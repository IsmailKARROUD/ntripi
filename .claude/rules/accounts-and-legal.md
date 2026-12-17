---
paths:
  - "social_api/app/services/account_service.py"
  - "social_api/app/services/auth.py"
  - "social_api/app/services/auth_service.py"
  - "social_api/app/services/age_service.py"
  - "social_api/app/services/dob_correction_service.py"
  - "social_api/app/services/email_change_service.py"
  - "social_api/app/services/email_token_service.py"
  - "social_api/app/services/google_people.py"
  - "social_api/app/services/refresh_token_service.py"
  - "social_api/app/routers/auth.py"
  - "social_api/app/routers/users.py"
  - "social_api/app/routers/web.py"
  - "social_api/app/constants/legal/**"
  - "social_api/app/constants/tos.py"
  - "social_api/app/constants/privacy.py"
  - "social_api/app/constants/guidelines.py"
  - "social_api/app/i18n.py"
  - "social_api/app/validators/date_of_birth.py"
  - "social_api/app/templates/legal.html"
  - "social_api/app/templates/delete_account*"
  - "social_api/app/templates/email_change*"
  - "social_flutter/lib/features/auth/**"
  - "social_flutter/lib/features/profile/**"
---

# Accounts and legal — account lifecycle, legal documents, ToS and the age gate

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Legal Documents and ToS Acceptance

Three documents — Terms of Service, Privacy Policy, Community Guidelines — in six languages, served through one pipeline to both the website and the app.

- **Bodies live in `app/constants/legal/<lang>.py`**, one module per *language* (not per document), each exporting `TOS` / `PRIVACY` / `GUIDELINES` as **plain text**. Plain text, never HTML: the same string renders on the web page (`white-space: pre-wrap`) and in the Flutter sheet, which is a bare `Text`. HTML would need a renderer package on the client or a second copy of every document.
- `app/constants/{tos,privacy,guidelines}.py` keep the version/date constants and expose `get_tos(lang)` / `get_privacy(lang)` / `get_guidelines(lang)`, all through `legal.document()`, which falls back to English twice over — unknown language code, and a language module missing that document.
- **English is authoritative.** Every other language carries a prevailing-language clause from `i18n.py` (`legal_notice_terms` / `_privacy` / `_guidelines`, empty for `en`) — one key per document, not one with a `{document}` placeholder, because Arabic and Chinese put the noun where interpolation cannot reach it.
- **Where the policy says to tap, it names the screen's own labels** — Security, Danger zone, Delete account, Email address — and `test_privacy_names_the_apps_own_labels` reads them from the app's `.arb` files in every language; 2.7 still put Delete account under a section the screen no longer showed it in.
- **One template, `legal.html`**, for all three routes. They were three near-identical files, so `dir="{{ dir }}"` (Arabic bodies need RTL — the old `dir="ltr"` predates translation), the translated `<h1>`, and the "Last updated"/"Version" labels each had to be fixed three times.
- `i18n.py` `SUPPORTED` must stay in step with the app's `kAppLocaleCodes`: the app appends `?lang=<its locale>` when it opens a legal page in the browser, and a code missing there silently serves English.
- **`GET /auth/tos?lang=` returns all three documents plus their notices** in one response. Three consumers share it — the signup agreement, the Google consent sheet, and the re-acceptance gate.

### Acceptance

- `TOS_VERSION` is written verbatim into `users.tos_accepted_version` at signup, on **both** paths. Bumping it is what makes "which document did this person agree to" answerable; rows are never backfilled.
- **`GoogleAuthRequest.tos_accepted` defaults `False`.** Only the create-a-new-account branch reads it, answering 400 `tos_required`; sign-in and account-linking never consult it. The client's move is **consent-on-demand**: post the token, and on `tos_required` show the sheet and re-post the *same* ID token with `True` (Google ID tokens live ~1h, verification is stateless). Asking before the picker would re-prompt every returning Google user at every sign-in.
- **The re-acceptance gate is client-side** — `UserPrivateProfile.tos_current` (reads `User.tos_current`) plus `TosGate` in `main.dart`'s `MaterialApp.router` builder. It sits there, not in `_AppShell`, because many routes are declared at the router's root level and would slip past a shell-mounted gate. It is inert unless `hasSessionProvider` **and** a loaded profile **and** `tos_current == false`, so `/splash` `/login` `/register` `/suspended` need no allowlist. Loading and error fall through — a profile we could not read is not evidence of a stale agreement.
- `hasSessionProvider` (not `authNotifierProvider`) is the "is somebody signed in?" signal outside the router: splash restores a session without calling `setAuthenticated`, so the notifier is null for exactly the returning users the gate exists for.
- `POST /auth/accept-tos` never takes a **version** — it stamps the server's own `TOS_VERSION`, so a client cannot claim acceptance of a document it never rendered. Its body (`AcceptTosRequest`) carries a date of birth and nothing else, and is itself optional so a client deployed before the age gate still works.
- `AcceptTermsScreen` always carries a sign-out action. A gate with no exit is a lockout, and signing out is also how someone reaches account deletion.
- **The document sheet subscribes to `legalDocumentsProvider` from inside its own route.** `showModalBottomSheet` builds on a separate route, so a parent `setState` never reaches it — capturing the body at call time is what left it on "Loading…" forever. Three async states: spinner, body, and error with Retry + open-in-browser.

---

## Age Gate (16+)

The ToS asserted a minimum age for a release before anything asked for one. `users.date_of_birth` + `users.dob_source` now back it on all three write paths.

- **`app/services/age_service.py` is the single source of truth** — `MINIMUM_AGE`, `calculate_age`, `is_old_enough`, `is_plausible`. No router re-implements the arithmetic. 16 clears GDPR Art. 8 in every member state, so no parental-consent path is ever needed; it does **not** imply contract capacity, which is why the ToS keeps its separate age-of-majority / guardian clause.
- The age comparison is a tuple compare (`(today.month, today.day) < (dob.month, dob.day)`), which is what makes a 29 Feb birth turn 16 on 1 March. `DateOfBirthField.isOldEnough` mirrors it on the client and the two must stay in step.
- **Shape errors are 422, policy refusals are 400.** A future or >120-year date fails `dob_must_be_plausible` (`app/validators/date_of_birth.py`, shared by every schema that takes a date of birth); a real date under 16 answers 400 `underage` from the router. The client renders a field error for one and a message for the other. New codes: `underage`, `dob_required`.
- **The age check runs before `moderate_or_422`**, exactly like the `tos_accepted` gate above it — an underage signup must not spend a paid provider call to earn its 400. `create_user` re-checks (it commits, so a later failure could not undo the account).
- **Only the Google create-a-new-account branch reads `date_of_birth` / `google_access_token`**, the same rule that already governs `tos_accepted`. Sign-in and account-linking must never consult them or every returning user is re-prompted forever.
- **Google supplies the date when it can; the consent sheet is the guaranteed fallback.** Google ID tokens carry **no birthdate claim** — it needs the People API, the `user.birthday.read` **sensitive scope** (Google verification review before non-test users can grant it), and an access token rather than the ID token. Many accounts have no birthday, many more hide the **year** (`{month, day}` cannot answer an age question), and the scope is refusable. `dob_source` records which source stood behind the account.
- **`google_people.fetch_birthdate` verifies `resourceName == "people/{sub}"`.** The access token is a separate credential from the ID token, so without this check a caller could pair their own ID token with an access token minted for a different Google account and inherit that account's birthday. It returns `None` for every unusable answer and never raises — the caller falls through to asking.
- **The client requests the birthday scope only after the server answers `tos_required`.** That 400 is the only signal the token means signup rather than sign-in; prompting before the picker would nag every returning Google user at every login. The client's People API read is a **prefill hint only** — the server re-reads it and its answer is what gets stored.
- **Existing accounts backfill at the re-acceptance gate.** `date_of_birth` is nullable and never backfilled with a date nobody gave us. `AcceptTermsScreen` shows the field exactly when `UserPrivateProfile.date_of_birth` is null, and `accept-tos` 400s `dob_required` until one arrives. An existing date is **never overwritten** — it is a declaration of record, and re-declaring on demand would defeat the gate — except by a correction a moderator approves (`dob_correction_service`, since 2026-12-14; `dob_source` `corrected`).
- `date_of_birth` is on **`UserPrivateProfile` only** — never a profile another user can read.
- **Deploy note:** the Google-sourced half is blocked on OAuth verification for `user.birthday.read` (100-test-user cap and an "unverified app" warning until it clears). The sheet fallback means everything else ships without waiting. App Store privacy nutrition label and Play Data safety both need the DOB declared.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`app/services/email_token_service.py` `within_limits(db, user_id, purpose, limits)`** — the one email-link limit: it counts the account's `email_tokens` rows of that purpose in each rolling `(count, window)` (the sweep deletes a row only 30 days after it expires — `token_util.EXPIRED_TOKEN_KEPT`, and `within_limits` raises on a longer window — so the rows are the record). The sender reads the user `FOR UPDATE` first, and over a limit sends nothing and answers the same — never a 429, which would confirm the account. `auth_service.PASSWORD_RESET_EMAIL_LIMITS` (2/hour, 5/24 h), `account_service.DELETION_EMAIL_LIMITS` (2/24 h) and `email_change_service.REQUEST_LIMITS` (2/24 h, counted from the old-address links; said with a 429, since the person is signed in) use it; both senders are background jobs with their own session, so `POST /auth/forgot-password` and the deletion request take no database session.
- **`app/services/email_change_service.py`** — the only code that changes `users.email` (`_apply`): both addresses agree (`both`: the old address approves, the new one confirms, 24 h), or the old inbox is lost and the new address confirms after `WAIT_PERIOD` (7 days) that the old address and the app can cancel (`wait`; the sweep's `send_due_links` sends the link). Its links are `email_tokens` rows (`email_change_old`, `email_change_new`) tied to an `email_change_requests` row by `email_tokens.email_change_id`; their pages (`/email-change/review`, `/email-change/confirm`) never spend a link on a GET. The old address sees the new one masked (`mask`). A change makes the address verified, retires the links that went to the old address, tells both, signs every session out (`user_service.sign_out_everywhere`) and ends the Google sign-in (`google_sub` — the old address's Google account; sign-in finds an account by that ID, never by its address, and Google with the new address links itself at its first sign-in; an account left without a password chooses one through "Forgot password?", which serves every active account since 2026-12-15); emails go out after the commit (`email_service.Mail` values, `send_mails`). The security log's one writer is `auth_service.record_security_event`. Reference: `docs/features/email-change.md`.
- **`app/services/dob_correction_service.py`** — the only code that changes an existing `users.date_of_birth`: a person asks in the app (`/users/me/dob-correction`; one pending request, a new one cancelling it; 2 a day, said with a 429), a moderator decides at `/admin/dob-corrections` (`decide`), and no proof of age is ever asked. Approve sets the date and `dob_source` `corrected`. A date under 16 needs `confirm_under_minimum_age`, is never approved, and its Suspend goes through `admin_service.suspend_account` (the steps `ban_user` shares; the account keeps its old date); the sweep's `erase_underage` deletes the account 30 days later through `account_service.erase_account`, unless it was restored or an appeal or a legal hold is waiting. A suspension ends only through `admin_service.reactivate_account` (the unban, an appeal that lifts a ban), which marks such a request `restored` at once. Emails in the request's language, after the commit. The app's screen is `DateOfBirthScreen` (`/settings/date-of-birth`, the Security section's Date of birth row): the only `DateOfBirthField(refuseUnderMinimumAge: false)`, and a date under 16 is sent only after `confirmDestructiveAction`'s warning; `kUnderageErasureDays` mirrors the 30 days, held equal by `test_dob_correction.py`. Reference: `docs/features/dob-correction.md`.
- **`app/services/account_service.py` `erase_account(db, user)`** — the only code that deletes a User row: `DELETE /users/me` (after its re-authentication), the web route at `/delete-account` (an emailed single-use link — Google Play's deletion URL, and a suspended account's only route) and the sweep all hand over to it. It locks the row first (a second erasure returns `False` and decrements nothing), decrements the follow counters, anonymises ratings (score and text stay), keeps images under a legal escalation, and blocks a suspended account's address from signing up again (`signup_blocks`, a keyed hash, kept until `/admin/suspended` lifts it; both sign-up paths answer 400 `email_unavailable` before any paid scan, Google's ahead of its ToS gate). The web route **defers** while `erasure_blocked` (an open escalation on the account, a trip it owns or a review it wrote): `defer_erasure` records it, the sweep's `erase_deferred` finishes it. Its request route takes **no database session** (`send_deletion_link` runs after the response), and its confirm GET `peek`s and never spends or erases. Reference: `docs/features/account-deletion.md`.

## Text Moderation

- **Account creation scans before it writes.** `create_user` commits, so a rejection found afterwards could not undo the account — `moderate_or_422` runs first, with `author=None`. `POST /auth/google` scans the username it builds from the e-mail address and the Google profile name, in one request, but **never rejects either**: neither was typed on Ntripi, so a 422 would lock a real person out with no recourse. The username is held to the link rule first (`anna.paris` → `anna_paris`). A reject drops the name (as `validate_display_name` already does) and rescans the username alone — kept if it passes, else the `traveler` fallback — and stores `approved`: nothing offensive was persisted. Its photo is copied through `google_avatar` (Shared Helpers), never stored as Google's URL.

## Hosting / Deployment

Optional (account deletion without the app): `ACCOUNT_DELETION_RATE_LIMIT=5/hour` — per-IP limit on `POST /web/delete-account-request`, each of which can email a link to an address (an account also gets at most 2 links in 24 hours, `DELETION_EMAIL_LIMITS`, silently); over the limit, both deletion form posts answer an HTML page in the reader's language (`web.deletion_rate_limited_page`, `limiter.retry_after`). The default needs no deploy change. The page is `https://ntripi.app/delete-account` — the URL in Play Console's account-deletion field.

Optional (security log): `SECURITY_LOG_RETENTION_DAYS=365` (at least 1) — how long a password event's IP address and browser are kept before the sweep deletes them. The privacy policy must state the same period. The default needs no deploy change.

## What NOT To Do

- Do NOT scan account text *after* `create_user` — it commits, so the 422 could not undo the account
- Do NOT let a moderation verdict reject a Google sign-up over its name or the username built from its e-mail address — drop the name, rescan the username alone and fall back to `traveler`; the user cannot edit what Google sent, and a username is permanent
- Do NOT give `email_token_service.within_limits` a window longer than `token_util.EXPIRED_TOKEN_KEPT` — the sweep deletes a link 30 days after it expires, so a longer window would count fewer links than were sent; it raises
- Do NOT re-implement the age arithmetic anywhere but `age_service.py` — three write paths enforce it and a second copy will drift on the leap-year boundary
- Do NOT run the age check after `moderate_or_422` — an underage signup must not spend a paid provider call to earn its 400
- Do NOT turn an underage date into a 422 or a malformed date into a 400 — the client shows a field error for one and a message for the other
- Do NOT read `date_of_birth` or `google_access_token` on the Google sign-in or account-linking branches — same rule as `tos_accepted`, or every returning user is re-prompted forever
- Do NOT request the `user.birthday.read` scope before the server answers `tos_required` — that 400 is the only signal the token means signup, and prompting earlier nags every returning Google user at every sign-in
- Do NOT trust a People API result without checking `resourceName == "people/{sub}"` — the access token is a separate credential and could belong to another Google account
- Do NOT treat a birthday with no `year` as usable, or let a People API failure raise — both must fall through to asking the user
- Do NOT trust the client's People API read — it is a prefill hint; the server re-reads and stores its own answer
- Do NOT overwrite an existing `date_of_birth`, and do NOT backfill the column — it is a declaration of record, and inventing one fakes the evidence the gate exists to produce. The one exception is a correction a moderator approves (`dob_correction_service.decide`)
- Do NOT set `is_active = True` anywhere but `admin_service.reactivate_account` — it is what ends an under-age suspension's deletion; set directly, a restored account could be deleted later for a date it no longer stands for
- Do NOT approve a date of birth under 16, ask for proof of age, or give an account a date under 16 while it is active — Suspend (`admin_service.suspend_account`), and the sweep deletes it 30 days later unless restored or appealed; the account keeps its old date, so a restore never leaves a minor's date on an active account
- Do NOT put `date_of_birth` on `UserBase` or `UserPublicProfile` — it is owner-only
- Do NOT make the `accept-tos` body required — clients deployed before the age gate post none and would be locked behind a gate they cannot satisfy
- Do NOT default `tos_accepted` to `True` anywhere — an account created without an explicit acceptance is the App Store 1.2 / Play UGC violation this was all built to close
- Do NOT check the sign-up block behind Google's ToS gate — the app's first post never carries `tos_accepted`, so a blocked person would get the consent sheet and the birthday scope only to be refused at the end
- Do NOT ask for ToS consent *before* the Google picker — only the server knows whether a token means sign-in or signup, and a consent-first sheet re-prompts every returning user forever
- Do NOT let `POST /auth/accept-tos` take a version from the client — it must stamp the server's `TOS_VERSION`
- Do NOT hand a legal document body to `showModalBottomSheet` at call time — the sheet is a separate route that no parent `setState` reaches, and a null capture is a permanent "Loading…"
- Do NOT swallow a failed `/auth/tos` fetch — silence is how the sheet broke; surface it with a retry
- Do NOT ship a legal document in HTML — plain text is what lets one string serve the web page and the in-app sheet without a renderer package
- Do NOT put a personal mailbox or a postal address in the legal documents or the help centre — `privacy@ntripi.app` is the only contact and Privacy §1 names the person who runs Ntripi (the owner's choice, 2026-12-13); the CNDP filing needs an address, the policy does not
- Do NOT add a language to the app's locales without adding it to `i18n.py` `SUPPORTED` — the app's `?lang=` would silently fall back to English
- Do NOT pin a legal page's body to `dir="ltr"` — the bodies are translated now, and Arabic needs RTL
- Do NOT make an access token or an admin session cookie without the account's `session_version`, or end every session of an account by revoking its refresh tokens alone — `user_service.sign_out_everywhere`; a revoked refresh token leaves the device working until its access token expires
- Do NOT change `users.email` anywhere but `email_change_service`, or apply a change on one address's word — both addresses agree, or the new one confirms after the 7-day wait the old address and the app can cancel; never show the old address the new one in full; and never keep `google_sub` through a change — Google sign-in matches the Google ID, not the address, so the old address went on signing in
- Do NOT delete a User row any way but `account_service.erase_account`, or copy its steps — the app, the web route and the sweep share it, and a second copy drifts on the counters, the evidence and the sign-up block
- Do NOT give `POST /web/delete-account-request` a database session, or make a GET on the deletion link spend or erase — the first makes the answer depend on the address, the second lets a mail scanner delete the account
- Do NOT tell a requester why a deletion was deferred — the page and the emails say only that it will happen; a legal hold is not ours to announce
- Do NOT store a blocked sign-up address in plain text — `signup_blocks` holds `keyed_hash` of it, and sign-up hashes the address it is given
