# Ratings

**Status:** shipped
**Tables:** `itinerary_ratings`
**Config:** none (see [feed-and-search.md](feed-and-search.md) for `FEED_TOP_MIN_RATINGS`)

## Purpose

Community ratings on an itinerary. One required overall score plus five optional
dimensions, one rating per user per trip, editable in place. Replaced an earlier
owner-declared `safety_rating` — the author scoring their own trip's safety was
not information anyone could use.

## Rules

- **One rating per user per itinerary**, UNIQUE `uq_itinerary_rating
  (itinerary_id, user_id)`. `POST /ratings` is an **upsert**.
- **`stars` (1–5) is required; all five dimensions are optional.** `NULL` means
  "not rated", not zero. Columns are `*_stars`; the API exposes them as
  `*_score` in `RatingWithUser`.
- **Every dimension is higher-is-better**, crowdedness included — 5 means
  pleasantly uncrowded, 1 means overcrowded — so a single `ratingColor` ramp
  keeps "green is good" true across all six.
- **Averages are computed in SQL, never in Python.** `recalculate_rating()`
  (`itinerary_access.py:167`) runs `func.count` + `func.avg` and writes
  `rating_avg` / `rating_count` back onto the itinerary. Call it after every
  insert, update, delete **and after any change to a rating's
  `moderation_status`**.
- **The aggregate write never moves `updated_at`.** `recalculate_rating` writes
  through `admin_service.set_preserving_etag`, because `updated_at` is the
  itinerary's `If-Match` ETag and a rater or a moderator is never the owner's
  editing session — before 2026-09-26 every rating 412'd the owner's open editor.
  The detail GET's cache validator carries a body hash beside that token (since
  2026-09-28), so a viewer with a cached detail still sees the new average on the
  next open. See [decisions.md](../decisions.md) and
  [etag-concurrency.md](etag-concurrency.md).
- **The aggregate locks the itinerary row before counting.** `recalculate_rating`
  starts with `db.refresh(itinerary, ["updated_at"], with_for_update=True)`. The
  rating upsert loads the itinerary unlocked and spends a moderation call first;
  without the lock an owner's save in between was rolled back when
  `set_preserving_etag` wrote the stale `updated_at` (a spurious 412 on their next
  save), and two concurrent first ratings both counted N+1.
- **A rating's answer carries the trip's aggregate** (since 2026-10-21).
  `POST /ratings` always appends `rating_avg` and `rating_count` after the
  rating's own keys (`RatingSubmitResponse`, a subclass of `RatingResponse`, so
  `GET /ratings/me`, which shares that class, is unchanged). `DELETE /ratings/me`
  answers 204, or — asked with `?return=aggregate` — 200 with
  `RatingAggregate {rating_avg, rating_count}`. Both values are read back after
  the commit from what `recalculate_rating` wrote, never computed in Python.
- **A rating updates the trip page without reloading it.**
  `MyRatingNotifier.submitRating` / `deleteRating` hand the answered aggregate
  to the loaded detail (`adoptRatingAggregate`; `updatedAt`, and so the ETag,
  stay put) — and to nothing when no trip is loaded, since building one would
  be a GET. Until 2026-10-21 each rating was followed by a forced reload of the
  whole trip.
- **Rating with the Ratings page loaded adopts the page from the answer**
  (since 2026-10-22). `ratingsPageProvider` is keep-alive, so once opened it
  holds the list, averages and histogram; `MyRatingNotifier.submitRating` /
  `deleteRating` then ask for the page (`?return=ratings_page`) and adopt it
  (`RatingsPageNotifier.adopt`), aggregate onto the trip included, with no
  `GET /ratings` after the write. A page never opened is not asked for —
  reading the provider would build it, which is a GET — and the aggregate path
  above is used. From 2026-09-28 the page was invalidated and re-downloaded;
  before that the list the rater was looking at stayed without their review.
  The answered page also becomes the cached `GET /ratings` (`cacheAsGet`), the
  copy it shows offline.
- **The page is built once, `_ratings_page`**, for the GET and both writes, so
  an answer and a GET can never describe the page differently. Asked for the
  page, `DELETE /ratings/me` first checks the caller may still see the trip
  (403 `itinerary_access_denied`, nothing deleted) — the page is the GET's,
  which refuses; asked nothing or for the aggregate, it deletes as before.
- **Hidden ratings are excluded from the public aggregate, including the
  author's own.** `recalculate_rating` passes `visible_rating_criteria(None)` —
  no viewer — because an aggregate is public and even its author's hidden rating
  must not move the number strangers see.
- **A rating carries its own `moderation_status`** (`itineraries.py:1756`). A
  stranger's abusive review must never take down the owner's trip, so the status
  lives on the rating, not the itinerary.
- **Editing a review cannot un-hide it.** The upsert sets the status through
  `apply_author_edit_status`: a rewritten note that passes still clears an
  automated flag, but a `hidden` / `rejected` review stays down until a moderator
  or an appeal lifts it ([text-moderation.md](text-moderation.md#escalate-only)).
- **Only the first rating notifies the owner.** `is_first_rating`
  (`itineraries.py:1768`) is set on the insert branch; editing an existing rating
  is silent.
- **Rating endpoints are `VIEWER_WRITE`** — no edit lock, no `If-Match`. They
  write a sibling table, never itinerary content, which is why
  `test_edit_guard_coverage.py:77` exempts them.
- `GET /ratings/me` and `DELETE /ratings/me` deliberately skip `_require_viewable`
  — your own rating is your own data.
- Show dimension averages only when the count is ≥ 3.

### What `GET /ratings` does, in order (`itineraries.py:1935`)

1. Applies `visible_rating_criteria(current_user.id)` — a moderated note is
   visible to its author and nobody else.
2. Computes the **distribution over the returned rows *before* the block
   filter**, so the histogram cannot disagree between two viewers. It skips the
   viewer's **own** hidden rating: step 1 keeps that row so its author can see
   and appeal it, but `recalculate_rating` excludes it, and the bars must sum to
   `rating_count` for the author too (before 2026-09-27 they came to one more).
3. Filters out blocked authors' rows **after** that.
4. Forces every other viewer's `moderation_status` to `"approved"` — `pending`
   and `flagged` are internal and never leak.
5. Blanks `display_name` when the rater's own `moderation_status` is hidden or
   rejected.

`RatingWithUser.id` is appended **last** in the field list so a reader can report
an individual review without the key order of the rest changing.

## Data model

`itinerary_ratings` — `user_id` is FK **SET NULL**, so a deleted account's rating
survives anonymised: the trip keeps its score and the reviewer disappears. That
is the GDPR trade-off, and `account_service.erase_account` (both deletion
routes) nulls the column explicitly as well as relying on the constraint. The
`note` and its translations stay too — Terms §9.2 and Privacy §10 say so since
3.3 / 2.6, where they had promised "score only"
([account-deletion.md](account-deletion.md)).

Seven CHECK constraints: `ck_rating_stars BETWEEN 1 AND 5`, one
`<dim> IS NULL OR BETWEEN 1 AND 5` per dimension, and
`ck_rating_moderation_status`.

Full columns:
[reference/data-model.md](../reference/data-model.md#itinerary_ratings).

Migration history: `07035928fd6c` created it · `a1b2c3d4e5f6` added the
sub-ratings · `c1d2e3f4a5b6` added `note` · `72e6d3947e49` added crowdedness ·
`e493ea56a71b` made `user_id` SET NULL · `d3db17c28b44` added
`moderation_status` · `b7c8d9e0f1a2` dropped `itineraries.safety_rating`.

**Adding a dimension** means: a nullable `*_stars` column (model + migration +
schemas + router mapping) plus a `DimensionKey` enum value, which auto-wires the
viewer and aggregate screens.

## API surface

| Method | Path | Auth | Request | Response | Errors |
|---|---|---|---|---|---|
| POST | `/itineraries/{id}/ratings` | verified email | `RatingSubmit` | `RatingSubmitResponse` 201; with `?return=ratings_page`, `RatingSubmitWithPageResponse` 201 | 404, 403 `itinerary_access_denied`, 422 `text_moderation_rejected` |
| GET | `/itineraries/{id}/ratings/me` | user | — | `RatingResponse` | 404 `rating_not_found` |
| DELETE | `/itineraries/{id}/ratings/me` | user | — | 204; with `?return=aggregate`, `RatingAggregate` 200; with `?return=ratings_page`, `RatingsPageResponse` 200 | 404 `rating_not_found`, 403 `itinerary_access_denied` (page asked for, trip no longer visible) |
| GET | `/itineraries/{id}/ratings` | user | — | `RatingsPageResponse` | 403 `itinerary_access_denied` |

`RatingSubmit` = `{stars (1–5, required), safety_stars?, experience_stars?,
accessibility_stars?, family_friendly_stars?, crowdedness_stars?, note? (≤2000)}`.

`RatingSubmitResponse` = `RatingResponse` (`{stars, safety_stars,
experience_stars, accessibility_stars, family_friendly_stars,
crowdedness_stars, note, updated_at, moderation_status}`) **followed by**
`rating_avg`, `rating_count`. `RatingSubmitWithPageResponse` = that **followed
by** `ratings_page: RatingsPageResponse`. `RatingAggregate` = `{rating_avg,
rating_count}`. Both opt-ins come from the shared `return_requested`
(`app/dependencies.py`).

`RatingsPageResponse` = `{rating_avg, rating_count,
distribution: RatingDistribution{five, four, three, two, one},
ratings: [RatingWithUser]}`.

`RaterInfo` = `{user_id, username, display_name, avatar_url}` — reused by
`ItineraryFeedItem.owner`.

## Flutter surface

- **Screens** — `RatingsHubScreen` (`ratings_page_screen.dart`, route
  `/itineraries/:id/ratings`), `DimensionRatingsScreen` (route
  `/itineraries/:id/ratings/:dimension`).
- **`rate_itinerary_dialog.dart`** — shows Overall plus the review note first,
  and reveals the five optional dimensions only once Overall is rated.
  Crowdedness renders **person glyphs instead of stars**. The note takes 2,000
  characters, counted from 1,800, and Submit waits past the cap (text_rules.dart).
- **A review's note folds to one line** on the Ratings page (`FoldedMarkdown`):
  the words without the markup, and a note short enough to need no fold
  formatted at once — until 2026-11-09 a short note showed its `**` as typed
  ([itineraries.md](itineraries.md)). Since 2026-12-04 the line ends in "…"
  alone, with no "view more": a tap on it opens it formatted, and it stays
  selectable — a tap on the open note moves the selection, a long press offers
  Copy, and neither the toolbar nor the handles fold it. A tap anywhere else on
  the page folds it, a scroll does not, and **See translation** leaves it open.
  Regression tests: `expandable_text_test.dart`, `translation_toggle_test.dart`.
- **A review opens its author's profile through `openProfile`** — your own
  review opens your Profile tab (since 2026-12-14). It used to push
  `/profile/<your id>`: a stranger's view of you, with a Follow button the
  server refuses ([accounts-and-profiles.md](accounts-and-profiles.md#flutter-surface)).
- **`DimensionKey`** (`features/itineraries/domain/dimension_key.dart:9`) —
  `overall, safety, experience, accessibility, familyFriendly, crowdedness`, with
  `fromPath()` mapping the route segment (`family_friendly` → `familyFriendly`).
  Adding an enum value wires both screens.
- **Providers** — `myRatingProvider` and `ratingsPageProvider`, both
  `AsyncNotifierProvider.family` keyed by itinerary id.
- **A reload keeps the page on screen** — `RatingsPageNotifier.refresh()` goes
  through `ReloadKeepsContent` ([itineraries.md](itineraries.md)): both screens
  keep the reviews through a pull, and a failed one keeps them and says why in
  a SnackBar. A refusal (403 when the trip is no longer yours to see) shows the
  error in their place: the screens draw from `.value`, which an `AsyncError`
  still carries, so they test `hasError` alone — until 2026-10-25 they kept
  showing the reviews over it.

## Known gaps / TODOs

- `social_api/README.md` still documents the dropped `itineraries.safety_rating`
  column.
- The dimension-average "≥ 3 ratings" threshold is a client-side rendering rule,
  not a server-enforced one — the aggregate endpoint returns whatever it has.
- **After a rating, the trip's offline copy keeps the old average** until the
  trip is next downloaded. A trip save writes the answered trip into the HTTP
  cache ([itineraries.md](itineraries.md)), but a rating's answer carries two
  numbers, not the trip, so there is no body to write; online, the next open
  fetches the new one.

## Related

- [itineraries.md](itineraries.md) — holds `rating_avg` / `rating_count`
- [visibility-and-access.md](visibility-and-access.md) — `visible_rating_criteria`
- [blocking.md](blocking.md) — blocked authors' rows are filtered from the page
- [text-moderation.md](text-moderation.md) — `note` is scanned; the status is per-rating
- [content-reports.md](content-reports.md) — a rating is a reportable target
- [admin-and-appeals.md](admin-and-appeals.md) — `/admin/ratings/{id}/unhide`
- [notifications.md](notifications.md) — `itinerary_rated`, first rating only
- [account-deletion.md](account-deletion.md) — SET NULL on deletion; the score and the text stay
- [translations.md](translations.md) — `note` carries `source_lang`; an anonymised review keeps its translations
- [reference/data-model.md](../reference/data-model.md)
