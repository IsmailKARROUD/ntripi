"""
test_moderation_record_retention.py — how long moderation records outlive what
they concern (Privacy §10, since 2026-12-15).

While an account, a trip or a review exists, its moderation decisions and the
reports about it stay with it. Once it is gone, the sweep deletes them — and the
trip covers kept as evidence at the erasure — MODERATION_RECORD_RETENTION_YEARS
after the newest of them, unless a legal escalation names it. The variable may
go below the period the policy promises (MODERATION_RECORDS_MAX_YEARS), never
above. Until 2026-12-15 they were kept "without a time limit".

Also here: the two purges that ran only on the next write (an image check's
record, a reporter's IP hash) now run from the sweep as well.
"""

from __future__ import annotations

import uuid
from datetime import datetime, timedelta, timezone

import pytest
from pydantic import ValidationError

from conftest import (
    ADMIN_BASIC, TestingSessionLocal, admin_session, make_admin, register_user,
)
from app.config import Settings, get_settings
from app.constants.help import articles
from app.constants.privacy import MODERATION_RECORDS_MAX_YEARS, get_privacy
from app.models.content_report import ContentReport
from app.models.image_moderation_log import ImageModerationLog
from app.models.legal_escalation import LegalEscalation
from app.models.moderation_log import ModerationLog
from app.services import sweep_service

YEAR = timedelta(days=365)
DAY = timedelta(days=1)
PERIOD = MODERATION_RECORDS_MAX_YEARS * YEAR  # the default variable

# The words each language's policy and help use for the promised period. A new
# MODERATION_RECORDS_MAX_YEARS fails here until all six texts say it.
PERIOD_WORDS = {
    5: {"en": "five years", "fr": "cinq ans", "es": "cinco años",
        "de": "fünf Jahre", "ar": "خمس سنوات", "zh": "五年"},
}


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _run_sweep() -> dict:
    db = TestingSessionLocal()
    try:
        return sweep_service.run_moderation_sweep(db, get_settings())
    finally:
        db.close()


@pytest.fixture()
def storage_deletes(monkeypatch) -> list[str]:
    """The keys the sweep hands to storage, after its commit."""
    keys: list[str] = []
    monkeypatch.setattr(
        sweep_service, "delete_from_sync", lambda key: keys.append(key) or True
    )
    return keys


def _seed(*rows) -> list[uuid.UUID]:
    db = TestingSessionLocal()
    try:
        db.add_all(rows)
        db.commit()
        return [row.id for row in rows]
    finally:
        db.close()


def _decision(target_type: str, target_id, age: timedelta, action: str = "ban") -> ModerationLog:
    # A moderator's row: its copy holds what a deleted account leaves behind.
    return ModerationLog(
        target_type=target_type, target_id=target_id, action=action,
        reason="Spam account", created_at=_now() - age,
        content_snapshot={"username": "gone", "email": "gone@example.com"},
    )


def _report(target_type: str, target_id, filed: timedelta,
            resolved: timedelta | None = None) -> ContentReport:
    # Resolved, so the SLA step leaves it alone: only the retention rule acts.
    return ContentReport(
        target_type=target_type, target_id=target_id, reason="spam",
        notes="the reporter's own words", created_at=_now() - filed,
        resolved_at=_now() - (resolved if resolved is not None else filed),
        resolution="dismissed",
    )


def _escalation(target_type: str, target_id, *, closed: bool,
                report_id=None) -> LegalEscalation:
    return LegalEscalation(
        target_type=target_type, target_id=target_id, source="report",
        report_id=report_id, created_at=_now() - 6 * YEAR,
        closed_at=_now() - 6 * YEAR if closed else None,
        closure_note="Reviewed" if closed else None,
    )


def _still_there(model, ids) -> list[bool]:
    db = TestingSessionLocal()
    try:
        return [db.get(model, row_id) is not None for row_id in ids]
    finally:
        db.close()


# ---------------------------------------------------------------------------
# The rule
# ---------------------------------------------------------------------------

def test_a_deleted_accounts_records_go_five_years_after_the_last_one(client, storage_deletes):
    gone_user, gone_trip = uuid.uuid4(), uuid.uuid4()
    decisions = _seed(
        _decision("user", gone_user, PERIOD + DAY),
        _decision("itinerary", gone_trip, PERIOD + DAY, action="hide"),
    )
    reports = _seed(_report("user", gone_user, PERIOD + 2 * DAY, resolved=PERIOD + DAY))

    counters = _run_sweep()

    assert _still_there(ModerationLog, decisions) == [False, False]
    assert _still_there(ContentReport, reports) == [False]
    assert counters["moderation_records_purged"] == 2
    assert counters["reports_purged"] == 1
    # The trip's cover, kept as evidence at the erasure, goes with its records.
    assert storage_deletes == [f"itineraries/{gone_trip}.jpg"]
    assert counters["evidence_images_deleted"] == 1


def test_a_day_younger_they_stay(client, storage_deletes):
    gone_user = uuid.uuid4()
    decisions = _seed(_decision("user", gone_user, PERIOD - DAY))
    reports = _seed(_report("user", gone_user, PERIOD - DAY))

    _run_sweep()

    assert _still_there(ModerationLog, decisions) == [True]
    assert _still_there(ContentReport, reports) == [True]
    assert storage_deletes == []


def test_while_the_account_exists_its_records_stay(client):
    alive = register_user(client, "stillhere", "stillhere@example.com")
    decisions = _seed(_decision("user", uuid.UUID(str(alive["user_id"])), 10 * YEAR, action="warn"))

    _run_sweep()

    assert _still_there(ModerationLog, decisions) == [True]


@pytest.mark.parametrize("closed", [False, True])
def test_whatever_a_legal_escalation_names_stays(client, closed):
    # How long a possible offence's evidence is kept is a lawyer's question.
    gone_user = uuid.uuid4()
    decisions = _seed(_decision("user", gone_user, 10 * YEAR))
    _seed(_escalation("user", gone_user, closed=closed))

    _run_sweep()

    assert _still_there(ModerationLog, decisions) == [True]


def test_the_newest_decision_or_report_starts_the_clock(client):
    recent_report, recent_resolution = uuid.uuid4(), uuid.uuid4()
    decisions = _seed(
        _decision("user", recent_report, 10 * YEAR),
        _decision("user", recent_resolution, 10 * YEAR),
    )
    reports = _seed(
        _report("user", recent_report, YEAR),
        # Filed long ago, decided last year: the decision is what counts.
        _report("user", recent_resolution, 10 * YEAR, resolved=YEAR),
    )

    _run_sweep()

    assert _still_there(ModerationLog, decisions) == [True, True]
    assert _still_there(ContentReport, reports) == [True, True]


def test_a_report_an_escalation_points_at_keeps_its_link(client):
    # A report that never named its target goes by its own date — unless an
    # escalation points at it: deleting it would null the escalation's link.
    linked, loose = _seed(
        _report("itinerary", None, 10 * YEAR), _report("itinerary", None, 10 * YEAR),
    )
    _seed(_escalation("itinerary", uuid.uuid4(), closed=True, report_id=linked))

    _run_sweep()

    assert _still_there(ContentReport, [linked, loose]) == [True, False]


def test_a_report_the_sweep_just_closed_is_not_purged_with_it(client):
    # The SLA step closes a long-pending report in the same sweep: that closing
    # is its newest date. Before the flush, the purge deleted the row under the
    # session's pending write and the whole sweep failed on commit.
    pending, = _seed(ContentReport(
        target_type="itinerary", target_id=None, reason="spam",
        created_at=_now() - 10 * YEAR, resolution="pending",
    ))

    _run_sweep()

    assert _still_there(ContentReport, [pending]) == [True]


def test_the_period_follows_the_variable(client, monkeypatch):
    monkeypatch.setattr(get_settings(), "MODERATION_RECORD_RETENTION_YEARS", 1)
    decisions = _seed(_decision("user", uuid.uuid4(), 2 * YEAR))

    _run_sweep()

    assert _still_there(ModerationLog, decisions) == [False]


def test_a_period_above_the_policys_refuses_to_start():
    assert Settings(
        MODERATION_RECORD_RETENTION_YEARS=MODERATION_RECORDS_MAX_YEARS
    ).MODERATION_RECORD_RETENTION_YEARS == MODERATION_RECORDS_MAX_YEARS
    with pytest.raises(ValidationError, match="Privacy §10"):
        Settings(MODERATION_RECORD_RETENTION_YEARS=MODERATION_RECORDS_MAX_YEARS + 1)


@pytest.mark.parametrize("lang", ["en", "fr", "es", "de", "ar", "zh"])
def test_the_policy_and_the_help_state_the_period(lang):
    words = PERIOD_WORDS.get(MODERATION_RECORDS_MAX_YEARS)
    assert words, (
        f"MODERATION_RECORDS_MAX_YEARS is {MODERATION_RECORDS_MAX_YEARS}: write it "
        "into Privacy §10 and help#what-deletion-keeps in six languages, then here"
    )
    assert words[lang] in get_privacy(lang)
    article = next(a for a in articles(lang) if a.slug == "your-data-and-privacy")
    block = next(b for b in article.blocks if b.anchor == "what-deletion-keeps")
    assert words[lang] in block.body


def test_the_moderation_log_page_says_how_long_it_keeps_a_copy(client, admin_enabled, monkeypatch):
    # It used to say the evidence survives the purge of what it concerns, full stop.
    register_user(client, "opsadmin", "ops@test.com")
    make_admin("ops@test.com")
    admin_session(client, "ops@test.com")
    monkeypatch.setattr(get_settings(), "MODERATION_RECORD_RETENTION_YEARS", 3)
    page = client.get("/admin/log", auth=ADMIN_BASIC).text
    assert "for\n  3 years after the newest" in page


# ---------------------------------------------------------------------------
# The two purges that waited for the next write
# ---------------------------------------------------------------------------

def test_old_image_checks_and_ip_hashes_go_without_new_traffic(client):
    old_check, = _seed(ImageModerationLog(
        image_hash="0" * 64, target_kind="avatar", action="approved",
        labels=[], created_at=_now() - 91 * DAY,
    ))
    hashed, = _seed(ContentReport(
        target_type="itinerary", target_id=uuid.uuid4(), reason="spam",
        reporter_ip_hash="f" * 64, created_at=_now() - 2 * DAY,
        resolved_at=_now() - 2 * DAY, resolution="dismissed",
    ))

    counters = _run_sweep()

    assert _still_there(ImageModerationLog, [old_check]) == [False]
    db = TestingSessionLocal()
    try:
        assert db.get(ContentReport, hashed).reporter_ip_hash is None
    finally:
        db.close()
    assert counters["image_logs_purged"] == 1
    assert counters["report_ip_hashes_cleared"] == 1
