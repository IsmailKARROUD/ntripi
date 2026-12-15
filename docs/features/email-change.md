# Changing the email address

**Status:** shipped (2026-12-13): the backend, the app's screen, Privacy 2.8
**Tables:** `email_change_requests`, `email_tokens` (purposes `email_change_old`, `email_change_new`; column `email_change_id`)
**Config:** none — a sweep driver (`SWEEP_IN_PROCESS` or the scheduler) sends the `wait`-mode links and purges old requests

## Purpose

A person changes the email address of their own account. The owner chose a
design that protects an account whose password has leaked:

- **Both addresses agree** (mode `both`): the old address approves and the new
  address confirms, each from its own link.
- **The old inbox is lost** (mode `wait`): the new address gets its link only
  after **7 days**. During the wait, the old address and the app can cancel.

Moroccan Law 09-08 (Art. 8) and the GDPR (Art. 16) give a right to have an
inaccurate address corrected. Until this feature, only an email to privacy@ did.

## Rules

- **`email_change_service` is the only code that changes `users.email`.**
  - The change happens in `_apply`, only once both ends agree.
  - It locks the user row (`FOR UPDATE`).
  - The address must still be free and not under a sign-up block (`email_taken` /
    `email_unavailable`). If not, the change is cancelled and the page says the
    address can't be used, never why.
  - `users.email` is unique, so a race that slips past the check fails at commit
    and is treated the same way.
- **What a change does:**
  - `email_verified` becomes true: the new address just proved itself by its own
    link.
  - Reset, verification and deletion links still outstanding are retired, since
    they went to the old address.
  - Both addresses are told.
  - **Every session ends at once** (`user_service.sign_out_everywhere`): the
    refresh tokens are revoked, the access tokens still out are refused
    (`users.session_version`, the `sv` claim), an admin's open dashboard ends
    (its cookie carries `sv` too), and the push registrations go.
    The person signs in again with the new address; the old one no longer
    signs in, with a password (login matches the email exactly) or with Google
    (next point). Until both ends agree, nothing is signed out.
  - **The Google sign-in ends with it** (since 2026-12-14): `_apply` clears
    `google_sub`. Google sign-in finds an account by the Google account's ID,
    never by its address (`auth_service.login_or_register_google`, step 1).
    Until then the old address's Google account went on opening the account
    after the change. It stopped only when Google with the new address signed
    in and step 2 replaced the link.
    - The old Google account now finds no account. The app offers it a new
      one ("You're creating a new Ntripi account"), and Cancel creates nothing.
      Nothing about it is kept.
    - Google with the new address links itself at its first sign-in (step 2:
      the address matches, and both Google and the change have verified it).
      A password stays.
    - An account that signed in with Google alone is left with neither a
      password nor Google. "Forgot password?" reaches it
      (`auth_service.send_password_reset`; the owner's choice), and the password
      it sets is its way back in. An account still linked to Google gets no
      reset link, as before.
    - The person is told how to sign in, only when the account had Google:
      before, under the form's intro (`changeEmailGoogleEndsWithPassword` /
      `changeEmailGoogleEndsNoPassword`); after, on the last link's page and in
      the new address's email (`email_change_google_ended_password` /
      `_no_password`, `Outcome.note`).
- **Re-authentication first**, through `user_service.reauthenticate`, the one
  re-authentication shared with `DELETE /users/me`: the password, or a fresh
  Google ID token whose `sub` is the account's.
- **The old address never sees the new one in full.** The emails to it and its
  page show `n***@example.com`, in case that inbox is no longer the owner's.
- **Limits:**
  - two requests a day, counted by `email_token_service.within_limits` from the
    old-address links (one per request);
  - one completed change a day;
  - a refusal answers 429 `email_change_limited`. The person is signed in and asking
    about their own account, so the limit is said, unlike the anonymous
    password-reset limit.
- **One open request per account:** a new request cancels the last and retires its
  links.
- **The link pages never spend a link on a GET**, because mail scanners open every link
  in an email. `/email-change/review` (old address) and `/email-change/confirm`
  (new address) only read the link; their form's POST acts.
- **How long the links work:**
  - `both`: both links and the request last 24 hours;
  - `wait`: the old address's cancel link lasts 9 days (the wait, the sweep's
    delay, and the new link's day); the new address's link, which the sweep sends
    once the wait ends, lasts 24 hours.
- **Emails are sent after the commit** (FastAPI `BackgroundTasks`, or the sweep after
  its own commit). A mail outage never rolls back a change. They are in the language
  the app asked in (`EmailChangeBody.lang`, kept on the request for the sweep's
  email days later).
- **The security log records** `email_change_requested`, `email_changed` and
  `email_change_cancelled`, each with the IP address and browser
  (`auth_service.record_security_event`, the one writer of the log).

## Data model

`email_change_requests` — `user_id` CASCADE (indexed); `new_email` (lowercased);
`mode` (`both` | `wait`); `lang`; `created_at`; `available_at` (`wait` only);
`expires_at` (`both`: +24 h; `wait`: set when the new link goes out);
`old_confirmed_at`, `new_link_sent_at`, `new_confirmed_at`, `completed_at`,
`cancelled_at`. Migration `b1f903310c4b`.

`email_tokens.email_change_id` — FK → `email_change_requests.id` CASCADE, nullable
and indexed; set only on the two email-change purposes. Its index is built
`CONCURRENTLY`, since `email_tokens` holds rows.

**Retention:** the sweep deletes a request 30 days after it completes, is
cancelled or expires, and its links go with it (`email_change_service.purge`,
listed in `test_retention_coverage.py`).

## API surface

| Method | Path | Auth | Rate | Request | Response |
|---|---|---|---|---|---|
| GET | `/users/me/email-change` | Bearer | — | — | `EmailChangeState` or `null` |
| POST | `/users/me/email-change` | Bearer | 10/h per IP | `EmailChangeBody {new_email, lost_old_address, password \| google_id_token, lang}` | 201 `EmailChangeState` |
| DELETE | `/users/me/email-change` | Bearer | — | — | 204, also when nothing is open |
| GET | `/email-change/review?token=` | link | — | — | HTML: approve (`both`) or cancel |
| POST | `/web/email-change/review` | link | 10/h per IP | form: `token`, `action` (`approve` \| `cancel`) | HTML |
| GET | `/email-change/confirm?token=` | link | — | — | HTML: confirm |
| POST | `/web/email-change/confirm` | link | 10/h per IP | form: `token` | HTML |

Errors from the POST:
- 401: the re-authentication codes `incorrect_password`, `google_token_invalid`,
  `google_account_mismatch`, `google_reauth_required`;
- 400 `email_same_as_current`, 409 `email_taken`, 400 `email_unavailable`;
- 429 `email_change_limited`;
- 422 for an address that is not ASCII (`validators/email.py`, shared with
  sign-up).

The rate-limited pages answer in the reader's language (`EMAIL_CHANGE_FORM_PATHS`
in `main.py`).

## Flutter surface

- **Where:** the profile edit form's **Security** section, which shows on every
  account since this feature (Change password stays `has_password` only). Its
  **Email address** row (`EditorialRow`) shows the address, or "Changing to …"
  while a change is open.
- **`ChangeEmailScreen`** (`/settings/change-email`, classified as landable):
  - the current address; the new one (the sign-up email check, ASCII only, and
    refused when it is the current one); the switch "I can no longer open my
    current address";
  - re-authentication as on the delete-account screen: the password, or
    Google — the picker on a phone, the rendered button on the web, shown once
    the address is valid; a device without Google sign-in points a Google-only
    account to the web app;
  - then the change in progress: both addresses waiting (each with its
    state), or the day of the 7-day wait, or the last step once the new link
    is out; Cancel behind a confirm dialog.
- **State:** `emailChangeProvider` (autoDispose, `ReloadKeepsContent`). A request
  or a cancel adopts the server's answer; the screen reads the change again on
  opening and on the app's resume, since it completes in a browser.
- **Words:** 32 strings in six `.arb` files; `email_same_as_current` and
  `email_change_limited` are localized; `email_unavailable` gets the screen's
  own `changeEmailUnavailable`, since the shared string speaks of creating an
  account.

## Help centre

`sign-in-and-account-security#changing-email` ("How do I change my email
address?"), and `your-data-and-privacy#requests` sends the address change
there instead of to privacy@ — six languages. What's New 0.4.0 has the entry.
None of the eight in-app FAQ answers covers it. Privacy 2.8 §11 says it.
Since 2026-12-14 (`updated`, six languages) `changing-email` and the 0.4.0
entry say the Google sign-in ends with the change. Since 2026-12-15 the
article's intro and `#forgot-password` say any account created with Google can
choose a password through Forgot password, an email change or not
([passwords-and-email.md](passwords-and-email.md)).

## Known gaps / TODOs

- The sweep's run interval delays a `wait`-mode link by up to one interval after
  the 7 days.

## Related

- [passwords-and-email.md](passwords-and-email.md) — the email links and their limits
- [authentication.md](authentication.md) — sessions, which a change ends
- [google-sign-in.md](google-sign-in.md) — a returning Google sign-in matches the account's Google ID, not its email, which is why a change ends the link
- [account-deletion.md](account-deletion.md) — the other route behind `reauthenticate`, and the sign-up block
- [accounts-and-profiles.md](accounts-and-profiles.md) — the profile the address belongs to
- [dob-correction.md](dob-correction.md) — the other correction asked for in the app, decided by a moderator
- [reference/data-model.md](../reference/data-model.md#email_change_requests)
- [reference/error-codes.md](../reference/error-codes.md)

## OPEN QUESTIONS

None.
