# Backlog

Ideas and unbuilt work found referenced in the code, comments, tests, specs and
plan files. Each item carries its **status**, its evidence, and why it is not
built.

- **idea** — referenced somewhere, no commitment
- **planned** — a decision has been made, or an insertion point is already marked
- **in-progress** — code exists but is inert or incomplete

The codebase has only **two literal `TODO` markers**. Nearly every `TODO` grep
hit is the Spanish word *todo* in the `es` locale and help/legal modules, so the
real backlog was recovered from prose comments, skipped tests, un-vendored
assets and unticked operator checklists.

---

## Test coverage

### planned — the Flutter tests on GitHub

The GitHub Action runs the backend suite only. `flutter test` has one known
failure (`profile_wide_layout_test.dart`: 796 px against 776), so adding it as it
is would hold back every production deploy. Fix that test first, then add
`flutter analyze` and `flutter test` as a second job, on the Flutter version the
Mac builds with. → [features/web-and-platform.md](features/web-and-platform.md#how-a-change-reaches-production)

### idea — migration-only schema objects cannot be tested

The suite builds its schema from ORM metadata on SQLite, so `COLLATE "C"` on both
rank columns and both partial feed indexes are never exercised. Migration
`12b6e3451c36` records what this cost once. Either declare them in
`__table_args__` or add a PostgreSQL-backed test lane. →
[reference/data-model.md](reference/data-model.md#migration-only-objects)

### idea — the web pages' other copies of the app's colours are untested

The brand green has one source on the server and a test
(`test_brand_green.py`). The app's other light-theme colours are still typed by
hand in two places. The homepage's `--nt-*` variables are the phone mockup's
"exact Flutter light-theme tokens". The share layout's `:root` block says "keep
these in step". The help diagrams also type literals of mist, sand, border and
bark. All of them matched `app_theme.dart` on 2026-12-08, so nothing has
drifted, but nothing would fail if one did. A test could compare each named
variable with the `NtripiColors.light` field of the same name, as
`test_radius_scale.py` does for corners. →
[decisions.md](decisions.md#2026-12-08--one-brand-green-and-the-launch-screens-show-it)

---

## Half-built features

### ~~in-progress — correcting the date of birth: the app's screen (D2)~~ — done 2026-12-14

Done 2026-12-14: the screen, the four codes mapped, Privacy 2.9 and the help
centre ([dob-correction.md](features/dob-correction.md)). The plan was: the
backend and the moderator page shipped on 2026-12-14; D2 adds `/settings/date-of-birth`: the current date and where it
came from (`UserPrivateProfile.dob_source`), "Ask to correct it" through
`DateOfBirthField`, a warning to confirm for a date under 16 (it sends
`confirm_under_minimum_age`), and the request's state with Cancel; the four new
codes mapped in `api_error_codes.dart`; Privacy 2.9 (§11: corrections in the
app, decided by a person, no proof of age; §10: the requests are kept with the
account; an under-16 account is deleted 30 days after its suspension); the help
centre's age answer ("asked once") and What's New, in six languages. →
[decisions.md](decisions.md)

### planned — Sign in with Apple (Guideline 4.8)

Until 2026-12-09 an Apple device's login screen showed **Continue with Apple**,
which only said "Coming soon" — the same placeholder `f44d75d` (2026-05-18) had
added for Google, which shipped a month later (`eb63f28`); Apple's never did. It
came out before the first App Review reply, along with the `comingSoon` string,
`apple_platform.dart` and the help centre's "three ways" to sign up: a button
that does nothing is a Guideline 2.1 rejection, and the review recording starts
on that screen. →
[decisions.md](decisions.md#2026-12-09--no-sign-in-with-apple-button-until-it-works)

**Why it is still planned.** Guideline 4.8: an app whose account can be set up
with Google sign-in must also offer an equivalent login that limits data to a
name and an email address and lets the person keep the address private. Email
and password does not, since we see the address, and Apple's own wording cites
Sign in with Apple. App Review can ask for it on any iOS submission.

**What building it takes:**

- **Server:** verify Apple's identity token (Apple's keys, `iss`, `aud` = the
  bundle id), and keep its `sub` in a new unique, indexed `users.apple_sub`. The
  same branches as `POST /auth/google`: consent on demand (`tos_required`), the
  date-of-birth sheet (Apple gives no birthday), the sign-up block, and a
  username and name scanned but never rejected.
- **The name comes once:** Apple hands it to the app on the first authorization
  only, never in the token, so the app must send it with that first request.
- **A hidden address:** emails to `@privaterelay.appleid.com` arrive only from a
  sending domain and From address registered with Apple's private email relay
  (Resend's `send.ntripi.app` and `noreply@ntripi.app`). Without that, an Apple
  account gets no verification, reset or deletion link.
- **Deletion (Guideline 5.1.1(v)):** revoke the account's Apple tokens when it
  is erased. That means exchanging the authorization code at sign-in, keeping
  the refresh token, a client secret signed with a Sign in with Apple key (a
  `.p8`, kept like the other service keys), and a call from
  `account_service.erase_account`. Delete account also needs Apple
  re-authentication beside the password and Google.
- **The app:** the Sign in with Apple capability on the App ID and in
  `Runner.entitlements`, and the button in Apple's own style.
- **Words:** Privacy §5 ("Who else receives your data") names Apple beside
  Google, in all six languages, and the help centre's sign-up and sign-in
  articles say three ways again.

→ [features/authentication.md](features/authentication.md)

### ~~in-progress — the client NSFW pre-check is inert on both platforms~~ — done 2026-11-07

Both models were committed on 2026-07-28 (`f9a8ceb`), and the phones' pre-check
has run since. The web's did not: `nsfw_glue.js` loaded the vendored *graph*
model without `{ type: 'graph' }`, NSFWJS read it as a layers model, and the
load threw inside a catch — so the web let every picture through to the crop
editor while the phones refused it on the spot. Fixed 2026-11-07, with one
decision and a 5 s time budget for both platforms
([decisions.md](decisions.md)). → [features/image-moderation.md](features/image-moderation.md#the-client-pre-check)

### planned — tune the NSFW pre-check's threshold on real photos

`kNsfwThreshold` (0.6, `nsfw_precheck.dart`) is the old five-class model's porn
and hentai line, carried over to Marqo's two-class model on 2026-12-21
([decisions.md](decisions.md)): the repo holds no photos to tune it on. The model
was trained with label smoothing 0.1, so its confident answers sit near 0.95. A
flat skin-coloured square, one of the pictures the script draws, already scores
0.54, so a close-up of sand or a wall of that colour may sit near the line.
Next step: run `tool/nsfw_model/convert_nsfw_model.py --samples <folder>
--dry-run` (the Docker command is in `social_flutter/assets/models/README.md`)
over everyday travel photos — beaches, pools, statues, museums, swimwear — and
over pictures that must be refused, then set the line between them. Too low
refuses holiday photos at the pick; too high leaves them to the backend scan,
which refuses at save. → [features/image-moderation.md](features/image-moderation.md#the-client-pre-check)

### planned — the NSFW device test on both phones, for the new model

`integration_test/nsfw_precheck_device_test.dart` must pass on an Android phone
and an iPhone, as a profile build, after a new model
(`.claude/rules/moderation.md`); it prints the scan times. No phone was attached
when the model changed on 2026-12-21. The command is in the test's header. On
the Medium_Tablet emulator that day the model loaded and answered, and two of
the three checks passed; the third failed, with a median scan of 9.4 s against
the 5 s budget (next item).
→ [features/image-moderation.md](features/image-moderation.md#the-client-pre-check)

### planned — the phones' NSFW scan on XNNPACK, in the pre-check's own isolate

Marqo's ViT-tiny does about 3.5 G multiply-adds a picture, twelve times
GantMan's MobileNetV2, and the phones run it on LiteRT's plain CPU kernels:
`Interpreter.fromAsset` with no options, one thread, through flutter_litert's
`IsolateInterpreter`. On the Medium_Tablet emulator (x86_64, two vCPUs, the
Intel Mac) a 2,400 × 1,800 picture took a median of 9.4 s on 2026-12-21, over
`kNsfwPrecheckBudget`, so the pick went on unchecked. The same file on the
XNNPACK delegate ran in about 1.0 s on two threads and 1.8 s on one, with the
same answer; two threads without XNNPACK changed nothing. flutter_litert keeps
delegates out of `IsolateInterpreter` (an interpreter created on one isolate and
run on another crashed with hardware delegates, fixed in its 0.1.0), so the way
in is to create the interpreter and its delegate inside the pre-check's own
worker isolate. That isolate would also answer a failed run with its error:
today a run that throws in `IsolateInterpreter`'s isolate never answers, and
only the time budget lets the pick through. Next step: the device test on the
Pixel 9a, as it is — the emulator is not a phone — then this change if the
phone's median is near the budget.
→ [features/image-moderation.md](features/image-moderation.md#the-client-pre-check)

### idea — the web pre-check's files from Cloudflare's cache

Cloudflare caches by file extension, and its default list has `.js` but not
`.onnx`, `.wasm` or `.mjs`: every browser's first upload field fetches the model
and the runtime's 14.8 MB `.wasm` from Railway, where NSFWJS's weight shards
(`.bin`) came from the edge. A Cache Rule on `/app/nsfw/*` would serve them from
the edge, but the files keep their names between releases, so a new model or
runtime would need a purge, or names that carry a version.
→ [features/image-moderation.md](features/image-moderation.md)

### in-progress — push notifications are code-complete but not provisioned

Two external blockers:

- The Android API key's `(package, SHA-1)` restriction **silently blocks token
  registration** — no error, no token.
- The APNs `.p8` has not been uploaded to Firebase.

The backend is safe unconfigured: with `FCM_PROJECT_ID` or
`FCM_SERVICE_ACCOUNT_JSON` unset, nothing is sent and nothing raises, and the
60-second poll behaves exactly as before. → [features/notifications.md](features/notifications.md)

### in-progress — translation is code-complete but switched off

Every layer ships dark (2026-10-07): `POST /translations` 404s and the app draws
no button until `TRANSLATION_PROVIDERS` is set. Switching it on is operator
work, in this order: run `scripts/backfill_source_lang.py` (dry run first) in
the Railway container; create the Azure Translator F0 resource and set
`AZURE_TRANSLATOR_KEY` / `_REGION`; add an OpenAI budget alert; deploy Privacy
2.3 and the help article **before** enabling (an undisclosed processor is a
GDPR breach); set `TRANSLATION_PROVIDERS=openai,azure`; smoke-test in `fr` and
`ar`; then update the App Store privacy label and Play Data safety for
Microsoft. Not yet done: a manual end-to-end run against real keys.
→ [features/translations.md](features/translations.md#operations)

### planned — the Google birthday half of the age gate is blocked externally

`user.birthday.read` is a **sensitive scope** requiring Google verification
review: a 100-test-user cap and an "unverified app" warning until it clears. The
consent-sheet fallback is what let everything else ship.

Two unticked store-compliance tasks ride along: **App Store privacy nutrition
label** and **Play Data safety** both need the date of birth declared. →
[features/legal-and-age-gate.md](features/legal-and-age-gate.md)

### planned — auto-generated per-itinerary OG preview images

The repo's **one real code-adjacent TODO**, `app/static/README.md:15`:

> TODO (Jira Ticket 3): Replace with dynamic per-itinerary preview images
> generated from the itinerary's cover image + title overlay.

The insertion point is already marked in `share_service.py:170`: *"1.
User-uploaded cover image (Phase 1 — this release). 2. Auto-generated map image
(Phase 2 — future) … Phase 2 map-image fallback goes here."* →
[features/sharing.md](features/sharing.md)

### idea — a leg's direction is never shown to readers

The leg form asks for a `direction` (200 characters, moderated with the rest
of the leg) and the server stores it, but no reader ever sees it: the trip
page's transit card shows the mode and the line, and the stop page's Transit
section the same. Found on 2026-12-04, while making a long line wrap. Showing
it — under the line, folded like the leg's thoughts — would make the field
worth filling in. → [features/transit-segments.md](features/transit-segments.md)

---

## Error-contract cleanup

### idea — 11 `AuthError` sites share one error code

All carry the default `code="auth_error"` (`auth_service.py` lines 212, 247, 417,
421, 518, 526, 529, 534, 583, 587). The client localizes by code, so these are
indistinguishable: "Google account has no email", "email already registered, use
your password", "reset link invalid", "verification link invalid", "no password
set", "current password incorrect", "can't reuse a recent password", "password
appeared in a breach".

**The last four all surface on the change-password screen and need different
UI.** → [features/authentication.md](features/authentication.md)

### idea — reachable `HTTPException` raises with no code

`follows.py:125` (409 already following / pending) · `itineraries.py:250` (400
stop not in itinerary) · `:491,502,547,559` (422 bad rank anchors) ·
`:1526–1578` (422 reorder validation, six distinct messages) · `:2172` (409
duplicate leg position) · `users.py:446,499` and `itineraries.py:2261` (400
`ImageProcessingError`, **user-facing and untranslated**).

### idea — `reject_follow_request` leaks what `accept` hides

`follows.py:338` answers **403 `cannot_reject_request`** where
`accept_follow_request` answers **404 `follow_request_not_found`** for the
identical condition — and the accept path carries an explicit comment saying 404
exists "to avoid leaking the existence of other users' requests". →
[features/follows.md](features/follows.md)

### idea — `POST /reports` answers `itinerary_not_found` for every target type

`reports.py:82`, including a `rating` or `user` target. Either deliberate
uniformity or a copy-paste; nothing records which.

---

## Unenforced invariants

### planned — a model docstring asserts a rule nothing checks

`models/transit_segment.py:5` — *"A TransitSegment lives strictly between two
adjacent stops (`from_stop.position + 1 == to_stop.position`)"*. The `position`
column was removed by `d5e6f7a8b9c0`, and `_require_stops_in_itinerary` checks
only itinerary membership. **Adjacency is enforced nowhere.** Either the comment
is stale or a check is missing. (Its sibling — `models/transport_leg.py:20`,
"deleting the last leg deletes the segment" — is enforced by `delete_leg` since
2026-09-26.) → [features/transit-segments.md](features/transit-segments.md)

### idea — `Stop.outgoing_segment` is one-to-one in the ORM, one-to-many in the data

`models/stop.py` declares `outgoing_segment` / `incoming_segment` with
`uselist=False` and the comment "at most one per stop", but the only constraint is
`UNIQUE(from_stop_id, to_stop_id)`. A stop before a track of parallel
alternatives legitimately has one segment into **each** of them, and the client
already treats it that way (`stop_detail_screen.dart` filters a list). Its one
reader was the public share page, which rendered one arbitrary segment per stop;
since 2026-10-19 that page shows a teaser and loads no stops, so **nothing reads
the relationship now** — the mismatch is latent and bites the next reader, who
should take `uselist=True` (and a decision on how a branch reads) rather than the
first row. Deletion is unaffected — the DB `ON DELETE CASCADE` removes the rest.
→ [features/transit-segments.md](features/transit-segments.md)

### idea — `moderate_or_422`'s documented precondition is not held

Its docstring says the caller "must not have added rows to the session", but
`require_edit_access` writes the lock heartbeat before the endpoint body runs, so a
rejected PATCH commits that write. Harmless in effect; the contract is wrong as
written. → [features/text-moderation.md](features/text-moderation.md)

### idea — the profile's image cache calls can fail a write that landed

`MyProfileNotifier`'s avatar and cover uploads seed the image cache with the new
bytes (`_refreshImageCache`: evict, then `putFile`) after the upload landed, and
its deletes clear the cache (`_evictImageCache`) before the delete is sent —
both straight through `CachedNetworkImage`/`NtripiImageCacheManager`. A cache
that throws turns a landed upload into an error the edit form reports, and
stops a delete before it is sent. Itinerary covers already go through the
best-effort `ImageCacheEviction` (2026-10-25); the profile's calls could do the
same, with the seed best-effort too. → [features/accounts-and-profiles.md](features/accounts-and-profiles.md)

### idea — the reloads the app starts with `ref.invalidate` can still blank a screen

A `refresh()` keeps content on screen through any failure but a refusal
(`ReloadKeepsContent`, 2026-10-25), and the guard test holds every one of them.
The reloads the app starts after a write whose answer cannot carry the result
go through `ref.invalidate` instead, outside both: the feed after a block or
unblock and my Following list after a follow (`profile_screen.dart`),
someone's Followers list and trips after an unfollow and their Following list
after a removal (`follow_actions.dart`), and the blocked users list after a
block or unblock (`ugc_actions.dart`, `blocked_users_screen.dart`). Riverpod keeps the
old value on screen while such a rebuild runs, but a failed one replaces it
with the error view. They target screens that are usually closed at that
moment; giving each provider a `refresh()` and calling it would close the gap.
→ [constraints.md](constraints.md)

---

## Moderation coverage (the 2026-11-08 audit)

Found while writing down the rule that the server moderates everything users
write (decisions.md 2026-11-08). The four gaps it found — the Google sign-up
username and photo, the words in a stop's map link, a trip's currency, and a
taken-down trip's title in notifications — were closed on 2026-11-09
(decisions.md). What is left:

### idea — a flagged @username cannot be hidden

Moderation blanks a profile's display name and bio (`user_service.py`
`public_profile_text`), never its username, and nobody can change a username, so
only a ban takes an offensive handle off the site. A design question for the
owner: a moderator forcing a new handle, or a neutral one shown while the
profile is hidden.

### idea — an automatic spam check

OpenAI's moderation has no spam category, so nothing flags spam until four
people report it (`REPORT_HIDE_THRESHOLDS`, `spam:4`). Not built: typed links
can no longer be stored or tapped anywhere, which is what spam is for. A
starting point if it is ever needed: send a text with heavy repetition to the
review queue (flag, never refuse).

---

## Policy calls left by the 2026-09-28 sweep

Found while debugging and verified in the code, but each is a decision rather
than a bug, so none was changed.

### idea — an anonymous IP counts again once its hash is scrubbed

`scrub_expired_ip_hashes` nulls hashes past the rate window, after which
`has_pending_report_by_ip` no longer sees the earlier report, and
`count_distinct_reporters` counts every hash-less row as one reporter "apiece" —
deliberately, so an attacker cannot age out evidence. The side effect: one IP can
reach a threshold by reporting once a day (`harassment:2` in two days). →
[features/content-reports.md](features/content-reports.md)

### idea — reviews by banned users stay visible and counted

The ratings page joins `User` but never checks `is_active`, and
`recalculate_rating` counts the stars. A banned owner's itineraries are hidden;
a banned rater's review is not. Hiding it also means recounting every itinerary
they rated at ban time. → [features/ratings.md](features/ratings.md)

### idea — a replaced itinerary cover keeps its URL

Itinerary covers use `cache_bust=False` by design (documented in
`.claude/rules/images-and-storage.md`), so a replacement reuses
`itineraries/{id}.jpg` and URL-keyed image caches (CachedNetworkImage, the
browser) keep the old picture until they expire. R2's `max-age=3600` bounds only
the CDN. → [features/image-pipeline.md](features/image-pipeline.md)

### idea — password reset skips the reuse and breach checks

`change_password` refuses a recently used or breached password; the email reset
path does not. And `forgot_password` does a write, a commit and a mail call only
when the account exists, so its latency leaks existence despite the
enumeration-safe body (`/web/appeal-request` has the same shape). →
[features/passwords-and-email.md](features/passwords-and-email.md)

### idea — smaller loose ends

- `create_appeal` does not check that the action is still in force; the feed
  hides lifted actions, but the endpoint accepts them.
- `jira_service._summary` collapses the whole message, not the first line its
  docstring promises.
- Deleting a transport leg has no confirmation or undo (`leg_form_dialog.dart`).
- A leg's thoughts, shown to readers since 2026-10-08, have no report target
  of their own — `ReportTarget` has no leg kind, so a viewer reports the stop
  or the trip. → [features/transit-segments.md](features/transit-segments.md)
- The client drops a leg's `note_type` on every segment save: no control writes
  it and `LegEditor.legToMap` omits it. Give it a control or retire the column.
  → [features/transit-segments.md](features/transit-segments.md)
- A request that reaches Railway directly, bypassing Cloudflare, can forge
  `CF-Connecting-IP` as easily as `X-Forwarded-For` — closing that is edge
  configuration (restrict the origin to Cloudflare), not app code. →
  [features/web-and-platform.md](features/web-and-platform.md)

---

## Design consistency

### planned — replace the remaining copies of shared chrome

The radius scale ([decisions](decisions.md), 2026-10-28) made every corner a
token, so these copies can no longer drift on their corners. Everything else in
them can: margins, insets, borders. The rules forbid each of them
(`.claude/rules/flutter/ui.md`), and each differs a little from the widget it
copies, so replacing them is a structural change, not a find-and-replace:

- `stop_detail_screen.dart`'s private `_SectionCard` (one child,
  `Clip.antiAlias`) and `_SectionLabel` (16 from the edge instead of 22, and it
  uppercases itself) → `SectionCard` / `SectionLabel`.
- About 14 inline look-alikes of `SectionCard` — a `Container` with
  `nt.surface`, `nt.border` and `NtripiRadius.card` — e.g. the trip page's stop
  list, `ratings_page_screen.dart`, `profile_settings_sheet.dart`,
  `leg_form_dialog.dart`, `open_in_maps_sheet.dart`, `editors_screen.dart`,
  `visibility_screen.dart`, `bug_report_sheet.dart`.
- `_ErrorBanner`, copied into `login_screen.dart`, `register_screen.dart`,
  `forgot_password_screen.dart` and `accept_terms_screen.dart`.
- 22 per-call `OutlineInputBorder` copies of `inputDecorationTheme` (e.g.
  `stop_form_screen.dart`, `map_picker_screen.dart`, `visibility_screen.dart`,
  `language_picker_sheet.dart`).
- 8 hand-rolled 36×4 drag handles where `.claude/rules/flutter/ui.md` asks for
  `showDragHandle: true`: `google_tos_consent_sheet.dart`,
  `legal_doc_sheet.dart`, `stop_form_screen.dart` (place type),
  `itinerary_form_screen.dart` (currency), `recommended_period_screen.dart`,
  `language_picker_sheet.dart`, `profile_settings_sheet.dart`,
  `duration_picker_sheet.dart`.

### idea — spacing tokens

The geometry scale in [constraints.md](constraints.md) keeps two spacing values
beside the radii — card margin 16, label inset 22 — and both are still typed at
every call site. A token for each, held by a guard like
`radius_scale_guard_test.dart`, would do for spacing what `NtripiRadius` did for
corners. Not built: the 2026-10-28 change was scoped to corners.

### idea — a profile's cover and photo are unlabelled for a screen reader

A trip's cover is a button named "Cover image" whose screen-reader tap opens
the photo viewer from the centre ([decisions](decisions.md), 2026-11-07). A
profile's cover (`ProfileHero`'s tap layer, `profile_chrome.dart`) and photo
(`onAvatarTap`) open the same viewer through a bare `GestureDetector`: a screen
reader hears a tap target with no name, and its tap reaches `onTapUp` with no
position, so the viewer grows out of the top-left corner. Not built: the
2026-11-07 change was scoped to the trip's cover. Both taps branch — the cover
to the visited-places map when there is none, the photo to the add-photo hint
— so each needs its own label rather than one shared wrapper.

### idea — the duplicate-stop warning in the stop form may run edge to edge

A bug spotted during the radius sweep, not yet checked on a device: the warning
shown when a new stop duplicates one already in the trip
(`stop_form_screen.dart`, "Duplicate warning") has a top margin and no side
margin, while the widgets around it pad themselves 16 in — so it likely runs to
both edges of the form.

### ~~idea — the Register header overflows at very large text~~ — done 2026-12-04

Found on 2026-11-03 by a widget test, and older than the change that found it.
`register_screen.dart:130` lays the back button, logo, theme picker and language
picker in one `Row` with nothing flexible, and the app does not limit text size.
Measured with DM Sans (the flag taken at its usual 1.25 em), the row needs about
266 px at normal text, which every phone has. It overflows past about 1.95× on a
390 px phone, 1.58× on 360 and 1.07× on 320, and the language pill runs off the
edge. iOS's accessibility sizes and Android's largest font size reach those
scales. `accept_terms_screen.dart:92` has the same row without the back button,
so 48 px more room. The login screen avoids it by giving the pickers their own
row. Under test the row overflows on anything narrower than 393 px at normal
text, because the test font draws "Tripi" at 102 px rather than 44. Fixed
2026-12-04: `AuthHeader`, shared by Register and the terms gate, stands the
pickers under the logo when the row cannot hold them, and a field's label wraps
beside its "?" (`AuthFieldLabel`) ([decisions.md](decisions.md)). →
[features/authentication.md](features/authentication.md)

### idea — the side bar on reading pages

On a wide window the tabs' side bar shows on the shell's screens only; a trip,
a stop, ratings and another person's profile stay full-screen pages with a back
arrow, as on a phone (decided 2026-11-07). Keeping the bar there would let a
reader move between tabs without going back. It needs navigation above the
router — those routes sit outside the shell on purpose, since nesting them
froze the app — and guards so a click cannot leave a trip in edit mode or a
form with unsaved text. → [features/web-and-platform.md](features/web-and-platform.md)

### idea — sort and filter the feed by a trip's length

Since 2026-11-09 a trip can carry its author's recommended time to spend
(`recommended_duration_min`), and every list shows a trip's length as
`TripLength.of` decides it. Nothing sorts or filters by it yet: "a weekend",
"under a week" would need the feed query to order on the same rule — the
author's minimum, else `total_duration_min` — and an index to keep it cheap.

### idea — a wide trip layout with the map beside the stops

Every screen keeps to the 600 px column (2026-11-07). The trip page is the one
screen a wide window could serve better — its Map view beside the stops instead
of behind a toggle — and that belongs in a layout of its own, not in a wider
column for every screen. → [features/web-and-platform.md](features/web-and-platform.md)

### idea — the cover's shading does not follow a very tall title

Since 2026-12-04 the trip page's cover grows with its title, from 240 px. Its
gradient stretches with it — dark at the top and the foot, clear in the middle
— so past about six lines of title (very large text, or a long title in
German) the upper lines sit over the clear middle, where a light photo leaves
them hard to read. A shade that follows the title's own height would keep the
whole title on a dark ground. → [features/itineraries.md](features/itineraries.md)

---

## Dead and unread code

### planned — retire `POST`/`DELETE /itineraries/{id}/image`

Since 2026-10-21 the app changes an itinerary's cover only through the form
routes (`POST /itineraries/form`, `PATCH /itineraries/{id}/form`), which check it
with the fields under the edit lock and `If-Match`. The pair stays, unchanged,
because builds already installed upload through it — and a build that still does
keeps the 412 described in [decisions.md](decisions.md). Remove both routes,
their `OWNER_ONLY` rows in `test_edit_guard_coverage.py` and their tests once no
build in testing calls them; the request-timing log at `SLOW_REQUEST_LOG_MS=0`
shows whether anything still does. Do not "fix" their 412 with
`set_preserving_etag` in the meantime — that was the rejected alternative.
→ [features/image-pipeline.md](features/image-pipeline.md)

### idea — delete `segment_form_screen.dart`

The entire file body (line 12 onward) is wrapped in a `/* */` block, with
`//--TODO: In the future we could consider deleting this from because no need of
it.` above it. **The only commented-out code block in all of `lib/`.** Left
behind by `7025987` (2026-05-05, *"bypass the concept of segement"*). Its two
apparent references are prose mentions in comments. →
[features/transit-segments.md](features/transit-segments.md)

### idea — a decorative message button with no action

`features/profile/presentation/widgets/follow_action_row.dart:39` — *"Decorative
message button placeholder — not yet wired to a route."* A 46×46 mail-icon
`Container` with no `onTap` ships to users. Either wire direct messaging or remove
the affordance. → [features/accounts-and-profiles.md](features/accounts-and-profiles.md)

### idea — four backend endpoints have no client

`GET /itineraries/{id}/segments` (Flutter reads segments from the detail payload)
and the three `/legs` writes (the segment PATCH does a full replace). Documented
as "for future API consumers" in `api_endpoints.dart:199` and
`social_api/README.md:328`, but there is no public API programme. Also
`GET /users/by-username/{username}`, a functional duplicate of
`GET /users/{identifier}`.

### idea — written-and-never-read columns and helpers

| Thing | Note |
|---|---|
| `security_audit_log` | holds six `event_type` values; **no endpoint, admin lane or query in `app/` reads the table** |
| `refresh_tokens.rotated_to` | written at rotation, documented "informational" |
| `refresh_tokens.user_agent` | captured for a **"list active sessions" UI** its docstring anticipates, which does not exist |
| `Storage.exists()` | on the ABC, implemented by both backends, **no caller anywhere** |
| `ResetPasswordRequest` (`schemas/auth.py:141`) | defined, referenced by no router or test |
| `MODERATION_LOG_SYSTEM_ACTIONS`'s `"recheck"` | permitted by the CHECK; nothing writes it |

---

### idea — the browser AVIF re-encode can go once Flutter decodes AVIF in Chromium

`core/media/browser_reencode_web.dart` re-encodes a picked AVIF to PNG because
Flutter 3.44.2's web engine sends AVIF to WebCodecs' `ImageDecoder`, which Edge
157 refuses outright ([decisions.md](decisions.md)). Re-test after every Flutter
upgrade by picking an AVIF in Edge with the re-encode bypassed: `a09e37c28f9`,
which landed after 3.44.2, rewrites web image decoding. Until then the re-encode
stays. → [features/image-pipeline.md](features/image-pipeline.md)

## Operations and compliance

### ~~in-progress — staging, and releases through a pull request (operator rollout)~~ — done 2026-12-11

The dashboard half followed the code the same day: staging's photo bucket,
variables, first deploy and address, the first release through a pull request
(`0e535f0`), then production's *Wait for CI* and its health check. Both servers
were checked from outside. The one thing not seen then, a production deploy
waiting for the tests, showed at the next release that evening: *Waiting*, then
live. →
[features/web-and-platform.md](features/web-and-platform.md#how-a-change-reaches-production)

### idea — production still accepts a web app run from `localhost:5555`

Its `ALLOWED_ORIGINS` holds `http://localhost:5555` beside `https://ntripi.app`,
the one value [constraints.md](constraints.md) gives. `scripts/prod.sh` and the
VS Code entry "Ntripi — Production" need it in Chrome: they run local code
against real users' data, which staging now replaces. Remove it from the
variable, and the script with it. Phones are not affected.

### idea — staging's pages show production's preview picture

`home.html` and `_base.html` type `https://ntripi.app/static/ntripi-og-default.png`
into their preview tags. It is the same file today, so nobody sees a difference.
`share_service.default_preview_image_url()`, which the share pages use, builds
the address from `SHARE_BASE_URL`. →
[features/web-and-platform.md](features/web-and-platform.md#known-gaps--todos)

### idea — go back to the previous version after a release with a migration

Railway's Rollback starts the older image, whose `alembic upgrade head` does not
know the revision the database is at, so the server never starts. Today such a
release can only be fixed forward. Two ways out: keep every migration compatible
with the version before it and skip the upgrade when the database is ahead, or
downgrade by hand first. →
[features/web-and-platform.md](features/web-and-platform.md#how-a-change-reaches-production)

### idea — the staging app beside the store app on one phone

Both are `com.ismailkarroud.ntripi`, so a phone holds one of them, and on Android
the Play version must be uninstalled first (another signing key). A second app
ID would fix it, with its own Firebase apps and Google sign-in clients.

### planned — the web build's Flutter image stopped at 3.44.0

The Dockerfile builds on `ghcr.io/cirruslabs/flutter:stable`, which has not moved
since 3.44.0 (checked 2026-12-11), while the Mac builds the phone apps with
3.44.2. It works today. A package that needs a newer Flutter would break the web
build, and therefore every deploy. Pin a version, from an image that is still
updated or by installing Flutter in the build stage, together with the next
Flutter upgrade.

### planned — before launch: Ntripi in every EU country's store, no Cloudflare country rule

The Geo-blocking Regulation, (EU) 2018/302, counts an app as an online interface
(recital 18), so a store listing that leaves out an EU country limits access by
place of residence (Art. 3). Two dashboard checks, neither visible from the repo:
Play Console → Production → Countries / regions and App Store Connect → Pricing
and Availability include all 27 EU countries; Cloudflare holds no WAF custom rule
and no IP Access rule on a visitor's country. The web app at `/app/` opens from
everywhere, which softens a missing store but does not cure it.
→ [constraints.md](constraints.md)

### idea — a deploy reaches returning web browsers up to four hours late

`/app/main.dart.js` and `flutter_bootstrap.js` carry no content hash, and the
origin sends static files no `Cache-Control`, so Cloudflare's browser TTL
(`max-age=14400`) applies. A browser that loaded the app in the four hours before
a deploy keeps running the previous build until its copy expires. On 2026-11-07
the owner tested an AVIF on a build from before `94f5497` this way, after it had
been deployed. `_SPAStaticFiles` (`main.py`) sends `no-cache` for `index.html`
only; its comment assumes content-hashed assets, which Flutter's web build does
not produce. `Cache-Control: no-cache` on the app's static files (ETag
revalidation answers 304 when nothing changed) would close it.

### ~~planned — `media_pipeline_spec.md` §5: eight unticked operator steps~~ — done 2026-12-12

R2 bucket + token · proxied custom domain · enable CSAM Scanning · Railway vars ·
run `scripts/migrate_to_r2.py` · verify and detach the Railway volume · fill in
the runbook counsel block · **optional: register with NCMEC as an ESP**.

Done 2026-12-12, but for the last two: the owner confirmed the first four on
2026-12-09, the backfill was not needed (no stored address pointed to
`/uploads`), and the volume is detached from the API in both environments, so
the move to R2 is now one-way. The counsel block is the next item, the NCMEC
registration an idea below it. → [decisions.md](decisions.md)

### planned — `csam_response_runbook.md` needs counsel sign-off

**§6 is a six-row decision table with an unticked `Signed off ☐` column** —
reproduced in [decisions.md](decisions.md). Line 23: *"Get counsel to review §6
before going live — the stances there are engineering defaults, not legal
advice."* §5's counsel contact block is an empty fill-in form, and **§7's six
readiness boxes are all unticked**, including *"Calendar reminder for a quarterly
dry run"*. → [features/content-reports.md](features/content-reports.md)

### idea — register with NCMEC as an ESP

The pipeline spec's last step, and optional: Cloudflare's CSAM tool works
without it, but our own filings, still ours on every match, would go through a
better portal (`media_pipeline_spec.md` §5, step 8).

### idea — delete the old photo volume, `ntripi-volume`

Detached from the API in both environments on 2026-12-12 and kept, so nothing
was lost. Nothing reads it: no stored address points to `/uploads`. It may still
hold photos of accounts deleted since the move to R2, which account deletion
promises to erase. The owner's call, after a few weeks: a deleted volume can be
restored for 48 hours only, and a delete may reach both environments at once —
never with `railway volume delete`, whose request names no environment. →
[decisions.md](decisions.md)

### ~~planned — four Google profile photos on production are still Google's addresses~~ — done 2026-12-13

On 2026-12-12 four profile photos on production pointed to
`lh3.googleusercontent.com`: accounts made with Google before 2026-11-09, when
sign-up started copying the photo. Until `scripts/copy_google_avatars.py` runs
(dry run first, inside the production API), they skip our image scan and
Cloudflare's CSAM scan, and Google can change them at any time. →
[features/google-sign-in.md](features/google-sign-in.md)

Done 2026-12-13: the script ran inside the production API (`railway ssh`), a dry
run first. All four photos were copied and none removed, a second dry run found
none left, and each copy answers from `images.ntripi.app` through Cloudflare.

### idea — the in-app deletion does not wait for a legal escalation

The web route at `/delete-account` defers an erasure while an escalation holds
the account and lets the sweep finish it; `DELETE /users/me` still erases at
once, keeping only the images, because its answer is what installed builds
parse. Aligning it needs a new answer (a 202 with a code) and app copy for it
in six languages. → [features/account-deletion.md](features/account-deletion.md)

### idea — the app's delete screen says "all personal data"

`deleteAccountBullet1` ("Your profile and all personal data") promises more than
deletion does: since Privacy 2.6 the policy says a moderator's decision keeps a
copy of what it concerned, an account's email address and username included. The
string ships with the binary, in six `.arb` files, so rewording it waits for an
app release. → [features/account-deletion.md](features/account-deletion.md)

### idea — no operator erase for someone who lost the mailbox

The web route proves the request with a link to the account's address. Someone
who can no longer receive mail there can only write to privacy@, and erasing
for them takes SQL. An `/admin` action running `account_service.erase_account`
behind a typed confirmation would close it.
→ [features/account-deletion.md](features/account-deletion.md)

### idea — three per-event operator emails still inline their guard

`report_service`, `bug_report_service` and the image-flag email in
`moderation_service` each write their own `OPERATOR_EMAIL` check; the deferred
account deletion uses `operator_alerts.email_operator`. Moving the three onto
it removes the copies (the image-flag one builds its body on the loop and sends
on a thread, so it needs care). → [constraints.md](constraints.md#shared-helpers-dry)

### planned — counsel: how long a deletion may wait, and what to say

A web deletion held by a legal escalation waits until the escalation closes,
and the requester is told only that it will happen. GDPR Art. 12(3)–(4) set a
month (extendable) for an answer and expect reasons for not acting; what a
legal hold allows us to say is for counsel. Railway's backups (Pro since
2026-12-09: daily, weekly and monthly, the oldest kept 89 days) keep an erased
account until they expire, and a restore brings it back; the Privacy Policy, which
says deletion "permanently removes" the data, does not mention backups — a
sentence in six languages and a `PRIVACY_VERSION` bump, for counsel. →
[features/account-deletion.md](features/account-deletion.md#open-questions)

### ~~planned — the Privacy Policy puts Delete account "under Security"~~ — done 2026-12-13

§10 and §11, in all six languages, send the reader to the profile's edit screen
"under Security". The screen shows Delete account under **Danger zone**, and
shows Security only on an account with a password. The help centre was
corrected on 2026-12-09. The policy waits for its next revision, with the
backups sentence above, because each change means six languages and a
`PRIVACY_VERSION` bump. → [features/account-deletion.md](features/account-deletion.md)

Done 2026-12-13 in Privacy 2.8, with the email change, in six languages; the
backups sentence stays with counsel (the item above).
`test_privacy_names_the_apps_own_labels` now reads the app's labels from the
.arb files, so the policy cannot point at a section the screen does not show.

### planned — legal translations need counsel review

Three documents × six languages. English is authoritative and every other
language carries a prevailing-language clause, which bounds the exposure in the
meantime. → [features/legal-and-age-gate.md](features/legal-and-age-gate.md)

### ~~planned — two build values hardcoded in the Dockerfile~~ — done 2026-12-11

`API_BASE_URL` and `SHARE_BASE_URL` were typed in the Dockerfile, so a staging
image would have held a web app that talks to production. Both now come from the
build argument `SHARE_BASE_URL`. →
[features/web-and-platform.md](features/web-and-platform.md#the-image)

### planned — revoke the old build-time Maps Embed key

Builds installed before 2026-10-31 still embed maps with the key compiled into
them, which is in git history. Once those builds have aged out, delete that key
in Google Cloud; the server's new key is the only one in use.
→ [features/places-and-maps.md](features/places-and-maps.md)

### planned — a geocoder that can carry real traffic

The OpenStreetMap search runs on the public Nominatim server, whose limit of
one request per second applies to the whole app, not to each user. It now
searches only on submit, as the policy requires, but launch traffic would
still exceed it: self-host Nominatim (or Photon), or move to a paid OSM
geocoder, before then. → [features/places-and-maps.md](features/places-and-maps.md)

### idea — search-as-you-type on the OSM side

Photon (komoot) is an OSM geocoder built for typing suggestions, which Nominatim
forbids. Considered and set aside on 2026-10-31: a new third party to name in
Privacy, on a free public server with no guarantees.

### idea — the Google Maps logo under Google's suggestions

Google's Places policies ask for the Google Maps logo where space allows and
accept the text "Google Maps" where it is short; the stop form shows the text.
The logo assets (light and dark) are not vendored.

### idea — bug-report screenshots can capture Google's suggestions

A screenshot taken while Google's suggestions are on screen keeps their text
for as long as bug reports are kept (`BUG_REPORT_RETENTION_DAYS` after closing).
User-initiated and short-lived, but it is the one place Google content can be
stored.

### planned — `.env.example` does not list every setting

15 are missing (counted 2026-12-11). **Six of them are validator-backed**
(`NOTIFICATION_*`, `EDIT_LOCK_*`, `APP_OPEN_HOST`), so an operator has no
discoverable way to learn constraints that will refuse to boot. Full list in
[constraints.md](constraints.md#envexample-does-not-list-every-setting).

### ~~idea — `POST /waitlist/join` has no rate limit~~ — done 2026-12-13

Every other public POST does. Its body schema is also the only one defined inline
in a router rather than in `schemas/`.

Done 2026-12-13: the route is gone with the waitlist (`decisions.md`, "The
homepage's waitlist is removed").

### idea — transitive dependencies resolve fresh on every build

`requirements.txt` pins only top-level packages and the Dockerfile runs a plain
`pip install -r`, so every Railway build installs the newest versions the
dependencies allow. FastAPI 0.135.1 asks only for `starlette>=0.46.0`: on
2026-10-07 the image resolved **Starlette 1.7.0** while the dev venv tested
0.52.1, and 27 other transitive packages differed (cryptography 46 → 50,
websockets 16 → 17, …). The suite happened to pass against that resolution
(1898 passed), but nothing keeps the next build's set equal to the tested one. A
constraints file generated from the tested venv and installed with `-c` would
make the image reproducible. → [web-and-platform.md](features/web-and-platform.md)

### planned — Android builds on built-in Kotlin, with the next Flutter upgrade

Flutter 3.44 warns on every Android build that the app applies the Kotlin
Gradle Plugin, which "will cause build failures in future versions of Flutter"
(no date given). Flutter's guide says built-in Kotlin needs AGP 9 and Flutter
3.47 or later; the app is on Flutter 3.44.2 and AGP 8.13.2. The plugin that
blocked it, `shake`, is gone (decisions.md, 2026-12-07). With the upgrade:
- AGP 9 and the Gradle version it requires;
- in `android/app/build.gradle.kts`, remove `id("kotlin-android")` and replace
  `kotlinOptions` with `kotlin { compilerOptions { jvmTarget = JVM_17 } }`; drop
  the KGP declaration from `settings.gradle.kts` if the guide allows;
- `android.builtInKotlin=true` in `gradle.properties` (and decide
  `android.newDsl`);
- rework the root `android/build.gradle.kts` block that names `KotlinCompile` and
  `BaseExtension` (it pins every module to Java/Kotlin 17 for the plugins still
  on Java 11 or 1.8 — `vibration`, `jni`, `jni_flutter`, `geolocator_android`;
  `tflite_flutter`, which it was written for, left on 2026-12-19, and its
  successor `flutter_litert` pins 17 itself and is ready for AGP 9), since KGP
  leaves the build classpath;
- confirm the build no longer lists any plugin that applies KGP.

### idea — Remove CocoaPods from the iOS project

Since `flutter_litert` replaced `tflite_flutter` (decisions.md, 2026-12-19),
every iOS plugin is a Swift package and `ios/Podfile.lock` lists only
`Flutter`; CocoaPods' trunk is read-only since 2026-12-02. Every iOS build still
runs `pod install`, and Flutter says so: "All plugins found for ios are Swift
Packages, but your project still has CocoaPods integration … Removing CocoaPods
integration will improve the project's build time." Its steps, for this
project's Podfile, which it calls non-standard:
- `pod deintegrate` in `ios/`, then delete `ios/Podfile` and `ios/Podfile.lock`;
- remove the `#include? "Pods/Target Support Files/Pods-Runner/…"` line from
  `ios/Flutter/Debug.xcconfig` and `ios/Flutter/Release.xcconfig`;
- keep the iOS 15.0 floor, which the Xcode project already sets
  (`IPHONEOS_DEPLOYMENT_TARGET`), not only the Podfile's `platform` line;
- confirm a release archive and `integration_test/nsfw_precheck_device_test.dart`
  on an iPhone afterwards.
A plugin added later that has no Swift package would bring CocoaPods back.
→ [image-moderation.md](features/image-moderation.md)

### idea — Redis-backed rate limiting, gated on horizontal scaling

The in-memory store is documented as single-instance-only in **four** places
(`limiter.py:12`, `main.py:219`, `social_api/README.md:535`, the
**Rate limiting** rule in `.claude/rules/backend/http-and-config.md`), plus
the operator-alert throttle (`operator_alerts.py:30`). Nothing records the
threshold at which it becomes necessary.

### idea — reporter reputation weighting

`report_service.py:41` names the feature, says "when it arrives", and
pre-designates the insertion point: *"it belongs in `_effective_threshold`, which
is the only place that decides how many reporters are 'enough' — nothing else
needs to change."* → [features/content-reports.md](features/content-reports.md)

### idea — admin provisioning UI

`models/user.py:80` — *"Set manually via SQL — there is no API or UI to promote a
user (single-operator model)."* Needed when a second operator exists.

### idea — outbound email authentication

The `temporal-wondering-walrus` plan (which shipped as `428088c`, 2026-08-30,
wiring the four `@ntripi.app` mailboxes into the app) also flagged **incomplete
SPF / DKIM / DMARC** on the sending domain. Whether that half shipped is not
visible from the repository — it is DNS state. → [constraints.md](constraints.md#mailboxes)

### idea — a password reset ends sessions only at their next renewal

`auth_service.reset_password` revokes every refresh token, so each device signs
out when it next renews its session; its access token keeps working until it
expires (`ACCESS_TOKEN_EXPIRE_MINUTES`, 15 by default, 1440 in the Railway list
`.claude/rules/deployment.md` gives), and its push registration stays. A reset
after a break-in is the case where that matters.
`user_service.sign_out_everywhere` (2026-12-13, the email change) ends them at
once; the password change would need the same minus the current device, whose
new tokens already carry the raised version, though its push registration
cannot be told from the others'. The owner's call. →
[features/authentication.md](features/authentication.md),
[features/passwords-and-email.md](features/passwords-and-email.md)

### planned — before Ntripi is run from Morocco: Law 09-08

The owner will soon run Ntripi from Morocco, and Moroccan Law 09-08 then
applies in full (Art. 2.2.a); the GDPR keeps applying to EU users (Art. 3(2)).
Before processing starts there:
- ~~a register of processing activities (GDPR Art. 30), which is also what the
  CNDP declaration asks for (Art. 15)~~ — done 2026-12-15:
  [reference/processing-register.md](reference/processing-register.md), with
  the filing kit; its OPEN QUESTIONS are the owner's to answer;
- the CNDP declaration (form F-211), filed so its receipt exists on the first
  day, and the transfers (form F-118): EU destinations notified, the US
  processors authorised or covered by explicit consent at sign-up (Arts.
  43–44) — the owner's, with the kit;
- a Moroccan lawyer on offence data (Art. 49: legal escalations, illegal-image
  match records, the sign-up block list), on the GDPR representative in the EU
  (Art. 27), on the governing-law clause (Terms §16) and on the five years
  moderation records now last;
- each processor's data-processing agreement (Art. 23);
- then the policy: §1 the Moroccan details and the receipt numbers (also under
  the sign-up form), §11 the 10-day correction deadline and the CNDP in place of
  the Belgian authority, §13 the transfer basis, §14 the warning that data sent
  over open networks can travel without security guarantees.

Law 09-08 in full, the CNDP's forms and a checklist for changes are the
`moroccan-law-09-08` skill (`.claude/skills/moroccan-law-09-08/`, 2026-12-15).

→ [features/legal-and-age-gate.md](features/legal-and-age-gate.md),
[reference/processing-register.md](reference/processing-register.md),
[decisions.md](decisions.md)

### ~~planned — how long moderation records and reports are kept~~ — done 2026-12-15

Done 2026-12-15 (Privacy 2.10): the owner chose a variable,
`MODERATION_RECORD_RETENTION_YEARS`, at most the five years §10 now promises.
While an account, trip or review exists its records stay; once it is gone the
sweep deletes its moderation-log rows, the reports about it and a trip's cover
kept as evidence, five years after the newest of them. Whatever a legal
escalation names stays — still a lawyer's question, in the Morocco entry
([admin-and-appeals.md](features/admin-and-appeals.md)). The plan was:

Three tables keep personal data with no end date: `moderation_log` (an
operator's row keeps a copy of what it decided about — a text, or a deleted
account's email address and username), `content_reports` (the reason and the
reporter's note; the IP hash is cleared after a day) and `legal_escalations`.
Privacy §10 says moderation decisions are kept "without a time limit". The GDPR
(Art. 5(1)(e)) and Moroccan Law 09-08 (Art. 3.1.e) ask for a period. The owner
decides it, ideally with a lawyer; `moderation_log.content_snapshot` is then
cleared that long after the decision once the account is gone, the decision
rows stay, and a known-illegal-image match stays as it is.
`test_retention_coverage.py` lists the three as kept and points here. →
[features/admin-and-appeals.md](features/admin-and-appeals.md),
[features/content-reports.md](features/content-reports.md)

### ~~idea — two purges run only when the next row is written~~ — done 2026-12-15

Done 2026-12-15: the sweep runs both too (`moderation_service.purge_expired_logs`,
`report_service.scrub_expired_ip_hashes`), with step 4 of the Morocco plan. The
idea was:

`image_moderation_logs` loses its rows past `moderation_service.LOG_RETENTION`
(90 days) when the next image is scanned, and an anonymous reporter's IP hash is
cleared by the next anonymous report once a day has passed
(`report_service.scrub_expired_ip_hashes`). Without a next scan or report, a row
stays past its window. Running both from the sweep as well would hold the
window whatever the traffic; the image half touches the code that keeps a
known-illegal-image match, so it is a change of its own. Found while writing
`test_retention_coverage.py` (2026-12-13). →
[features/image-moderation.md](features/image-moderation.md),
[features/content-reports.md](features/content-reports.md)

---

## Translation

Deferred when "See translation" shipped (2026-10-07). →
[features/translations.md](features/translations.md)

### idea — DeepL as a third engine

`translation_providers.py` takes a new engine as one class plus a
`_FACTORIES` entry and a name in `TRANSLATION_PROVIDER_NAMES`. Azure already
covers the fallback role at no cost, so there was nothing to gain yet.

### idea — a translation language other than the app's

The target is always the app language, on both sides. A reader who wants the
app in English but trips in Spanish has no way to say so. Translations are
already wrapped in a `Directionality` by their own language, so the client
would render one correctly.

### idea — stop names

Excluded because nothing records whether the author typed a name or the form
imported it from Nominatim or a Google Maps link — translating an imported
place name breaks the match with signs and maps. Needs a provenance column on
`stops` first.

### ~~idea — leg notes for viewers~~ — done 2026-10-08

`transport_legs.notes` is translatable on the server, but only
`leg_form_dialog.dart` ever shows leg notes. Showing them to viewers comes
first; the client half of translating them follows, and `TransportLeg` gains
its `sourceLang` then. Done 2026-10-08: readers see a leg's thoughts on the
trip page and the stop page, translated with the trip's or the stop's group,
and `TransportLeg` carries `sourceLang`. →
[features/transit-segments.md](features/transit-segments.md)

### idea — the surfaces that still show originals

Saved, profile and shared-with-me lists (the feed alone carries
`title_translation`); the profile bio (not in the registry); the public
`/share/*` page (signed-out visitors get nothing, by decision).

### idea — originals laid out by their own language

An Arabic review in an English app renders left to right. Only translations
are wrapped by their language; originals take the app's direction. The
detected `source_lang` is already on every row.

### idea — a "translate" button in `/admin`

Moderators read reports in languages they may not speak. It would need its own
budget line, since it is not a reader's quota.

### idea — expiry for cached translations

Rows live as long as their source text. A TTL would let a better model replace
old answers; nothing needs it yet.

### idea — Microsoft attribution

Microsoft *recommends* a "Translated by Microsoft" line on Azure output; it is
not required. The client does not know which engine answered a field (the
`provider` key is parsed but not shown).

### idea — three-letter spoken-language codes

Profile `languages` allow 2–3 letter codes; lingua returns ISO 639-1. A reader
who listed a three-letter code never matches, so the feed shows them the
translated title.

### idea — Simplified and Traditional Chinese

lingua reports `zh` without telling them apart, and `zh` is the one Chinese
target (`zh-Hans` at Azure). A reader of the Simplified app gets no toggle on
Traditional text detected as `zh`.

---

## Follows

### idea — a "Follows you" label on profiles

`UserPublicProfile.follows_you` (2026-10-18) exists so the ⋯ menu offers
**Remove follower** only when it applies. The same flag could label a profile
"Follows you", as most social apps do — nothing renders it yet. →
[features/follows.md](features/follows.md)

### idea — the follow lists refresh only when pulled

Accepting a request takes it off the requests section but does not add the
person to ALL FOLLOWERS until a pull-to-refresh, and following someone from
their profile does not refresh their Followers list or the trips shown on their
profile. The row actions sync every cache they touch (`follow_actions.dart`);
these two older paths were left as they were. →
[features/follows.md](features/follows.md)

### idea — the Decline ✕ pill has no accessible label

`_ActionPill` became a `Semantics` button on 2026-10-18 and the new row pills
announce whom they act on, but the Decline pill on a request row is icon-only:
a screen reader hears "button" and not whose request it declines. Needs a
`declineRequestSemantics(username)` key in the six `.arb` files. →
[features/follows.md](features/follows.md)

---

## Roadmap

### idea — the three features named in the root README

`README.md:283`, the only explicit roadmap line in the repository:

> Upcoming: posts feature, real-time feed, native app store distribution.

- **Posts** — no schema, no endpoint, no screen. Entirely unstarted.
- **Real-time feed** — the current feed is a paginated poll. Would need a push
  channel; FCM exists but is scoped to notifications.
- **Store distribution** — Android is on Google Play. Every download button on
  the web follows `APP_STORE_URL` / `PLAY_STORE_URL` (the share pages since
  2026-10-18, the homepage, the help CTA and the web app's banner since
  2026-12-09), so the App Store's launch day is setting `APP_STORE_URL`; until
  then a tap on the App Store button says the app is coming soon there.

### idea — Order by distance through Google Routes (measures Google picks)

Order by distance works in straight lines on the device, from coordinates a stop
stores itself, so a Google pick or a Google Maps link is never measured: it stays
after the track before it. Google's Routes API can reorder the stops itself
(`computeRoutes` with `optimizeWaypointOrder`): real driving, walking or cycling
distance, and it takes place IDs, so Google picks would count too.

Why not now: it needs the backend (the key never ships in an app), a per-user
cap, and a Privacy Policy line in all six languages naming what goes to Google.
It is billed as "Routes: Compute Routes Pro": 5,000 free a month across all
users, then $10 per 1,000, with at most 25 stops between start and end
(Google's price list, checked 2026-11-14). Rejected for the first version by the
owner, who wanted it free and on the phone. →
[features/order-by-distance.md](features/order-by-distance.md)

### ~~planned — the homepage's store buttons follow the store URLs at launch~~ — done 2026-12-09

The share pages send their download buttons to `APP_STORE_URL` / `PLAY_STORE_URL`
once set, but `home.html`'s three download buttons still open the waitlist, and
its `#get-the-app` hash handler — what the help CTA and the share pages' nav
button land on — opens the waitlist too. On launch day those should read the same
settings, or the share pages and the homepage disagree about whether the app can
be installed. → [features/app-links.md](features/app-links.md)

Done 2026-12-09: the homepage's store buttons, badge and `#get-the-app` read the
same settings, and the web app's banner too (`decisions.md`, "Every download on
the web follows the store URLs").

### idea — open the shared trip after installing (deferred deep linking)

Installing the app from a share page does not open the shared trip on first
launch. Android can carry it through the Play Store URL's `referrer` and the Play
Install Referrer API; iOS has no equivalent without a third-party attribution
service or the clipboard, both of which bring privacy questions of their own.
Until then the share page, once a store is live, tells a phone visitor to tap
the link again after installing — the same link then opens the app. →
[features/app-links.md](features/app-links.md)

### planned — image keys nobody can guess (share teaser, step 2)

Covers and avatars are stored at keys derived from published ids
(`itineraries/<trip id>.jpg`, `avatars/<user id>.jpg`, `covers/<user id>.jpg`) on
the public image domain, so a private trip's share link leads straight to its
cover and an avatar URL gives away the profile cover. Approved 2026-10-19: a
random part in every key, a re-key script for the existing objects, and
`parse_storage_key` accepting both forms. → [features/sharing.md](features/sharing.md)

### planned — public trips and profiles findable by search and answer engines (share teaser, step 3)

Approved 2026-10-19: `sitemap.xml` lists every live public trip and public
profile; `robots.txt` refuses the six AI training crawlers (GPTBot, ClaudeBot,
CCBot, Bytespider, Google-Extended, Applebot-Extended) while search engines and
answer bots stay welcome, enforced by Cloudflare's AI Crawl Control; and the
app, the help centre and the Privacy Policy say that "public" means findable.
→ [features/sharing.md](features/sharing.md)

### idea — open more of the teaser if search engines will not index it

A trip with no description is a title, a photo and a rating. Once the sitemap
ships, Search Console shows whether such pages are "crawled — not indexed"; if
so, the next layer to open is a template change. Opening is reversible; what a
crawler has read is not. → [features/sharing.md](features/sharing.md)

### idea — language in the share URL, so Cloudflare can cache share pages

The share pages' chrome language comes from a cookie or `Accept-Language`, and
Cloudflare varies its cache on `Accept-Encoding` only, so caching them at the
edge would serve one visitor's language to everyone. Reading the language from
`?lang=` alone — as the help centre's machine surfaces do — would make the URL
the whole cache key. → [features/sharing.md](features/sharing.md)

### idea — site-wide dark mode

No page on ntripi.app honours `prefers-color-scheme`. The share pages copy the
app's light tokens only, so a visitor in dark mode goes from a white page to a
dark app on sign-in. A dark set belongs in every template at once, not the share
pages alone. → [features/web-and-platform.md](features/web-and-platform.md)

### in-progress — turn on the iPhone "Open in Ntripi" (operator rollout)

Built on 2026-10-26. Done on 2026-12-09: `open.ntripi.app` is a Railway custom
domain behind a proxied Cloudflare CNAME, Apple's CDN serves its AASA
(`app-site-association.cdn-apple.com/a/v1/open.ntripi.app`), and
`APP_OPEN_HOST=open.ntripi.app` is set (its `/share/…` answers 302 with
`?app=missing`). Left: a build carrying the second `applinks:` entry (every build
since 2026-10-26; 0.3.14+25 checked) installed through TestFlight, and the iPhone
check — **Open in Ntripi** on a share page opens the app. Until that build is
installed, an iPhone with an older one taps the button and comes back with the
"didn't open" note. →
[features/app-links.md](features/app-links.md#opening-the-app-from-the-page)

### idea — claim `www.ntripi.app` too

Only the apex is claimed. Every link the app builds uses `SHARE_BASE_URL`
(`https://ntripi.app`), so this matters only for links people type or rewrite;
claiming it means serving both association files on `www` without a redirect. →
[features/app-links.md](features/app-links.md)

### idea — web push

`models/device_token.py:34` — *"Web push needs a service worker and a VAPID key
that this build does not ship, so it is deliberately not accepted."*
`DEVICE_PLATFORMS = ("ios", "android")`. The same note appears at
`core/push/push_service.dart:10`. Web is poll-only by design.

### idea — a web tab closed while editing still holds the trip

On the web the edit-claim journal lives in the tab's `sessionStorage`
(2026-10-15) — the one storage that survives a reload without being shared by
other tabs — so a *closed* tab takes its entry with it, and its claim reads as
"you, on another device" in the next tab until **Continue here**. The Web Locks
API could tell a closed tab from a live one: each tab holds a named lock for its
lifetime, the journal moves to `localStorage`, and an entry whose tab no longer
holds its lock is a leftover. →
[features/collaborative-editing.md](features/collaborative-editing.md)

### idea — `/help/whats-new` is thin

`RELEASES` holds two entries (`0.3.0`, `0.4.0`). The trap that came with it —
`releases()` falls back **whole**, so an entry added only to `en.py` left the
other five languages an outdated What's New — is closed:
`test_every_language_lists_every_release` fails the suite for it.
→ [features/help-centre.md](features/help-centre.md)

### idea — housekeeping

An abandoned `.CLAUDE.md.swp` (16 KB, untracked, dated 2026-04-23) sits in the
repo root. `storage/filesystem.py:7` still calls itself "Phase 1 implementation"
although R2 superseded it on 2026-05-02, and `app/static/README.md` claims the
default OG PNG is "not committed to version control" although it is on disk and
tracked.

---

## Documentation drift

Recorded because a reader who trusts these will be wrong. None is a code change.

| Document | Stale claim |
|---|---|
| `README.md` | 24-hour JWT (really 15 min + refresh); `ACCESS_TOKEN_EXPIRE_MINUTES=1440` (default 15); "auto-logout on **any** 401" (really codeless-401 only); ratings list omits crowdedness; `features/users/` (really `profile/`); a 4-row Flutter test table against 62 backend test files; `is_private` "default false" (the model default is `True`); `GET /` described as returning `{"status":"ok"}` (that is `/health`) |
| `social_api/README.md` | documents **11 of 30** tables; the endpoint tables omit ~60 endpoints; still documents the dropped `itineraries.safety_rating`; `Storage backend (filesystem or s3-compatible)` predates the R2 decision |
| `social_flutter/README.md` | still presents transit segments as a current feature after `7025987` bypassed the concept; names no unbuilt work at all |
| `dependencies.py:110` | `require_verified_email`'s message says verification happens "only by signing in with Google", but `/auth/register` emails a link and `/verify-email` sets the flag |

`docs/` supersedes the schema and endpoint sections of both backend READMEs. →
[README.md](README.md)

---

## Performance

### planned — saves still take 1–1.5 s; the bar is under one second

After Postgres moved to the API's region (2026-10-20,
[decisions.md](decisions.md)), the owner timed five actions on the phone, from
tapping Save to seeing the result: create a trip 1.3 s, add a stop 1.0 s, edit
the description 1.1 s, add a trip note 1.5 s, rate a trip 1.51 s. A local replay
at a 2 ms database delay puts server time at 0.07–0.17 s per action, plus about
0.1 s of network per request, so 0.6–1.1 s per action is unaccounted for. The
owner set the bar at under one second per action, timed the same way.

Next step: set `SLOW_REQUEST_LOG_MS=0` on Railway, do each action twice, read
the `slow request:` lines, then put the threshold back. The candidates those
lines will rank:

- **The OpenAI moderation call on every text save** —
  `TEXT_MODERATION_PROVIDER=openai` in production. Even a refused request to
  `api.openai.com` takes about 0.2 s from Belgium, and a real check adds the
  model's time. Moderation runs before the write by design (a reject is a 422 and
  nothing is stored), so taking it off the request would be a policy reversal,
  not tuning.
- ~~**The reload after every save**~~ — **done 2026-10-21.** The log showed it
  after every stop, note and rating save: 43–68 ms of server time plus a round
  trip, and a full-screen rebuild of the trip view. Every trip edit now answers
  with the whole trip (`?return=itinerary`) and a rating with the trip's
  aggregate, which the app adopts; nothing follows a save
  ([decisions.md](decisions.md)). To check after a deploy: with
  `SLOW_REQUEST_LOG_MS=0`, no `GET /itineraries/{itinerary_id}` line follows a
  save's line.
- **First requests after a restart** — the language detector loads a model the
  first time it meets a language, and imports and pool connections warm up.
- ~~**Rating only** — the push to the trip's owner is sent inline, before the
  response~~ — **done 2026-10-22**, for every push, not only the rating's: the
  request queues it after commit and one background worker sends it, so no
  write waits on FCM ([decisions.md](decisions.md)). To check after a deploy:
  with `SLOW_REQUEST_LOG_MS=0`, a rating of someone else's trip shows no
  `ext=fcm.googleapis.com`, and the owner's phone still gets the push.
- ~~**The waits after other writes**~~ — **done 2026-10-22.** Creating a trip
  downloaded it, a grant or revoke reloaded the owner's trip, a follow or block
  re-read `/users/me`, accepting the terms re-read it too, an appeal re-read the
  Account status list, a rating on the Ratings page re-read the page, and stop
  and header saves re-downloaded the Itineraries tab's lists. Each now answers
  with what the screen shows next and the app adopts it
  ([decisions.md](decisions.md)). To check after a deploy, with
  `SLOW_REQUEST_LOG_MS=0`: no GET of a trip after its create, of
  `/itineraries/me` or `/shared-with-me` after a save, of `/users/me` after a
  follow write or accepting the terms, of `/appeals/violations` after an
  appeal, or of `…/ratings` after a rating from that page.
- ~~**A new connection for most requests**~~ — **done 2026-10-25.** Dio's
  adapter closed an unused connection after 3 s, so nearly every save, every
  lock heartbeat and every notification poll paid a TCP and TLS handshake:
  90–125 ms to the first byte from Belgium, against 40–60 ms on a connection
  already open. The app now keeps it for two minutes and starts over after
  leaving the app or changing network ([decisions.md](decisions.md)). The
  server's timing line cannot show it, because it starts after the handshake.
  To check on a phone: DevTools' Network tab shows two saves a minute apart on
  the same local port.
- **The phone** — the closing animation of the form or dialog. (The trip
  screen no longer redraws behind a reload.)

→ [features/web-and-platform.md](features/web-and-platform.md)

### idea — delta answers merged in the app

**Tracked in Jira.** A save could answer with only what it changed — the stop,
the note, the totals — for the app to merge into its copy of the trip, instead
of the whole trip it answers with since 2026-10-21. It was rejected for now: it
needs about a dozen merge paths in the app, each free to drift from what the
server holds, where adopting the whole trip has one. Worth revisiting only if a
trip's full answer grows large enough to cost noticeable time on a phone
connection. The opt-in leaves room for it: a `?return=` value of its own, which
servers without it refuse with a 422 rather than answering a shape the client
cannot read. → [features/itineraries.md](features/itineraries.md),
[decisions.md](decisions.md)
