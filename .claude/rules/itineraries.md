---
paths:
  - "social_api/app/routers/itineraries.py"
  - "social_api/app/schemas/itinerary.py"
  - "social_api/app/services/ordering.py"
  - "social_api/app/services/itinerary_access.py"
  - "social_api/app/services/translation_service.py"
  - "social_api/app/validators/currency.py"
  - "social_api/app/constants/currencies.py"
  - "social_flutter/lib/features/itineraries/**"
  - "social_flutter/assets/data/currencies.json"
---

# Itineraries — trips, tracks, stops, ratings and annotations

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`app/services/translation_service.py`** — `REGISTRY` is the one list of translatable fields (itinerary title/description/period note, both annotation tables, stop notes, review notes, leg notes — never place names). **Every write of translatable text calls `sync_translations(db, row, changed=...)` before the commit** (re-detects `source_lang`, drops translations whose source hash moved); **every delete below the itinerary calls `purge_orphans(db, itinerary.id)` after the flush** — a stop delete cascades annotations and legs out of the app's sight. Trip and account deletes need neither: `content_translations.itinerary_id` cascades. A new write or delete path that skips these leaves a copy of rewritten or deleted text behind.
- **`app/routers/itineraries.py` router-private helpers** (keep router-private; don't re-inline):
  - `_etag_json_response(schema_cls, obj, itinerary, status_code)` — every response that carries the concurrency ETag. A response carrying the trip is built from the freshly reloaded detail, never the stale itinerary.
  - `_viewer_detail(itinerary, viewer_id, db)` — **the one builder of the trip as a GET shows it to a viewer** (sets their `can_edit`). `get_itinerary`, the bare reorder answer and every trip edit's answer use it, so a save's answer and a GET can never describe the trip differently.
  - `_trip_edit_answer(itinerary_id, viewer, db, created_id=, status_code=)` + the `wants_itinerary` dependency (`?return=itinerary`) — the full-trip answer every `EDIT_GUARDED` route and both creates give when asked: `ItineraryEditResponse {itinerary, created_id}`, read back after the route's **last** commit. A new trip edit depends on `wants_itinerary` and ends with it, or `test_trip_edit_answers.py` fails.
  - `_ratings_page(itinerary, viewer_id, db)` — the one builder of the ratings page: `GET /ratings` and both rating writes' `?return=ratings_page` answers.
  - `_require_viewable(itinerary, viewer_id, db, detail=…)` — the only 403 access gate (wraps `can_view_itinerary`). `get_itinerary` passes its historical divergent wording explicitly — do not "fix" it.
  - `_two_phase_renumber(rows, db)` — the only way to rewrite a full rank set (`!`-prefixed temp ranks dodge the UNIQUE constraint). Callers validate ownership first.
  - `_validate_layout` + `_apply_layout` — the only way to rewrite a trip's whole structure in one request (`POST /reorder` `layout`, arrange mode's save): everything validated before a write, only what moved written, emptied tracks deleted — their `stops` expired first — before the track renumber.
  - `_require_stops_in_itinerary(...)` — segment stop-membership check.
  - Annotation CRUD: `_get_itinerary_annotation_or_404` / `_get_stop_annotation_or_404` (joins Stop — the IDOR guard) / `_apply_annotation_fields` / `_save_annotation` / `_delete_annotation`.
  - `_moderate_itinerary_text` = `_scan_itinerary_text` + `_stamp_itinerary_text`. Call the halves apart only when something else is checked between them — the form routes scan the cover there, and a refused image commits the session, so the itinerary must still be clean. A `hide_escalate` verdict whose cover is then refused goes through `_escalate_text_left_unsaved` (against the author).
  - The itinerary header's shared steps: `_require_visibility_owner`, `_itinerary_text_fields`, `_apply_itinerary_update`, `_new_itinerary` + `_insert_new_itinerary` (both creates). Covers: `_cover_refusal` (the 400/422 mapping; the key is `storage/keys.py` `itinerary_cover_key`), `_apply_cover_status`, `_store_cover` (the form routes' sync call into `process_and_store`), `_delete_cover_object` (best-effort, from a sync route).
- **`app/services/moderation_service.py` `attach_itinerary(ctx)`** — links a create-time cover scan's audit row to its trip after the flush (the image twin of text's `attach_target`). A create scans before its row exists, `target_itinerary_id` is a real FK and a reject commits the row, so the context says `itinerary_pending=True` and the row is linked afterwards — `/admin/flagged` finds a cover's trip only through that column.
- **`app/schemas/itinerary.py`** — reuse `_NOTE_TYPE_PATTERN`, `_PLACE_TYPE_PATTERN`, `_VISIBILITY`; annotation request schemas subclass `_AnnotationCreateBase`/`_AnnotationUpdateBase`. The two annotation **Response** classes stay separate on purpose — a shared base would reorder JSON keys (base-class fields serialize first). Same rule for any future Response dedup: JSON key order = Pydantic field-definition order = part of the API contract. The trip answers share their thirteen summary fields through the private `_ItinerarySummaryFields`, which `ItinerarySummary`, `ItineraryFeedItem` and `ItineraryDetail` each extend: a field every trip answer gains is declared **last in each of the three** (`recommended_duration_min` was the first), never on the base.
- **`app/validators/currency.py` `refuse_unknown_currency(data, stored)`** — the one currency rule: a code from `constants/currencies.py`, exactly the app picker's ISO codes (`test_currency.py` holds it equal to `social_flutter/assets/data/currencies.json`), else 422 `currency_not_supported` — refused only when the value changes, so a trip priced before the rule stays editable. All four trip writes call it before their text scan.
- **`lib/features/itineraries/domain/trip_length.dart` `TripLength`** — the one way a trip's length is shown: `TripLength.of(trip)` is the author's recommended minimum time to spend (`recommended_duration_min`) when set, marked as one ("3d+", `tripLengthAtLeastShort`), else the computed `total_duration_min`; `ofAll` adds trips up, each its own way. The trip page's chip, trip cards, the share caption and the Itineraries tab's total read it. Spelled out ("At least 3 days") with `formatDurationLong` (`shared/utils/duration_format.dart`); the wheels convert through `durationPartsOf` / `minutesOrNull` (`duration_picker_sheet.dart`).
- **`lib/features/itineraries/domain/order_by_distance.dart` `orderByDistanceChoices`** — the one place a trip's order is worked out by distance (arrange mode's **Order by distance**, `docs/features/order-by-distance.md`): straight lines in whole metres from the coordinates a stop stores itself — never `mapPointOf`, which reads a link's coordinates for Google's own map — whole tracks only, exact Held-Karp up to 12 movable blocks and a seeded local search above, deterministic (fixed seed, fixed work, never a time limit — a clock decides only when the screen gets a turn, about once a frame, so Cancel is heard on a trip of any size). Its cost table has one builder, `PathCosts.of`. Read through `orderByDistanceSolverProvider`, run only on the tap; its answer is previewed and saved as arrange mode's one `layout`. Tests: the owner's 35-item specification, a golden file the VM, the browser and a phone must all match (`order_by_distance_golden_test.dart`, `integration_test/`), and speed checks behind `--dart-define=ORDER_SPEED=true`.

### Stop / Track Ordering (fractional indexing)
- **Tracks** are a first-class table (`tracks`). A track is a vertical column of parallel stop alternatives.
- `tracks.rank` and `stops.rank` are lexicographic string keys — `TEXT COLLATE "C"` in PostgreSQL.
- Ordering helper: `app/services/ordering.py` — `key_between(a, b)` and `n_keys_between(a, b, n)`.
- `stops` table has `track_id` (FK) + `rank`. No `position` or `parallel_position` columns exist.
- Track lifecycle: a track only exists when it has ≥ 1 stop. Creating a stop with `track_id=null` creates a new track + stop atomically. Deleting the last stop in a track also deletes the track (app-level, not DB cascade).
- **Arrange mode is the one place a trip's structure changes** (`ArrangeTripView`, `TripArrangement`): track order, alternative order and which track a stop is in, all local until Save sends one `layout` (`docs/features/tracks-and-stops.md`).

### ETag / If-Match (optimistic concurrency)
- Scope: whole-itinerary. Any mutation bumps `itinerary.updated_at`.
- ETag value = quoted ISO datetime of `updated_at`: `"2026-05-11T14:18:05.079393+00:00"`. The Flutter client emits the same field as `…Z` (Dart's `toIso8601String()`); the server's `_normalize_etag()` collapses both forms before byte-compare.
- Every GET returns `ETag` header. Every mutation requires `If-Match` header.
- Only the owner's editing session may move `updated_at`: moderation writes, lock heartbeats and the rating aggregate (`recalculate_rating`) all go through `set_preserving_etag` or leave it alone, or a stranger's action 412s the owner's open editor. Granting or revoking edit rights and the allowlist leave it alone too — they change what some viewer's GET shows, which the body-hash validator already refreshes.
- Missing `If-Match` → 428. Mismatch → 412 `{"detail":"itinerary modified, please reload"}`.
- `_normalize_etag()` strips three intermediary mutations: whitespace, `W/` weak prefix (added by Cloudflare when it recompresses), and `Z` ↔ `+00:00` timezone serialization. **`require_etag` then compares instants, not strings** (`_concurrency_token`, `datetime.fromisoformat` on both sides): Dart drops the sub-millisecond digits when they are zero (`.123Z` vs Python's `.123000+00:00`), and a byte compare left ~1 in 1000 itineraries permanently unsaveable. Anything after `;` (the GET's body-hash suffix, below) is ignored.
- Dependency: `require_etag` in `app/dependencies.py` (SELECT FOR UPDATE + ownership + ETag compare).
- **A trip edit answers with the whole trip when asked** (`?return=itinerary`, every `EDIT_GUARDED` route and both creates): `ItineraryEditResponse {itinerary, created_id}` — exactly the body `GET /itineraries/{id}` would give that caller right after the save, plus the new concurrency ETag. `itinerary` is null only when the save took the caller's view away (moderation hiding an editor's text on the spot). Asked nothing, every route answers byte for byte as before — installed builds depend on it. Ratings: `POST /ratings` appends `rating_avg`/`rating_count` (and `ratings_page` with `?return=ratings_page`); `DELETE /ratings/me` answers them with `?return=aggregate`, or the whole page with `?return=ratings_page`.

### Frontend

- Owner UI elements via explicit `currentUser?.id == itinerary.ownerId`
- `ItineraryStaleException` thrown by repository on 412 — presentation catches and shows reload dialog

## Data Conventions

### Stop Role (StopType)
Frontend-only — never stored. Derived in `Itinerary._parseTracks()`:
- 1 track → all stops: `origin`
- 2+ tracks → first track: `origin`, last track: `arrival`, rest: `waypoint`

`Stop.fromJson` always sets placeholder `waypoint`; real type assigned after deserialization.
No `type` column on stops. Never send or expect a `type` field in stop API payloads.

### Stop Place Types
11 camelCase strings in `place_type` (nullable): `eatDrink` · `sleep` · `pray` · `learnSee` · `buy` · `playWatch` · `nature` · `transport` · `healBathe` · `entertainment` · `sight`

### Itinerary Visibility
`public` / `followers` / `restricted` / `only_me` (default). Single source of truth: `can_view_itinerary()`.

### Multi-Dimensional Ratings
Required: `score` (1-5). Optional (columns `*_stars` on `itinerary_ratings`, exposed as `*_score` in `RatingWithUser`): `safety`, `experience`, `accessibility`, `family_friendly`, `crowdedness`. NULL = not rated. All optional dimensions are higher-is-better (crowdedness: 5 = pleasantly uncrowded, 1 = overcrowded) so `ratingColor` green stays meaningful. Show dimension averages only when count ≥ 3.
The rate dialog (`rate_itinerary_dialog.dart`) shows Overall + the review note first, then reveals the optional dimensions once Overall is rated. Crowdedness renders person glyphs instead of stars. Adding a dimension = new nullable `*_stars` column (model + migration + schemas + router mapping) plus a `DimensionKey` enum value (auto-wires the viewer/aggregate screens).

### Annotations
Two systems — same four types (advice/caution/avoid/info):
- **Stop-level** (`annotations` table, FK: `stop_id`) — per-stop notes
- **Itinerary-level** (`itinerary_annotations` table, FK: `itinerary_id`) — trip-wide notes
Both require `If-Match` on mutations.

## UX Conventions

### Segment orphan warning
When inserting a new track between two adjacent tracks that have a segment connecting them, show a confirmation dialog. The segment becomes invisible once the tracks are no longer adjacent. If confirmed, delete the segment(s) before navigating to the stop form.

## What NOT To Do

- Do NOT add `type`, `position`, or `parallel_position` columns to `stops`
- Do NOT send or return `position` / `parallel_position` in any API payload
- Do NOT skip `If-Match` on any mutation endpoint
- Do NOT scan a cover for an itinerary whose row is not inserted yet without `itinerary_pending=True` and an `attach_itinerary` after the flush — the audit row's `target_itinerary_id` is a real FK, and a reject commits it on the spot
- Do NOT use locale-aware collation on `rank` columns — must be `COLLATE "C"`
- Do NOT put a reorder or move control back on a stop card, or save a change to a trip's structure outside arrange mode — three mechanisms (a reorder pill, a move pill, a reorder-tracks sheet) each saving on its own is what confused users and the owner; arrange mode saves one `layout`, all or nothing
- Do NOT measure a stop for Order by distance through `mapPointOf` or a link's text, or show its straight-line length as a distance or a saving — only a stop's own stored `lat`/`lng` counts (a link's coordinates are Google's content), and a straight line cannot say what the traveller gains on the road; and do NOT work it out before the button is tapped or against a time limit
- Do NOT end a drag on `onDragEnd` — Flutter skips it once the dragged widget is rebuilt away, and a row's hover tint (a `Container` gaining a box) did exactly that: arrange mode stayed stuck mid-drag, its stop highlighted and every target open. End drags through `onDragCompleted` + `onDraggableCanceled`, and never let a highlight add or remove a widget above a draggable
- Do NOT let lifting a stop or track change the arrange view's layout — targets open only once the drag has travelled past the slop (`_dragTravelled`), and the faded copy keeps the chip's size; opened at the lift, they pushed the rows down under a finger held still, and the next tremble dropped the stop wherever that landed
- Do NOT make a tap on a stop place the picked one — with a stop picked, a tap on another stop picks that one instead: people read a second tap as "move this one instead", and placing before it either changed nothing and seemed only to unselect, or moved a stop they had stopped thinking about. A tap places only on a gap or a track; only a drag drops a stop in front of another
- Do NOT delete a track in a session where its stops just moved without expiring its `stops` collection first — `Track.stops` cascades delete-orphan, so a collection loaded before the move deletes the moved stops with it (`_apply_layout`)
- Do NOT accept a trip currency outside `constants/currencies.py`, or change that list without the app's `assets/data/currencies.json` — `refuse_unknown_currency` on all four trip writes, and `test_currency.py` holds the two lists equal; a value the trip already has passes unchanged
- Do NOT compute rating averages in Python — use SQL `AVG()`
- Do NOT write `rating_count` / `rating_avg` directly — `recalculate_rating` preserves the ETag; a raw write 412s the owner every time someone rates
- Do NOT call `refresh()`, invalidate the detail, or otherwise GET the trip after a trip save — the save's answer is the whole trip; adopt it through `_save`. The reload was a second request every form waited on, and its loading state rebuilt the whole trip view behind the full-screen loader
- Do NOT write a trip save that skips `_save` — it is what adopts the answer, counts the write for `writesSettled()`, and keeps the Itineraries tab's row in step; `_listsChanged()` placed by hand is how segment saves left stale totals
- Do NOT add a trip edit route without the full-trip answer — depend on `wants_itinerary` and return `_trip_edit_answer` after the last commit; `test_trip_edit_answers.py` fails until the route has a case
- Do NOT change a trip edit's answer when `?return=itinerary` is absent — that answer is what installed builds parse, byte for byte
- Do NOT add a field to `_ItinerarySummaryFields` — it lands in the middle of the feed's and the detail's JSON; declare it last in `ItinerarySummary`, `ItineraryFeedItem` and `ItineraryDetail`
- Do NOT show a trip's length from `totalDurationMin` — `TripLength.of`, which prefers the author's minimum; a second path would show two lengths for one trip
- Do NOT render a transport leg's thoughts as markdown — the leg form is a plain field, so a typed `#` or `*` must stay a character
- Do NOT hide a leg's thoughts in the editable transit card — what readers see must not vanish from under the person editing it; there they show as written, and a tap opens the leg (`LegThoughts(expandOnTextTap: false)`)
- Do NOT compare an `If-Match` as a string — `_concurrency_token` compares instants; Dart and Python spell the same `updated_at` differently one time in a thousand
