"""
services/dob_correction_service.py — correcting an account's date of birth.

The person asks in the app (POST /users/me/dob-correction); a moderator decides
at /admin/dob-corrections. No proof of age is ever asked, by the owner's choice:
a moderator approves an obvious typo and declines when unsure, and the declared
date then stays. An approved correction is the one way an existing
date_of_birth changes (dob_source "corrected"): sign-up and the terms gate only
ever set a missing one.

A date under the minimum age (age_service) is accepted and marked, and never
approved, since an active account cannot hold one. The moderator suspends the
account instead (admin_service.suspend_account), and erase_underage, a sweep
job, deletes it UNDERAGE_ERASURE_DELAY later, unless it was restored (an unban
or an appeal) or an appeal is still waiting. The person is told both in their
language, with the appeal link.

Limits: one pending request per account, a new one cancelling the last, and at
most REQUEST_LIMIT requests in REQUEST_WINDOW, said with a 429 since the person
is signed in. The decision emails are Mail values, sent after the commit.
"""

from __future__ import annotations

import logging
import uuid
from datetime import date, datetime, timedelta, timezone

from sqlalchemy import func, select, update
from sqlalchemy.orm import Session

from app.errors import ApiError
from app.i18n import SUPPORTED, translator
from app.models.appeal import Appeal
from app.models.dob_correction_request import (
    APPROVED, CANCELLED, DECLINED, PENDING, RESTORED, SUSPENDED, DobCorrectionRequest,
)
from app.models.user import User
from app.services import account_service, admin_service, appeal_token, email_service
from app.services.age_service import MINIMUM_AGE, is_old_enough
from app.services.email_service import Mail

logger = logging.getLogger(__name__)

REQUEST_LIMIT = 2
REQUEST_WINDOW = timedelta(hours=24)
# How long an account suspended for an under-age date waits before the sweep
# deletes it: the time to appeal a mistaken date. The appeal link lasts as long.
UNDERAGE_ERASURE_DELAY = timedelta(days=30)
ERASURE_BATCH = 100

APPROVE, DECLINE, SUSPEND = "approve", "decline", "suspend"
DECISIONS = (APPROVE, DECLINE, SUSPEND)

# dob_source of a date a moderator approved.
SOURCE_CORRECTED = "corrected"

# The reason of record on the suspension's audit row, shown at /admin/log.
UNDERAGE_REASON = (
    "Date of birth under the minimum age, sent in a correction request (Terms §2). "
    "The account is deleted 30 days later unless restored or an appeal is waiting."
)


class DobCorrectionError(Exception):
    """A decision that cannot be made; the message is the dashboard's notice."""

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


def _now() -> datetime:
    return datetime.now(timezone.utc)


# ---------------------------------------------------------------------------
# The person's side
# ---------------------------------------------------------------------------

def current(db: Session, user_id: uuid.UUID) -> DobCorrectionRequest | None:
    """What the app shows: the pending request, else the latest decided one.
    A cancelled request is the person's own doing and shows nothing."""
    pending = db.execute(
        select(DobCorrectionRequest).where(
            DobCorrectionRequest.user_id == user_id,
            DobCorrectionRequest.status == PENDING,
        )
    ).scalar_one_or_none()
    if pending is not None:
        return pending
    return db.execute(
        select(DobCorrectionRequest)
        .where(
            DobCorrectionRequest.user_id == user_id,
            DobCorrectionRequest.status.in_((APPROVED, DECLINED, SUSPENDED, RESTORED)),
        )
        .order_by(DobCorrectionRequest.decided_at.desc(), DobCorrectionRequest.id)
        .limit(1)
    ).scalar_one_or_none()


def request_correction(
    db: Session, user: User, requested: date, *,
    confirm_under_minimum_age: bool, lang: str,
) -> DobCorrectionRequest:
    """Ask a moderator to correct the account's date of birth. Commits.

    A date under the minimum age needs the person's confirmation that they read
    the warning (confirm_under_minimum_age), the server-side half of the app's
    dialog. A new request cancels the pending one.
    """
    # FOR UPDATE: two requests for one account take turns, so the second's count
    # and its cancellation see the first.
    user = db.execute(
        select(User).where(User.id == user.id).with_for_update()
    ).scalar_one()
    if user.date_of_birth is None:
        # A pre-gate account declares its date at the terms gate, not here.
        raise ApiError(
            status_code=409, code="dob_not_declared",
            detail="This account has no date of birth to correct yet.",
        )
    if requested == user.date_of_birth:
        raise ApiError(
            status_code=400, code="dob_same_as_current",
            detail="This is already the account's date of birth.",
        )
    under = not is_old_enough(requested)
    if under and not confirm_under_minimum_age:
        raise ApiError(
            status_code=400, code="underage_confirmation_required",
            detail=(f"This date is under the minimum age of {MINIMUM_AGE}: "
                    "confirm that you read what follows."),
        )

    now = _now()
    asked = db.execute(
        select(func.count())
        .select_from(DobCorrectionRequest)
        .where(
            DobCorrectionRequest.user_id == user.id,
            DobCorrectionRequest.created_at > now - REQUEST_WINDOW,
        )
    ).scalar_one()
    if asked >= REQUEST_LIMIT:
        raise ApiError(
            status_code=429, code="dob_correction_limited",
            detail="A date-of-birth correction can be asked for twice a day.",
        )

    db.execute(
        update(DobCorrectionRequest)
        .where(
            DobCorrectionRequest.user_id == user.id,
            DobCorrectionRequest.status == PENDING,
        )
        .values(status=CANCELLED, decided_at=now)
        .execution_options(synchronize_session=False)
    )
    req = DobCorrectionRequest(
        user_id=user.id,
        previous_date=user.date_of_birth,
        previous_source=user.dob_source,
        requested_date=requested,
        under_minimum_age=under,
        status=PENDING,
        lang=lang if lang in SUPPORTED else "en",
        created_at=now,
    )
    db.add(req)
    db.commit()
    db.refresh(req)
    return req


def cancel(db: Session, user: User) -> None:
    """The person withdraws the pending request. Idempotent. Commits."""
    db.execute(
        update(DobCorrectionRequest)
        .where(
            DobCorrectionRequest.user_id == user.id,
            DobCorrectionRequest.status == PENDING,
        )
        .values(status=CANCELLED, decided_at=_now())
        .execution_options(synchronize_session=False)
    )
    db.commit()


# ---------------------------------------------------------------------------
# The moderator's side (/admin/dob-corrections)
# ---------------------------------------------------------------------------

def pending(db: Session) -> list[tuple[DobCorrectionRequest, User]]:
    """The queue, oldest first."""
    return [
        (req, user) for req, user in db.execute(
            select(DobCorrectionRequest, User)
            .join(User, User.id == DobCorrectionRequest.user_id)
            .where(DobCorrectionRequest.status == PENDING)
            .order_by(DobCorrectionRequest.created_at, DobCorrectionRequest.id)
        ).all()
    ]


def history(db: Session, user_ids: list[uuid.UUID]) -> dict[uuid.UUID, dict[str, int]]:
    """Each account's earlier decided requests by status, for the queue's rows."""
    counts: dict[uuid.UUID, dict[str, int]] = {}
    for user_id, status, n in db.execute(
        select(DobCorrectionRequest.user_id, DobCorrectionRequest.status, func.count())
        .where(
            DobCorrectionRequest.user_id.in_(user_ids),
            DobCorrectionRequest.status.in_((APPROVED, DECLINED, SUSPENDED, RESTORED)),
        )
        .group_by(DobCorrectionRequest.user_id, DobCorrectionRequest.status)
    ).all():
        counts.setdefault(user_id, {})[status] = n
    return counts


def decide(
    db: Session, admin: User, request_id: uuid.UUID, decision: str,
) -> list[Mail]:
    """Apply a moderator's decision. Commits; the emails go after.

    approve — the account takes the requested date (dob_source "corrected");
    decline — nothing changes; suspend — only for a date under the minimum age,
    which can never be approved: the account is suspended, and erase_underage
    deletes it UNDERAGE_ERASURE_DELAY later. The age is checked on the day of
    the decision, not on the day of the request.
    """
    if decision not in DECISIONS:
        raise DobCorrectionError("Unknown decision.")
    req = db.execute(
        select(DobCorrectionRequest)
        .where(DobCorrectionRequest.id == request_id)
        .with_for_update()
    ).scalar_one_or_none()
    if req is None or req.status != PENDING:
        db.rollback()
        # Another tab, a double submit, or the person cancelled meanwhile.
        raise DobCorrectionError("That request was already handled or withdrawn.")
    user = db.execute(
        select(User).where(User.id == req.user_id).with_for_update()
    ).scalar_one()

    under = not is_old_enough(req.requested_date)
    if decision == APPROVE and under:
        db.rollback()
        raise DobCorrectionError(
            f"A date under {MINIMUM_AGE} can't be approved: suspend the account, "
            "or decline the request as a typo."
        )
    if decision == SUSPEND and not under:
        db.rollback()
        raise DobCorrectionError(
            f"Only a date under {MINIMUM_AGE} suspends the account: approve or decline it."
        )

    if decision == APPROVE:
        user.date_of_birth = req.requested_date
        user.dob_source = SOURCE_CORRECTED
        req.status = APPROVED
        mails = [_decision_mail(user, req, "dob_correction_approved")]
    elif decision == DECLINE:
        req.status = DECLINED
        mails = [_decision_mail(user, req, "dob_correction_declined")]
    else:
        log = admin_service.suspend_account(db, admin, user, UNDERAGE_REASON)
        req.status = SUSPENDED
        mails = [_suspended_mail(user, req, log.id)]
    req.decided_at = _now()
    req.decided_by = admin.id
    db.commit()
    return mails


# ---------------------------------------------------------------------------
# The sweep's job
# ---------------------------------------------------------------------------

def erase_underage(db: Session, settings) -> int:
    """UNDERAGE_ERASURE_DELAY after an under-age suspension, delete the account
    (account_service.erase_account, which also blocks its address from signing up
    again) and email it. Returns how many.

    A restored account's request already reads "restored": an unban and an
    appeal that lifts the ban mark it at once (admin_service.reactivate_account),
    so a later suspension for anything else can never bring the deletion back.
    An active account is never erased, whatever its request says. One with an
    appeal still waiting, or under a legal hold, is asked again at the next
    sweep. Each erasure commits on its own, and one that fails is rolled back
    and retried on the next run.
    """
    due = db.execute(
        select(DobCorrectionRequest)
        .where(
            DobCorrectionRequest.status == SUSPENDED,
            DobCorrectionRequest.decided_at <= _now() - UNDERAGE_ERASURE_DELAY,
        )
        .order_by(DobCorrectionRequest.decided_at, DobCorrectionRequest.id)
        .limit(ERASURE_BATCH)
    ).scalars().all()

    erased = 0
    for req in due:
        try:
            user = db.get(User, req.user_id)
            if user is None:
                continue
            if user.is_active:
                # Reactivated some other way (an operator's SQL): restored all the same.
                req.status = RESTORED
                db.commit()
                continue
            if _appeal_waiting(db, user.id) or account_service.erasure_blocked(db, user):
                continue
            address, lang = user.email, req.lang
            # The request goes with the account (CASCADE); the suspension's audit
            # row stays as the record.
            if not account_service.erase_account(db, user):
                continue
        except Exception:
            db.rollback()
            logger.exception("under-age account erasure failed")
            continue
        erased += 1
        email_service.send_mails([_erased_mail(address, lang, settings)])
    return erased


def _appeal_waiting(db: Session, user_id: uuid.UUID) -> bool:
    return db.execute(
        select(Appeal.id).where(Appeal.user_id == user_id, Appeal.status == "pending")
        .limit(1)
    ).first() is not None


# ---------------------------------------------------------------------------
# Emails — in the language the request was made in
# ---------------------------------------------------------------------------

def _decision_mail(user: User, req: DobCorrectionRequest, prefix: str) -> Mail:
    t = translator(req.lang)
    return Mail(
        to=user.email,
        subject=t(f"{prefix}_subject"),
        html=email_service.branded_email_html(
            t("dob_correction_heading"), t(f"{prefix}_body"),
            t("open_ntripi"), email_service.web_app_link(), lang=req.lang,
        ),
    )


def _suspended_mail(user: User, req: DobCorrectionRequest, log_id: uuid.UUID) -> Mail:
    t = translator(req.lang)
    link = appeal_token.appeal_link(appeal_token.mint_appeal_token(
        user.id, admin_service.TARGET_USER, user.id, log_id,
    ))
    return Mail(
        to=user.email,
        subject=t("dob_underage_suspended_subject"),
        html=email_service.branded_email_html(
            t("dob_underage_suspended_heading"),
            t("dob_underage_suspended_body", age=MINIMUM_AGE,
              days=UNDERAGE_ERASURE_DELAY.days),
            t("dob_underage_appeal_button"), link, lang=req.lang,
        ),
    )


def _erased_mail(address: str, lang: str, settings) -> Mail:
    t = translator(lang)
    return Mail(
        to=address,
        subject=t("dob_underage_erased_subject"),
        html=email_service.branded_email_html(
            t("delete_done_heading"),
            t("dob_underage_erased_body", age=MINIMUM_AGE),
            t("delete_keeps_link"), account_service.what_deletion_keeps_link(lang, settings),
            lang=lang,
        ),
    )
