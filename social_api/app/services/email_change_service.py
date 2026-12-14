"""
services/email_change_service.py — changing an account's email address.

The person asks in the app (POST /users/me/email-change, after
user_service.reauthenticate). The address changes only once both ends agree:

- "both": the OLD address approves and the NEW address confirms, each from its
  own link, within BOTH_TTL;
- "wait": the person can no longer open the old inbox. The old address is told
  and can cancel, and so can the app; after WAIT_PERIOD the sweep sends the new
  address its link (send_due_links), and confirming it makes the change.

The old address's email shows the new address masked: if that inbox is no
longer only the owner's, it must not learn where the account is going.

A completed change signs every session out (user_service.sign_out_everywhere)
and ends the Google sign-in, which was the old address's: from then on only the
new address signs in.

Limits: two requests a day, counted from the old-address links (one per
request, email_token_service.within_limits), and one completed change a day.
One open request per account; a new one cancels the last.

Emails are handed back as Mail values and sent by the caller after the commit:
a mail outage must never roll back a change, and nobody waits on the provider.
"""

from __future__ import annotations

import html
import uuid
from dataclasses import dataclass, field, replace
from datetime import datetime, timedelta, timezone

from sqlalchemy import delete, or_, select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.config import get_settings
from app.errors import ApiError
from app.i18n import SUPPORTED, translator
from app.models.email_change_request import EmailChangeRequest
from app.models.email_token import EmailToken
from app.models.user import User
from app.services import account_service, auth_service, email_service, user_service
from app.services import email_token_service as tokens
from app.services.token_util import as_aware_utc

WAIT_PERIOD = timedelta(days=7)
# "both" mode: both links, and the request itself.
BOTH_TTL = timedelta(hours=24)
# "wait" mode: the new address's link, from when the sweep sends it.
NEW_LINK_TTL = timedelta(hours=24)
# "wait" mode: the old address's cancel link outlives the wait, the sweep's
# delay and the new link's day, so it can cancel until the very end.
OLD_LINK_WAIT_TTL = WAIT_PERIOD + timedelta(days=2)
# Counted from the old-address links: one per request.
REQUEST_LIMITS = ((2, timedelta(hours=24)),)
# At most one completed change in this long.
CHANGE_INTERVAL = timedelta(hours=24)
# How long a closed request (completed, cancelled or expired) is kept.
KEPT_AFTER_CLOSE = timedelta(days=30)

MODE_BOTH = "both"
MODE_WAIT = "wait"

# Outcomes of a link, which the pages word.
APPROVED = "approved"    # the old address approved; the new one has yet to confirm
CONFIRMED = "confirmed"  # the new address confirmed; the old one has yet to approve
CHANGED = "changed"
CANCELLED = "cancelled"
TAKEN = "taken"          # the address went to another account, or was blocked
INVALID = "invalid"      # unknown, used or expired link, or the change is closed

# Links that went to the old address and must not outlive the change.
_RETIRED_ON_CHANGE = (
    tokens.PURPOSE_PASSWORD_RESET,
    tokens.PURPOSE_EMAIL_VERIFY,
    tokens.PURPOSE_ACCOUNT_DELETE,
)

_TAKEN_DETAIL = "An account with this email already exists."
_LIMITED_DETAIL = (
    "An email address can be changed once a day, and a change asked for twice a day."
)


@dataclass(frozen=True)
class Mail:
    to: str
    subject: str
    html: str


@dataclass(frozen=True)
class Outcome:
    kind: str
    new_email: str | None = None
    mails: tuple[Mail, ...] = field(default_factory=tuple)
    # An i18n key the page adds under its message: how to sign in once Google ended.
    note: str | None = None


@dataclass(frozen=True)
class ReviewView:
    """What the old address's page shows, read without spending the link."""
    username: str
    masked_new_email: str
    mode: str
    can_approve: bool


def _now() -> datetime:
    return datetime.now(timezone.utc)


def mask(address: str) -> str:
    """n***@example.com — the domain, and nothing of the local part's length."""
    local, _, domain = address.partition("@")
    return f"{local[:1]}***@{domain}"


def _is_open(req: EmailChangeRequest, now: datetime) -> bool:
    if req.completed_at is not None or req.cancelled_at is not None:
        return False
    return req.expires_at is None or as_aware_utc(req.expires_at) > now


def open_request(db: Session, user_id: uuid.UUID) -> EmailChangeRequest | None:
    """The account's change still in progress, if any."""
    now = _now()
    rows = db.execute(
        select(EmailChangeRequest)
        .where(
            EmailChangeRequest.user_id == user_id,
            EmailChangeRequest.completed_at.is_(None),
            EmailChangeRequest.cancelled_at.is_(None),
        )
        .order_by(EmailChangeRequest.created_at.desc())
    ).scalars().all()
    return next((req for req in rows if _is_open(req, now)), None)


def _changed_recently(db: Session, user_id: uuid.UUID, now: datetime) -> bool:
    last = db.execute(
        select(EmailChangeRequest.completed_at)
        .where(
            EmailChangeRequest.user_id == user_id,
            EmailChangeRequest.completed_at.is_not(None),
        )
        .order_by(EmailChangeRequest.completed_at.desc())
        .limit(1)
    ).scalar_one_or_none()
    return last is not None and as_aware_utc(last) > now - CHANGE_INTERVAL


def _address_unusable(db: Session, address: str, user_id: uuid.UUID) -> str | None:
    """The refusal code for an address this account cannot take, else None."""
    if account_service.is_signup_blocked(db, address):
        return "email_unavailable"
    taken = db.execute(
        select(User.id).where(User.email == address, User.id != user_id)
    ).first()
    return "email_taken" if taken else None


def _close(db: Session, req: EmailChangeRequest, now: datetime) -> None:
    """Cancel a request and every link it still has out."""
    req.cancelled_at = now
    db.execute(
        update(EmailToken)
        .where(EmailToken.email_change_id == req.id, EmailToken.used_at.is_(None))
        .values(used_at=now)
        .execution_options(synchronize_session=False)
    )


def request_change(
    db: Session,
    user: User,
    new_email: str,
    *,
    lost_old_address: bool,
    lang: str,
    ip: str | None,
    user_agent: str | None,
) -> tuple[EmailChangeRequest, list[Mail]]:
    """Open a change and issue its first links; the caller has re-authenticated
    the person. Raises ApiError on a refusal. Commits."""
    lang = lang if lang in SUPPORTED else "en"
    address = (new_email or "").strip().lower()
    now = _now()
    # FOR UPDATE: two requests for one account take turns at the limits.
    locked = db.execute(
        select(User).where(User.id == user.id).with_for_update()
    ).scalar_one()

    if address == locked.email:
        raise ApiError(status_code=400, code="email_same_as_current",
                       detail="This is already your email address.")
    refusal = _address_unusable(db, address, locked.id)
    if refusal == "email_unavailable":
        raise ApiError(status_code=400, code="email_unavailable",
                       detail=auth_service.EMAIL_UNAVAILABLE)
    if refusal == "email_taken":
        raise ApiError(status_code=409, code="email_taken", detail=_TAKEN_DETAIL)
    if _changed_recently(db, locked.id, now) or not tokens.within_limits(
        db, locked.id, tokens.PURPOSE_EMAIL_CHANGE_OLD, REQUEST_LIMITS,
    ):
        raise ApiError(status_code=429, code="email_change_limited",
                       detail=_LIMITED_DETAIL)

    previous = open_request(db, locked.id)
    if previous is not None:
        _close(db, previous, now)

    mode = MODE_WAIT if lost_old_address else MODE_BOTH
    req = EmailChangeRequest(
        user_id=locked.id, new_email=address, mode=mode, lang=lang,
        expires_at=now + BOTH_TTL if mode == MODE_BOTH else None,
        available_at=now + WAIT_PERIOD if mode == MODE_WAIT else None,
    )
    db.add(req)
    db.flush()

    old_raw = tokens.issue(
        db, locked.id, tokens.PURPOSE_EMAIL_CHANGE_OLD,
        BOTH_TTL if mode == MODE_BOTH else OLD_LINK_WAIT_TTL,
        email_change_id=req.id,
    )
    mails = [_review_mail(locked.email, req, old_raw)]
    if mode == MODE_BOTH:
        new_raw = tokens.issue(
            db, locked.id, tokens.PURPOSE_EMAIL_CHANGE_NEW, BOTH_TTL,
            email_change_id=req.id,
        )
        mails.append(_confirm_mail(req, new_raw))
    auth_service.record_security_event(
        db, locked.id, "email_change_requested", ip, user_agent,
    )
    db.commit()
    return req, mails


def cancel_in_app(
    db: Session, user: User, *, ip: str | None, user_agent: str | None,
) -> None:
    """Cancel the account's open change, if any — idempotent. Commits."""
    req = open_request(db, user.id)
    if req is None:
        return
    _close(db, req, _now())
    auth_service.record_security_event(
        db, user.id, "email_change_cancelled", ip, user_agent,
    )
    db.commit()


def view_review(db: Session, raw_token: str) -> ReviewView | None:
    """The old address's page, for a GET — the link is never spent here, since
    mail scanners open every link in an email."""
    try:
        row = tokens.peek_row(db, raw_token, tokens.PURPOSE_EMAIL_CHANGE_OLD)
    except tokens.InvalidTokenError:
        return None
    req = db.get(EmailChangeRequest, row.email_change_id) if row.email_change_id else None
    if req is None or not _is_open(req, _now()):
        return None
    user = db.get(User, req.user_id)
    if user is None:
        return None
    return ReviewView(
        username=user.username,
        masked_new_email=mask(req.new_email),
        mode=req.mode,
        can_approve=req.mode == MODE_BOTH and req.old_confirmed_at is None,
    )


def view_confirm(db: Session, raw_token: str) -> tuple[str, str] | None:
    """The new address's page, for a GET: (username, new address). Never spends."""
    try:
        row = tokens.peek_row(db, raw_token, tokens.PURPOSE_EMAIL_CHANGE_NEW)
    except tokens.InvalidTokenError:
        return None
    req = db.get(EmailChangeRequest, row.email_change_id) if row.email_change_id else None
    if req is None or not _is_open(req, _now()):
        return None
    user = db.get(User, req.user_id)
    return (user.username, req.new_email) if user is not None else None


def _spend(db: Session, raw_token: str, purpose: str) -> EmailChangeRequest | None:
    """Spend a link and lock its open request; None — nothing spent — otherwise."""
    try:
        row = tokens.consume_row(db, raw_token, purpose)
    except tokens.InvalidTokenError:
        return None
    req = None
    if row.email_change_id is not None:
        req = db.execute(
            select(EmailChangeRequest)
            .where(EmailChangeRequest.id == row.email_change_id)
            .with_for_update()
        ).scalar_one_or_none()
    if req is None or not _is_open(req, _now()):
        db.rollback()
        return None
    return req


def approve(db: Session, raw_token: str, *, ip: str | None, user_agent: str | None) -> Outcome:
    """The old address approves ("both" mode). Commits."""
    req = _spend(db, raw_token, tokens.PURPOSE_EMAIL_CHANGE_OLD)
    if req is None or req.mode != MODE_BOTH:
        db.rollback()
        return Outcome(INVALID)
    req.old_confirmed_at = _now()
    if req.new_confirmed_at is None:
        masked = mask(req.new_email)
        db.commit()
        return Outcome(APPROVED, new_email=masked)
    outcome = _apply(db, req, ip, user_agent)
    # The old address's page never shows the new one in full.
    return replace(outcome, new_email=mask(outcome.new_email)) if outcome.new_email else outcome


def cancel(db: Session, raw_token: str, *, ip: str | None, user_agent: str | None) -> Outcome:
    """The old address cancels, in either mode. Commits."""
    req = _spend(db, raw_token, tokens.PURPOSE_EMAIL_CHANGE_OLD)
    if req is None:
        return Outcome(INVALID)
    user_id = req.user_id
    _close(db, req, _now())
    auth_service.record_security_event(
        db, user_id, "email_change_cancelled", ip, user_agent,
    )
    db.commit()
    return Outcome(CANCELLED)


def confirm(db: Session, raw_token: str, *, ip: str | None, user_agent: str | None) -> Outcome:
    """The new address confirms. Commits."""
    req = _spend(db, raw_token, tokens.PURPOSE_EMAIL_CHANGE_NEW)
    if req is None:
        return Outcome(INVALID)
    req.new_confirmed_at = _now()
    if req.mode == MODE_BOTH and req.old_confirmed_at is None:
        address = req.new_email
        db.commit()
        return Outcome(CONFIRMED, new_email=address)
    return _apply(db, req, ip, user_agent)


def _apply(
    db: Session, req: EmailChangeRequest, ip: str | None, user_agent: str | None,
) -> Outcome:
    """Both ends agreed: make the change. Commits."""
    now = _now()
    request_id, lang, address = req.id, req.lang, req.new_email
    user = db.execute(
        select(User).where(User.id == req.user_id).with_for_update()
    ).scalar_one_or_none()
    if user is None:
        db.rollback()
        return Outcome(INVALID)
    if _address_unusable(db, address, user.id):
        _close(db, req, now)
        db.commit()
        return Outcome(TAKEN)

    old_address = user.email
    user.email = address
    # The new address just proved itself by its own link.
    user.email_verified = True
    req.completed_at = now
    note = _google_ended_note(user)
    # The Google account was the old address's, and Google sign-in finds an
    # account by its ID, never by the address: kept, the old address would go on
    # signing in. Google with the new address links itself at its first sign-in.
    user.google_sub = None
    # Every session ends: the account signs in again with its new address.
    user_service.sign_out_everywhere(db, user)
    db.execute(
        update(EmailToken)
        .where(
            EmailToken.user_id == user.id,
            EmailToken.purpose.in_(_RETIRED_ON_CHANGE),
            EmailToken.used_at.is_(None),
        )
        .values(used_at=now)
        .execution_options(synchronize_session=False)
    )
    auth_service.record_security_event(db, user.id, "email_changed", ip, user_agent)
    try:
        db.commit()
    except IntegrityError:
        # users.email is unique: another account took the address this instant.
        db.rollback()
        again = db.get(EmailChangeRequest, request_id)
        if again is not None:
            _close(db, again, _now())
            db.commit()
        return Outcome(TAKEN)
    return Outcome(
        CHANGED,
        new_email=address,
        mails=(_changed_old_mail(old_address, address, lang),
               _changed_new_mail(address, lang, note)),
        note=note,
    )


def _google_ended_note(user: User) -> str | None:
    """How an account that signed in with Google signs in once that ends: with its
    password, or — with none — "Forgot password?", which reaches an account left
    with no way in (auth_service.send_password_reset). None without Google."""
    if not user.has_google:
        return None
    if user.has_password:
        return "email_change_google_ended_password"
    return "email_change_google_ended_no_password"


def send_due_links(db: Session) -> list[Mail]:
    """"wait"-mode requests whose wait is over: the new address gets its link.
    The sweep commits, then sends."""
    now = _now()
    due = db.execute(
        select(EmailChangeRequest).where(
            EmailChangeRequest.mode == MODE_WAIT,
            EmailChangeRequest.new_link_sent_at.is_(None),
            EmailChangeRequest.completed_at.is_(None),
            EmailChangeRequest.cancelled_at.is_(None),
            EmailChangeRequest.available_at <= now,
        )
    ).scalars().all()
    mails = []
    for req in due:
        raw = tokens.issue(
            db, req.user_id, tokens.PURPOSE_EMAIL_CHANGE_NEW, NEW_LINK_TTL,
            email_change_id=req.id,
        )
        req.new_link_sent_at = now
        req.expires_at = now + NEW_LINK_TTL
        mails.append(_confirm_mail(req, raw))
    return mails


def purge(db: Session, now: datetime) -> int:
    """Delete requests KEPT_AFTER_CLOSE after they completed, were cancelled or
    expired — their links go with them. The caller commits."""
    cutoff = now - KEPT_AFTER_CLOSE
    result = db.execute(
        delete(EmailChangeRequest).where(or_(
            EmailChangeRequest.completed_at < cutoff,
            EmailChangeRequest.cancelled_at < cutoff,
            EmailChangeRequest.expires_at < cutoff,
        ))
    )
    return result.rowcount or 0


def send(mails) -> None:
    """Best-effort, after the commit: send_email never raises."""
    for mail in mails:
        email_service.send_email(to=mail.to, subject=mail.subject, html=mail.html)


# ---------------------------------------------------------------------------
# Emails — branded_email_html takes HTML, so anything from a person is escaped.
# ---------------------------------------------------------------------------

def _link(path: str, raw: str, lang: str) -> str:
    return f"{get_settings().share_base_url}{path}?token={raw}&lang={lang}"


def _review_mail(to: str, req: EmailChangeRequest, raw: str) -> Mail:
    t = translator(req.lang)
    masked = html.escape(mask(req.new_email))
    prefix = "email_change_old" if req.mode == MODE_BOTH else "email_change_wait"
    return Mail(
        to=to,
        subject=t(f"{prefix}_subject"),
        html=email_service.branded_email_html(
            t("email_change_heading"), t(f"{prefix}_body", new=masked),
            t(f"{prefix}_button"), _link("/email-change/review", raw, req.lang),
            lang=req.lang,
        ),
    )


def _confirm_mail(req: EmailChangeRequest, raw: str) -> Mail:
    t = translator(req.lang)
    return Mail(
        to=req.new_email,
        subject=t("email_change_new_subject"),
        html=email_service.branded_email_html(
            t("email_change_new_heading"), t("email_change_new_body"),
            t("email_change_new_button"), _link("/email-change/confirm", raw, req.lang),
            lang=req.lang,
        ),
    )


def _open_app_link() -> str:
    return f"{get_settings().share_base_url}/app/"


def _changed_old_mail(old_address: str, new_address: str, lang: str) -> Mail:
    t = translator(lang)
    support = html.escape(get_settings().SUPPORT_CONTACT_EMAIL)
    return Mail(
        to=old_address,
        subject=t("email_changed_old_subject"),
        html=email_service.branded_email_html(
            t("email_changed_heading"),
            t("email_changed_old_body", new=html.escape(mask(new_address)), support=support),
            t("open_ntripi"), _open_app_link(), lang=lang,
        ),
    )


def _changed_new_mail(address: str, lang: str, note: str | None) -> Mail:
    t = translator(lang)
    body = t("email_changed_new_body")
    if note:
        body = f"{body}<br><br>{t(note)}"
    return Mail(
        to=address,
        subject=t("email_changed_new_subject"),
        html=email_service.branded_email_html(
            t("email_changed_heading"), body,
            t("open_ntripi"), _open_app_link(), lang=lang,
        ),
    )
