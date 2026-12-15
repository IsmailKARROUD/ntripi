"""
routers/users.py — User profile endpoints.

Route prefix: /users
All routes require Bearer token authentication (Depends(get_current_user)).

Endpoints:
  GET  /users/me              → own full profile (includes email)
  PATCH /users/me             → partial update own profile
  GET  /users/search?q=...    → search users by username or display_name
  GET  /users/{user_id}       → public profile of any user (with follow status)
"""

import uuid

from fastapi import (
    APIRouter, BackgroundTasks, Depends, File, HTTPException, Query, UploadFile, status,
)
from fastapi.responses import Response
from sqlalchemy import case, select, or_, update
from sqlalchemy.orm import Session, selectinload
from starlette.requests import Request

from app.storage.keys import avatar_key, profile_cover_key
from app.config import get_settings
from app.database import get_db
from app.dependencies import get_current_user, wants_counts
from app.limiter import limiter
from app.models.follow import Follow, FollowStatus
from app.models.itinerary import Itinerary
from app.models.track import Track
from app.models.user import User
from app.routers.follows import counts_answer
from app.schemas.user import (
    DeleteAccountRequest,
    DobCorrectionBody,
    DobCorrectionState,
    EmailChangeBody,
    EmailChangeState,
    UserImageResponse,
    UserPrivateProfile,
    UserPublicProfile,
    UserSearchResult,
    UserUpdateRequest,
    VisitedLocationItem,
    VisitedLocationsResponse,
)
from app.services.user_service import (
    bump_follow_counters,
    get_active_user_by_username_or_404,
    get_active_user_or_404,
    get_follow,
    is_accepted_follower,
    public_profile_text,
    reauthenticate,
)
from app.services.image_service import (
    ImageProcessingError,
    process_and_store,
    process_avatar_image,
    process_cover_image,
)
from app.services.moderation_service import ModerationContext, ModerationRejectedError
from app.services import (
    account_service, block_service, dob_correction_service, email_change_service,
    email_service, notification_service,
)
from app.services.itinerary_access import can_view_itinerary
from app.services.text_moderation_service import (
    apply_author_edit_status, moderate_or_422,
)
from app.services.moderation_actions import escalate_if_flagged
from app.storage.factory import storage
from app.errors import ApiError
from app.validators.links import refuse_new_links

router = APIRouter(prefix="/users", tags=["Users"])


def _require_not_blocked(db: Session, viewer: User, target: User) -> None:
    """Thin adapter over the shared helper — see block_service for the why."""
    block_service.require_not_blocked_or_404(db, viewer.id, target.id)


def _build_public_profile(target_user: User, current_user: User,
                          db: Session) -> UserPublicProfile:
    _require_not_blocked(db, current_user, target_user)
    # is_following / follow_is_pending / follows_you aren't columns — derived
    # from the follow rows in each direction and built by hand.
    follow_record = get_follow(db, current_user.id, target_user.id)
    display_name, bio = public_profile_text(target_user, current_user.id)
    return UserPublicProfile(
        id=target_user.id,
        username=target_user.username,
        display_name=display_name,
        bio=bio,
        avatar_url=target_user.avatar_url,
        cover_image_url=target_user.cover_image_url,
        is_private=target_user.is_private,
        followers_count=target_user.followers_count,
        following_count=target_user.following_count,
        created_at=target_user.created_at,
        passport_countries=target_user.passport_countries,
        resident_country=target_user.resident_country,
        languages=target_user.languages,
        is_following=(
            follow_record is not None
            and follow_record.status == FollowStatus.accepted
        ),
        follow_is_pending=(
            follow_record is not None
            and follow_record.status == FollowStatus.pending
        ),
        follows_you=is_accepted_follower(db, target_user.id, current_user.id),
    )


@router.get(
    "/me",
    response_model=UserPrivateProfile,
    summary="Get the current user's full profile",
)
def get_my_profile(
    current_user: User = Depends(get_current_user),
) -> UserPrivateProfile:
    """
    Return the authenticated user's own profile, including email.
    This is the only endpoint that exposes the email address.
    """
    return current_user  # type: ignore[return-value]
    # Pydantic's from_attributes mode converts the ORM object automatically.


@router.patch(
    "/me",
    response_model=UserPrivateProfile,
    summary="Update the current user's profile",
)
def update_my_profile(
    payload: UserUpdateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> UserPrivateProfile:
    """
    Partial update of the authenticated user's profile.

    Only fields present in the request body are updated.
    If is_private switches from True → False, all pending follow requests
    are automatically accepted (with counter updates).
    """
    # Determine if we're switching from private to public.
    # This must be detected BEFORE we update the user record.
    switching_to_public = (
        payload.is_private is not None
        and not payload.is_private   # new value is False (public)
        and current_user.is_private  # current value is True (private)
    )

    # Apply only the provided fields (partial update pattern).
    update_data = payload.model_dump(exclude_unset=True)

    # PATCH may clear an image or leave it be, never repoint it: the schema's
    # prefix check alone let anyone wear another user's avatar, or republish
    # their own taken-down cover (kept in storage as evidence). New images go
    # through the upload endpoints, which scan them.
    for key in ("avatar_url", "cover_image_url"):
        if key in update_data and update_data[key] not in (None, getattr(current_user, key)):
            raise ApiError(
                status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
                code="image_url_not_allowed",
                detail="Upload a new image instead of setting its URL.",
            )

    profile_text = {key: update_data[key]
                    for key in ("display_name", "bio") if key in update_data}
    # Only a changed name or bio may not carry a link; before the paid scan.
    refuse_new_links(profile_text, current_user)
    ctx = moderate_or_422(
        db, get_settings(),
        target_type="user",
        author=current_user,
        fields=profile_text,
        target_id=current_user.id,
    )
    if "display_name" in update_data or "bio" in update_data:
        # Rewritten profile text is new content, so a full rewrite clears an
        # automated flag — but a partial one leaves unscanned text in place, and
        # no author edit may lift a takedown.
        apply_author_edit_status(
            current_user, ctx.status,
            # An omitted field only matters if it holds text the scan skipped.
            rescanned_all=all(
                key in update_data or not getattr(current_user, key)
                for key in ("display_name", "bio")
            ),
        )
        escalate_if_flagged(
            db, "user", current_user,
            escalate_flag=ctx.escalate, decision_id=ctx.decision_id,
        )

    for field, value in update_data.items():
        setattr(current_user, field, value)

    # Handle the private → public transition.
    # Auto-accept all pending follow requests targeting this user.
    if switching_to_public:
        pending_follows = db.execute(
            select(Follow).where(
                Follow.following_id == current_user.id,
                Follow.status == FollowStatus.pending,
            )
        ).scalars().all()

        for follow in pending_follows:
            follow.status = FollowStatus.accepted
            bump_follow_counters(db, db.get(User, follow.follower_id), current_user, 1)
            # One per requester — going public accepts them all at once, and
            # each of them is owed the same notice as an individual accept.
            notification_service.notify(
                db,
                user_id=follow.follower_id,
                type="follow_accepted",
                actor=current_user,
                entity_type="user",
                entity_id=current_user.id,
            )

    db.commit()
    db.refresh(current_user)
    return current_user  # type: ignore[return-value]


@router.delete(
    "/me",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Permanently delete the current user's account",
)
def delete_my_account(
    payload: DeleteAccountRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> None:
    """
    Permanently delete the authenticated user's account.

    Step 1 is here: re-authenticate — prevents accidental or unauthorized
    deletion. Password accounts re-verify their password; passwordless (SSO)
    accounts re-verify with their provider (Google today) — a fresh ID token
    whose `sub` must match the account.

    The erasure itself is account_service.erase_account, shared with the web
    flow at /delete-account and the sweep, so the three cannot drift apart.
    """
    # Step 1 — re-authenticate before an irreversible delete.
    reauthenticate(current_user, payload.password, payload.google_id_token)

    account_service.erase_account(db, current_user)


def _email_change_state(req) -> EmailChangeState | None:
    if req is None:
        return None
    return EmailChangeState(
        new_email=req.new_email,
        mode=req.mode,
        created_at=req.created_at,
        available_at=req.available_at,
        expires_at=req.expires_at,
        old_confirmed=req.old_confirmed_at is not None,
        new_confirmed=req.new_confirmed_at is not None,
    )


@router.get(
    "/me/email-change",
    response_model=EmailChangeState | None,
    summary="The signed-in user's email change in progress, if any",
)
def get_my_email_change(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> EmailChangeState | None:
    return _email_change_state(email_change_service.open_request(db, current_user.id))


@router.post(
    "/me/email-change",
    response_model=EmailChangeState,
    status_code=status.HTTP_201_CREATED,
    summary="Ask to change the signed-in user's email address",
)
@limiter.limit("10/hour")
def request_email_change(
    request: Request,  # required first positional for slowapi rate limiting
    payload: EmailChangeBody,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> EmailChangeState:
    """Both addresses confirm, or — the old inbox lost — the new one confirms
    after a 7-day wait anyone can cancel (email_change_service). Answers the
    change as the screen shows it next; the emails go out after the response."""
    reauthenticate(current_user, payload.password, payload.google_id_token)
    req, mails = email_change_service.request_change(
        db, current_user, payload.new_email,
        lost_old_address=payload.lost_old_address,
        lang=payload.lang,
        ip=request.client.host if request.client else None,
        user_agent=request.headers.get("user-agent"),
    )
    background_tasks.add_task(email_service.send_mails, mails)
    return _email_change_state(req)


@router.delete(
    "/me/email-change",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Cancel the signed-in user's email change",
)
def cancel_my_email_change(
    request: Request,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> None:
    """Idempotent: nothing to cancel answers the same."""
    email_change_service.cancel_in_app(
        db, current_user,
        ip=request.client.host if request.client else None,
        user_agent=request.headers.get("user-agent"),
    )


def _dob_correction_state(req) -> DobCorrectionState | None:
    if req is None:
        return None
    return DobCorrectionState(
        requested_date=req.requested_date,
        under_minimum_age=req.under_minimum_age,
        status=req.status,
        created_at=req.created_at,
        decided_at=req.decided_at,
    )


@router.get(
    "/me/dob-correction",
    response_model=DobCorrectionState | None,
    summary="The signed-in user's date-of-birth correction: the pending one, else the latest decision",
)
def get_my_dob_correction(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DobCorrectionState | None:
    return _dob_correction_state(dob_correction_service.current(db, current_user.id))


@router.post(
    "/me/dob-correction",
    response_model=DobCorrectionState,
    status_code=status.HTTP_201_CREATED,
    summary="Ask a moderator to correct the signed-in user's date of birth",
)
@limiter.limit("10/hour")
def request_dob_correction(
    request: Request,  # required first positional for slowapi rate limiting
    payload: DobCorrectionBody,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DobCorrectionState:
    """A moderator decides; no proof of age is asked (dob_correction_service).
    A date under the minimum age needs `confirm_under_minimum_age`. Answers the
    request as the screen shows it next."""
    req = dob_correction_service.request_correction(
        db, current_user, payload.date_of_birth,
        confirm_under_minimum_age=payload.confirm_under_minimum_age,
        lang=payload.lang,
    )
    return _dob_correction_state(req)


@router.delete(
    "/me/dob-correction",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Withdraw the signed-in user's pending date-of-birth correction",
)
def cancel_my_dob_correction(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> None:
    """Idempotent: nothing to withdraw answers the same."""
    dob_correction_service.cancel(db, current_user)


@router.get(
    "/by-username/{username}",
    response_model=UserPublicProfile,
    summary="Get a user's public profile by username (case-insensitive)",
)
def get_user_by_username(
    username: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> UserPublicProfile:
    target_user = get_active_user_by_username_or_404(db, username)
    return _build_public_profile(target_user, current_user, db)


@router.get(
    "/search",
    response_model=list[UserSearchResult],
    summary="Search users by username or display name",
)
@limiter.limit("30/minute")
def search_users(
    request: Request,
    q: str = Query(..., min_length=1, description="Search query"),
    limit: int = Query(20, ge=1, le=100),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[UserSearchResult]:
    """
    Case-insensitive search on username OR display_name.

    Results are:
      - Ordered by followers_count DESC (most popular first)
      - The current user is excluded from results
      - Paginated via limit/offset

    ILIKE: PostgreSQL's case-insensitive LIKE. % wildcard matches any sequence.
    Using %query% means the query can appear anywhere in the field.
    """
    # Escaped so the user's text is matched literally: '_' and '%' are ILIKE
    # wildcards, and q="_" matched every account (and "a_b" matched "axb").
    literal = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    search_term = f"%{literal}%"
    q_lower = q.lower()
    prefix_term = f"{literal.lower()}%"

    # A blocked account must be unfindable, not merely unopenable — leaving it
    # in the results tells the blocked user the account still exists. Filtered
    # in the query, not after, or limit/offset would silently shrink pages.
    hidden = block_service.blocked_user_ids(db, current_user.id)

    results = db.execute(
        select(User)
        .where(
            User.id != current_user.id,
            User.is_active == True,
            *([User.id.notin_(hidden)] if hidden else []),
            or_(
                User.username_lower.ilike(search_term.lower(), escape="\\"),
                User.display_name.ilike(search_term, escape="\\"),
            ),
        )
        .order_by(
            (User.username_lower == q_lower).desc(),
            User.username_lower.ilike(prefix_term, escape="\\").desc(),
            User.followers_count.desc(),
            User.username_lower,  # unique: a total order, so offset pages are stable
        )
        .limit(limit)
        .offset(offset)
    ).scalars().all()

    # Built by hand rather than from_attributes: a moderated display name must
    # not leak through search, which is exactly where an abusive handle would
    # get the most reach. (The user is excluded from their own results, so the
    # author-sees-own case can't arise here.)
    return [
        UserSearchResult(
            id=user.id,
            username=user.username,
            display_name=public_profile_text(user, current_user.id)[0],
            avatar_url=user.avatar_url,
            is_private=user.is_private,
            followers_count=user.followers_count,
        )
        for user in results
    ]


# ---------------------------------------------------------------------------
# Avatar & cover image — multipart upload + delete
#
# Both endpoints reuse the existing 1200×630 process_cover_image pipeline.
# The avatar gets center-cropped into a circle on the client (ClipOval +
# BoxFit.cover), so a single image pipeline is enough.
# ---------------------------------------------------------------------------

@router.post(
    "/me/avatar",
    response_model=UserImageResponse,
    summary="Upload or replace the current user's avatar",
)
@limiter.limit("10/minute")
async def upload_my_avatar(
    request: Request,
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> UserImageResponse:
    raw_bytes = await file.read()
    key = avatar_key(current_user.id)
    moderation = ModerationContext(
        db=db, settings=get_settings(), target_kind="avatar",
        uploader=current_user, storage_key=key,
    )
    try:
        # Square 800×800 pipeline so the client's 1:1 crop is preserved.
        versioned_url = await process_and_store(
            raw_bytes, key, process_avatar_image, cache_bust=True,
            moderation=moderation)
    except ImageProcessingError as exc:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(exc))
    except ModerationRejectedError:
        raise ApiError(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            code="image_moderation_rejected",
            detail="This image appears to contain prohibited content and was not uploaded.",
        )

    current_user.avatar_url = versioned_url
    db.commit()

    return UserImageResponse(avatar_url=versioned_url)


@router.delete(
    "/me/avatar",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Remove the current user's avatar",
)
async def delete_my_avatar(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> None:
    key = avatar_key(current_user.id)
    await storage().delete(key)
    current_user.avatar_url = None
    db.commit()


@router.post(
    "/me/cover-image",
    response_model=UserImageResponse,
    summary="Upload or replace the current user's cover image",
)
@limiter.limit("10/minute")
async def upload_my_cover_image(
    request: Request,
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> UserImageResponse:
    raw_bytes = await file.read()
    key = profile_cover_key(current_user.id)
    moderation = ModerationContext(
        db=db, settings=get_settings(), target_kind="user_cover",
        uploader=current_user, storage_key=key,
    )
    try:
        # See note on upload_my_avatar — same cache-busting rationale.
        versioned_url = await process_and_store(
            raw_bytes, key, process_cover_image, cache_bust=True,
            moderation=moderation)
    except ImageProcessingError as exc:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(exc))
    except ModerationRejectedError:
        raise ApiError(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            code="image_moderation_rejected",
            detail="This image appears to contain prohibited content and was not uploaded.",
        )

    current_user.cover_image_url = versioned_url
    db.commit()

    return UserImageResponse(cover_image_url=versioned_url)


@router.delete(
    "/me/cover-image",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Remove the current user's cover image",
)
async def delete_my_cover_image(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> None:
    key = profile_cover_key(current_user.id)
    await storage().delete(key)
    current_user.cover_image_url = None
    db.commit()


# ---------------------------------------------------------------------------
# GET /users/{user_id}/locations — aggregate stop coords for the profile hero
#
# Declared BEFORE the catch-all /{identifier} so the typed UUID path parameter
# takes precedence and bad-UUID requests return 422 instead of falling through
# to the username lookup.
# ---------------------------------------------------------------------------

@router.get(
    "/{user_id}/locations",
    response_model=VisitedLocationsResponse,
    summary="All stop coordinates visible to the viewer for this user",
)
def get_user_locations(
    user_id: uuid.UUID,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> VisitedLocationsResponse:
    target = get_active_user_or_404(db, user_id)  # 404 if the target doesn't exist
    # can_view_itinerary already empties the list across a block; 404ing instead
    # keeps it from confirming the account exists at all.
    _require_not_blocked(db, current_user, target)

    itineraries = db.execute(
        select(Itinerary)
        .where(Itinerary.user_id == user_id)
        .options(selectinload(Itinerary.tracks).selectinload(Track.stops))
    ).scalars().all()

    locations: list[VisitedLocationItem] = []
    for itin in itineraries:
        if not can_view_itinerary(itin, current_user.id, db):
            continue
        for track in itin.tracks:
            for stop in track.stops:
                if stop.lat is None or stop.lng is None:
                    continue
                locations.append(
                    VisitedLocationItem(
                        lat=float(stop.lat),
                        lng=float(stop.lng),
                        place_name=stop.place_name,
                        place_type=stop.place_type,
                        itinerary_id=itin.id,
                        stop_id=stop.id,
                    )
                )

    return VisitedLocationsResponse(locations=locations)


# ---------------------------------------------------------------------------
# Blocking
#
# Declared before /{identifier} so "me" and the block paths are matched
# literally rather than being swallowed as a username.
# ---------------------------------------------------------------------------

@router.get(
    "/me/blocks",
    response_model=list[UserSearchResult],
    summary="List the accounts the current user has blocked",
)
def list_my_blocks(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[UserSearchResult]:
    """The blocked-users list. Reviewers look for this specifically: a block
    that cannot be found and lifted is not a real block."""
    return [
        UserSearchResult(
            id=user.id,
            username=user.username,
            # Blocked-user text is shown to the person who blocked them, so the
            # moderation filter still applies.
            display_name=public_profile_text(user, current_user.id)[0],
            avatar_url=user.avatar_url,
            is_private=user.is_private,
            followers_count=user.followers_count,
        )
        for user in block_service.list_blocks(db, current_user)
    ]


@router.post(
    "/{user_id}/block",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Block a user",
)
def block_user(
    user_id: uuid.UUID,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    wants: str | None = Depends(wants_counts),
) -> Response:
    if user_id == current_user.id:
        raise ApiError(
            status_code=status.HTTP_400_BAD_REQUEST,
            code="cannot_block_self", detail="You cannot block yourself.",
        )
    # Deliberately not get_active_user_or_404's blocked-aware variant: blocking
    # someone must work even if they already blocked you.
    target = db.get(User, user_id)
    if target is None or not target.is_active:
        raise ApiError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="user_not_found", detail="User not found.",
        )
    block_service.create_block(db, current_user, target)
    # The block severed any follow both ways; `them` is null now, by design.
    if wants:
        return counts_answer(db, current_user, user_id)
    return None  # type: ignore[return-value]


@router.delete(
    "/{user_id}/block",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Unblock a user",
)
def unblock_user(
    user_id: uuid.UUID,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> None:
    # Idempotent: unblocking someone who isn't blocked is a no-op, so an
    # optimistic UI never has to error.
    block_service.delete_block(db, current_user, user_id)


@router.get(
    "/{identifier}",
    response_model=UserPublicProfile,
    summary="Get a user's public profile (by UUID or username)",
)
def get_user_profile(
    identifier: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> UserPublicProfile:
    """
    Return a user's public profile with follow-status context.

    Accepts either a UUID or a username (case-insensitive) as the path parameter,
    so existing UUID-based clients keep working while new code can use usernames.

    The response includes three computed fields:
      is_following: True if the current user has an ACCEPTED follow to this user.
      follow_is_pending: True if the current user has a PENDING follow request.
      follows_you: True if this user has an ACCEPTED follow to the current user.
    """
    target_user = None
    try:
        user_uuid = uuid.UUID(identifier)
        target_user = db.get(User, user_uuid)
    except ValueError:
        target_user = db.execute(
            select(User).where(User.username_lower == identifier.lower())
        ).scalar_one_or_none()

    if not target_user or not target_user.is_active:
        raise ApiError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="user_not_found", detail="User not found.",
        )

    return _build_public_profile(target_user, current_user, db)
