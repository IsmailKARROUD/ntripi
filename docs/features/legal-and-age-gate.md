# Legal documents, ToS acceptance and the 16+ age gate

**Status:** shipped (the Google-sourced birthday half is **blocked externally**)
**Tables:** `users.tos_accepted_at`, `.tos_accepted_version`, `.date_of_birth`, `.dob_source`
**Config:** none (versions are code constants)

## Purpose

Three legal documents in six languages, served through one pipeline to both the
website and the app; an explicit ToS acceptance recorded on every signup path;
and a 16+ minimum age the ToS had asserted for a release before anything asked
for one.

## Rules

### The documents

| Document | Version | Date |
|---|---|---|
| Terms of Service | **3.3** | 2026-11-03 |
| Privacy Policy | **2.10** | 2026-12-15 |
| Community Guidelines | **1.1** | 2026-08-06 |

- **Bodies live in `app/constants/legal/<lang>.py`, one module per *language*
  (not per document)**, each exporting `TOS` / `PRIVACY` / `GUIDELINES` as
  **plain text**.
- **Plain text, never HTML.** The same string renders on the web page
  (`white-space: pre-wrap`) and in the Flutter sheet, which is a bare `Text`.
  HTML would need a renderer package on the client or a second copy of every
  document.
- `app/constants/{tos,privacy,guidelines}.py` keep the version/date constants and
  expose `get_tos(lang)` / `get_privacy(lang)` / `get_guidelines(lang)`, all
  through `legal.document()`, which **falls back to English twice over** —
  unknown language code, and a language module missing that document.
- **English is authoritative.** Every other language carries a
  prevailing-language clause from `i18n.py` (`legal_notice_terms` / `_privacy` /
  `_guidelines`, empty for `en`) — **one key per document, not one with a
  `{document}` placeholder**, because Arabic and Chinese put the noun where
  interpolation cannot reach it.
- **One template, `legal.html`, for all three routes.** They were three
  near-identical files, so `dir="{{ dir }}"` (Arabic needs RTL — the old
  `dir="ltr"` predates translation), the translated `<h1>`, and the "Last
  updated"/"Version" labels each had to be fixed three times.
- **`i18n.py` `SUPPORTED` must stay in step with the app's `kAppLocaleCodes`** —
  the app appends `?lang=<its locale>` when it opens a legal page in the browser,
  and a code missing there silently serves English.
- **`GET /auth/tos?lang=` returns all three documents plus their notices in one
  response.** Three consumers share it: the signup agreement, the Google consent
  sheet, and the re-acceptance gate.
- **Privacy §5 names every third party that receives user data, in every
  language** — an undisclosed processor is a GDPR breach and a store-label
  mismatch. Translation (2.3) added Microsoft (Azure AI Translator) and widened
  OpenAI to "moderation and translation"; §4 became "Automated content
  moderation **and translation**" rather than gaining a section, because §5 and
  §11 are cited by number in the bodies, six times over.
  `test_privacy_names_every_translation_engine` fails a language that drops
  Microsoft. Image moderation (2.4) named Google Cloud Vision beside Amazon
  Web Services' Rekognition: §4's photo paragraph names both, and says Cloud
  Vision checks images in the EU and in memory, without writing them to disk,
  and that Google does not use them to train or improve it. The disk and
  training claims are only what Google's Cloud Vision data-usage FAQ says; the
  EU one is the `eu` location the call names. §5 gained a
  `Google (Cloud Vision)` line. Either can be switched on by
  `MODERATION_PROVIDER`, so `test_privacy_names_every_image_moderation_provider`
  fails a language that does not name every value.

### Acceptance

- **Moderation records have an end date (Privacy 2.10, 2026-12-15).** §10's
  moderation paragraph: decisions, the reports behind them, a moderator's copy
  and the photos kept as evidence stay while the account or content exists, and
  are deleted at the latest five years after the last decision or report once it
  is gone — except what has been under legal review, kept as evidence of a
  possible offence. §8: a report outlives its content for at most five years. The
  number is `privacy.MODERATION_RECORDS_MAX_YEARS`; `MODERATION_RECORD_RETENTION_YEARS`
  may be lower, never higher (startup refuses), and
  `test_moderation_record_retention.py` names the words each language uses for
  it. Under Law 09-08 keeping data past the period a declaration states is an
  offence (Art. 55). No ToS bump. See
  [admin-and-appeals.md](admin-and-appeals.md).
- **The date-of-birth correction in the app (Privacy 2.9, 2026-12-14).** §11
  says the date is corrected in the app — Security, Date of birth: a person
  checks each request, no proof of age is ever asked, a date that cannot be
  confirmed stays as declared, and a date under 16 suspends the account and
  deletes it 30 days later unless the person appeals — and privacy@ keeps only
  the username correction. §2 adds the corrected source and that a request is
  kept with the account; §10 that requests go with the account, and the
  under-16 deletion. `test_privacy_names_the_apps_own_labels` now reads the
  row's label too (`dobCorrectionTitle`). No ToS bump. See
  [dob-correction.md](dob-correction.md).
- **The email change in the app (Privacy 2.8, 2026-12-13).** §11 says the
  address is changed in the app — Security, Email address: both addresses
  confirm, or a 7-day wait anyone can cancel — and privacy@ keeps only the
  username and date-of-birth corrections. §2 lists the email-change events in
  the security log, §10 keeps a request 30 days after it closes, and §10–11
  put Delete account under **Danger zone**, where the screen shows it (2.7
  still said Security). `test_privacy_names_the_apps_own_labels` reads the
  app's `.arb` files and fails a language whose policy does not name the
  screen's own labels; the Chinese policy now quotes 删除账号 as the button
  does. No ToS bump. See [email-change.md](email-change.md).
- **Who runs Ntripi, and the rights as they really work (Privacy 2.7,
  2026-12-13).** From the check against Moroccan Law 09-08 and the GDPR's
  information duties (Art. 13). §1 names Ismail KARROUD as the person who runs
  Ntripi and is the controller, with privacy@ntripi.app as the only contact: no
  postal address, the owner's choice. §2 lists the security log (password
  events, with the IP address and browser) and the browser each sign-in session
  keeps. §10 states the periods the sweep keeps (the log a year, session and
  email-link records 30 days after they expire) and stops saying unread
  notifications are kept: they go after a year. §11 no longer promises an in-app
  export, which never existed. privacy@ gives a copy of the data and corrects the
  email address, username or date of birth, free, within one month (two more
  for a complex request, said within the first). A complaint goes to the Belgian
  Data Protection Authority, named while Ntripi is run from Belgium, or to the
  authority where the user lives or works. No ToS bump, so nobody is asked to
  accept again. `test_privacy_promises_no_in_app_export` and
  `test_privacy_names_who_runs_ntripi_and_where_to_complain` hold every
  language to it.
- **Deletion without the app, and what deletion keeps (Terms 3.3, Privacy
  2.6, 2026-11-03).** The web route at ntripi.app/delete-account is named in
  ToS §7 and Privacy §10–11, and §11's "Settings, Delete account" became the
  app's real path (the profile's edit screen, Security, Delete account). The
  ratings clause no longer promises "score only": deletion keeps a review's
  text too, so ToS §9.2 and Privacy §10 say the scores and the text stay,
  without the author's name or any link to the account — the open question
  this doc carried until then, resolved by changing the documents rather than
  the code. ToS §7 says a deleted suspended account's address cannot open a
  new one; Privacy §10 says how (a keyed one-way hash, kept until we lift the
  block), that a deletion requested under legal review waits for it and then
  happens with an email, and — replacing "moderation records are deleted after
  90 days", true only of the scan records — that moderation decisions, their
  reports and the operator's copy of what they concerned are kept without a
  time limit, as are photos a moderator removed. Privacy §3 lists the deletion
  email, and §5 names the two email processors it had never named: Resend
  (sends every email) and Google Workspace (receives mail to our addresses).
  The ToS bump asks every user to accept once more, only days after 3.2.
  `test_no_document_promises_a_score_only_rating`,
  `test_both_documents_name_the_web_deletion_page` and
  `test_privacy_names_every_email_processor` hold every language to it. See
  [account-deletion.md](account-deletion.md).
- **Google Maps Platform (Terms 3.2, Privacy 2.5, 2026-10-31).** Google's
  Places policies require an app's terms and privacy policy to incorporate
  Google's, so ToS §12 names the Google Maps/Google Earth Additional Terms of
  Service and the Google Privacy Policy by URL (and its service list now names
  maps and place search, push notifications and translation — the last two
  were missing). Privacy §2 says the device's position, rounded to about 10 km,
  ranks a trip's first place search and is never stored, and that a Google
  place keeps only its ID and the user's search words; §4 adds those words to
  the moderated text; §5 names "Google (Google Maps Platform)" and says what
  Nominatim receives; §9 the cookies Google may set in its map frames; §10 how
  long the ID and the words are kept. The two sentences the feature made false
  — "does not track your device's location" alone, and "we do not store your
  raw search queries" — are rewritten in all six languages.
  `test_privacy_names_google_maps_platform` and
  `test_tos_binds_users_to_googles_maps_terms` hold every language to it. See
  [places-and-maps.md](places-and-maps.md).
- **`TOS_VERSION` is written verbatim into `users.tos_accepted_version` at
  signup, on both paths.** Bumping it is what makes "which document did this
  person agree to" answerable. **Rows are never backfilled.**
- **`GoogleAuthRequest.tos_accepted` defaults `False`.** Only the
  create-a-new-account branch reads it, answering 400 `tos_required`; sign-in and
  account-linking never consult it. **Never default it `True` anywhere** — an
  account created without an explicit acceptance is the App Store 1.2 / Play UGC
  violation this was all built to close.
- **The client's move is consent-on-demand**: post the token, and on
  `tos_required` show the sheet and re-post the *same* ID token with `True`
  (Google ID tokens live ~1 h, verification is stateless). Asking before the
  picker would re-prompt every returning Google user at every sign-in.
- **`POST /auth/accept-tos` never takes a version** — it stamps the server's own
  `TOS_VERSION`, so a client cannot claim acceptance of a document it never
  rendered. Its body (`AcceptTosRequest`) carries a date of birth and nothing
  else, and **is itself optional** so a client deployed before the age gate still
  works.
- **The re-acceptance gate is client-side** — `UserPrivateProfile.tos_current`
  (reads the `User.tos_current` property) plus `TosGate` in `main.dart`'s
  `MaterialApp.router` builder. It sits **there, not in `_AppShell`**, because
  many routes are declared at the router's root level and would slip past a
  shell-mounted gate. It is inert unless `hasSessionProvider` **and** a loaded
  profile **and** `tos_current == false`, so `/splash` `/login` `/register`
  `/suspended` need no allowlist. **Loading and error fall through** — a profile
  we could not read is not evidence of a stale agreement.
- **`hasSessionProvider`, not `authNotifierProvider`**, is the "is somebody
  signed in?" signal: splash restores a session without calling
  `setAuthenticated`, so the notifier is null for exactly the returning users the
  gate exists for.
- **`AcceptTermsScreen` always carries a sign-out action.** A gate with no exit is
  a lockout, and signing out is also how someone reaches account deletion.
- **The document sheet subscribes to `legalDocumentsProvider` from inside its own
  route.** `showModalBottomSheet` builds on a separate route, so a parent
  `setState` never reaches it — capturing the body at call time is what left it on
  "Loading…" forever. Three async states: spinner, body, and **error with Retry +
  open-in-browser**.

### The age gate

- **`app/services/age_service.py` is the single source of truth** —
  `MINIMUM_AGE = 16`, `MAX_PLAUSIBLE_AGE = 120`, `calculate_age`, `is_old_enough`,
  `is_plausible`. **No router re-implements the arithmetic.**
- **16 clears GDPR Art. 8 in every member state**, so no parental-consent path is
  ever needed. It does **not** imply contract capacity, which is why the ToS keeps
  its separate age-of-majority / guardian clause.
- **The comparison is a tuple compare** (`(today.month, today.day) < (dob.month,
  dob.day)`), which is what makes a 29 February birth turn 16 on 1 March.
  **`DateOfBirthField.isOldEnough` mirrors it on the client and the two must stay
  in step.**
- **Shape errors are 422, policy refusals are 400.** A future or >120-year date
  fails `_dob_must_be_plausible` in the schema; a real date under 16 answers
  **400 `underage`** from the router. The client renders a field error for one and
  a message for the other.
- **The age check runs *before* `moderate_or_422`**, exactly like the
  `tos_accepted` gate above it — an underage signup must not spend a paid provider
  call to earn its 400. **`create_user` re-checks** (it commits, so a later failure
  could not undo the account).
- **Three enforcement points**: `/auth/register`, the Google new-account branch,
  and `/auth/accept-tos`.
- **Only the Google create-a-new-account branch reads `date_of_birth` /
  `google_access_token`** — the same rule that governs `tos_accepted`. Sign-in and
  linking must never consult them or every returning user is re-prompted forever.
- **Google supplies the date when it can; the consent sheet is the guaranteed
  fallback.** Google ID tokens carry **no birthdate claim**; it needs the People
  API, the `user.birthday.read` **sensitive scope**, and an access token. Many
  accounts have no birthday, many more hide the **year** (`{month, day}` cannot
  answer an age question), and the scope is refusable. **`dob_source` records
  which source stood behind the account.**
- **`google_people.fetch_birthdate` verifies `resourceName == "people/{sub}"`** —
  the access token is a separate credential, so without this check a caller could
  pair their own ID token with an access token minted for a different Google
  account and inherit that account's birthday. It returns `None` for every
  unusable answer and **never raises**.
- **The client requests the birthday scope only after the server answers
  `tos_required`** — that 400 is the only signal the token means signup rather than
  sign-in. The client's People API read is a **prefill hint only**; the server
  re-reads it and its answer is what gets stored.
- **Existing accounts backfill at the re-acceptance gate.** `date_of_birth` is
  nullable and **never backfilled with a date nobody gave us**.
  `AcceptTermsScreen` shows the field exactly when
  `UserPrivateProfile.date_of_birth` is null, and `accept-tos` 400s `dob_required`
  until one arrives. **An existing date is never overwritten** — it is a
  declaration of record, and re-declaring on demand would defeat the gate —
  **except by a correction a moderator approves** (since 2026-12-14,
  [dob-correction.md](dob-correction.md)): `dob_source` then reads `corrected`,
  no proof of age is asked, and a date under 16 is never approved.
- **`date_of_birth` is on `UserPrivateProfile` only** — never on `UserBase` or
  `UserPublicProfile`.

## Data model

Four columns on `users`: `tos_accepted_at`, `tos_accepted_version` VARCHAR(16),
`date_of_birth` DATE nullable, `dob_source` VARCHAR(16) nullable. Plus the
`tos_current` property (`tos_accepted_version == TOS_VERSION`).

Migrations: `9dcbd2b7d34c` and `e493ea56a71b` (ToS version / accepted_at),
`2ddec1197cc9` (date of birth). Full columns:
[reference/data-model.md](../reference/data-model.md#users).

## API surface

| Method | Path | Auth | Rate | Request | Response |
|---|---|---|---|---|---|
| GET | `/auth/tos?lang=` | **none** | — | — | all three documents + versions + dates + notices + `abuse_contact` + `community_guidelines_url` |
| POST | `/auth/accept-tos` | Bearer | 10/h | `AcceptTosRequest{date_of_birth?}` — **body optional** | `UserPrivateProfile` |
| GET | `/terms`, `/privacy`, `/guidelines` | none | — | `?lang=` | HTML (`legal.html`) |

`tos_accepted` also appears on `RegisterRequest` and `GoogleAuthRequest`, and
`date_of_birth` on `RegisterRequest`, `GoogleAuthRequest` and `AcceptTosRequest`.

New error codes: `tos_required`, `underage`, `dob_required`.

## Flutter surface

- **`AcceptTermsScreen`** — **no route**; mounted by `TosGate`
  (`features/auth/presentation/widgets/tos_gate.dart`) inside
  `MaterialApp.router`'s builder. Its header is `AuthHeader`, Register's: the
  theme and language pickers stand under the logo when one row cannot hold
  them (since 2026-12-04, [authentication.md](authentication.md)).
- **Accepting adopts the answered profile; nothing re-reads `/users/me`**
  (since 2026-10-22). `POST /auth/accept-tos` answers `UserPrivateProfile`, and
  `AuthRepository.acceptTos` returns it as a `User`; the screen hands it to
  `MyProfileNotifier.adopt`, and the new `tos_current` lowers the gate. The
  answer is also written into the HTTP cache as `GET /users/me` — without it an
  app started offline read the old `tos_current: false` from the cache and
  raised the gate again. Regression test: `test/widgets/tos_gate_test.dart`.
- **`legalDocumentsProvider`** — `FutureProvider`
  (`features/auth/providers/legal_provider.dart`), subscribed from inside the
  sheet's own route.
- `DateOfBirthField` — mirrors `is_old_enough`, including the leap-year rule. Four places collect a date through it: register, the Google consent sheet, the terms gate and the date-of-birth correction, the only one that passes `refuseUnderMinimumAge: false` (it warns instead; [dob-correction.md](dob-correction.md)). `formatBirthDate` beside it is the one way a date of birth is written on screen.
- l10n keys: `registerDob`, `registerDobHelp`, `registerDobHint`,
  `registerDobRequired`, `registerDobTooYoung`, `dobPickerHelp`, `dobFromGoogle`,
  `acceptTermsDobPrompt`, `googleConsentDobLabel`, plus `errorUnderage` /
  `errorDobRequired`, which `localizedApiError` maps from `underage` /
  `dob_required` so the signup and re-acceptance screens show them in the
  reader's language.

## Known gaps / TODOs

- **The Google-sourced half is blocked on OAuth verification** for
  `user.birthday.read` — a 100-test-user cap and an "unverified app" warning until
  it clears. The sheet fallback means everything else ships without waiting.
- **App Store privacy nutrition label and Play Data safety both need the DOB
  declared** — outstanding.
- **The six-language translations still need counsel review**, and English is
  authoritative in the meantime — the 2.3 translation paragraphs, the 2.4
  image-moderation paragraphs, what Terms 3.3 and Privacy 2.6 added on
  deletion and retention, and Privacy 2.7's operator, periods and rights
  included.
- **Play Data safety's account-deletion field** takes
  `https://ntripi.app/delete-account` — see
  [account-deletion.md](account-deletion.md).
- **App Store privacy label and Play Data safety must name Microsoft** before
  translation is switched on.
- Tests: `test_legal_documents.py`, `test_tos_acceptance.py`, `test_age_gate.py`,
  `test_web_i18n.py` all run.

## Related

- [authentication.md](authentication.md) — the two gates before moderation
- [google-sign-in.md](google-sign-in.md) — consent-on-demand and the People API
- [accounts-and-profiles.md](accounts-and-profiles.md) — the four columns, private-only DOB
- [text-moderation.md](text-moderation.md) — why the age check runs first
- [help-centre.md](help-centre.md) — shares `i18n.py` `SUPPORTED` and the SEO layer
- [web-and-platform.md](web-and-platform.md) — the server-rendered legal pages
- [reference/error-codes.md](../reference/error-codes.md#registration-tos-and-age-gate)
- [translations.md](translations.md) — the two engines Privacy §4 and §5 disclose
- [image-moderation.md](image-moderation.md) — the two image scanners Privacy §4 and §5 disclose
- [places-and-maps.md](places-and-maps.md) — Terms 3.2 and Privacy 2.5 name Google Maps Platform
- [account-deletion.md](account-deletion.md) — Terms 3.3 and Privacy 2.6 describe it
- [dob-correction.md](dob-correction.md) — the one way an existing date changes: a moderator approves a correction
