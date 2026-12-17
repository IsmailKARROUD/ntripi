---
paths:
  - "social_api/app/services/edit_lock_service.py"
  - "social_api/app/services/itinerary_access.py"
  - "social_api/app/dependencies.py"
  - "social_api/app/routers/itineraries.py"
  - "social_api/test/test_edit_guard_coverage.py"
  - "social_flutter/lib/features/itineraries/providers/edit_lock_provider.dart"
  - "social_flutter/lib/features/itineraries/providers/itinerary_providers.dart"
  - "social_flutter/lib/features/itineraries/data/edit_claim*"
  - "social_flutter/lib/features/itineraries/domain/edit_lock.dart"
  - "social_flutter/lib/features/itineraries/domain/itinerary_editor.dart"
  - "social_flutter/lib/features/itineraries/presentation/editors_screen.dart"
  - "social_flutter/lib/features/itineraries/presentation/itinerary_detail_screen.dart"
  - "social_flutter/lib/features/itineraries/presentation/itinerary_form_screen.dart"
  - "social_flutter/lib/features/itineraries/presentation/itinerary_list_screen.dart"
  - "social_flutter/lib/features/itineraries/presentation/stop_detail_screen.dart"
  - "social_flutter/lib/features/itineraries/presentation/widgets/edit_lock*"
  - "social_flutter/lib/features/itineraries/presentation/widgets/edit_pencil_button.dart"
  - "social_flutter/lib/features/itineraries/presentation/widgets/long_press_to_edit.dart"
  - "social_flutter/lib/features/itineraries/presentation/widgets/shared_itinerary_card.dart"
---

# Collaborative editing — editors and the edit lock

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Collaborative Editing (editors + edit lock)

An itinerary has one owner and any number of **editors**, plus a server-enforced
**edit lock** so two people never write at once. Everything is decided
server-side; the client renders state and may be stale or hostile.

### Editors

- **`itinerary_editors`** mirrors `itinerary_allowed_users` exactly — composite PK
  `(itinerary_id, user_id)`, both FKs CASCADE, presence means granted, revoke by
  deleting the row. It adds `granted_by` (SET NULL, audit only) and an
  `ix_itinerary_editors_user` index, which the allowlist does not need: this table
  *is* queried by the trailing column ("itineraries I can edit").
- **`can_edit_itinerary()` in `itinerary_access.py` is the single source of truth**,
  and it *delegates to `can_view_itinerary()` first*. That is what makes edit
  rights re-derived rather than stored: a block, a visibility change, a moderator
  hide, a banned owner or a soft delete revokes editing the moment it revokes
  viewing, with no rows to clean up and no sweep. There is one access ladder,
  never two.
- **Only the owner grants or revokes.** An editor cannot recruit more editors —
  the grant is the owner's trust decision and does not carry the power to
  delegate it. `GET /editors` is readable by editors too (someone sharing a
  document should see who else holds a pen).
- **Granting to someone who cannot view answers 409 `editor_cannot_view`** with
  `{visibility, can_fix_with_allowlist}`. That is a question, not an error: the
  client asks the owner and re-posts with `grant_view: true`. `grant_view` only
  ever inserts an `ItineraryAllowedUser` row and only for `restricted` — it must
  never change `visibility`, because `followers` -> `restricted` silently cuts off
  every follower and `only_me` -> anything is a privacy decision the owner has to
  make deliberately on the visibility screen.
- Revoking **also deletes that user's lock row**, in the same transaction —
  otherwise a removed editor's claim blocks everyone until the TTL runs out.
  Removing a follower and a block (both directions) can end edit rights on all
  of an owner's trips at once, so they call
  `edit_lock_service.release_claims_lost_by(db, owner_id, user_id)`, which
  drops only the claims the person can no longer edit.
- The editor endpoints leave `updated_at` alone, like the allowlist (since
  2026-10-22; they used to call `_touch_itinerary`). `ItineraryDetail.can_edit`
  rides in the detail, but its cache validator is `"<updated_at>;<body hash>"`,
  so a changed `can_edit` already fails a cached copy's 304; the bump only made
  the owner reload to learn the new stamp. The guard re-derives the right on
  every save.
- New notification type **`itinerary_editor_added`**, mandatory (not in
  `MUTABLE_TYPES`, so no new boolean column on `users`) — edit rights nobody
  knows they hold are edit rights nobody uses.

### Finding a shared trip again — `GET /itineraries/shared-with-me`

- The grant notification cannot be the only way back to a shared trip: a
  `restricted` itinerary is in no feed and no search, and notifications are
  purged (90 days read / 365 hard cap). This is the durable surface, and it is
  the only query that reads `itinerary_editors` by its trailing column — what
  `ix_itinerary_editors_user` was created for.
- **Reuses `ItineraryFeedItem` and `_to_feed_item`**, not a new schema: summary
  + `owner: RaterInfo` is exactly this payload, and `_to_feed_item` already
  routes the display name through `public_profile_text`. `ItinerarySummary`
  gains **no** `can_edit` — that would churn the key order of `/me`, `/saved`
  and `/feed` for a flag only this list needs.
- Two filters, like `/saved`: `public_listing_criteria` in SQL (deleted /
  hidden / banned owner / blocked, and it needs the `join(User)` the attribution
  wants anyway), then **`can_edit_itinerary` per row** — the SQL half does not
  cover the visibility ladder and a granted editor's access is usually
  `restricted` or `followers`. Its re-lookup of the editor row the join already
  proved is deliberate: one access ladder beats saving a query.
- Mine and Shared are **disjoint by construction** (`add_editor` 400s on the
  owner), so the merged view needs no de-duplication.
- A read, so `test_edit_guard_coverage.py` neither covers nor wants it —
  adding it to any of those four sets fails the suite on `classified - live`.
- Frontend: `sharedWithMeProvider` stays a **separate provider** from
  `myItinerariesProvider` — two endpoints that fail independently, and the
  active segment decides which must be settled, so a dead `shared-with-me` can
  never blank the Mine segment. The scope selector, the loader and the error
  therefore all live **inside** the list: replacing the screen wholesale would
  take the control away with it and strand the user on a scope they cannot
  leave. Client-side filter only — flipping segments must not refetch.
- **A row's provenance, not an id comparison, gates the owner-only chrome.**
  `/itineraries/me` is owner-only by construction, so a null `owner` is a
  stronger signal than `currentUser?.id == itinerary.userId` and needs no
  profile load. Shared rows get `SharedItineraryCard` (attribution + an Editor
  badge, no share action) and never the long-press delete.
- `OwnerAttributionRow` (`shared/widgets/editorial_widgets.dart`) is the row
  `FeedCard` and `SharedItineraryCard` share. It takes plain nullable strings
  rather than a `FeedOwner` so `shared/` never imports a feature's domain layer.

### Edit lock

- **`itinerary_edit_locks` has `itinerary_id` as its PRIMARY KEY**, so "at most
  one holder" is a database invariant rather than something app code remembers.
- **The claim is identified by a rotating opaque token, never by `user_id`.**
  `token_hash` stores only the SHA-256 (`token_util`, same treatment as refresh
  and email tokens); the raw token is returned exactly once, by the claim
  endpoint. Every takeover mints a fresh one, and *that rotation is the entire
  mechanism* behind "the displaced device cannot save": it still holds the old
  token, still believes it is editing, and fails closed on its next write. A
  `user_id` comparison could not express this (the same person on a second device
  looks identical) and a check at acquire time could not express it at all.
- **No `expires_at` column.** Staleness is derived from `last_heartbeat_at`
  against the config windows at read time, so raising the TTL takes effect on
  claims that already exist.
- **`state` is computed server-side and shipped as a word** — `active` (heartbeat
  current) / `idle` (quiet, claim still stands, presentational only) / `takeable`
  (past the TTL, any editor may take it). The client renders it and counts down
  against absolute timestamps; it never derives it. The GET body carries
  **absolute timestamps and no remaining-seconds field**, so it stays
  byte-identical between polls and `ETagMiddleware` answers 304.
- **`takeover` defaults `false` on every displacing path** — a takeable claim,
  your own other device, and the owner's immediate reclaim all need the explicit
  flag, so a steal is always a deliberate second call the UI confirmed.
- `DELETE /lock` is **idempotent and never 404s** (same rule as the notification
  DELETE — the client fires it from teardown). The owner may release without a
  token: that is the "unlock it from my other device" path. **A token, when
  sent, ends only the claim it names — the owner's included**: the client hands
  journalled claims back late, and by then the owner may hold a newer claim on
  another device.
- Config: `EDIT_LOCK_HEARTBEAT_SECONDS=30` / `EDIT_LOCK_IDLE_SECONDS=90` /
  `EDIT_LOCK_TTL_SECONDS=300`. A startup validator refuses `TTL <= IDLE` or
  `IDLE < 2 x HEARTBEAT`. `sweep_service._purge` deletes long-dead rows
  (`edit_locks_purged`) — housekeeping only; a surviving row still reads
  `takeable`.

### The guard

`require_edit_access` in `app/dependencies.py` — the same object as
`require_etag`, which keeps its name for the ten endpoints and the docs that
already use it. Order is load-bearing:

```
1. 404  missing OR deleted_at is not None   (require_etag never checked this)
2. 403  itinerary_not_owner   - can_edit_itinerary() false
3. 428  edit_lock_required    - no X-Edit-Lock header
4. 409  edit_lock_lost        - no lock row, or the token does not match
5. 428 if_match_required / 412 itinerary_stale
6. refresh the claim's heartbeat - saving is activity
```

- **Step 4 sits above step 5** deliberately: after a takeover the ETag has usually
  moved too, and 412 would send the user to reload into a screen they still
  cannot save from. "You lost the claim" is the more specific truth and the only
  actionable one.
- **409, not 423, on the write path.** 423 means "you asked to claim and cannot"
  (answerable by waiting or taking over); 409 means "you believed you held it and
  do not" (protect the unsaved input). The client reacts differently to each.
- **A matching token past its TTL is honoured** and its heartbeat refreshed —
  nobody took the claim, so refusing would discard real work to enforce a
  deadline that was not holding anyone up.
- **Editor rights are content only.** Owner-only: delete the itinerary,
  `visibility` (rejected in `update_itinerary`'s body — the guard admits editors,
  the body does not), the allowlist, the editor list, and the **cover image**
  (the trip's public face, and every upload spends a paid image scan).
  The Edit itinerary form saves through `PATCH /itineraries/{id}/form`, which
  the guard admits editors to for the fields; an `image` or `remove_cover` part
  from an editor is a 403 for the whole request, nothing saved.
- **One user action is one guarded write.** The form used to send its cover
  through `POST`/`DELETE /image` (`OWNER_ONLY`, outside the guard) and then
  PATCH the fields with the `If-Match` read before — every cover write that
  changed the row 412'd the PATCH. Never split a save into a lock-free write
  and a guarded one again; the `/image` pair stays only for installed builds.
- `X-Edit-Lock` must stay in `main.py`'s CORS `allow_headers` or the browser
  preflight fails before the request is sent.

### `test_edit_guard_coverage.py` — the structural proof

Introspects `app.main.app.routes` and asserts every mutating route under
`/itineraries/{itinerary_id}` is in **exactly one** of `EDIT_GUARDED` /
`OWNER_ONLY` / `LOCK_ENDPOINTS` / `VIEWER_WRITE`, that every `EDIT_GUARDED` one
depends on `require_edit_access`, and that none of the others do. A new endpoint
fails the suite until somebody classifies it — that is what keeps "no exceptions"
true for code nobody has written yet. `VIEWER_WRITE` (ratings, saves) is exempt
because those write sibling tables, never itinerary content.

### Frontend

- `EditLockNotifier` (`providers/edit_lock_provider.dart`, family by itinerary
  id, **not autoDispose**) owns the token and the heartbeat. It lives in a
  provider because the claim must survive the detail screen being covered by the
  stop form. Saves and heartbeats use **only the token in memory**. It is also
  written to `EditClaimJournal` (`data/edit_claim_journal.dart`) until its
  release lands — secure storage on a device, the tab's `sessionStorage` on the
  web — and `peek()`/`acquire()` first hand back any journalled claim that is
  not the live one. Memory dies with the app: before the journal, a claim the
  app was closed holding read as "you're editing this on another device" from
  the very device that left it.
- **The claim follows the screens editing under it.** The detail screen and the
  stop page `attach()` in `initState` and `detach()` in `dispose` (notifier held
  in a field); when the last screen detaches the claim is released after
  `kEditLockDetachGrace` unless one re-attaches — a `router.go()` rebuild does.
  A claim that lands after every screen has gone starts the same grace.
  **Edit mode IS this device holding the claim, wherever it was taken**: a
  rebuilt detail screen resumes a claim it already holds, `_enterEditMode` never
  re-acquires a held one, and a claim taken while the detail screen is covered
  (from the stop page) flips it into edit mode via `ref.listen` on the acquire
  edge. The heartbeat stops for good on 403 (rights
  revoked → lost) and 404 (itinerary gone), and skips while the app is
  backgrounded. Sign-out calls `releaseAllEditClaims` before the tokens go.
- **The claim is never handed back under a running save.** Every write that
  carries it goes through `ItineraryDetailNotifier._write`, which hands it the
  token (readable nowhere else) and counts it until its answer is adopted — a
  save answers with the whole trip, so no refresh follows it.
  ✓ and Back call `_requestExitEditMode`: nothing running → leave at once;
  otherwise `SavingOverlay` with `editModeLeaveAfterSave`, no new edit, and leave
  once `writesSettled()` answers — a failed write keeps edit mode and the claim,
  under its own error, then `editModeStayedAfterFailedSave` (the only word on it
  when the save came from a stop page that has already gone). Released first, the write was refused after the card that
  would show its error had gone. Regression test:
  `test/widgets/edit_mode_exit_while_saving_test.dart`.
- `mayEdit = isOwner || itinerary.canEdit`. Ownership is OR-ed in because it is
  the one case the client can derive itself, and a summary payload (no `can_edit`
  key) must not take the owner's own pencil away.
- **`long_press_to_edit.dart`'s "role-disjoint" invariant is now can-edit vs
  report**, not owner vs report — an editor gets the pencil and never the flag.
  `_CoverHero.canEdit` (renamed from `isOwner`) is what picks that chrome.
- **`itinerary_form_screen.dart` in edit mode ("Edit Itinerary") opens on
  `mayEdit`; each owner-only CONTROL inside it gates on `isOwner`.** The screen
  is not one permission — `title`, `currency` and the recommended period are an
  editor's to change, while cover, visibility, the editor list and delete are
  not. So the owner-only rows are hidden rather than offered and left to 403,
  and an editor's `else` branch of the danger zone is `EditorAccessRow`
  (removing themselves — the way out that *is* theirs). `_CannotEditNotice`
  refuses only someone who can neither own nor edit, and fires **only on
  evidence** — a profile or detail still loading falls through to the form, or a
  cold deep link would lock the owner out of their own trip.
  **`visibility` must be absent from the PATCH body for a non-owner**: the
  server refuses the key, not the value, so `visibility: null` 403s exactly as a
  real one does (`_ownsItinerary(watch: false)` — `ref.watch` is build-only, and
  `_save` runs from a callback). Regression test:
  `test/widgets/itinerary_edit_form_access_test.dart`.
- **Any surface that pushes an itinerary editing route claims the lock first.**
  `require_edit_access` demands `X-Edit-Lock` from the owner too, and no form
  claims one for itself, so a route pushed without a claim looks editable and
  then 428s on Save. `_openStopForm` and `_openDetailsForm` both do the round
  trip before pushing and abandon the push if the claim is refused — the
  "someone else is editing" banner is the honest answer at that point, not an
  error after the user has typed. The read-mode long-presses (description,
  itinerary note, a stop) claim — and await the claim — the same way.
  **Editing from the stop page enters the trip's edit mode.** Its pencil and
  long-presses gate on `mayEdit` (not ownership) in both modes and run through
  `_inEditMode`: acquire when this device holds no claim, never with `takeover`,
  and **keep** it — the user leaves edit mode with ✓ on the trip page. A refused
  claim is a pop-up in the banner's words (`editLockCopy`) offering the takeover
  the banner would (owner always, own other device always, an editor only when
  `takeable`); confirming takes over and opens nothing, and a disallowed takeover
  is `ConfirmDialog.inform`. While the claim is held the page shows originals.
  Regression test: `test/widgets/stop_detail_edit_lock_test.dart`.
  Self-removal (`EditorsNotifier.leave`) sets `can_edit` false on the
  loaded trip and drops its Shared row; the form pops `true` so the detail
  screen leaves edit mode, and nothing is downloaded.
- **A lock loss must never pop a route or clear a controller.** The ejected user
  is mid-edit and their unsaved text is now the only copy: `EditLockLostNotice`
  is a persistent banner (not a snackbar — it has to still be visible two minutes
  later), Save is disabled, every field stays populated and editable, and there
  are two ways out that both preserve the work — reclaim, or copy.
- `extractErrorMessage` maps the three typed lock exceptions, so every compose
  surface explains itself without its own branch. The forms that must *also*
  protect unsaved input catch the type instead.
- `EditLockState.fromString` degrades unknown values to **`active`** — the
  conservative direction, so a newer backend never makes an older client offer a
  takeover it does not understand.

## Hosting / Deployment

Optional (collaborative editing): `EDIT_LOCK_HEARTBEAT_SECONDS=30` / `EDIT_LOCK_IDLE_SECONDS=90` / `EDIT_LOCK_TTL_SECONDS=300`. All have working defaults — the feature ships with no deploy change. Startup refuses `TTL <= IDLE` or `IDLE < 2 x HEARTBEAT`: a claim that becomes takeable before it even reads as inactive would be stolen out from under someone the UI still shows as editing.

## What NOT To Do

- Do NOT split one save into a lock-free write and a guarded one — the first moves `updated_at` and the second's `If-Match` is stale; the itinerary form's cover went through `POST`/`DELETE /image` first and 412'd every PATCH behind it. Carry both in one request, as `PATCH /itineraries/{id}/form` does
- Do NOT create a second access ladder for editing — `can_edit_itinerary` must keep delegating to `can_view_itinerary`, or edit rights outlive view rights
- Do NOT identify an edit claim by `user_id` — the rotating token is the only thing that can tell a displaced device from the same person on a new one
- Do NOT check the claim only at acquire time — every mutating request re-checks it, which is the whole point
- Do NOT put the lock check after the If-Match check — a taken-over client would be told to reload into a screen it still cannot save from
- Do NOT collapse 409 `edit_lock_lost` and 423 `itinerary_locked` — one says protect unsaved input, the other says offer to wait
- Do NOT let a heartbeat or a takeover touch `itinerary.updated_at` — that column IS the concurrency ETag and would 412 every open client once a minute
- Do NOT put lock state on `ItineraryDetail` — it changes every heartbeat while that response's ETag does not
- Do NOT put a remaining-seconds field in the lock GET body — it would change on every poll and defeat the 304
- Do NOT let `grant_view` change `visibility` — it may only add an allowlist row, and only for `restricted`
- Do NOT let an editor grant edit rights, change visibility, delete the itinerary, or replace the cover
- Do NOT gate the whole "Edit Itinerary" form on `isOwner` — it opens on `mayEdit` and hides the owner-only controls individually; refusing the screen would also refuse the title, currency and period an editor may already change
- Do NOT send `visibility` from a non-owner — the server rejects the key's presence, so an explicit null 403s just like a real value
- Do NOT push an itinerary editing route without claiming the edit lock first — no form claims one for itself, and the owner needs it as much as an editor does, so the screen looks editable and 428s on Save
- Do NOT release a claim the stop page took after its edit — a claim is the trip's edit mode, and claim-per-edit is how a stop got edited while the trip sat in read mode
- Do NOT take over from the stop page without its pop-up's confirmation, or offer the takeover to an editor before the server says `takeable` — the same rule as the trip page's banner, worded by the same `editLockCopy`
- Do NOT leave a revoked editor's claim standing — it blocks everyone until the TTL for someone who can no longer use it
- Do NOT add a mutating itinerary endpoint without classifying it in `test_edit_guard_coverage.py` — the test fails until you do, deliberately
- Do NOT add a READ route to any `test_edit_guard_coverage.py` set — `classified - live` is asserted empty, so a GET listed there fails the suite
- Do NOT add `can_edit` to `ItinerarySummary` — it would reorder the JSON keys of `/me`, `/saved` and `/feed` for a flag only the shared list needs; reuse `ItineraryFeedItem`
- Do NOT filter `shared-with-me` with `public_listing_criteria` alone — it does not cover the visibility ladder, and a granted editor's access is usually `restricted` or `followers`
- Do NOT merge `sharedWithMeProvider` into `myItinerariesProvider` — two endpoints that fail independently, and one combined AsyncValue lets a dead shared call blank the Mine segment
- Do NOT put the scope selector, the loader, or the error outside the list — replacing the screen wholesale removes the control and strands the user on a scope they cannot leave
- Do NOT decide a list row's owner-only chrome by comparing ids — provenance is the stronger signal, since `/itineraries/me` is owner-only by construction and needs no profile load
- Do NOT offer the long-press delete on a shared row — an editor cannot delete, so the confirm dialog could only earn a 403 after they typed the trip's title into it
- Do NOT make `DELETE /lock` 404 — it is called from teardown, same rule as the notification DELETE
- Do NOT pop a route or clear a field when a save returns `edit_lock_lost` — the user's unsaved text is the only copy of it at that moment
- Do NOT leave edit mode with `_exitEditMode()` from a user action — ✓ and Back go through `_requestExitEditMode`, which waits for `writesSettled()`; releasing the claim under a running write loses that write without a word
- Do NOT read the edit-lock token outside `ItineraryDetailNotifier._write` — the wrapper is what counts a write as running, and leaving edit mode waits on that count
- Do NOT attach `X-Edit-Lock` from a Dio interceptor — a blanket one would send a dead token onto requests that must not carry one
- Do NOT adopt a journalled claim token for a save or a heartbeat — `EditClaimJournal` keeps it only so `DELETE /lock` can hand back a claim the app was closed holding; and do NOT journal it in web `localStorage`, which every tab shares, so a second tab would hand back the first one's live claim
