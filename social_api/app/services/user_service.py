"""
services/user_service.py — Shared user + follow-relationship helpers.

These small queries were duplicated across the users, follows, and itineraries
routers. Centralizing them keeps the 404 shapes, the `username_lower` lookup
rule, and the denormalized follow-counter invariant in one place.
"""

from __future__ import annotations

import uuid

from starlette import status
from sqlalchemy import case, delete, select, update
from sqlalchemy.orm import Session

from app.errors import ApiError
from app.models.device_token import DeviceToken
from app.models.follow import Follow, FollowStatus
from app.models.user import User
from app.services.auth import verify_google_id_token, verify_password
from app.services import refresh_token_service


def _user_not_found() -> ApiError:
    return ApiError(status_code=status.HTTP_404_NOT_FOUND,
                    code="user_not_found", detail="User not found.")


def public_profile_text(user: User, viewer_id: uuid.UUID | None) -> tuple[str | None, str | None]:
    """(display_name, bio) as `viewer_id` may see them.

    Moderated profile text is blanked for everyone but its author — the client
    already falls back to @username when display_name is None, so a hidden
    display name degrades to the handle rather than to an empty header. The
    account itself is untouched; bans are is_active.
    """
    if user.moderation_status in ("hidden", "rejected") and user.id != viewer_id:
        return None, None
    return user.display_name, user.bio


def get_active_user_or_404(db: Session, user_id: uuid.UUID) -> User:
    user = db.get(User, user_id)
    if not user or not user.is_active:
        raise _user_not_found()
    return user


def get_active_user_by_username_or_404(db: Session, username: str) -> User:
    # username_lower is the lookup key — never query User.username directly.
    user = db.execute(
        select(User).where(User.username_lower == username.lower())
    ).scalar_one_or_none()
    if not user or not user.is_active:
        raise _user_not_found()
    return user


def get_follow(db: Session, follower_id: uuid.UUID,
               following_id: uuid.UUID) -> Follow | None:
    """The follow row (any status) from follower_id → following_id, if present."""
    return db.execute(
        select(Follow).where(
            Follow.follower_id == follower_id,
            Follow.following_id == following_id,
        )
    ).scalar_one_or_none()


def is_accepted_follower(db: Session, follower_id: uuid.UUID,
                         following_id: uuid.UUID) -> bool:
    follow = db.execute(
        select(Follow).where(
            Follow.follower_id == follower_id,
            Follow.following_id == following_id,
            Follow.status == FollowStatus.accepted,
        )
    ).scalar_one_or_none()
    return follow is not None


def bump_follow_counters(db: Session, follower: User | None,
                         followed: User | None, delta: int) -> None:
    # follower gains/loses one `following`; followed gains/loses one `follower`.
    # None args are skipped so callers can pass a possibly-deleted counterpart.
    #
    # The arithmetic runs in SQL, never in Python: reading the count into an int
    # and writing it back is a lost update under READ COMMITTED — two people
    # following one account concurrently both read N and both write N+1, and the
    # count drifts low permanently. An UPDATE re-evaluates the column against the
    # latest committed row, so it cannot.
    for user, column in ((follower, User.following_count),
                         (followed, User.followers_count)):
        if user is None:
            continue
        bumped = column + delta
        db.execute(
            update(User)
            .where(User.id == user.id)
            # case(), not GREATEST() — the suite runs on SQLite, which has no
            # GREATEST. Counters never go negative (see routers/follows.py).
            .values({column: case((bumped < 0, 0), else_=bumped)})
            # synchronize_session='auto' would reconcile the identity map for us,
            # but only by re-SELECTing the row it just wrote. The expire() below
            # does the same job for free — the next read reloads either way.
            .execution_options(synchronize_session=False)
        )
        # Nothing has reconciled the loaded object, so its counter is now stale;
        # drop it rather than let a later read in this request serve the old value.
        db.expire(user, [column.key])


def _counts(user: User) -> dict[str, int]:
    return {
        "followers_count": user.followers_count,
        "following_count": user.following_count,
    }


def follow_counts(db: Session, me: User, them_id: uuid.UUID) -> dict:
    """Both accounts' follow counters as their profiles show them now — the
    shape of schemas.follow.FollowCounts.

    Called after the write's commit, so these are the counters the database
    holds (commit expired the loaded values): read, never computed — a local
    ±1 from a stale row would count twice. `them` is None wherever GET
    /users/{id} would 404 for `me`, block included, so the answer never tells a
    blocked user that the account behind the block exists.
    """
    # Local import: block_service imports this module.
    from app.services.block_service import is_blocked_either_way

    them = db.get(User, them_id)
    visible = (
        them is not None and them.is_active
        and not is_blocked_either_way(db, me.id, them_id)
    )
    return {"me": _counts(me), "them": _counts(them) if visible else None}


def delete_follow(db: Session, follow: Follow, follower: User | None,
                  followed: User | None, *,
                  only_if: FollowStatus | None = None) -> bool:
    """Delete one follow row and keep the counters honest. True if THIS call
    removed it.

    The only way to delete a Follow — unfollow, remove-follower, decline and a
    block's sever all end here. A statement, not db.delete(): two concurrent
    deletes (a double tap, an unfollow racing a block) both loaded the row, and
    the ORM only warns when the second DELETE matches nothing, so both
    decremented. RETURNING reports the status the row had when it went, which is
    what decides the decrement — not the status loaded earlier, which an accept
    landing in between makes stale. `only_if` makes the delete conditional on a
    status (decline must never remove a follow accepted meanwhile). Does not
    commit.
    """
    stmt = delete(Follow).where(Follow.id == follow.id)
    if only_if is not None:
        stmt = stmt.where(Follow.status == only_if)
    deleted_status = db.execute(
        stmt.returning(Follow.status)
        .execution_options(synchronize_session=False)
    ).scalar_one_or_none()
    if deleted_status is None:
        return False
    # The object now describes a row that no longer exists.
    db.expunge(follow)
    if deleted_status == FollowStatus.accepted:
        bump_follow_counters(db, follower, followed, -1)
    return True


def reauthenticate(user: User, password: str | None, google_id_token: str | None) -> None:
    """The one re-authentication before a write that changes who owns the account:
    deleting it (DELETE /users/me) and changing its email address. Password
    accounts give their password; passwordless (SSO) accounts a fresh Google ID
    token whose `sub` is this account's. Raises ApiError 401 with a code the app
    reads — coded, so the app's interceptor never mistakes it for an expired
    session.

    Dual-method accounts (password + linked Google) may present EITHER: the
    branch is picked by what the client sent, not by account precedence. Truthy
    checks mean an empty-string password counts as "not given", so a dual-method
    user sending only a Google token still reaches the Google path.
    """
    if password and user.has_password:
        # has_password guarantees password_hash is not None — keeps
        # verify_password None-safe (it can't hash a None).
        if not verify_password(password, user.password_hash):
            raise ApiError(
                status_code=status.HTTP_401_UNAUTHORIZED,
                code="incorrect_password", detail="Incorrect password.",
            )
    elif google_id_token and user.google_sub:
        try:
            claims = verify_google_id_token(google_id_token)
        except Exception:
            # Any verification failure is an auth failure — never leak details.
            raise ApiError(
                status_code=status.HTTP_401_UNAUTHORIZED,
                code="google_token_invalid", detail="Invalid Google token.",
            )
        if claims.get("sub") != user.google_sub:
            raise ApiError(
                status_code=status.HTTP_401_UNAUTHORIZED,
                code="google_account_mismatch",
                detail="Google account does not match.",
            )
    # No usable credential was supplied — report by what the account expects.
    # A future provider (Apple) adds an `elif user.apple_sub:` branch above.
    elif user.has_password:
        raise ApiError(
            status_code=status.HTTP_401_UNAUTHORIZED,
            code="incorrect_password", detail="Incorrect password.",
        )
    elif user.google_sub:
        raise ApiError(
            status_code=status.HTTP_401_UNAUTHORIZED,
            code="google_reauth_required",
            detail="Google re-authentication required.",
        )
    else:
        # No password and no known provider — should be unreachable; fail closed.
        raise ApiError(
            status_code=status.HTTP_401_UNAUTHORIZED,
            code="reauth_required", detail="Re-authentication required.",
        )


def sign_out_everywhere(db: Session, user: User) -> None:
    """End every session of the account at once. The caller commits.

    - The refresh tokens are revoked, so no device can renew its session.
    - session_version goes up (an atomic UPDATE, like the counters), so
      get_current_user refuses the access tokens already out — otherwise each
      device would keep working until its access token expired.
    - The push registrations go: no device is signed in any more, and a token
      that outlives its session puts this account's notifications on a lock
      screen. A device registers again when someone signs in on it.
    """
    db.execute(
        update(User)
        .where(User.id == user.id)
        .values(session_version=User.session_version + 1)
        .execution_options(synchronize_session=False)
    )
    db.expire(user, ["session_version"])
    refresh_token_service.revoke_all_for_user(db, user.id)
    db.execute(delete(DeviceToken).where(DeviceToken.user_id == user.id))
