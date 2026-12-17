"""
services/email_token_service.py — Issue and consume single-use email tokens.

Mirrors refresh_token_service's threat model: the raw token is an opaque
URL-safe random string; only its SHA-256 hash is stored. Tokens are single-use
(used_at is stamped on consume) and expire.
"""

from __future__ import annotations

import uuid
from collections.abc import Sequence
from datetime import datetime, timedelta, timezone

from sqlalchemy import delete, func, select, update
from sqlalchemy.orm import Session

from app.models.email_token import EmailToken
from app.services.token_util import (
    EXPIRED_TOKEN_KEPT, as_aware_utc, hash_token, new_raw_token,
)

PURPOSE_PASSWORD_RESET = "password_reset"
PURPOSE_EMAIL_VERIFY = "email_verify"
# The /delete-account link. email_tokens.purpose is VARCHAR(20) with no CHECK,
# so a new purpose needs no migration.
PURPOSE_ACCOUNT_DELETE = "account_delete"
# The email-change links (email_change_service), each tied to its request by
# email_change_id: the old address's approve-or-cancel page, and the new
# address's confirmation.
PURPOSE_EMAIL_CHANGE_OLD = "email_change_old"
PURPOSE_EMAIL_CHANGE_NEW = "email_change_new"


class InvalidTokenError(Exception):
    """Raised when an email token is unknown, expired, used, or wrong-purpose."""


def within_limits(
    db: Session,
    user_id: uuid.UUID,
    purpose: str,
    limits: Sequence[tuple[int, timedelta]],
) -> bool:
    """True when one more `purpose` link for this user stays within every
    (count, window) limit — counted from the links already issued.

    The one email-link limit. Every link sent is a row here until the sweep
    deletes it, EXPIRED_TOKEN_KEPT after it expires (a retired link is only
    stamped used), so the rows are the record: the windows roll, and a deploy
    resets nothing — unlike slowapi's in-memory count. A window longer than that
    would miss purged links, so it is refused. The caller reads the user row FOR
    UPDATE first, which makes two requests for one account take turns, so the
    second's count sees the first's link. Over a limit the caller sends nothing
    and says nothing different.
    """
    now = datetime.now(timezone.utc)
    for count, window in limits:
        if window > EXPIRED_TOKEN_KEPT:
            raise ValueError(
                f"a limit window over {EXPIRED_TOKEN_KEPT} outlives the rows it counts"
            )
        issued = db.execute(
            select(func.count())
            .select_from(EmailToken)
            .where(
                EmailToken.user_id == user_id,
                EmailToken.purpose == purpose,
                EmailToken.created_at > now - window,
            )
        ).scalar_one()
        if issued >= count:
            return False
    return True


def issue(
    db: Session,
    user_id: uuid.UUID,
    purpose: str,
    ttl: timedelta,
    *,
    email_change_id: uuid.UUID | None = None,
) -> str:
    """Create a token row and return the raw token (never readable again)."""
    raw = new_raw_token()
    row = EmailToken(
        user_id=user_id,
        token_hash=hash_token(raw),
        purpose=purpose,
        expires_at=datetime.now(timezone.utc) + ttl,
        email_change_id=email_change_id,
    )
    db.add(row)
    db.flush()
    return raw


def _valid_row(db: Session, raw_token: str, purpose: str) -> EmailToken:
    row = db.execute(
        select(EmailToken).where(EmailToken.token_hash == hash_token(raw_token))
    ).scalar_one_or_none()

    if row is None or row.purpose != purpose:
        raise InvalidTokenError("unknown token")
    if row.used_at is not None:
        raise InvalidTokenError("token already used")
    if as_aware_utc(row.expires_at) <= datetime.now(timezone.utc):
        raise InvalidTokenError("token expired")
    return row


def peek(db: Session, raw_token: str, purpose: str) -> uuid.UUID:
    """
    The user_id a still-valid token names, WITHOUT spending it — for a page that
    only shows what the link will do. A mail scanner opens every link it sees, so
    a GET that consumed would spend the link before its owner clicked. Raises
    InvalidTokenError exactly as consume() does.
    """
    return _valid_row(db, raw_token, purpose).user_id


def peek_row(db: Session, raw_token: str, purpose: str) -> EmailToken:
    """peek() for a link that carries more than its user (email_change_id):
    the still-valid row itself, unspent."""
    return _valid_row(db, raw_token, purpose)


def consume_row(db: Session, raw_token: str, purpose: str) -> EmailToken:
    """consume() returning the spent row. The caller commits."""
    row = _valid_row(db, raw_token, purpose)
    row.used_at = datetime.now(timezone.utc)
    return row


def consume(db: Session, raw_token: str, purpose: str) -> uuid.UUID:
    """
    Validate and single-use-consume a token for the given purpose. Returns the
    user_id. Raises InvalidTokenError on unknown / expired / used / wrong-purpose.
    The caller commits.
    """
    row = _valid_row(db, raw_token, purpose)
    row.used_at = datetime.now(timezone.utc)
    return row.user_id


def retire_unused(db: Session, user_id: uuid.UUID, purpose: str) -> None:
    """Stamp every still-unused token of `purpose` for this user as used.

    A password reset or change must retire the OTHER reset links too — each
    forgot-password request mints its own, and one left in an old email would
    otherwise still reset the password for the rest of its 30 minutes. The
    caller commits.
    """
    db.execute(
        update(EmailToken)
        .where(
            EmailToken.user_id == user_id,
            EmailToken.purpose == purpose,
            EmailToken.used_at.is_(None),
        )
        .values(used_at=datetime.now(timezone.utc))
    )


def purge_expired(db: Session, now: datetime) -> int:
    """Delete links EXPIRED_TOKEN_KEPT past their expiry; returns how many went.

    No limit can miss one: a deleted row was created before its expiry, so more
    than EXPIRED_TOKEN_KEPT ago — outside every window within_limits accepts.
    The caller commits."""
    result = db.execute(
        delete(EmailToken).where(EmailToken.expires_at < now - EXPIRED_TOKEN_KEPT)
    )
    return result.rowcount or 0
