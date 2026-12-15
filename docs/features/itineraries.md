# Itineraries

**Status:** shipped
**Tables:** `itineraries`
**Config:** none (see [feed-and-search.md](feed-and-search.md) for `FEED_TOP_MIN_RATINGS`)

## Purpose

The itinerary is the unit of content: a titled trip with a cover image, a
currency, denormalised cost/duration totals, a visibility level, and an optional
"best time to visit" recommendation. Everything else — tracks, stops, segments,
annotations, ratings, saves, editors — hangs off it.

## Rules

- **The owner is `itineraries.user_id`**, FK CASCADE. Deleting an account deletes
  their itineraries outright.
- **`updated_at` IS the concurrency ETag.** Every content mutation bumps it via
  `_touch_itinerary`; anything that writes an itinerary from outside the owner's
  own request must go through `admin_service.set_preserving_etag` instead, or it
  412s the author's open editor over a change they cannot see. See
  [etag-concurrency.md](etag-concurrency.md).
- **Two soft-state columns, different meanings:** `deleted_at` hides the row from
  *everyone* including the owner; `hidden_at` hides it from everyone *except* the
  owner. Both are set only by the admin paths.
- **Denormalised totals.** `total_duration_min`, `total_cost`, `rating_avg`,
  `rating_count` and the response-only `stops_count` are maintained alongside
  their sources. `rating_avg`/`rating_count` are recomputed by SQL `AVG()` in
  `recalculate_rating()` — never in Python. `stops_count` is not a column at all
  but a Python property on the ORM model (`models/itinerary.py:195`); the three
  list endpoints eager-load `tracks → stops` specifically to keep it free of an
  N+1 (`itineraries.py:710,756,789`).
- **`currency` is a code from the ISO 4217 list** (since 2026-11-09), default
  `EUR`. The list is `constants/currencies.py`: exactly the app's picker
  (`social_flutter/assets/data/currencies.json`, its `"type": "currency"`
  entries — no metals, bond or accounting units, `XTS` or `XXX`), held equal by
  `test_currency.py`. The four trip writes call `validators/currency.py`
  `refuse_unknown_currency` before their text scan → **422
  `currency_not_supported`**. **A value the trip already has is never
  refused**, as the link rule refuses only a changed text: the form sends the
  currency on every save, so a trip priced before the rule, or in a currency
  later withdrawn from the list, stays editable. Until then any three characters
  were stored — text no moderation read, shown on every card. The app's picker
  never offered anything else, so only a direct API call could have stored one.
- **`visibility` is owner-only to change.** `require_edit_access` admits editors,
  but `update_itinerary`'s body rejects the *presence* of the key for a non-owner
  — so `visibility: null` 403s exactly as a real value does. The cover image is
  owner-only for the same reason. See
  [collaborative-editing.md](collaborative-editing.md).
- **Creating requires a verified email** (`require_verified_email`), which today
  means having signed in with Google. Reading and editing do not.
- **The itinerary form saves in one request** (since 2026-10-21): its fields and
  its cover change travel together, so one guard checks them together. The
  Edit itinerary form uses `PATCH /itineraries/{id}/form` for every save,
  editors included; the New itinerary form uses `POST /itineraries/form` when a
  cover was picked and `POST /itineraries/` otherwise. Until then the form sent
  the cover first (`POST`/`DELETE /itineraries/{id}/image`) and the fields after
  it with an `If-Match` read before the cover write moved `updated_at` — a 412 on
  every save that set a first cover, removed one, or got a flagging or failed
  scan, with the cover saved and the fields not (production logs, 2026-10-20).
  See [decisions.md](../decisions.md).
- **On the edit form route, nothing touches the row until both checks pass.**
  After the guard and the field validation, the text is scanned, then the cover
  is processed, scanned and stored, and only then are the verdicts, the cover URL
  and the fields applied, followed by `sync_translations` and one commit. Either
  refusal commits the session for its own audit row, which is why the itinerary
  must still be clean at that point. A removed cover's object is deleted after
  the commit, best-effort, so a failed save never takes the visible cover down.
- **The cover parts are the owner's.** An `image` or `remove_cover` from an
  editor is a 403 `itinerary_not_owner` for the whole request, with nothing
  saved; `visibility` keeps the PATCH's rule; an image needs a verified email,
  as `POST /image` does.
- **A create with a cover is all or nothing.** The id is assigned before the
  cover is stored under `itineraries/{id}.jpg`; text and image are both checked
  before the row is written, so a refused text or cover creates nothing, and a
  commit that fails after the object was stored deletes it best-effort. The
  image's audit row is linked to the new trip after the flush
  (`moderation_service.attach_itinerary`) — see
  [image-moderation.md](image-moderation.md).
- **A trip edit answers with the whole trip when asked** (since 2026-10-21).
  With `?return=itinerary`, every `EDIT_GUARDED` route — all 18 writes to the
  trip and what hangs off it (the header PATCH, the form PATCH, stops, reorder,
  both annotation systems, segments, legs) — answers with
  `ItineraryEditResponse = {itinerary, created_id}`. `itinerary` is exactly the
  body `GET /itineraries/{id}` would give the same caller right after the save:
  read back after the route's last commit and built by the GET's own helper
  (`_viewer_detail`, which also sets the caller's `can_edit`), with the new
  concurrency `ETag` in the header. `created_id` is what a create made — the
  stop form attaches its queued notes to it — and null for updates and deletes.
  Creates keep 201, updates answer 200, deletes answer 200 instead of 204.
  Without the parameter every route answers exactly as before — status, schema,
  key order, ETag header — so builds already installed keep working; any other
  value is FastAPI's 422. `test_trip_edit_answers.py` checks every route, as the
  owner and as an editor, against a GET made right after it, and fails on a new
  trip edit until it has a case.
- **A create answers with the trip it made when asked** (since 2026-10-22).
  `POST /itineraries/` and `POST /itineraries/form` take the same
  `?return=itinerary` and answer `ItineraryEditResponse` with 201, the
  concurrency `ETag`, and `created_id` = the new trip's id, so the trip's
  screen opens on the answer with no GET. Asked nothing, both answer
  `ItinerarySummary` as before.
- **`itinerary` is null only when the save took the caller's view away** — an
  editor's text hidden on the spot by moderation (a minors verdict), which a GET
  answers with 403 too. The owner's view of their hidden trip is an answer like
  any other, `hidden: true` included.
- **The app never downloads the trip again after a save** — the project-wide
  rule since 2026-10-22, that a write answers with what the screen shows next
  ([constraints.md](../constraints.md#frontend)). Every save sends
  `?return=itinerary` and `ItineraryDetailNotifier` adopts the trip it answers
  with; the trip's row in the Itineraries tab is replaced from the same answer,
  and a create's answer is what the new trip's screen opens on. Until
  2026-10-21 each stop, note and rating save was followed by a
  forced `GET /itineraries/{id}` that the form waited on, and its reload state
  put the whole trip view behind the full-screen loader; the production log of
  2026-10-20 showed it after every save. **Deploy the backend first**: the app
  asks for the trip and does not fall back to the old answers. See
  [decisions.md](../decisions.md).
- **JSON key order is the API contract.** `ItineraryDetail` declares `hidden`,
  the recommended-period fields and `can_edit` *inline and last* rather than by
  inheriting a mixin, because base-class fields serialize first and a mixin would
  reorder the whole response. The same reason keeps `can_edit` off
  `ItinerarySummary`. Since 2026-11-09 the thirteen summary fields live in a
  private base, `_ItinerarySummaryFields`, which `ItinerarySummary`,
  `ItineraryFeedItem` and `ItineraryDetail` each extend: a field every trip
  answer gains is declared last in each of the three — `recommended_duration_min`
  is the first. Added to a shared summary class, it would have landed in the
  middle of the feed's and the detail's bodies.
- **Lock state is deliberately absent from `ItineraryDetail`** — it changes on
  every heartbeat while this response's ETag does not, so it has its own endpoint.

## Data model

`itineraries` — see
[reference/data-model.md](../reference/data-model.md#itineraries) for the full
column list. Field limits enforced in `schemas/itinerary.py`:

| Field | Limit |
|---|---|
| `title` | 1–200 chars, required |
| `description` | ≤ 10,000 (`_MAX_DESCRIPTION`; 4,000 until 2026-11-09) |
| `currency` | a code from `constants/currencies.py` (unchanged stored values pass) |
| `recommended_period_note` | ≤ 4,000 (`_MAX_PERIOD_NOTE`; 200 until 2026-11-09) |
| recommended period windows | ≤ 6 (`_MAX_PERIOD_WINDOWS`) |
| `recommended_duration_min` | 1 … 527,039 or null (`_MAX_RECOMMENDED_DURATION_MIN`: 365 d 23 h 59 min, the top of the minutes wheel builds before 2026-12-07 still show; the app now picks whole hours); null clears it |

Characters are Unicode code points, as Pydantic counts them. A long text is
moderated in pieces ([text-moderation.md](text-moderation.md)). The app holds
the same caps in `lib/core/text/text_limits.dart` (`TextLimits`), and
`test_text_limits.py` fails when the two disagree — see
[constraints.md](../constraints.md).

## API surface

| Method | Path | Auth | Request | Response | Errors |
|---|---|---|---|---|---|
| POST | `/itineraries/` | verified email | `ItineraryCreate` | `ItinerarySummary` 201; with `?return=itinerary`, `ItineraryEditResponse` 201 + `ETag` | 422 `text_moderation_rejected` |
| POST | `/itineraries/form` | verified email | multipart: `fields` (`ItineraryCreate` as JSON) + `image` (required) | `ItinerarySummary` 201; with `?return=itinerary`, `ItineraryEditResponse` 201 + `ETag` | 422 (shape), 400 (unprocessable image), 422 `text_moderation_rejected` / `image_moderation_rejected` |
| GET | `/itineraries/me` | user | — | `list[ItinerarySummary]` | — |
| GET | `/itineraries/{id}` | user | — | `ItineraryDetail` + `ETag` | 404, 403 `itinerary_access_denied` |
| PATCH | `/itineraries/{id}` | `require_edit_access` | `ItineraryUpdate` | `ItinerarySummary`; with `?return=itinerary`, `ItineraryEditResponse` + `ETag` | 403 `itinerary_not_owner` (incl. `visibility` from an editor), 428/412, 409 |
| PATCH | `/itineraries/{id}/form` | `require_edit_access` | multipart: `fields` (`ItineraryUpdate` as JSON), `image?`, `remove_cover?` | `ItinerarySummary` + `ETag`; with `?return=itinerary`, `ItineraryEditResponse` + `ETag` | as PATCH, plus 403 `itinerary_not_owner` for a cover part from an editor, 403 `email_unverified` for an image, 422 (shape; both cover parts together), 400, 422 `image_moderation_rejected` |
| DELETE | `/itineraries/{id}` | **owner only** | — | 204 | 403, 428/412 |

`ItineraryCreate` = `{title, description?, currency='EUR', visibility='only_me',
recommended_duration_min?}` plus the recommended-period fields.
`ItineraryUpdate` is the same, all optional. `recommended_duration_min` is not
text: no moderation call, no translation, and an editor may set it.

**The form routes** are multipart because they carry a file. `fields` is one
text part holding the same JSON the JSON route takes, validated with the same
schema; a bad field answers FastAPI's own 422 body, located under the part
(`loc: ["body", "fields", "title"]` where the JSON route says
`["body", "title"]`). `remove_cover=true` takes the cover off; sending it with
an `image` is a 422 at `["body", "remove_cover"]`. Both routes are sync `def` —
FastAPI parses the multipart body before calling them — and reach the async
image pipeline through `anyio.from_thread.run`; see
[image-pipeline.md](image-pipeline.md#sync-and-async-upload-endpoints). The
edit route's answer carries the new concurrency `ETag`. The JSON PATCH serves
the description editor, the recommended-period picker and the visibility
screen, which never send an image.

**The full-trip answer.** Any trip edit — the 18 `EDIT_GUARDED` routes listed in
[collaborative-editing.md](collaborative-editing.md#test_edit_guard_coveragepy--the-structural-proof),
these two among them — and both creates take `?return=itinerary` and then
answer `ItineraryEditResponse` = `{itinerary: ItineraryDetail | null,
created_id: UUID | null}`, in that order. A query parameter rather than a
header, so CORS needs nothing new; it is one dependency, `wants_itinerary`,
built by the one opt-in factory every `?return=` answer shares
(`return_requested`, `app/dependencies.py`), and `test_trip_edit_answers.py`
requires it on every `EDIT_GUARDED` route and both creates.

`ItinerarySummary` = `{id, user_id, title, cover_image_url,
total_duration_min, total_cost, currency, visibility, created_at, updated_at,
rating_avg, rating_count, stops_count, recommended_duration_min}`.

`ItineraryDetail` = the first thirteen **plus, in this order** `description`,
`tracks`, `segments`, `annotations`, `hidden`, `recommended_periods`,
`recommended_weekdays`, `recommended_period_note`, `can_edit`, `source_lang`,
`recommended_duration_min`.

`ItineraryFeedItem` = the first thirteen + `owner: RaterInfo`, `source_lang`,
`title_translation`, `recommended_duration_min`.

**The recommended time to spend** (`recommended_duration_min`, since
2026-11-09) is the author's minimum: one value in minutes, set in days and
hours (with a minutes wheel too until 2026-12-07; the server takes any minute
count in range, so a save from such a build still passes). Every trip answer
carries it, last, because it is the
trip's length wherever one shows; null means not set, and the app shows
`total_duration_min` — the sum of every stop, parallel alternatives included,
and the transport — as before. Regression test: `test_recommended_duration.py`
(the four writes, the bounds, an editor, no provider call, the key last in
every answer).

`GET /users/{user_id}/itineraries` lists another user's itineraries and is
registered from the same router under the `/users` prefix.

## Flutter surface

- **Screens** — `ItineraryListScreen` (`/itineraries`, shell branch 3),
  `ItineraryDetailScreen` (`/itineraries/:id`), `ItineraryFormScreen`
  (`/itineraries/new` and `/itineraries/:id/edit`), `RecommendedPeriodScreen`
  (pushed imperatively from the form and the detail screen, not routed).
- **Providers** (`features/itineraries/providers/itinerary_providers.dart`):
  | Provider | Type | Holds |
  |---|---|---|
  | `myItinerariesProvider` | `AsyncNotifierProvider` | the owner's list |
  | `sharedWithMeProvider` | `AsyncNotifierProvider` | trips shared with me ([collaborative-editing.md](collaborative-editing.md)) |
  | `tripSeedsProvider` | `Provider` | trips created here, until their screen first reads them |
  | `itineraryDetailProvider` | `AsyncNotifierProvider.family` | one detail, keyed by id |
  | `itineraryScopeProvider` | `NotifierProvider` | Mine / Shared segment selection |
  | `userItinerariesProvider` | `AsyncNotifierProvider.family` | another user's list |
- **Repository** — `itineraryRepositoryProvider` → `ItineraryRepository`
  (`features/itineraries/data/itinerary_repository.dart`), which also converts the
  guard's rejections into the typed exceptions `ItineraryStaleException`,
  `EditLockLostException`, `ItineraryLockedException`,
  `EditLockRequiredException`. `saveItineraryForm` and `createItineraryWithCover`
  send the form routes; the client no longer calls the `/image` pair. Its 15
  trip edits and both creates go through one helper, `_tripEdit`, which sends
  `?return=itinerary` and returns a `TripEditAnswer`
  (`domain/trip_edit_answer.dart`: the parsed trip, `createdId`). The leg
  routes have no client.
- **Saves adopt the answer, never reload** — all 15 write methods of
  `ItineraryDetailNotifier` are one call to `_save` (or `_saveTrip`, for the
  three that hand something back): it runs the request through `_write`, hands
  the answer to `_adopt`, which sets the answered trip as the state, and to
  `_syncListRows`. No `GET` follows a save, the trip view is not rebuilt, and the
  next save's `If-Match` comes from the answered `updated_at`. `addStop` returns
  the stop the answer's `createdId` names, found in the answered trip. With no trip in the answer (the caller lost view
  access), `_adopt` makes the one GET whose 403 puts the screen in its no-access
  state, and the methods that return a value rethrow that refusal. That GET
  goes through `ReloadKeepsContent` like any reload: if it times out instead,
  the trip stays on screen and the save's caller gets the error. `refresh()` is
  left to pull-to-refresh and Retry.
- **A reload keeps the trip on screen** (since 2026-10-25). `refresh()` runs
  through `ReloadKeepsContent.reloadKeepingContent`
  (`core/providers/reload_keeps_content.dart`): during a pull the trip stays
  mounted — scroll position and every opened "view more" with it — and the
  pull's spinner is the only sign; the answer replaces it in place. A refusal
  (403, 404) shows the no-access or not-available view; any other failure
  keeps the trip and the screen says why in a SnackBar (`reportReloads`). A
  save that lands while the reload is in flight wins over it. Until then the
  pull put the whole trip behind `NTripiRouteLoader` and a failed one replaced
  it with the error view. The Itineraries tab's pull and Retry, and the other
  user's trips on a profile, reload the same way. Regression tests:
  `test/widgets/trip_reload_keeps_content_test.dart`,
  `test/widgets/list_tabs_reload_test.dart`,
  `test/providers/reload_keeps_content_test.dart`.
- **A pull clears the covers first, best-effort** — a cover keeps its storage
  key when replaced (no `?v=`), so the trip page and the Itineraries tab drop
  the cached copies before reloading, through `ImageCacheEviction`
  (`core/cache/image_cache.dart`, `imageCacheEvictionProvider`). An image
  cache that cannot be cleared leaves a stale cover; it never stops the reload
  and never escapes into the pull. Until 2026-10-25 each screen called
  `CachedNetworkImage.evictFromCache` itself, and a throw there skipped the
  reload and surfaced from the RefreshIndicator.
- **The Itineraries tab follows the answer** — `_syncListRows` replaces the
  trip's row in `myItinerariesProvider` and `sharedWithMeProvider` with
  `Itinerary.summary` (the answered trip without tracks, segments and
  annotations; a Shared row keeps its owner), wherever the list is loaded. No
  list is downloaded after a save; until 2026-10-22 stop and header saves
  re-downloaded both lists and segment saves left the totals stale. An answer
  with no trip takes the row out of Shared with me. Both lists are ordered by
  `created_at`, so a replaced row keeps its place.
- **The offline copy stays current** — the reload after a save also refreshed
  the HTTP cache's entry for `GET /itineraries/{id}`, which is what a trip shows
  when the app starts offline. `_tripEdit` writes the answered trip there
  instead (`cacheAsGet`, `core/api/api_client.dart`), under the signed-in
  account's key and with no validator, so the next online open downloads it
  once. Web keeps no disk cache. Regression test:
  `test/repositories/trip_edit_offline_copy_test.dart`.
- **The form's save** — the edit branch calls
  `ItineraryDetailNotifier.saveForm(data, coverBytes:, removeCover:)`, which runs
  through `_write` (the only reader of the claim token) and adopts the answered
  trip, cover URL and `updatedAt` (so the ETag) included. After a cover change
  the form clears the cached image under both the URL from before the save and
  the one after, through the same best-effort `ImageCacheEviction`: a cache
  that cannot be cleared no longer turns the saved form into a reported
  failure. The create branch calls
  `MyItinerariesNotifier.addItinerary(data, coverBytes:)`, which picks the
  multipart route when a cover was picked, inserts the new row, puts the
  answered trip in `tripSeedsProvider` and returns its id.
  `ItineraryDetailNotifier.build()` takes a seed before falling back to the GET,
  so the new trip's screen opens at once and with no request; a seed is taken
  once, and every later build downloads. `tripSeedsProvider` is in
  `_userScopedProviders`. A refusal of any kind — 412, a lost
  claim, a 422 on the text or the image — leaves the form open with every field
  and the picked image intact; on create that now includes a refused cover,
  which used to create the trip without it.
- **The owner's photo and name open the owner's profile** (since 2026-12-14) —
  the trip page's owner row (`_OwnerRow`, drawn with `AvatarInitials` since)
  is one tap target beside the ratings, through `openProfile`; on your own
  trip it opens your Profile tab
  ([accounts-and-profiles.md](accounts-and-profiles.md#flutter-surface)).
- **A tap on the cover opens it full screen** (since 2026-11-07) — `_CoverHero`
  hands a tap on the cover to `showFullscreenImage`
  (`shared/widgets/fullscreen_image_viewer.dart`), the viewer a profile's cover
  and photo open in: pinch or double-tap to zoom, ✕ to close, grown out of the
  tap point. The hero cuts the cover to fit its banner, so this is where
  the whole picture is seen. Anyone who can open the trip, in read and edit
  mode; deaf to it while arranging (`_InertWhileArranging`). The viewer is a
  pageless route on the root navigator — no URL, nothing to classify in
  `landing_routes_test.dart` — and asks for the same
  `CachedNetworkImageProvider` key as the hero, so it opens from the copy
  already in memory, offline too. For a screen reader the cover is a button
  named `coverImageLabel` ("Cover image") whose tap opens the viewer from the
  centre. Only a cover that shows answers: the placeholder — no cover, or one
  that failed to load, both labelled "No cover image" — keeps its own tap, the
  owner's add-cover hint and nothing for anyone else. The owner's and an
  editor's long press still opens the details form; the gesture arena gives a
  press to one or the other. Regression test:
  `test/widgets/itinerary_detail_cover_tap_test.dart`.
- **The route in Google Maps** (since 2026-10-29) — the directions arrow in the
  stops header (`_RoutePillButton`; read mode only, shown once the route has
  two points) opens the trip in Google Maps, the one maps app with multi-stop
  links. The route takes one point per track, the alternative on screen
  (`tripRoute`, `domain/trip_route.dart`): a Google place by its place ID
  (`*_place_id`, with its search text as the required fallback), a coordinate
  stop by its coordinates, a full link by what its own text carries; a short
  link or a place Google lost is skipped. It asks every time where to start (`showRouteStartSheet`,
  `widgets/route_start_sheet.dart`, which returns a `RouteStart` and launches
  nothing; its answers scroll, so the largest text sizes cannot push the second
  one off a small phone): `myLocation` sends no `origin`, so Google starts at
  the device location — the one case where it offers Start, turn-by-turn — and
  the link carries at most 10 stops; `firstStop` sends the first point as
  `origin`, which Google shows as a route preview of the trip alone, at most 11
  stops. Google's nine waypoints exclude origin and destination, which is the
  difference (`MapsLauncherService.maxRouteStops`). Over the cap the link keeps
  the first stops and the last, and a SnackBar names the cap (`routeTruncated`).
  The app never reads the location — Google Maps does. No backend. Until
  2026-10-29 every route started at the device location. Regression tests:
  `test/services/maps_launcher_service_test.dart`,
  `test/widgets/itinerary_route_start_test.dart`,
  `test/widgets/route_start_sheet_test.dart`.
- **The Map view is the same route on Google's map** (since 2026-10-31,
  `_TripRouteMap`) — the Maps Embed API's directions through the `tripRoute`
  points (≤ 22: origin, 20 waypoints, destination), Google choosing the travel
  mode; one point shows that place, none an empty state; a note counts the
  stops it could not place. Display only — the map takes no gesture, no zoom
  and no pan, by the owner's choice (2026-12-07) — but a tap on it opens the
  trip in Google Maps, in read and edit mode: the route sheet, as the arrow
  does, or, for a map of one place (which has no arrow), that place
  (`MapsLauncherService.openPoint`: by its place ID, else its coordinates). A
  screen reader hears one button, named as the arrow or "Opens in Google Maps".
  Until 2026-12-07 the tap never reached its handler: `GoogleMapEmbed` ignored
  pointers, so the `GestureDetector` around it was never hit (decisions.md).
  Regression tests: `test/widgets/trip_route_map_test.dart`,
  `test/widgets/google_map_embed_test.dart`. The
  List/Map toggle is hidden while the server has no embed key. The OSM
  `flutter_map` that drew every stop with coordinates, alternatives included,
  is gone from this screen. See [places-and-maps.md](places-and-maps.md).
- **Long texts fold** (since 2026-11-09) — on the trip page the description
  folds to three lines and the best-time note ("Why this time?") to two, each
  with "view more" opening it in place (`FoldedMarkdown`,
  `widgets/markdown_notes_editor.dart`, through `ExpandableText`). The folded
  lines are the text's words without the markup
  (`shared/utils/markdown_plain_text.dart`: an image is its description, a
  link its label, a list item keeps its bullet); unfolded, it is formatted by
  `InertMarkdownBody`. A text short enough to need no fold shows formatted at
  once. Stop-card notes (two lines) and review notes (one) fold the same way —
  until then a short note showed its `**` and `#` as typed, because only
  "view more" formatted it. In edit mode the description and note rows show a
  plain preview (three and two lines, ellipsised), and the form's Best time
  row a single line. Regression tests: `test/widgets/trip_long_texts_test.dart`,
  `test/widgets/expandable_text_test.dart`,
  `test/shared/utils/markdown_plain_text_test.dart`.
- **A one-line fold has no link** (since 2026-12-04) — the trip's notes
  ([annotations.md](annotations.md)) and review notes
  ([ratings.md](ratings.md)) fold to one line, which ends in "…" alone; "view
  more" / "view less" belong to folds of two lines or more (`ExpandableText`
  with `maxLines: 1`, which asserts `expandOnTextTap`). A tap on the line opens
  it, and a tap on it or anywhere else on its page folds it. A tap is a
  pointer that lifts within the touch slop of where it went down: `TapRegion`
  hears the pointer go down and `GestureBinding.instance.pointerRouter`
  follows it, so a scroll or a drag that starts elsewhere leaves the text open,
  and so do a tap in a sheet or dialog above the page, a route or tab out of
  sight (`TickerMode`), **See translation** (`KeepFoldsOpen`) and the
  selection's toolbar and handles. An open text drawn by an `expandedBuilder`
  (a review's selectable `InertMarkdownBody`) keeps its own taps for the
  selection and folds only on a tap elsewhere. A text that fits takes no tap;
  a foldable one is its own semantics node, with `expanded`. Until then a
  trip-wide note longer than the screen could not be read in full outside edit
  mode, and a review note ended in "… view more" on a line of its own.
- **Folding brings the text back into view** (since 2026-12-04) — after any
  fold ("view less", a tap on the text, a tap elsewhere), when the text's top
  has scrolled above the top of its vertical scroll view, the view scrolls up
  to it (180 ms). It never scrolls down, and the visible top is below the status
  bar, which the trip page draws under. Until then "view less" at the end of a
  long description left the reader deep in the stops.
- **The cover grows with its title** (since 2026-12-04) — `_CoverHero` is at
  least 240 px below the status bar (`_coverHeight`), and taller when the title
  needs it: the buttons stay at the top, the badge and the title at the foot,
  and the picture and its shading fill the height between. Until then a long
  title — at large text, or in German — climbed into the buttons and off the
  top of a fixed banner. The shading stretches with the cover, so past about
  six lines the top lines sit on its clear middle ([backlog](../backlog.md)).
  Regression test: `trip_long_texts_test.dart`.
- **The note is written like the description** (since 2026-11-09) —
  `RecommendedPeriodScreen` puts `MarkdownNotesEditor` (bold, italic,
  headings, lists, Preview) under "Why this time?", with the hint
  `periodWhyHint`. Done follows the text rules: no new link, at most 4,000
  characters, counted from 3,600 ([constraints.md](../constraints.md)).
- **Exact days fill in the other end** (since 2026-12-07) — a tap on a window
  in `RecommendedPeriodScreen` opens the Exact days sheet (`_ExactDaysSheet`):
  Starts on and Ends on, each "Whole month" until a day is picked. Once one end
  has a day and the other has not been touched in the sheet, the other shows
  the day "Whole month" already meant there: the end the last day of its month
  (`PeriodWindow.lastDay`, February 29 — a window has no year), the start the
  1st (`firstDay`). Shown, never saved: Done saves only what was picked, since
  a null day already means that day, so a filled-in end goes back to Whole
  month the moment the end it follows does, and Done with nothing picked
  changes nothing. An end picked by hand, Whole month included, is never
  changed. The one-month check (start ≤ end) reads the days shown. Labels never
  mix the two forms (`PeriodWindow.label`): a window with any exact day reads
  with a day at both ends — "Jun 15 – Aug 31", "Jun 1 – Aug 10" — on the
  window row, the form's Best time row and the trip page, windows saved
  earlier included; whole months still read "June", "September – March".
  Until then a start day sat beside a Whole month end, and the window read
  "Jun 15 – Aug". Regression tests: `test/models/recommended_period_test.dart`,
  `test/widgets/recommended_period_screen_test.dart` (`exact days`).
- **Opening and closing a trip is one tap** (since 2026-12-07) — the trip page
  plays `Sfx.openItinerary` after its first load and `Sfx.closeItinerary` on
  the way out, and each cue's haptic is one tap as its sound starts: heavy for
  open, whose sound peaks low and dull, medium for close, whose peak is bright
  (`Haptic.open` / `Haptic.fold` in `core/services/haptics_service.dart`,
  derived by `scripts/analyze_sfx.py` as each sound's strongest accent). The
  two sounds were cut the same day, to 471 and 334 ms; until then the cues
  were 17 and 9 taps over two seconds and one. They are ordinary
  `HapticFeedback` taps, so the phone's own haptics setting stops them as well
  as the app's Haptics switch. Regression test:
  `test/services/haptics_service_test.dart`, whose guard fails when any cue
  outlasts its sound.
- **The duration wheels tick** (on Android too since 2026-12-07) — every row a
  wheel passes fires `Haptic.selection`, one tick per row, as an iPhone's
  timer does: a stop's Time to spend, a leg's Duration and the trip's
  recommended time, all one widget (`_DurationWheel` in
  `shared/widgets/duration_picker_sheet.dart`). CupertinoPicker ticks on iOS
  only, and the wheel had copied that rule; on Android `selectionClick` plays
  `CLOCK_TICK`, the light tick of Android's own clock picker, meant to repeat
  value after value. On the web it is the browser's 10 ms vibrate where
  there is one (Android Chrome). `ListWheelScrollView` reports a new row once
  per scroll update, so a fling fast enough to pass two rows in one frame
  ticks once for both.
  The app's Haptics switch and the phone's own haptics setting both stop it.
  Regression test: `test/widgets/duration_picker_sheet_test.dart` (`the tick`,
  on Android and iOS, at 60 Hz).
- **A trip's length is `TripLength.of`** (since 2026-11-09,
  `domain/trip_length.dart`) — the author's recommended minimum when set,
  marked as one (`tripLengthAtLeastShort`: "3d+", "3j+", "3ي فأكثر", "3天以上"),
  otherwise the computed `total_duration_min`, unmarked. The trip page's length
  chip, a trip card, the share caption and the Itineraries tab's total
  (`TripLength.ofAll`: each trip its own way, a minimum as soon as one is) all
  read it; `Itinerary.formattedDuration` is gone, so there is no second path.
- **Setting it** — a row under Best time, in the form's Basics card
  (`formLabelRecommendedTime`) and on the trip page in edit mode
  (`_RecommendedTimeEditRow`, labelled `recommendedTimeLabel` with
  `recommendedTimeHelp`), both opening the shared duration sheet without its
  minutes wheel (since 2026-12-07): days and hours, since a minimum for a whole
  trip in minutes is false precision (`showDurationPickerSheet` with `minutes`
  left out, which answers `minutes: 0`; `durationPartsOf` / `minutesOrNull`).
  Every wheel at zero clears it. A minimum saved with minutes shows as saved,
  and its sheet opens on its whole days and hours, so Done saves what the
  wheels show. Each row reads "At least 3 days"
  (`recommendedTimeAtLeast` + `formatDurationLong`, each unit in its own
  plural form); unset, the form says "Not set" and the trip page offers
  `addRecommendedTime`. The trip page claims the edit lock first, like Best
  time, saves through `updateHeader` and downloads nothing after; Done on the
  saved value writes nothing. The form always sends the key, null to clear.
  Readers get no row: the chip is how they see it. Regression tests:
  `test/models/trip_length_test.dart`,
  `test/widgets/itinerary_edit_form_access_test.dart`,
  `test/widgets/itinerary_list_filter_test.dart`,
  `test/services/share_service_test.dart`.
- **Model** — `Itinerary` (`features/itineraries/domain/itinerary.dart`), manual
  `fromJson`/`toJson`. `_parseTracks()` is where stop roles are derived.

## Known gaps / TODOs

- **A currency stored before 2026-11-09 outside the list stays until someone
  changes it.** No clean-up was run: the picker never offered such a value, so
  only a direct API call could have stored one, and there is no right currency
  to replace it with. `SELECT id, currency FROM itineraries WHERE currency NOT
  IN (…)` with the codes of `constants/currencies.py` finds any.
- `ItineraryFormScreen` in edit mode opens on `mayEdit` and hides each owner-only
  control individually rather than gating the whole screen — a deliberate reversal
  of `1d3cf4a` on the same day (see [decisions.md](../decisions.md)).
- No test file covers itinerary CRUD directly; `test_feed_smoke.py` and
  `test_fractional_indexing_smoke.py` exercise it incidentally. The form routes
  have their own, `test_itinerary_form.py`.
- **The cover object is written before the commit, under its stable key.** On
  the edit form route a commit that fails after `process_and_store` leaves the
  new image at `itineraries/{id}.jpg` — visible at the old URL, or reachable
  with no row pointing at it for a first cover. Unguessable per-upload keys
  ([backlog.md](../backlog.md), share teaser step 2) would let the old object be
  deleted only after the commit.
- **The lists' offline copies lag a save.** `_syncListRows` replaces a row in
  memory; the cached `GET /itineraries/me` and `/shared-with-me` bodies stay as
  last downloaded, so an app started offline shows the rows from then until the
  next online read. A row is partial, so there is no whole body to write back.
- **A failed delete after a removal is not retried.** The row is committed
  without the cover and the object stays reachable at its key; the failure is
  logged at ERROR and nothing comes back for it.
- **A recommended time saved with minutes keeps them until it is picked
  again.** Builds from 2026-11-09 to 2026-12-07 could set one, and the API
  still takes one. It shows as saved ("At least 2 days, 3 hours, 30 minutes",
  "2d 3h 30min+"); its sheet opens on the whole days and hours, so Done saves
  2 d 3 h — and one under an hour opens on zero, so Done clears it. Cancel
  keeps it.
- **Builds from before 2026-12-07 and the duration wheels.** They show a
  minutes wheel for the recommended time, and their wheels tick on an iPhone
  only.
- **Builds from before 2026-12-07 and exact days.** They label a window with
  one exact day by month at its other end ("Jun 15 – Aug"), and their Exact
  days sheet shows that end as Whole month. Nothing is stored differently, so
  both builds read the same window, and a save from either keeps it.
- **Builds from before the recommended time to spend** ignore
  `recommended_duration_min`: they show the computed length, and their form
  neither shows nor sends it — a save from one leaves it as it was.
- **Builds from before 2026-11-09 and the long texts.** Their note field has
  `maxLength: 200`: a longer note saved from a new build is cut to 200
  characters at the first keystroke in an old one, and the cut is what its
  Done saves. They draw the note as plain text, markup and all, show the whole
  description unfolded, and name a text over its cap with the server's raw
  list. Nothing on the server can tell them apart.
- **A refused cover can leave a text verdict behind.** The image reject path
  commits the session, text decision included, so a `review` verdict on text
  the same request then did not save sits in the moderator queue. A
  `hide_escalate` verdict is escalated against the author instead
  ([text-moderation.md](text-moderation.md)).

## Related

- [visibility-and-access.md](visibility-and-access.md) — who may see it
- [tracks-and-stops.md](tracks-and-stops.md) · [transit-segments.md](transit-segments.md) · [annotations.md](annotations.md) — child content
- [ratings.md](ratings.md) · [saved-itineraries.md](saved-itineraries.md)
- [collaborative-editing.md](collaborative-editing.md) — the write guard
- [etag-concurrency.md](etag-concurrency.md) — `updated_at` as the ETag
- [image-pipeline.md](image-pipeline.md) — the cover image
- [text-moderation.md](text-moderation.md) — title and description are scanned
- [feed-and-search.md](feed-and-search.md) · [sharing.md](sharing.md)
- [translations.md](translations.md) — title, description and period note carry `source_lang`; their translations cascade with the trip
- [reference/data-model.md](../reference/data-model.md)
- [places-and-maps.md](places-and-maps.md) — the trip's route on Google's map, and the route link's place IDs

## OPEN QUESTIONS

- **`Itinerary.stops_count`'s fallback branch may be unreachable.** The property
  (`models/itinerary.py:195`) reads
  `sum(len(t.stops) for t in self.tracks) if self.tracks else len(self.stops)`.
  Since a stop cannot exist without a track (`stops.track_id` is NOT NULL), the
  `len(self.stops)` branch can only fire when `tracks` is empty — in which case
  `stops` is empty too, and both return 0. Whether the fallback guards a case
  that no longer exists or one that is not obvious is not recorded.
- **A route link may lose stops in a mobile browser.** Google documents three
  waypoints, not nine, when a Maps URL opens in a mobile browser — a phone
  without the Google Maps app, where the https link falls back to the website.
  The link always sends up to nine; what Google does with the rest there has
  not been checked on a device.
