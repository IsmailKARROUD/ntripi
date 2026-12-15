# Google Sign-In

**Status:** shipped (off unless a client id is configured)
**Tables:** `users.google_sub`, `users.email_verified`
**Config:** `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `GOOGLE_ANDROID_CLIENT_ID`

## Purpose

One endpoint, `POST /auth/google`, that does three different things depending on
what the ID token turns out to mean: sign in an existing Google account, link
Google to an existing email/password account, or create a brand-new account. It is
also **the only path that sets `email_verified`** for most users, which is what
gates the nine `require_verified_email` endpoints.

## Rules

### Token verification

- `verify_oauth2_token(audience=None)` first, then **manual checks**
  (`services/auth.py:136`):
  - `aud` must be in `settings.google_client_ids`;
  - `iss` must be `accounts.google.com` or `https://accounts.google.com`.
- Any failure → **401 `google_token_invalid`**, with no detail leaked about which
  check failed.
- **All three client ids empty ⇒ every token fails** `invalid_audience`, so
  Google sign-in is silently off. That is the "unset = invisible" pattern used
  throughout.
- Android tokens carry the **web** client id as `aud` (via `serverClientId`); the
  Android id is listed for completeness.

### The three branches

**1 — Existing Google account** (`auth_service.py:235`): matched on `google_sub`.
Flips `email_verified = True` if Google says the address is verified. 403
`account_deactivated` if banned. The match never looks at the address, so **a
completed email change clears `google_sub`** (`email_change_service._apply`,
since 2026-12-14): the Google account was the old address's, and kept, it went
on signing in after the change. Google with the new address then links through
branch 2; the old Google account reaches branch 3 like any unknown one.

**2 — Link to an existing account** (`auth_service.py:256`): matched on email,
**and only if Google reports `email_verified`** — otherwise anyone could claim
an address they do not control. Unverified, the answer is **409
`google_email_unverified`** (`auth_service.py:275`), its English `detail`
unchanged from before the code ("This email is already registered. Sign in with
your password."), which installed builds still show. The app words it from the
code: verify the address in the Google account and try again, or sign in with
the password. A second account is no way round it — emails are unique — and
when no account uses the address, branch 3 creates one with
`email_verified = False`. A **verified** account keeps `password_hash`,
producing a dual-method account that can then delete itself with either
credential. **An unverified one loses its password and every session**
(`unverified_password_dropped_on_google_link` in `security_audit_log`):
registration needs no verification, so the password may belong to someone who
squatted the owner's address first, and linking used to hand that person the
account the moment the owner signed in. From then on the owner signs in with
Google, and can choose a new password through forgot-password, which emails
the address Google verified (since 2026-12-15,
[passwords-and-email.md](passwords-and-email.md)). See
[decisions.md](../decisions.md).

**3 — New account** (`auth_service.py:298`):
- Refuses the address of an erased suspended account → **400
  `email_unavailable`** (`auth_service.py:286`), **first of all, ahead of the
  ToS gate**: the client's first post never carries `tos_accepted`, so a check
  behind that gate would walk the person through the consent sheet and the
  birthday scope only to refuse them at the end. It is the only branch that
  consults the block, since signing in and linking need an existing account.
  See [account-deletion.md](account-deletion.md#the-sign-up-block).
- Requires `tos_accepted` → **400 `tos_required`** otherwise.
- **Date of birth**: the People API result **wins over** the client-posted date
  (`auth_service.py:300`), and `dob_source` records which stood behind the
  account (`"google"` or `"self"`). No date at all → 400 `dob_required`; under
  16 → 400 `underage`.
- Username is synthesised by `generate_username_from`
  (`validators/username.py`) from the e-mail address's local part, and **held
  to the link rule** (`_google_username`): a local part that reads as a site
  name — `anna.paris`, `.paris` being a real top-level domain — has its dots
  turned into underscores (`anna_paris`), which no site name can hold. A Google
  name holding a link is dropped, as registration refuses one.
- **The username and the Google name are scanned in one request, and a reject
  never fails the signup** (`_scan_google_profile`). Neither was typed on
  Ntripi, so a 422 would lock a real person out with no recourse. On a reject
  the name is dropped — it can be set again on the profile — and the username,
  which can never be changed, is rescanned alone: kept if it passes, otherwise
  the fallback an unusable address already gets (`traveler`, `traveler1`, …).
  Nothing offensive is persisted, so the status is reset to `approved`; every
  decision row is attached to the new account. Until 2026-11-09 only the name
  was scanned.
- **The Google profile photo is copied in like an upload, never linked to**
  (`services/google_avatar.py`, after the account's commit). Until 2026-11-09
  `avatar_url` was Google's URL: never scanned, never stripped of its metadata,
  and served from outside the CDN Cloudflare's CSAM scan covers — the bypass
  `validators/image_url.py` refuses on `PATCH /users/me`. Now `photo_source`
  accepts only `https` on `lh<N>.googleusercontent.com` (no userinfo, port,
  query or fragment) and asks for 800 px (`=s800-c`); `_fetch` reads it with a
  5 s timeout, no redirect and the upload size limit; `process_and_store` makes
  the account's square 800 px avatar (`process_imported_avatar_image`: no
  600 px floor, Google's default being 96 px) and scans it. Refused,
  unreachable, not an image, or storage down → the account starts without a
  photo; the sign-up never fails over it. It costs the sign-up the time of one
  fetch and one image scan. Accounts made before the change are copied by
  `scripts/copy_google_avatars.py` (dry run first); on production it ran on
  2026-12-13 and copied all four such photos, none removed.

### Fields only branch 3 may read

**`tos_accepted`, `date_of_birth` and `google_access_token` are read only on the
create-a-new-account branch.** Sign-in and linking must never consult them, or
every returning Google user would be re-prompted forever.

### Consent-on-demand

The client's move is: post the token; on **400 `tos_required`**, show the consent
sheet and **re-post the same ID token** with `tos_accepted: true`. Google ID
tokens live about an hour and verification is stateless, so re-posting is free.
Asking before the picker would re-prompt every returning Google user at every
sign-in. Only `tos_required` opens the sheet: any other refusal, such as
`email_unavailable` or `account_deactivated`, shows on the login screen at once.

### The People API birthday read

- Google **ID tokens carry no birthdate claim**. Getting one needs the People
  API, the `user.birthday.read` **sensitive scope**, and an *access* token rather
  than the ID token.
- **`google_people.fetch_birthdate` verifies `resourceName == "people/{sub}"`**
  (`google_people.py:586`). This is load-bearing: the access token is a separate
  credential, so without the check a caller could pair their own ID token with an
  access token minted for a different Google account and inherit that account's
  birthday.
- `ACCOUNT` source beats `PROFILE`. An entry **without a `year` is unusable** — a
  `{month, day}` cannot answer an age question.
- **It never raises.** Every failure returns `None` and the caller falls through
  to asking the user.
- **The scope is requested only after the server answers `tos_required`** — that
  400 is the only signal the token means signup rather than sign-in.
- **The client's own People API read is a prefill hint only.** The server re-reads
  it and its answer is what gets stored.

## Data model

`users.google_sub` — VARCHAR(255), UNIQUE, nullable, indexed; cleared by a
completed email change. `users.password_hash` nullable. `users.dob_source` VARCHAR(16). Migration `0a2c5b2f918e` added
`google_sub` and made `password_hash` nullable; `2ddec1197cc9` added
`date_of_birth` / `dob_source`.

## API surface

| Method | Path | Auth | Rate | Request | Response | Errors |
|---|---|---|---|---|---|---|
| POST | `/auth/google` | none | 10/min | `GoogleAuthRequest` | `TokenPair` | 401 `google_token_invalid`, 403 `account_deactivated`, 400 `tos_required` / `dob_required` / `underage` / `email_unavailable`, 409 `google_email_unverified` |

`GoogleAuthRequest` = `{id_token, tos_accepted=false, date_of_birth=null,
google_access_token=null}`. **`tos_accepted` defaults `false`** — never `true`,
anywhere.

Two further endpoints consume a Google token for re-authentication rather than
sign-in: `DELETE /users/me` (account deletion) answers 401
`google_account_mismatch` or 401 `google_reauth_required`. See
[accounts-and-profiles.md](accounts-and-profiles.md).

## Flutter surface

- `core/auth/google_signin_service.dart` — the plugin wrapper. Every screen
  reaches it through `googleSignInServiceProvider` — login, the verify-email
  banner, the delete screen — because the plugin cannot run under test: the
  widget tests drive the Google flow with `test/support/fake_google_sign_in.dart`.
  The web button (`kIsWeb`) shares `_completeGoogleSignIn` with that path but
  cannot be driven there.
- **A failed sign-in is classified once, in `obtainIdToken`**, so every screen
  words it the same way:

  | Plugin code | Means | Becomes |
  |---|---|---|
  | `canceled` | the person closed the picker | null — no message |
  | `providerConfigurationError` | the device cannot run Google sign-in. Android: Credential Manager found no usable Google Play services (missing, turned off, or older than 23.08, the floor of androidx.credentials 1.6.0). iOS: a keychain or device-management (EMM) error | `GoogleSignInUnavailableException` |
  | `interrupted` | Android: Play services reported a network error (status 7) or a dropped connection to itself (20) | `GoogleSignInInterruptedException` |
  | anything else | nothing the person can act on (our configuration, no usable account) | rethrown as it came |

  Every failure but a cancel is first written to the device log by
  `logGoogleSignInFailure` — `Google sign-in failed: <code>: <description>`, never
  `details` — and so is the web button's `onError`. On 2026-10-15 a wrong client
  ID failed as a bare "try again" and left no trace anywhere. Test:
  `test/core/auth/google_signin_service_test.dart` (a fake `GoogleSignInPlatform`).
- **What each screen says** — the other way in that works there, never "try
  again" when trying again cannot help:

  | Screen | Unavailable | Interrupted | 409 `google_email_unverified` |
  |---|---|---|---|
  | Login (the banner beside the Google button) | `googleSignInUnavailableLogin` — email and password, or Google in a browser at the web app (`kWebAppUrl`, as host and path): an account created with Google has no password | `googleSignInInterrupted` | `apiErrorGoogleEmailUnverified` — the password, or verify with Google |
  | Verify-email banner (a snackbar) | `googleSignInUnavailableVerify` — the verification email | `googleSignInInterrupted` | `verifyEmailGoogleUnverified` — verify with Google, or the verification email: this person is already signed in |
  | Delete account, with a password | `googleSignInUnavailableUsePassword` | `googleSignInInterrupted` | — (re-authentication, not sign-in) |
  | Delete account, no password | `googleSignInUnavailableDeleteInBrowser` — names the web deletion page (`kDeleteAccountPageUrl`, as host and path) | `googleSignInInterrupted` | — |

  Both addresses are written as text the way a reader types them, host and
  path with no scheme, by one helper: `addressAsTyped` in
  `core/api/api_endpoints.dart`. Any other failure keeps the screen's generic
  message. Tests:
  `test/widgets/google_sign_in_failures_test.dart`,
  `test/widgets/delete_account_screen_test.dart`.
- A logcat warning `Google Play services out of date … Requires 252400000`
  during a sign-in that works is androidx.credentials 1.6.0 probing for its
  newer path and falling back, not a failure.
- `core/auth/google_web_button.dart` with `_stub` / `_web` conditional imports —
  the web flow needs Google's own rendered button.
- `core/auth/google_people_client.dart` — the client-side prefill read.
- `core/ui/google_g_logo.dart` — the mark.
- **`GOOGLE_WEB_CLIENT_ID` is regex-injected into the SPA's
  `<meta name="google-signin-client_id">` at serve time** by `_SPAStaticFiles`
  (`main.py:62`) and cached in memory — the web plugin reads its client id from
  that tag, and the value cannot be baked in at build time.
- Login leads with the Google button; email sign-up is secondary.

## Known gaps / TODOs

- **A photo Google will not serve at 800 px is scaled up.** `=s800-c` is how
  Google's photo host is asked for a bigger square; if it answers smaller (down
  to the 96 px floor), the stored avatar is that photo scaled to 800 px — no
  sharper than the 96 px URL it replaces. Not verified against the live host
  in tests, which never fetch.
- **The Google-sourced birthday half is blocked on OAuth verification** for the
  `user.birthday.read` sensitive scope: a 100-test-user cap and an "unverified
  app" warning until it clears. The consent-sheet fallback means everything else
  ships without waiting. See [backlog.md](../backlog.md).
- `google_reauth_required` has **no client-side localization**: the Google
  delete path always sends a token, so the app cannot reach it.
  `google_account_mismatch` is localized (`apiErrorGoogleAccountMismatch`) and
  shown by name on the delete screen — see
  [reference/error-codes.md](../reference/error-codes.md#unmapped-codes).
- **The web button's failures are logged but still generic** (`_onWebGoogleError`
  → `errorGenericRetry`): the web plugin reports through its own button, with no
  Play-services case to name.
- **The iOS unavailable case has not been seen on a device.** The plugin maps a
  keychain or device-management (EMM) error to `providerConfigurationError`; the
  message reads correctly for it, but no iPhone has shown it.
- **A Google-only account on a device that cannot run Google sign-in** has two
  ways in since 2026-12-15: a password it chooses through forgot-password, or a
  browser (the web app's Google button needs no Play services). The login
  message names the web app's address beside email and password, and the help
  centre's troubleshooting article (`#google-unavailable`) names both. Until
  then forgot-password sent such an account nothing, and the browser was its
  only way in.
- `require_verified_email`'s error message says verification happens **only** by
  signing in with Google, which is no longer true — see OPEN QUESTIONS in
  [passwords-and-email.md](passwords-and-email.md).

## Related

- [authentication.md](authentication.md) — the session model this feeds
- [legal-and-age-gate.md](legal-and-age-gate.md) — `tos_accepted` and the DOB rules
- [accounts-and-profiles.md](accounts-and-profiles.md) — dual-method deletion
- [text-moderation.md](text-moderation.md) — why a reject drops the name, and the username's scan
- [image-pipeline.md](image-pipeline.md) — the Google photo, copied in like an upload
- [passwords-and-email.md](passwords-and-email.md) — the other verification path
- [web-and-platform.md](web-and-platform.md) — the SPA meta-tag injection
- [reference/error-codes.md](../reference/error-codes.md#google-sign-in)
- [account-deletion.md](account-deletion.md) — the sign-up block on the new-account branch
- [email-change.md](email-change.md) — a completed change clears `google_sub`: the returning branch matches the Google ID, not the email, so the old address's Google account would otherwise go on signing in
