"""
schemas/itinerary.py — Pydantic schemas for itinerary-related requests and responses.

Hierarchy:
  AnnotationCreate / AnnotationResponse
  StopCreate / StopUpdate / StopResponse
  TrackResponse
  TransportLegCreate / TransportLegUpdate / TransportLegResponse
  TransitSegmentCreate / TransitSegmentResponse
  ItineraryCreate / ItineraryUpdate / ItinerarySummary / ItineraryDetail
  ItineraryEditResponse
  AllowedUserAdd / AllowedUserResponse
  EditorAdd / EditorResponse
  LockHolder / LockStateResponse / LockClaimResponse / LockClaimRequest
"""

import uuid
from datetime import datetime
from decimal import Decimal
from typing import Literal, Optional
from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.validators.map_link import is_google_maps_link, strip_link
from app.validators.not_null import reject_explicit_nulls


# Shared field constraints. Kept as regex strings (not Literal types) so the
# 422 validation-error shape stays byte-identical to the pre-refactor schemas.
_NOTE_TYPE_PATTERN = "^(advice|caution|avoid|info)$"
_PLACE_TYPE_PATTERN = (
    "^(eatDrink|sleep|pray|learnSee|buy|playWatch|nature|transport|healBathe|entertainment|sight)$"
)
_VISIBILITY = Literal['public', 'followers', 'restricted', 'only_me']
# Where a stop's location came from (stops.place_source).
_PLACE_SOURCE_PATTERN = "^(osm|google|link|typed)$"
# Google place IDs are URL-safe base64-ish; Google sets no maximum length.
_GOOGLE_PLACE_ID_PATTERN = "^[A-Za-z0-9_-]+$"

# Caps on the free-text columns (all `Text` in PostgreSQL, so previously
# unbounded). These bound what a single write can submit to the moderation
# provider — both a cost ceiling and a defence against a megabyte of prose in
# one request. Generous enough that no plausible travel note hits them; a long
# text is moderated in pieces (text_moderation_service.score_text). The app
# holds the same numbers (lib/core/text/text_limits.dart, test_text_limits.py).
_MAX_DESCRIPTION = 10000
_MAX_STOP_ADDRESS = 400
_MAX_STOP_NOTES = 2000
_MAX_RATING_NOTE = 2000
_MAX_LEG_DIRECTION = 200
_MAX_LEG_NOTES = 1000
# The recommended-period "why" is the author's case for the season — weather,
# festivals, crowds — written in the description's editor: room for a few
# paragraphs, still well under the description itself.
_MAX_PERIOD_NOTE = 4000
# 12 alternating months (Jan, Mar, May, …) is the densest arrangement of
# disjoint non-adjacent windows, so 6 is the true ceiling, not a guess.
_MAX_PERIOD_WINDOWS = 6
# The top of the days/hours/minutes wheel (365 d 23 h 59 min). The app picks
# the recommended time in whole hours since 2026-12-07; builds before it still
# show minutes, so the bound stays theirs.
_MAX_RECOMMENDED_DURATION_MIN = 365 * 24 * 60 + 23 * 60 + 59  # 527,039

# Days per month with February at 29: a window carries no year, so a boundary
# on the leap day is a legitimate choice rather than an off-by-one.
_DAYS_IN_MONTH = {
    1: 31, 2: 29, 3: 31, 4: 30, 5: 31, 6: 30,
    7: 31, 8: 31, 9: 30, 10: 31, 11: 30, 12: 31,
}


# A stop's map_url may only point at Google Maps — OSM's gazetteer is thinner,
# so users paste a Google Maps link for places it can't resolve. This is the
# security boundary (do not trust the client): only the link shapes Google Maps
# produces pass — a host check alone let Google's own redirect pages through
# (validators/map_link.py says which, and why).
def validate_google_maps_url(url: Optional[str]) -> Optional[str]:
    if url is None:
        return url
    if not is_google_maps_link(url):
        raise ValueError("map_url must be a Google Maps link")
    return strip_link(url)


def validate_stop_location(stop):
    """The location a client says it picked must be one the rules allow.

    Checks only what was sent: services/stop_location.normalize clears the
    rest against the stored row, and keeps a body without `place_source` (an
    installed build) inside the same rules.
    """
    source = stop.place_source
    google_sent = stop.google_place_id is not None or stop.google_place_query is not None
    if google_sent and source != "google":
        raise ValueError("google_place_id / google_place_query need place_source 'google'")
    coords_sent = stop.lat is not None or stop.lng is not None
    if source == "google":
        if not stop.google_place_id or not (stop.google_place_query or "").strip():
            raise ValueError("a Google place needs google_place_id and google_place_query")
        if coords_sent or stop.map_url is not None:
            raise ValueError("a Google place carries no coordinates and no map_url")
    elif source == "link":
        if not stop.map_url:
            raise ValueError("place_source 'link' needs map_url")
        if coords_sent:
            raise ValueError("a Google Maps link is never stored with coordinates")
    elif source in ("osm", "typed") and stop.map_url is not None:
        raise ValueError(f"place_source '{source}' carries no map_url")
    return stop


# ---------------------------------------------------------------------------
# Annotation schemas
#
# Itinerary-level and stop-level annotations share identical request bodies;
# only the response FK differs (itinerary_id vs stop_id). The two Response
# classes stay separate on purpose — a shared base would serialize the FK
# field last (base-class fields come first), changing the JSON key order.
# ---------------------------------------------------------------------------

class _AnnotationCreateBase(BaseModel):
    type: str = Field(..., pattern=_NOTE_TYPE_PATTERN)
    content: str = Field(..., min_length=1, max_length=2000)


class _AnnotationUpdateBase(BaseModel):
    type: str | None = Field(None, pattern=_NOTE_TYPE_PATTERN)
    content: str | None = Field(None, min_length=1, max_length=2000)

    @model_validator(mode='after')
    def at_least_one_field(self) -> '_AnnotationUpdateBase':
        if self.type is None and self.content is None:
            raise ValueError(
                "At least one field (type or content) must be provided."
            )
        return self


class ItineraryAnnotationCreate(_AnnotationCreateBase):
    pass


class ItineraryAnnotationUpdate(_AnnotationUpdateBase):
    pass


class ItineraryAnnotationResponse(BaseModel):
    id: uuid.UUID
    itinerary_id: uuid.UUID
    type: str
    content: str
    created_at: datetime
    updated_at: datetime
    # Appended last: field order is JSON key order. Detected language of
    # `content`, or null — the client offers "See translation" when it differs
    # from (or does not know) the viewer's language.
    source_lang: Optional[str] = None

    model_config = ConfigDict(from_attributes=True)


class AnnotationCreate(_AnnotationCreateBase):
    pass


class AnnotationUpdate(_AnnotationUpdateBase):
    pass


class AnnotationResponse(BaseModel):
    id: uuid.UUID
    stop_id: uuid.UUID
    type: str
    content: str
    created_at: datetime
    updated_at: datetime
    # Appended last (JSON key order is part of the contract). Detected
    # language of `content`, or null.
    source_lang: Optional[str] = None

    model_config = ConfigDict(from_attributes=True)


# ---------------------------------------------------------------------------
# Stop schemas
# ---------------------------------------------------------------------------

class StopCreate(BaseModel):
    # Track placement: provide an existing track_id to add within that track,
    # or omit (null) to create a new track.
    track_id: Optional[uuid.UUID] = None

    # Anchor stops for rank computation. Both optional; the server bisects.
    after_stop_id: Optional[uuid.UUID] = None
    before_stop_id: Optional[uuid.UUID] = None

    # Anchor tracks for rank computation when creating a new track (track_id=null).
    after_track_id: Optional[uuid.UUID] = None
    before_track_id: Optional[uuid.UUID] = None

    place_name: Optional[str] = Field(None, max_length=200)
    place_address: Optional[str] = Field(None, max_length=_MAX_STOP_ADDRESS)
    lat: Optional[float] = Field(None, ge=-90, le=90)
    lng: Optional[float] = Field(None, ge=-180, le=180)
    map_url: Optional[str] = Field(None, max_length=500)

    place_type: Optional[str] = Field(None, pattern=_PLACE_TYPE_PATTERN)

    duration_min: Optional[int] = Field(None, ge=0)
    cost: Decimal = Field(default=Decimal("0.00"), ge=0)
    is_free: bool = False
    notes: Optional[str] = Field(None, max_length=_MAX_STOP_NOTES)

    place_source: Optional[str] = Field(None, pattern=_PLACE_SOURCE_PATTERN)
    google_place_id: Optional[str] = Field(
        None, max_length=1024, pattern=_GOOGLE_PLACE_ID_PATTERN)
    # The user's own search text, never Google's suggestion.
    google_place_query: Optional[str] = Field(None, max_length=200)

    _validate_map_url = field_validator("map_url")(validate_google_maps_url)

    @model_validator(mode='after')
    def _validate_location(self) -> 'StopCreate':
        return validate_stop_location(self)


class StopUpdate(BaseModel):
    place_name: Optional[str] = Field(None, max_length=200)
    place_address: Optional[str] = Field(None, max_length=_MAX_STOP_ADDRESS)
    lat: Optional[float] = Field(None, ge=-90, le=90)
    lng: Optional[float] = Field(None, ge=-180, le=180)
    map_url: Optional[str] = Field(None, max_length=500)
    place_type: Optional[str] = Field(None, pattern=_PLACE_TYPE_PATTERN)
    duration_min: Optional[int] = Field(None, ge=0)

    _validate_map_url = field_validator("map_url")(validate_google_maps_url)
    cost: Optional[Decimal] = Field(None, ge=0)
    is_free: Optional[bool] = None
    notes: Optional[str] = Field(None, max_length=_MAX_STOP_NOTES)

    # Optional move: if track_id provided and differs from current, stop is moved.
    track_id: Optional[uuid.UUID] = None
    after_stop_id: Optional[uuid.UUID] = None
    before_stop_id: Optional[uuid.UUID] = None

    # New-track move: when track_id is null and either anchor is provided,
    # the server creates a brand-new track at that position and moves this
    # stop into it. Mirrors the StopCreate API for "create new track" inserts.
    after_track_id: Optional[uuid.UUID] = None
    before_track_id: Optional[uuid.UUID] = None

    # Sent only when the location itself changed — an untouched Google stop
    # must not re-send an ID the refresh sweep may have replaced meanwhile.
    place_source: Optional[str] = Field(None, pattern=_PLACE_SOURCE_PATTERN)
    google_place_id: Optional[str] = Field(
        None, max_length=1024, pattern=_GOOGLE_PLACE_ID_PATTERN)
    google_place_query: Optional[str] = Field(None, max_length=200)

    @model_validator(mode='after')
    def _validate_location(self) -> 'StopUpdate':
        return validate_stop_location(self)

    @model_validator(mode='after')
    def _validate_move_target(self) -> 'StopUpdate':
        # New-track anchors are only valid when track_id is null. Otherwise
        # the intent is ambiguous (move to existing track vs create new one).
        if self.track_id is not None and (
            self.after_track_id is not None or self.before_track_id is not None
        ):
            raise ValueError(
                "after_track_id / before_track_id are only valid when "
                "track_id is null (new-track move)."
            )
        return self

    @model_validator(mode='after')
    def _no_null_columns(self) -> 'StopUpdate':
        # track_id is not listed: null there means "move to a new track".
        return reject_explicit_nulls(self, ("cost", "is_free"))


class TrackLayout(BaseModel):
    """One track of a full layout: an existing track, or a new one (null id)."""

    track_id: Optional[uuid.UUID] = None
    stop_ids: list[uuid.UUID] = Field(min_length=1)


class ReorderRequest(BaseModel):
    """
    Batch reorder of tracks and/or stops, plus optional segment deletions.

    At least one of the four fields must be provided.

    stop_orders   — map of track_id → list of stop_ids in the desired display
                    order. For each entry, the provided stop_id set must
                    exactly match the track's current stop_id set (no missing,
                    no extra, no duplicates). Every track must belong to the
                    itinerary referenced in the URL.
    track_order   — full track order for the itinerary. If provided, must
                    contain exactly the current track-id set (no missing, no
                    extra, no duplicates).
    layout        — the whole trip as it should stand: tracks in order, each
                    with its stops in order. Stops may change track; a null
                    track_id creates a track, and an existing track left out is
                    deleted (it holds no stop any more). Every stop of the
                    itinerary appears exactly once. Replaces stop_orders and
                    track_order, so it cannot be combined with either.
    segments_to_delete
                  — segment IDs to delete in the same transaction (typically
                    those orphaned by a track reorder).

    Server computes new fractional-index ranks (via n_keys_between) — the
    client never sends rank strings, only order.
    """

    stop_orders: dict[uuid.UUID, list[uuid.UUID]] = Field(default_factory=dict)
    track_order: Optional[list[uuid.UUID]] = None
    layout: Optional[list[TrackLayout]] = None
    segments_to_delete: list[uuid.UUID] = Field(default_factory=list)

    @model_validator(mode='after')
    def _validate(self) -> 'ReorderRequest':
        if (not self.stop_orders
                and self.track_order is None
                and self.layout is None
                and not self.segments_to_delete):
            raise ValueError(
                "at least one of stop_orders, track_order, layout, or "
                "segments_to_delete must be provided"
            )
        if self.layout is not None and (self.stop_orders
                                        or self.track_order is not None):
            raise ValueError(
                "layout replaces stop_orders and track_order; send one or "
                "the other"
            )
        for track_id, stop_ids in self.stop_orders.items():
            if not stop_ids:
                raise ValueError(
                    f"stop_orders[{track_id}] must contain at least one stop"
                )
        return self


class StopResponse(BaseModel):
    id: uuid.UUID
    itinerary_id: uuid.UUID
    track_id: uuid.UUID
    rank: str
    place_name: Optional[str]
    place_address: Optional[str]
    lat: Optional[float]
    lng: Optional[float]
    map_url: Optional[str]
    place_type: Optional[str]
    duration_min: Optional[int]
    cost: float
    is_free: bool
    notes: Optional[str]
    created_at: datetime
    annotations: list[AnnotationResponse] = []
    # Appended last (JSON key order is part of the contract). Detected
    # language of `notes` — never of the place name — or null.
    source_lang: Optional[str] = None
    # Appended after source_lang, same rule. Where the location came from, and
    # for a Google place its ID and the user's own search text.
    place_source: Optional[str] = None
    google_place_id: Optional[str] = None
    google_place_query: Optional[str] = None
    # Whether Google lost the place, read from the row's google_place_missing_at
    # — the timestamp itself is never sent.
    google_place_missing: bool = Field(False, validation_alias="google_place_missing_at")

    model_config = ConfigDict(from_attributes=True)

    @field_validator("google_place_missing", mode="before")
    @classmethod
    def _missing_from_timestamp(cls, value):
        return value is not None and value is not False


# ---------------------------------------------------------------------------
# Track schemas
# ---------------------------------------------------------------------------

class TrackResponse(BaseModel):
    id: uuid.UUID
    itinerary_id: uuid.UUID
    rank: str
    stops: list[StopResponse] = []

    model_config = ConfigDict(from_attributes=True)


# ---------------------------------------------------------------------------
# TransportLeg schemas
# ---------------------------------------------------------------------------

_LEG_MODES = Literal[
    'walk', 'bus', 'tram', 'metro', 'train',
    'taxi', 'uber', 'bike', 'ferry', 'car', 'airplane',
]

_NOTE_TYPES = Literal['advice', 'caution', 'avoid', 'info']


class TransportLegCreate(BaseModel):
    position: int = Field(..., ge=1)
    mode: _LEG_MODES
    line: Optional[str] = Field(None, max_length=30)
    direction: Optional[str] = Field(None, max_length=_MAX_LEG_DIRECTION)
    duration_min: Optional[int] = Field(None, ge=0)
    cost: Decimal = Field(default=Decimal("0.00"), ge=0)
    is_free: bool = False
    notes: Optional[str] = Field(None, max_length=_MAX_LEG_NOTES)
    note_type: Optional[_NOTE_TYPES] = None


class TransportLegUpdate(BaseModel):
    # position is intentionally omitted — leg positions are reassigned as a
    # unit when the parent segment is updated (full replace via PATCH /segments/{id}).
    mode: Optional[_LEG_MODES] = None
    line: Optional[str] = Field(None, max_length=30)
    direction: Optional[str] = Field(None, max_length=_MAX_LEG_DIRECTION)
    duration_min: Optional[int] = Field(None, ge=0)
    cost: Optional[Decimal] = Field(None, ge=0)
    is_free: Optional[bool] = None
    notes: Optional[str] = Field(None, max_length=_MAX_LEG_NOTES)
    note_type: Optional[_NOTE_TYPES] = None

    @model_validator(mode='after')
    def _no_null_columns(self) -> 'TransportLegUpdate':
        return reject_explicit_nulls(self, ("mode", "cost", "is_free"))


class TransportLegResponse(BaseModel):
    id: uuid.UUID
    segment_id: uuid.UUID
    position: int
    mode: str
    line: Optional[str]
    direction: Optional[str]
    duration_min: Optional[int]
    cost: float
    is_free: bool
    notes: Optional[str]
    note_type: Optional[str]
    created_at: datetime
    # Appended last (JSON key order is part of the contract). Detected
    # language of `notes`, or null.
    source_lang: Optional[str] = None

    model_config = ConfigDict(from_attributes=True)


# ---------------------------------------------------------------------------
# TransitSegment schemas
# ---------------------------------------------------------------------------

class TransitSegmentCreate(BaseModel):
    from_stop_id: uuid.UUID
    to_stop_id: uuid.UUID
    # At least one leg required — a segment with zero legs is meaningless.
    legs: list[TransportLegCreate] = Field(..., min_length=1)

    @model_validator(mode='after')
    def _validate_legs(self) -> 'TransitSegmentCreate':
        # Enforce contiguous 1-based positions so the router can insert legs
        # in order without gaps or duplicate position violations.
        positions = sorted(leg.position for leg in self.legs)
        if positions != list(range(1, len(positions) + 1)):
            raise ValueError("Leg positions must be contiguous starting from 1.")
        return self


class TransitSegmentResponse(BaseModel):
    id: uuid.UUID
    itinerary_id: uuid.UUID
    from_stop_id: uuid.UUID
    to_stop_id: uuid.UUID
    total_duration_min: int
    total_cost: float
    legs: list[TransportLegResponse] = []
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


# ---------------------------------------------------------------------------
# Recommended travel period
# ---------------------------------------------------------------------------

class RecommendedPeriodWindow(BaseModel):
    """One recurring annual travel window. No year, by design.

    from_month=9, to_month=3 means "September through March" — a wrap-around,
    not reversed input. Days are optional refinements of the window's first and
    last month; null means "the whole of that month".

    One class for requests and the response alike. It is a fresh nested model
    rather than a shared base of two response classes, so the JSON-key-order
    hazard documented above the annotation responses does not apply.
    """
    from_month: int = Field(..., ge=1, le=12)
    from_day: Optional[int] = Field(None, ge=1, le=31)
    to_month: int = Field(..., ge=1, le=12)
    to_day: Optional[int] = Field(None, ge=1, le=31)

    @model_validator(mode="after")
    def _check_days(self):
        for month, day, label in (
            (self.from_month, self.from_day, "from_day"),
            (self.to_month, self.to_day, "to_day"),
        ):
            if day is not None and day > _DAYS_IN_MONTH[month]:
                raise ValueError(f"{label} {day} does not exist in month {month}")
        # Within a single month the days are a plain range. Without this,
        # "20 Jun → 10 Jun" would silently read as almost the whole year.
        if (
            self.from_month == self.to_month
            and self.from_day is not None
            and self.to_day is not None
            and self.from_day > self.to_day
        ):
            raise ValueError("from_day must not be after to_day within the same month")
        return self

    def months_covered(self) -> set[int]:
        """Every month this window touches, walking forward through a wrap."""
        months = set()
        month = self.from_month
        while True:
            months.add(month)
            if month == self.to_month:
                break
            month = month % 12 + 1
        return months


class _RecommendedPeriodInput(BaseModel):
    """Optional annual travel windows. Shared by create and update.

    A mixin only for the request schemas, where key order does not matter —
    ItineraryDetail declares the same three fields inline, because base-class
    fields serialize first and inheriting here would reorder its JSON keys.
    """
    recommended_periods: Optional[list[RecommendedPeriodWindow]] = None
    recommended_weekdays: Optional[list[int]] = None
    recommended_period_note: Optional[str] = Field(None, max_length=_MAX_PERIOD_NOTE)

    @model_validator(mode="after")
    def _check_period(self):
        windows = self.recommended_periods
        if windows is not None:
            if len(windows) > _MAX_PERIOD_WINDOWS:
                raise ValueError(
                    f"at most {_MAX_PERIOD_WINDOWS} recommended periods are allowed"
                )
            # Windows must neither overlap nor touch. Two adjacent windows are
            # really one (Jan–Mar + Apr–Jun IS Jan–Jun), and the month grid the
            # client edits with can only ever produce separated runs — so this
            # accepts exactly the shapes that round-trip through the editor.
            # Reject rather than auto-merge: rewriting Jan–Jun + Mar–Jul into
            # Jan–Jul would store a span the caller never sent.
            seen: set[int] = set()
            for window in windows:
                covered = window.months_covered()
                # The month after this window's end is its adjacency guard.
                covered.add(window.to_month % 12 + 1)
                if seen & covered:
                    raise ValueError(
                        "recommended periods must not overlap or be adjacent"
                    )
                seen |= covered
            # One stored representation for equivalent input.
            windows.sort(key=lambda w: w.from_month)
            self.recommended_periods = windows or None

        weekdays = self.recommended_weekdays
        if weekdays is not None:
            if any(d < 1 or d > 7 for d in weekdays):
                raise ValueError("recommended_weekdays must be ISO weekdays 1-7")
            if len(set(weekdays)) != len(weekdays):
                raise ValueError("recommended_weekdays must not repeat a day")
            self.recommended_weekdays = sorted(weekdays) or None

        if self.recommended_period_note is not None:
            self.recommended_period_note = self.recommended_period_note.strip() or None
        return self


# ---------------------------------------------------------------------------
# Itinerary schemas
# ---------------------------------------------------------------------------

class ItineraryCreate(_RecommendedPeriodInput):
    title: str = Field(..., min_length=1, max_length=200)
    description: Optional[str] = Field(None, max_length=_MAX_DESCRIPTION)
    currency: str = Field(default="EUR", max_length=3, min_length=3)
    visibility: _VISIBILITY = 'only_me'
    # The author's recommended minimum time to spend, in minutes. Not text: no
    # moderation, no translation.
    recommended_duration_min: Optional[int] = Field(
        None, ge=1, le=_MAX_RECOMMENDED_DURATION_MIN)


class ItineraryUpdate(_RecommendedPeriodInput):
    title: Optional[str] = Field(None, min_length=1, max_length=200)
    description: Optional[str] = Field(None, max_length=_MAX_DESCRIPTION)
    currency: Optional[str] = Field(None, max_length=3, min_length=3)
    visibility: Optional[_VISIBILITY] = None
    # null clears it — the trip then shows the length computed from its stops.
    recommended_duration_min: Optional[int] = Field(
        None, ge=1, le=_MAX_RECOMMENDED_DURATION_MIN)

    @model_validator(mode='after')
    def _no_null_columns(self) -> 'ItineraryUpdate':
        return reject_explicit_nulls(self, ("title", "currency", "visibility"))


# ---------------------------------------------------------------------------
# Rating schemas
# ---------------------------------------------------------------------------

class RatingSubmit(BaseModel):
    stars: int = Field(..., ge=1, le=5)
    safety_stars: Optional[int] = Field(None, ge=1, le=5)
    experience_stars: Optional[int] = Field(None, ge=1, le=5)
    accessibility_stars: Optional[int] = Field(None, ge=1, le=5)
    family_friendly_stars: Optional[int] = Field(None, ge=1, le=5)
    crowdedness_stars: Optional[int] = Field(None, ge=1, le=5)
    note: Optional[str] = Field(None, max_length=_MAX_RATING_NOTE)


class RatingResponse(BaseModel):
    stars: int
    safety_stars: Optional[int]
    experience_stars: Optional[int]
    accessibility_stars: Optional[int]
    family_friendly_stars: Optional[int]
    crowdedness_stars: Optional[int]
    note: Optional[str]
    updated_at: datetime
    # Appended, never inserted — field order is JSON key order, part of the API
    # contract. Author-scoped endpoint, so the raw value is safe here.
    moderation_status: str = "approved"

    model_config = ConfigDict(from_attributes=True)


class RatingSubmitResponse(RatingResponse):
    """POST /ratings: the review as saved, then the trip's aggregate after it.

    A subclass so the two keys land after RatingResponse's own — base-class
    fields serialize first — and GET /ratings/me, which shares RatingResponse,
    stays as it was.
    """
    # What recalculate_rating wrote, so the app adopts it instead of reloading
    # the whole trip to learn two numbers.
    rating_avg: Optional[float]
    rating_count: int


class RatingAggregate(BaseModel):
    """DELETE /ratings/me?return=aggregate: the trip's aggregate once the review
    is gone, as recalculate_rating wrote it."""
    rating_avg: Optional[float]
    rating_count: int


class RaterInfo(BaseModel):
    # All fields are Optional because the rater may have deleted their account.
    user_id: Optional[uuid.UUID]
    username: Optional[str]
    display_name: Optional[str]
    avatar_url: Optional[str]


class RatingWithUser(BaseModel):
    score: int
    safety_score: Optional[int]
    experience_score: Optional[int]
    accessibility_score: Optional[int]
    family_friendly_score: Optional[int]
    crowdedness_score: Optional[int]
    note: Optional[str]
    updated_at: datetime
    user: RaterInfo
    # Appended, never inserted: field order is JSON key order, which is part of
    # the API contract. Needed so a reader can report an individual review.
    id: uuid.UUID
    # The viewer's OWN status only — every other row is forced to 'approved' by
    # the router. A hidden review is already filtered from other viewers, and
    # 'pending'/'flagged' are internal states that must never reach any client.
    moderation_status: str = "approved"
    # Appended last, like `id`. Detected language of `note`, or null.
    source_lang: Optional[str] = None


class RatingDistribution(BaseModel):
    five: int
    four: int
    three: int
    two: int
    one: int


class RatingsPageResponse(BaseModel):
    rating_avg: Optional[float]
    rating_count: int
    distribution: RatingDistribution
    ratings: list[RatingWithUser]


class RatingSubmitWithPageResponse(RatingSubmitResponse):
    """POST /ratings?return=ratings_page: the review and the aggregate as
    always, then the whole ratings page as GET /ratings now shows it — what the
    app has open when it asks. A subclass, so the page lands after every key the
    plain answer has."""
    ratings_page: RatingsPageResponse


class _ItinerarySummaryFields(BaseModel):
    """The trip's summary fields, which every trip answer opens with.

    Private and never a response on its own: base-class fields serialize first,
    so a field added here would land in the middle of the feed's and the
    detail's JSON. A field every trip answer gains is declared LAST in each of
    the three classes below instead — `recommended_duration_min` is the first.
    """
    id: uuid.UUID
    user_id: uuid.UUID
    title: str
    cover_image_url: Optional[str]
    total_duration_min: int
    total_cost: float
    currency: str
    visibility: _VISIBILITY
    created_at: datetime
    updated_at: datetime
    rating_avg: Optional[float]
    rating_count: int = 0
    stops_count: int = 0

    model_config = ConfigDict(from_attributes=True)


class ItinerarySummary(_ItinerarySummaryFields):
    # Appended last — field order is JSON key order. The author's recommended
    # minimum time to spend, in minutes; null when not set, and the app shows
    # total_duration_min instead.
    recommended_duration_min: Optional[int] = None


# ItineraryFeedItem extends ItinerarySummary with owner attribution — the discovery
# feed lists itineraries across users, so each card needs to show who authored it.
# RaterInfo is reused (same user_id/username/display_name/avatar_url shape).
class TitleTranslation(BaseModel):
    lang: str
    text: str


class ItineraryFeedItem(_ItinerarySummaryFields):
    owner: RaterInfo
    # Appended after owner — field order is JSON key order. The detected
    # language of the trip, and the cached title translation for the `lang` the
    # feed was asked in, when one exists for the current title. Null on
    # shared-with-me, which takes no language.
    source_lang: Optional[str] = None
    title_translation: Optional[TitleTranslation] = None
    # Appended last, as on ItinerarySummary.
    recommended_duration_min: Optional[int] = None


# ItineraryDetail extends the summary fields with tracks (ordered) + segments.
class ItineraryDetail(_ItinerarySummaryFields):
    description: Optional[str]
    tracks: list[TrackResponse] = []
    segments: list[TransitSegmentResponse] = []
    annotations: list[ItineraryAnnotationResponse] = []
    # Moderator-hidden flag (from Itinerary.hidden). Appended last so existing
    # JSON key order — part of the API contract — is unchanged. Only ever true
    # for the owner: every other viewer is filtered out or 403s before this.
    hidden: bool = False
    # Recommended travel period. Declared inline rather than by inheriting
    # _RecommendedPeriodInput: base-class fields serialize first, so the mixin
    # would push these ahead of `description` and reorder the whole response.
    # Detail only — summary and feed payloads stay exactly as they were.
    recommended_periods: Optional[list[RecommendedPeriodWindow]] = None
    recommended_weekdays: Optional[list[int]] = None
    recommended_period_note: Optional[str] = None
    # Whether THIS viewer may edit — owner or granted editor, from
    # can_edit_itinerary(). Appended last for the same reason `hidden` was: field
    # order is JSON key order and that is part of the contract. Only ever a hint
    # for rendering the edit affordance; the server re-derives it on every write.
    # The live edit lock is deliberately NOT here — it changes on every heartbeat
    # while this response's ETag is updated_at, so it gets its own endpoint.
    can_edit: bool = False
    # Appended last, after can_edit. Detected language of title + description
    # + period note, or null. Detail only: ItinerarySummary stays unchanged,
    # since a new key there would reorder /me, /saved and /feed.
    source_lang: Optional[str] = None
    # Appended last, as on ItinerarySummary.
    recommended_duration_min: Optional[int] = None


class ItineraryEditResponse(BaseModel):
    """What a trip edit answers when asked to (`?return=itinerary`): the body
    GET /itineraries/{id} would give this caller right after the save, so the
    app adopts it instead of downloading the trip again.

    `itinerary` is null only when the save itself took the caller's view away —
    an editor's text hidden on the spot by moderation, which the GET would
    answer with 403. `created_id` is what a create made, so the stop form can
    attach its queued notes to the new stop; null for updates and deletes.
    """
    itinerary: Optional[ItineraryDetail]
    created_id: Optional[uuid.UUID] = None


# ---------------------------------------------------------------------------
# Allowlist schemas
# ---------------------------------------------------------------------------

class AllowedUserAdd(BaseModel):
    user_id: uuid.UUID


class AllowedUserResponse(BaseModel):
    user_id: uuid.UUID
    username: str
    display_name: Optional[str]
    created_at: datetime


# ---------------------------------------------------------------------------
# Editor schemas — who, besides the owner, may modify the itinerary
# ---------------------------------------------------------------------------

class EditorAdd(BaseModel):
    user_id: uuid.UUID
    # Opt-in, never a default: the owner is agreeing to widen who can SEE the
    # itinerary, which is a separate decision from who can edit it. The client
    # only sets this after asking, on the second attempt.
    grant_view: bool = False


class EditorResponse(BaseModel):
    user_id: uuid.UUID
    username: str
    display_name: Optional[str]
    avatar_url: Optional[str]
    created_at: datetime


# ---------------------------------------------------------------------------
# Edit-lock schemas
# ---------------------------------------------------------------------------

class LockHolder(BaseModel):
    """A claim as any editor is allowed to see it.

    Absolute timestamps only — no remaining-seconds field. The body then stays
    byte-identical while nothing changes, so polling GET /lock costs a 304
    through ETagMiddleware. The client subtracts to draw its countdown; `state`
    is the server's word and the client never re-derives it.
    """
    holder_id: uuid.UUID
    holder_username: str
    holder_display_name: Optional[str]
    holder_avatar_url: Optional[str]
    is_you: bool
    state: Literal['active', 'idle', 'takeable']
    acquired_at: datetime
    last_heartbeat_at: datetime
    idle_at: datetime
    takeover_available_at: datetime


class LockClaimRequest(BaseModel):
    # Displacing an existing claim always needs this flag, so a steal is always
    # a deliberate second call the UI confirmed — never something a retry did.
    takeover: bool = False


class LockStateResponse(BaseModel):
    can_edit: bool
    lock: Optional[LockHolder]
    heartbeat_interval_seconds: int
    ttl_seconds: int


class LockClaimResponse(BaseModel):
    # The raw claim token, returned here and nowhere else. Every takeover mints
    # a new one, which is what leaves the displaced device unable to save.
    token: str
    lock: LockHolder
    heartbeat_interval_seconds: int
    ttl_seconds: int


# ---------------------------------------------------------------------------
# Cover image schema
# ---------------------------------------------------------------------------

class ItineraryImageResponse(BaseModel):
    cover_image_url: str
