# Accounts and profiles

**Status:** shipped
**Tables:** `users`
**Config:** `STORAGE_PUBLIC_URL_PREFIX`, `R2_PUBLIC_URL` (for the image-URL validator)

## Purpose

The user's own account: profile fields, avatar and cover image, travel identity
(passport countries, residence, languages), the visited-locations map, privacy
toggle, notification preferences, and GDPR account deletion (in the app; the
web route and the erasure itself are [account-deletion.md](account-deletion.md)).

## Rules

### Identity

- **`username_lower` is the lookup key.** Never query `User.username == …`. It
  is UNIQUE; `username` itself is indexed but not unique and preserves the
  display casing.
- **Email is always lowercased** before storage and comparison.
- **Display name is free Unicode, ≤50 chars, and falls back to `@{username}`**
  via the `name_for_display` property.
- **Username cannot be edited.** It is deliberately absent from
  `UserUpdateRequest`, because `share_service.py:145` builds profile share URLs
  from the handle and depends on handles being immutable.

### `public_profile_text` — the leak guard

`user_service.py:725` returns `(None, None)` for display name and bio when the
subject's `moderation_status` is `hidden` or `rejected` **and** the viewer is not
the subject. **Eleven surfaces route through it**: user search, public profile,
blocks list, follow lists, follow requests, feed owner attribution, the editors
list, notification resolution, push actor names, the lock-holder view, the
ratings page, and the share profile page.

`GET /users/search` builds its results **by hand rather than with
`from_attributes`** (`users.py:401`) for exactly this reason — an ORM-to-schema
mapping would bypass the guard.

### Privacy toggle

- **`is_private` defaults `True`** — new accounts are private.
- **Flipping private → public auto-accepts every pending follow request**
  (`users.py:137,168`), bumps both counters, and emits one `follow_accepted`
  notification each.

### Images

- **Storage keys are deterministic**: `avatars/{user_id}.jpg` and
  `covers/{user_id}.jpg`. Because the key is stable, both use
  **`cache_bust=True`**, which appends `?v=<ms>` so a replaced image is not
  served from cache. Itinerary covers use `cache_bust=False` — they never carried
  a `?v=`.
- **`PATCH /users/me` can clear an image or resend the one stored, never repoint
  it.** `validators/image_url.py` refuses anything outside our own storage (the
  external-image bypass `d7f48e8` closed), and since 2026-09-28 `update_my_profile`
  also refuses any value other than `null` or the current one with **422
  `image_url_not_allowed`** — the prefix check alone let anyone wear another
  user's avatar, or republish their own taken-down cover, which stays in storage
  as evidence. New images go through the upload endpoints, which scan them. The
  app never PATCHes an image URL.
- Avatar is a square crop; the cover is a wide crop.

### Text moderation

`PATCH /users/me` scans the submitted `display_name` + `bio` in one call and
sets the status through `apply_author_edit_status` (`users.py:157`). Cleaning up
a flagged profile still clears the flag — provided every stored text field was
in the rewrite. A partial edit (only `display_name` sent while a `bio` is
stored) can only raise the status, and **no edit lowers a takedown**: a `hidden`
or `rejected` profile stays hidden until a moderator restores it or an appeal
succeeds. See [text-moderation.md](text-moderation.md#escalate-only).

### One account's data never reaches the next (client)

A shared phone is the case: the next person to sign in must see nothing the last
one left behind. The HTTP cache keys on `<JWT sub>:<url>` and is cleaned on
sign-out, and every keep-alive user-scoped provider is reset on sign-in and
sign-out — see [authentication.md](authentication.md#flutter-surface). Before
2026-09-28 the cache keyed on the URL alone: offline, user B was served user A's
`/users/me` (email, date of birth), private trips and notifications.

### Account deletion (GDPR)

`DELETE /users/me` re-authenticates in the route — the branch is chosen by
**what the client sent**, not by account precedence (`users.py:246`):

| Sent | Checked against | Failure |
|---|---|---|
| `password` + account has one | bcrypt | 401 `incorrect_password` |
| `google_id_token` + account has `google_sub` | Google, then `sub` match | 401 `google_token_invalid` / 401 `google_account_mismatch` |
| neither | account type decides | 401 `incorrect_password` / `google_reauth_required` / `reauth_required` |

A dual-method account can therefore delete itself with **either** credential.
The erasure itself — counters, anonymised ratings, the cascade, the images,
what survives as evidence — is `account_service.erase_account`, shared with the
web flow at `/delete-account` for people without the app and with the sweep.
All of it is in **[account-deletion.md](account-deletion.md)**.

## Data model

`users` — 29 columns. Non-column properties: `has_password`, `has_google`,
`tos_current`, `name_for_display`, `handle`. Full list:
[reference/data-model.md](../reference/data-model.md#users).

`date_of_birth` is on **`UserPrivateProfile` only** — never on `UserBase` or
`UserPublicProfile`.

Migrations: `d4e5f6a7b8c9` (username_lower + display_name), `95a44d78f959`
(travel identity), `460d73edaf3d` (cover image), `9dcbd2b7d34c` (ToS version),
`2ddec1197cc9` (date of birth).

## API surface

| Method | Path | Auth | Request | Response | Errors |
|---|---|---|---|---|---|
| GET | `/users/me` | Bearer | — | `UserPrivateProfile` | — |
| PATCH | `/users/me` | Bearer | `UserUpdateRequest` | `UserPrivateProfile` | 422 `text_moderation_rejected`, 422 on an external image URL |
| DELETE | `/users/me` | Bearer | `DeleteAccountRequest{password?, google_id_token?}` | 204 | 401 ×4 (see above) |
| GET | `/users/{identifier}` | Bearer | UUID **or** username — the username form is how a shared profile link resolves its handle in the app ([app-links.md](app-links.md)) | `UserPublicProfile` + `is_following`, `follow_is_pending`, `follows_you` | 404 `user_not_found` |
| GET | `/users/by-username/{username}` | Bearer | — | `UserPublicProfile` | 404 `user_not_found` |
| GET | `/users/{user_id}/locations` | Bearer | — | `VisitedLocationsResponse` | 404 `user_not_found` |
| POST | `/users/me/avatar` | Bearer, 10/min | multipart `file` | `UserImageResponse{avatar_url}` | 400 (uncoded), 422 `image_moderation_rejected` |
| DELETE | `/users/me/avatar` | Bearer | — | 204 | — |
| POST | `/users/me/cover-image` | Bearer, 10/min | multipart `file` | `UserImageResponse{cover_image_url}` | same as avatar |
| DELETE | `/users/me/cover-image` | Bearer | — | 204 | — |

`UserUpdateRequest` = `{display_name? (≤50), bio? (≤500), avatar_url?,
cover_image_url?, is_private?, passport_countries? (≤5 × 2-letter),
resident_country?, languages? (≤60), notify_ratings?, notify_saves?,
notify_follow_accepted?}`.

`UserPrivateProfile` adds `email, email_verified, has_password, has_google,
is_active, updated_at, moderation_status, notify_*, tos_current, date_of_birth`
over the public shape.

`VisitedLocationsResponse` = `{locations: [{lat, lng, place_name, place_type,
itinerary_id, stop_id}]}` — derived from the user's stops, filtered by
`can_view_itinerary`.

## Flutter surface

- **Screens** — `ProfileScreen` (`/profile/me` in shell branch 5, and
  `/profile/:userId` at root, plus `/search/profile/:userId` nested),
  `DeleteAccountScreen` (`/settings/delete-account`), `CountryPickerScreen`
  (pushed imperatively from `profile_edit_form.dart`),
  `FullscreenLocationsMapScreen` (pushed from `ProfileScreen`),
  `AccountStatusScreen` (`/settings/account-status`), `ChangePasswordScreen`.
- **Providers** (`features/profile/providers/`):
  | Provider | Type | Holds |
  |---|---|---|
  | `profileRepositoryProvider` | `Provider` | `ProfileRepository` |
  | `myProfileProvider` | `AsyncNotifierProvider` | own `UserPrivateProfile` |
  | `userProfileProvider` | `AsyncNotifierProvider.family` | another user's profile |
  | `myViolationsProvider` | `AsyncNotifierProvider.autoDispose` | moderation history |
  | `userLocationsProvider` | `AsyncNotifierProvider.family` | the visited-locations map |
- **Model** — `User` (`shared/models/user.dart`), manual
  `fromJson`/`toJson`/`copyWith`.
- **A profile on a wide window** (since 2026-11-07). The Followers / Following
  counts join the name's row when they fit (`ProfileHeroAndIdentity`, through
  `SideBySideWhenFits`): each count beside its label on one line, the count in
  bold (`Tally(inline: true)`), the name, Followers and Following spread evenly
  apart — at least 24 px — and the counts level with the @handle. When they do
  not fit they drop below the name, each count above its label — the phone
  layout, unchanged. Passport, Lives in and Speaks are the one part of a
  profile not held to the column: `ProfileScreen` scrolls across the whole
  screen and applies the column to each section (`SliverContentColumn`), while
  their row may run from the side bar — or the window's edge — toward the
  screen's far edge, centred on the window once it is wider than the column
  (`ProfileIdentityFacts(alignment:)`), wrapping only when even that is too
  narrow. Loading, an error and the edit form keep to the column.
- **A long name wraps** (since 2026-12-04) — the display name sits at the
  avatar's foot and, when one line cannot hold it, wraps and grows the header
  downward, never up onto the map the avatar overlaps
  (`ProfileHeroAndIdentity`; the identity row keeps 16 px free at its end
  edge). A name too long to share its row drops the counts below it, as on a
  phone. Until then a long name — at large text, or one near its 50-character
  cap — ran off the screen. Regression test: `profile_wide_layout_test.dart`.
- **The Profile tab shows your photo** (since 2026-10-31) — `ProfileTabIcon`
  (`shared/widgets/profile_tab_icon.dart`), the last tab of the bar — along
  the bottom, or down the side on a wide window, where it keeps the same 24 px
  box and ring.
  The shell reads `avatarUrl` from `myProfileProvider` under `TosGate`'s gate
  (`hasSessionProvider`), so it never sends a request of its own, and draws it
  through `cachedImageProvider` (`core/cache/image_cache.dart`). The photo keeps
  to the icon's 24 px box, so the Profile label lines up with the others; the
  open tab rings it in the bar's selected color. With no photo, while it loads,
  when it fails to load and when nobody is signed in, the tab shows the person
  icon it always had. A changed or removed photo shows at once: the tab reads
  the same state the profile adopts.
- **A person's photo opens their profile** (since 2026-12-14) — a trip's owner
  on a feed card, a Shared card and the trip page (photo and name, one tap
  target), a notification's sender (the rest of the row still opens what it is
  about), a follow request, the editors list and the "is editing" banner.
  `openProfile` (`features/profile/presentation/open_profile.dart`) is the one
  way a tap on a person opens a profile: someone else's is pushed at
  `/profile/<id>` (at `/search/profile/<id>` from the Search tab, which keeps
  the bar). **Your own opens your Profile tab** (`go('/profile/me')`) — never
  `/profile/<own id>`, a stranger's view of you with a Follow button the server
  refuses, and never the self profile pushed over a root-level page, whose
  settings rows push routes inside the tab shell (the second-shell collision).
  It knows who you are from `myProfileProvider` only when that is already
  loaded, so a tap sends no request. The rows that already opened a profile —
  a review, a follow list, a search result — go through it too.
  `UserAvatar`, `AvatarInitials` and `OwnerAttributionRow` take a **required,
  nullable** `userId`, which `OpensProfile` turns into a tap target read out as
  a "View profile" button; a null says on its line why that photo opens
  nothing: the profile's own photo (it opens full screen), the edit form's (a
  tap changes it), the add-editor dialog (a tap adds the person), Blocked
  accounts (a blocked profile cannot be opened), a deleted account, and a photo
  inside a row that opens the profile itself. `test/profile_photo_guard_test.dart`
  fails on a `CircleAvatar` with a picture anywhere but `UserAvatar`; the taps:
  `test/widgets/profile_photo_opens_profile_test.dart`.
- **Initials split on any run of spaces** (since 2026-12-14) — a person with no
  photo shows their initials (`AvatarInitials`). A display name may hold two
  spaces in a row (the server trims only its ends), and the old split on one
  space indexed the empty word between them: the feed card failed to build.
  Each initial is a whole character, so an emoji is never halved
  (`test/widgets/avatar_initials_test.dart`).
- Profile screens use the Editorial layout; the map is `flutter_map` +
  OpenStreetMap.
- The delete flow is Tier-3 destructive: `confirmTypedDestructiveAction()`.
- **When Google sign-in cannot run on the device, the delete screen names what
  still works** (since 2026-12-08): the password, on an account that has one
  (`googleSignInUnavailableUsePassword`); otherwise the web page that deletes by
  emailed link, written as host and path (`googleSignInUnavailableDeleteInBrowser`
  with `kDeleteAccountPageUrl`). An interrupted sign-in says so
  (`googleSignInInterrupted`); any other picker failure keeps
  `deleteAccountGenericError`. See
  [google-sign-in.md](google-sign-in.md#flutter-surface).
- **A reload keeps the profile on screen** — the pull reloads the profile, its
  trips, the places map and (on your own) the follow requests through
  `ReloadKeepsContent` ([itineraries.md](itineraries.md)): the content stays,
  an answer replaces it in place, a 404 (deleted, banned, blocked) shows the
  unavailable view, and any other failure keeps it and says why in a SnackBar.
  These four reloads are forced since 2026-10-25, so a failure is reported
  rather than answered from the cache's stored copy.
- **A refused profile save keeps the form** — `MyProfileNotifier.updateProfile`
  throws on failure and leaves the profile as it was, so the edit form's catch
  shows the reason (a moderated bio, a timeout) and every typed field stays.
  Until 2026-10-25 it wrote the failure into the profile, and the error view
  replaced the screen, the form and its text with it.

## Known gaps / TODOs

- **A decorative message button ships with no action.**
  `features/profile/presentation/widgets/follow_action_row.dart:39` —
  *"Decorative message button placeholder — not yet wired to a route."* A 46×46
  mail-icon container with no `onTap` is visible to users. Either wire direct
  messaging or remove the affordance.
- **`GET /users/by-username/{username}` has no client and is a functional
  duplicate** — `GET /users/{identifier}` already accepts a username.
- `security_audit_log` is written by the password paths and read by nothing.
- Two error codes on the deletion path stay unmapped on purpose, because the
  app cannot reach them: `google_reauth_required` (the Google path always sends
  a fresh token) and `reauth_required` (fail-closed, for an account with neither
  a password nor a provider). `google_account_mismatch` — the user picked a
  different Google account in the re-auth picker — is localized, and it is the
  one server answer `_deleteWithGoogleToken` names instead of the generic
  message, since it is the only one the user can fix. (The picker's own
  failures are named before any request — see Flutter surface.)

## Related

- [authentication.md](authentication.md) · [google-sign-in.md](google-sign-in.md) · [passwords-and-email.md](passwords-and-email.md)
- [follows.md](follows.md) — the counters and the private-account flip
- [blocking.md](blocking.md) — the blocks list lives here
- [image-pipeline.md](image-pipeline.md) — avatar and cover processing
- [image-moderation.md](image-moderation.md) — the scan the URL validator forces
- [text-moderation.md](text-moderation.md) — display name and bio
- [feed-and-search.md](feed-and-search.md) — search, and `public_profile_text`
- [legal-and-age-gate.md](legal-and-age-gate.md) — `date_of_birth`, `tos_current`
- [admin-and-appeals.md](admin-and-appeals.md) — `is_active`, `moderation_status`
- [app-links.md](app-links.md) — a shared profile link opening the profile in the app
- [translations.md](translations.md) — account deletion cascades a user's trips' translations
- [account-deletion.md](account-deletion.md) — the erasure, the web route without the app, the deferral and the sign-up block
- [email-change.md](email-change.md) — changing the account's email address
- [reference/data-model.md](../reference/data-model.md)
