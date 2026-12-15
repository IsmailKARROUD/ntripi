"""
services/sweep_service.py — the periodic moderation sweep.

Three jobs, in one pass so a single scheduler trigger is all the deployment needs:

  1. SLA enforcement. A report that nobody has reviewed is auto-actioned before
     the 24 h deadline. The clock starts when the report is FILED, not when the
     sweep runs, so the threshold is 20 h by default (capped at 22): worst case
     is threshold + sweep interval, which leaves room for a couple of missed
     runs during a deploy.

  2. Post-outage re-check. Content that published as 'pending' because no
     provider answered is scanned again. This is the other half of the
     never-silently-approve promise: 'pending' is not a resting state.

  3. Housekeeping. Expired cache entries and old reviewed decisions are purged,
     and so is every row past its retention period — test_retention_coverage.py
     states each table's.

  4. Place IDs. Google place IDs a year old are refreshed with the free
     IDs-only call, after the commit and outside any transaction.

  5. Deferred account deletions. A deletion asked for on the web while a legal
     escalation held the account is done once every escalation on it is
     closed (account_service.erase_deferred) — each erasure its own commit.

  6. Under-age deletions. An account suspended for a date of birth under the
     minimum age is deleted 30 days later, unless it was restored or an appeal
     is waiting (dob_correction_service.erase_underage).

Every step is idempotent — running twice produces no additional effect — and a
PostgreSQL advisory lock makes concurrent runs impossible, so the HTTP endpoint,
the in-process timer, and a second container can all fire without stepping on
each other.

All times UTC. Emails are collected during the transaction and sent after the
commit, best-effort.
"""

from __future__ import annotations

import logging
from datetime import datetime, timedelta, timezone

from sqlalchemy import Connection, delete, func, select, text, update
from sqlalchemy.orm import Session

from app.models.content_report import ContentReport
from app.models.device_token import DeviceToken
from app.models.itinerary import Itinerary
from app.models.itinerary_rating import ItineraryRating
from app.models.legal_escalation import LegalEscalation
from app.models.moderation_log import ModerationLog
from app.models.security_audit_log import SecurityAuditLog
from app.models.stop import Stop
from app.models.text_moderation_cache import TextModerationCache
from app.models.text_moderation_decision import TextModerationDecision
from app.models.user import User
from app.services import (
    account_service, admin_service, bug_report_service, dob_correction_service,
    edit_lock_service, email_change_service, email_service, email_token_service,
    google_places,
    moderation_actions, moderation_service, notification_service,
    refresh_token_service, report_service, text_moderation_service,
    translation_service,
)
from app.services.token_util import as_aware_utc
from app.storage.factory import delete_from_sync
from app.storage.keys import itinerary_cover_key
from app.services.moderation_email_service import build_reason, send_auto_action_email
from app.validators.map_link import map_link_words

logger = logging.getLogger(__name__)

# Arbitrary but fixed: any process taking this lock is "the sweep". Two runs
# holding it simultaneously is exactly what we are preventing.
SWEEP_LOCK_KEY = 8_215_309_471_002_117

# Bounds one run's cost — a backlog is worked off over several runs rather than
# spending an unbounded amount on a paid API in a single pass.
RECHECK_BATCH = 100
SLA_BATCH = 200


def run_moderation_sweep(db: Session, settings) -> dict:
    """Run one sweep. Returns counters (also the endpoint's response body).

    Skips immediately if another run holds the lock — the next scheduled tick
    will pick the work up, which is preferable to two runs racing.
    """
    held, lock_conn = _acquire_lock(db)
    if not held:
        logger.info("moderation sweep skipped — another run holds the lock")
        return {"skipped": "locked"}

    counters = {
        "sla_hidden": 0,
        "sla_already_hidden": 0,
        "rechecked": 0,
        "still_pending": 0,
        "recheck_hidden": 0,
        "cache_purged": 0,
        "decisions_purged": 0,
        "bug_reports_purged": 0,
        "notifications_purged": 0,
        "device_tokens_purged": 0,
        "security_log_purged": 0,
        "refresh_tokens_purged": 0,
        "email_tokens_purged": 0,
        "email_change_links_sent": 0,
        "email_change_requests_purged": 0,
        "edit_locks_purged": 0,
        "translations_purged": 0,
        "place_search_usage_purged": 0,
        "place_ids_checked": 0,
        "place_ids_changed": 0,
        "place_ids_missing": 0,
        "deferred_erasures": 0,
        "underage_erasures": 0,
        "image_logs_purged": 0,
        "report_ip_hashes_cleared": 0,
        "moderation_records_purged": 0,
        "reports_purged": 0,
        "evidence_images_deleted": 0,
    }
    try:
        notifications: list[dict] = []
        _enforce_sla(db, settings, counters, notifications)
        _recheck_pending(db, settings, counters, notifications)
        # An email change whose 7-day wait is over: the new address's link.
        change_mails = email_change_service.send_due_links(db)
        counters["email_change_links_sent"] = len(change_mails)
        _purge(db, settings, counters)
        evidence_keys = _purge_moderation_records(db, settings, counters)
        db.commit()

        # After the commit: the records that kept these covers are gone for good.
        counters["evidence_images_deleted"] = sum(
            delete_from_sync(key) for key in evidence_keys
        )

        # After the commit: a mail outage must never roll back an action.
        for note in notifications:
            try:
                send_auto_action_email(settings=settings, **note)
            except Exception:
                logger.exception("sweep author notification failed")
        email_service.send_mails(change_mails)

        # Its own commits, and it calls Google: after everything above has
        # landed, so a Google outage can never cost the moderation work.
        try:
            _refresh_place_ids(db, settings, counters)
        except Exception:
            db.rollback()
            logger.exception("place ID refresh failed")

        # Last, and on its own: an erasure commits, and one that fails must
        # cost neither the moderation work nor the other erasures.
        try:
            counters["deferred_erasures"] = account_service.erase_deferred(db, settings)
        except Exception:
            db.rollback()
            logger.exception("deferred account erasures failed")
        try:
            counters["underage_erasures"] = dob_correction_service.erase_underage(db, settings)
        except Exception:
            db.rollback()
            logger.exception("under-age account erasures failed")
    except Exception:
        db.rollback()
        raise
    finally:
        _release_lock(lock_conn)

    logger.info("moderation sweep finished: %s", counters)
    return counters


# ---------------------------------------------------------------------------
# 1. SLA enforcement
# ---------------------------------------------------------------------------

def _enforce_sla(db: Session, settings, counters: dict, notifications: list) -> None:
    """Hide content whose report is about to breach the review deadline.

    The appeal path stays open — this is a provisional action taken because we
    ran out of time, not a judgement.
    """
    deadline = datetime.now(timezone.utc) - timedelta(hours=settings.MODERATION_SLA_HOURS)

    reports = db.execute(
        select(ContentReport)
        .where(
            ContentReport.resolution == "pending",
            ContentReport.created_at < deadline,
        )
        .order_by(ContentReport.created_at.asc())  # oldest first: closest to breach
        .limit(SLA_BATCH)
    ).scalars().all()

    for report in reports:
        target = moderation_actions.load_target(db, report.target_type, report.target_id)
        if target is None:
            # Content already gone; close the report so it stops being re-scanned.
            report.resolution = "auto_hidden"
            report.resolved_at = datetime.now(timezone.utc)
            counters["sla_already_hidden"] += 1
            continue

        author = moderation_actions.target_author(db, report.target_type, target)
        label = moderation_actions.target_label(report.target_type, target)
        log = moderation_actions.auto_hide(
            db, report.target_type, target,
            action="auto_hide_sla",
            reason=build_reason("auto_hide_sla", report.reason)
            + f" Report filed {report.created_at.isoformat()}, "
            f"deadline {settings.MODERATION_SLA_HOURS}h.",
            report=report,
        )
        if log is None:
            counters["sla_already_hidden"] += 1
            continue

        counters["sla_hidden"] += 1
        if author is not None:
            notifications.append({
                "user": author,
                "action": "auto_hide_sla",
                "item_label": label,
                "category": report.reason,
                "log_id": log.id,
                "target_type": report.target_type,
                "target_id": report.target_id,
            })


# ---------------------------------------------------------------------------
# 2. Post-outage re-check
# ---------------------------------------------------------------------------

# Which text belongs to each target type — every field the write paths scan.
def _itinerary_fields(row: Itinerary) -> dict:
    """The header AND everything that rolls up to the itinerary's status. A stop
    note or a leg written during an outage makes the itinerary 'pending' just as
    a title does; re-scanning only the header approved that text unread."""
    fields = {
        "title": row.title,
        "description": row.description,
        "recommended_period_note": row.recommended_period_note,
    }
    # Sorted, so the joined document (and its cache key) is stable across runs.
    for stop in sorted(row.stops, key=lambda s: str(s.id)):
        fields[f"stop:{stop.id}:place_name"] = stop.place_name
        fields[f"stop:{stop.id}:place_address"] = stop.place_address
        fields[f"stop:{stop.id}:notes"] = stop.notes
        fields[f"stop:{stop.id}:google_place_query"] = stop.google_place_query
        fields[f"stop:{stop.id}:map_url"] = map_link_words(stop.map_url)
        for note in sorted(stop.annotations, key=lambda a: str(a.id)):
            fields[f"annotation:{note.id}"] = note.content
    for note in sorted(row.annotations, key=lambda a: str(a.id)):
        fields[f"itinerary_annotation:{note.id}"] = note.content
    for segment in sorted(row.segments, key=lambda s: str(s.id)):
        for leg in sorted(segment.legs, key=lambda leg: str(leg.id)):
            fields[f"leg:{leg.id}:line"] = leg.line
            fields[f"leg:{leg.id}:direction"] = leg.direction
            fields[f"leg:{leg.id}:notes"] = leg.notes
    return fields


def _rating_fields(row: ItineraryRating) -> dict:
    return {"note": row.note}


def _user_fields(row: User) -> dict:
    # username too: registration scans it, so an outage there left it unscanned.
    return {"username": row.username, "display_name": row.display_name, "bio": row.bio}


_RECHECK_SOURCES = (
    (moderation_actions.TARGET_ITINERARY, Itinerary, _itinerary_fields),
    (moderation_actions.TARGET_RATING, ItineraryRating, _rating_fields),
    (moderation_actions.TARGET_USER, User, _user_fields),
)


def _recheck_pending(db: Session, settings, counters: dict, notifications: list) -> None:
    """Re-scan content that published unscanned during a provider outage."""
    if not text_moderation_service.is_enabled(settings):
        return

    remaining = RECHECK_BATCH
    for target_type, model, fields_of in _RECHECK_SOURCES:
        if remaining <= 0:
            break
        rows = db.execute(
            select(model)
            .where(model.moderation_status == "pending")
            .limit(remaining)
        ).scalars().all()
        remaining -= len(rows)

        for row in rows:
            # May be None for anonymized content (the author deleted their
            # account) — there is nobody to notify, but it still needs a verdict.
            author = moderation_actions.target_author(db, target_type, row)

            ctx = text_moderation_service.TextModerationContext(
                db=db, settings=settings, target_type=target_type,
                author=author, target_id=row.id, source="recheck",
            )
            try:
                text_moderation_service.moderate_fields_or_raise(fields_of(row), ctx)
            except text_moderation_service.TextModerationRejectedError as exc:
                # The content is already live, so there is no write to block —
                # take it down and tell the author instead.
                counters["rechecked"] += 1
                _hide_after_recheck(
                    db, target_type, row, author, exc.categories, counters,
                    notifications, status="rejected",
                )
                continue

            counters["rechecked"] += 1
            if ctx.status == "pending":
                # Provider still down. Leave it pending for the next run.
                counters["still_pending"] += 1
                continue

            if ctx.status == "hidden":
                _hide_after_recheck(
                    db, target_type, row, author, ["sexual/minors"], counters,
                    notifications, status="hidden",
                    escalate_decision_id=ctx.decision_id,
                )
                continue

            # An upload the image provider never saw is still unreviewed: clean
            # text alone must not approve the itinerary that carries it.
            if (
                ctx.status == "approved"
                and target_type == moderation_actions.TARGET_ITINERARY
                and admin_service.has_queued_image(db, row.id)
            ):
                counters["still_pending"] += 1
                continue

            # 'approved' or 'flagged' — the re-check produced a real verdict, so
            # assign it rather than escalate-only: 'pending' means we never
            # actually had one to escalate from.
            moderation_actions.set_status(target_type, row, ctx.status)


def _hide_after_recheck(
    db: Session, target_type: str, row, author, categories: list[str],
    counters: dict, notifications: list, *, status: str,
    escalate_decision_id=None,
) -> None:
    """Take down content that a re-check condemned.

    `status` is 'rejected' when the verdict would have blocked the original
    write, 'hidden' for a minors escalation. Always set through auto_hide so an
    itinerary's concurrency ETag survives.
    """
    category = categories[0] if categories else None
    log = moderation_actions.auto_hide(
        db, target_type, row,
        action="auto_reject",
        reason=build_reason("auto_reject", category)
        + " Detected on re-check after a provider outage.",
        status=status,
    )
    if log is None:
        return
    counters["recheck_hidden"] += 1

    if escalate_decision_id is not None:
        moderation_actions.escalate(
            db, target_type, row, source="score", decision_id=escalate_decision_id
        )

    if author is not None:
        notifications.append({
            "user": author,
            "action": "auto_reject",
            "item_label": moderation_actions.target_label(target_type, row),
            "category": category,
            "log_id": log.id,
            "target_type": target_type,
            "target_id": row.id,
        })


# ---------------------------------------------------------------------------
# 3. Housekeeping
# ---------------------------------------------------------------------------

def _purge(db: Session, settings, counters: dict) -> None:
    now = datetime.now(timezone.utc)

    result = db.execute(
        delete(TextModerationCache).where(TextModerationCache.expires_at < now)
    )
    counters["cache_purged"] = result.rowcount or 0

    cutoff = now - timedelta(days=settings.TEXT_MODERATION_LOG_RETENTION_DAYS)
    # Unreviewed rows are the moderator queue — retention must never empty it.
    result = db.execute(
        delete(TextModerationDecision).where(
            TextModerationDecision.created_at < cutoff,
            TextModerationDecision.reviewed_at.isnot(None),
        )
    )
    counters["decisions_purged"] = result.rowcount or 0

    # Bug-report screenshots can contain a third party's data — retention is a
    # privacy duty, not housekeeping. Only closed reports are eligible.
    counters["bug_reports_purged"] = bug_report_service.purge_expired(db, settings)

    # Read notifications only — an unread one is still the recipient's only
    # notice that something happened to them.
    counters["notifications_purged"] = notification_service.purge_expired(
        db, settings
    )

    # Device tokens that stopped checking in. An uninstall never tells us; the
    # send path prunes whatever FCM reports dead, and this catches the rest.
    device_cutoff = now - timedelta(days=settings.DEVICE_TOKEN_RETENTION_DAYS)
    result = db.execute(
        delete(DeviceToken).where(DeviceToken.last_seen_at < device_cutoff)
    )
    counters["device_tokens_purged"] = result.rowcount or 0

    # Each row holds an IP address and a browser; the privacy policy must state the period.
    log_cutoff = now - timedelta(days=settings.SECURITY_LOG_RETENTION_DAYS)
    result = db.execute(
        delete(SecurityAuditLog).where(SecurityAuditLog.created_at < log_cutoff)
    )
    counters["security_log_purged"] = result.rowcount or 0

    # Sessions and emailed links, a month after they expire (token_util.EXPIRED_TOKEN_KEPT).
    counters["refresh_tokens_purged"] = refresh_token_service.purge_expired(db, now)
    counters["email_tokens_purged"] = email_token_service.purge_expired(db, now)
    # Email changes, 30 days after they complete, are cancelled or expire.
    counters["email_change_requests_purged"] = email_change_service.purge(db, now)

    # Housekeeping only: a claim that survives this is still correctly reported
    # as takeable, since staleness is derived from last_heartbeat_at at read
    # time rather than stored.
    counters["edit_locks_purged"] = edit_lock_service.purge_expired(db, settings)

    # The safety net behind every delete path's own purge_orphans, plus
    # translations of moderator-removed trips and stale usage counters.
    counters["translations_purged"] = translation_service.purge_for_sweep(db)

    counters["place_search_usage_purged"] = google_places.purge_usage(db, now)

    # Both also run on the next scan or anonymous report; here, so a quiet week
    # cannot keep a record past the period Privacy §10 and §8 state.
    counters["image_logs_purged"] = moderation_service.purge_expired_logs(db, now)
    counters["report_ip_hashes_cleared"] = report_service.scrub_expired_ip_hashes(
        db, now - report_service.RATE_WINDOW
    )


# The table behind each target_type, for "does it still exist?".
_TARGET_TABLES = {"user": User, "itinerary": Itinerary, "rating": ItineraryRating}


def _purge_moderation_records(db: Session, settings, counters: dict) -> list[str]:
    """Delete the moderation decisions and reports about an account, a trip or
    a review that no longer exists, once the newest of them is
    MODERATION_RECORD_RETENTION_YEARS old (Privacy §10). While it exists they
    stay with it; whatever a legal escalation names stays regardless — how long
    that evidence is kept is a lawyer's question. Returns the covers of the
    purged trips, kept as evidence at the erasure, for after the commit.
    """
    # The SLA step may just have closed a report: let the queries below see it,
    # and never bulk-delete a row the session still has to write.
    db.flush()
    now = datetime.now(timezone.utc)
    # 365-day years: never later than the "at the latest" the policy promises.
    cutoff = now - timedelta(days=365 * settings.MODERATION_RECORD_RETENTION_YEARS)

    # The newest decision or report per target.
    newest: dict[tuple, datetime] = {}

    def seen(kind, target_id, *dates) -> None:
        when = max(as_aware_utc(d) for d in dates if d is not None)
        key = (kind, target_id)
        newest[key] = max(newest[key], when) if key in newest else when

    for kind, target_id, last in db.execute(
        select(ModerationLog.target_type, ModerationLog.target_id,
               func.max(ModerationLog.created_at))
        .where(ModerationLog.target_id.is_not(None))
        .group_by(ModerationLog.target_type, ModerationLog.target_id)
    ):
        seen(kind, target_id, last)
    for kind, target_id, filed, resolved in db.execute(
        select(ContentReport.target_type, ContentReport.target_id,
               func.max(ContentReport.created_at), func.max(ContentReport.resolved_at))
        .where(ContentReport.target_id.is_not(None))
        .group_by(ContentReport.target_type, ContentReport.target_id)
    ):
        seen(kind, target_id, filed, resolved)

    held = {
        (kind, target_id) for kind, target_id in db.execute(
            select(LegalEscalation.target_type, LegalEscalation.target_id)
            .where(LegalEscalation.target_id.is_not(None))
        )
    }
    old = [key for key, when in newest.items() if when < cutoff and key not in held]

    gone: dict[str, list] = {}
    for kind, model in _TARGET_TABLES.items():
        ids = [target_id for k, target_id in old if k == kind]
        for start in range(0, len(ids), 500):
            chunk = ids[start:start + 500]
            alive = set(db.execute(select(model.id).where(model.id.in_(chunk))).scalars())
            gone.setdefault(kind, []).extend(t for t in chunk if t not in alive)

    # A report an escalation points at keeps its link: deleting it would null it.
    escalated_reports = select(LegalEscalation.report_id).where(
        LegalEscalation.report_id.is_not(None)
    )
    records = reports = 0
    for kind, ids in gone.items():
        for start in range(0, len(ids), 500):
            chunk = ids[start:start + 500]
            records += db.execute(delete(ModerationLog).where(
                ModerationLog.target_type == kind, ModerationLog.target_id.in_(chunk),
            ).execution_options(synchronize_session=False)).rowcount or 0
            reports += db.execute(delete(ContentReport).where(
                ContentReport.target_type == kind, ContentReport.target_id.in_(chunk),
                ContentReport.id.notin_(escalated_reports),
            ).execution_options(synchronize_session=False)).rowcount or 0
    # A record that never named its target can only go by its own date.
    # synchronize_session=False throughout: reconciling the session compares the
    # dates in Python, and the SLA step loaded rows SQLite returned naive.
    records += db.execute(delete(ModerationLog).where(
        ModerationLog.target_id.is_(None), ModerationLog.created_at < cutoff,
    ).execution_options(synchronize_session=False)).rowcount or 0
    reports += db.execute(delete(ContentReport).where(
        ContentReport.target_id.is_(None),
        func.coalesce(ContentReport.resolved_at, ContentReport.created_at) < cutoff,
        ContentReport.id.notin_(escalated_reports),
    ).execution_options(synchronize_session=False)).rowcount or 0

    counters["moderation_records_purged"] = records
    counters["reports_purged"] = reports
    return [itinerary_cover_key(t) for t in gone.get("itinerary", [])]


# ---------------------------------------------------------------------------
# 4. Place ID refresh
# ---------------------------------------------------------------------------

def _refresh_place_ids(db: Session, settings, counters: dict) -> None:
    """Confirm the oldest stored Google place IDs with the free IDs-only call.

    Reads a batch and commits before calling Google — no transaction stays open
    across the HTTP calls. Each write is conditional on the ID it read, so an
    editor's new pick made meanwhile wins. Stops have no updated_at and the
    itinerary's is never touched: a refresh must not 412 an open editor.
    """
    if not settings.google_place_search_enabled:
        return
    now = datetime.now(timezone.utc)
    stale = now - timedelta(days=settings.GOOGLE_PLACE_REFRESH_DAYS)
    rows = db.execute(
        select(Stop.id, Stop.google_place_id)
        .where(
            Stop.google_place_id.isnot(None),
            Stop.google_place_missing_at.is_(None),
            (Stop.google_place_checked_at.is_(None))
            | (Stop.google_place_checked_at < stale),
        )
        .order_by(Stop.google_place_checked_at.asc().nulls_first(), Stop.id)
        .limit(settings.GOOGLE_PLACE_REFRESH_BATCH)
    ).all()
    db.commit()

    for stop_id, place_id in rows:
        outcome = google_places.refresh(settings, place_id)
        if outcome.kind == "transient":
            # Quota, outage or a key problem: the rest of the batch would fail
            # the same way. The next run picks it up.
            break
        values: dict = {"google_place_checked_at": datetime.now(timezone.utc)}
        if outcome.kind == "changed":
            values["google_place_id"] = outcome.place_id
            counters["place_ids_changed"] += 1
        elif outcome.kind == "missing":
            values["google_place_missing_at"] = values["google_place_checked_at"]
            counters["place_ids_missing"] += 1
        db.execute(
            update(Stop)
            .where(Stop.id == stop_id, Stop.google_place_id == place_id)
            .values(**values)
            .execution_options(synchronize_session=False)
        )
        db.commit()
        counters["place_ids_checked"] += 1


# ---------------------------------------------------------------------------
# Concurrency guard
# ---------------------------------------------------------------------------

def _is_postgres(db: Session) -> bool:
    return db.get_bind().dialect.name == "postgresql"


def _acquire_lock(db: Session) -> tuple[bool, Connection | None]:
    """Take the sweep lock on a connection of its own. Returns (held, conn).

    An advisory lock belongs to one physical connection, and the sweep's session
    hands its connection back to the pool at every commit — so the unlock used to
    run on whichever connection came next, the lock stayed held by an idle pooled
    one, and most later runs answered skipped/locked while SLA hides stopped. A
    dedicated connection held for the whole run keeps take and release together.

    SQLite (tests, local dev) has no equivalent and is single-process anyway, so
    the lock is skipped there.
    """
    if not _is_postgres(db):
        return True, None
    conn = db.get_bind().connect()
    try:
        held = bool(conn.execute(
            text("SELECT pg_try_advisory_lock(:key)"), {"key": SWEEP_LOCK_KEY}
        ).scalar())
        # Ends the implicit transaction only; a session-level lock survives it.
        conn.commit()
    except Exception:
        conn.close()
        raise
    if not held:
        conn.close()
        return False, None
    return True, conn


def _release_lock(conn: Connection | None) -> None:
    if conn is None:
        return
    try:
        conn.execute(text("SELECT pg_advisory_unlock(:key)"), {"key": SWEEP_LOCK_KEY})
        conn.commit()
    except Exception:
        logger.exception("failed to release the moderation sweep lock")
        # Discarding the physical connection is what releases the lock for sure;
        # returning it to the pool would leave it held by an idle connection.
        conn.invalidate()
    finally:
        conn.close()
