# Changing the email address

**Status:** backend shipped (2026-12-13); the app's screen is not built yet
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
  - Sessions stay signed in.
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

Not built yet. The screen (`/settings/change-email`) comes next: the new
address, "I can no longer open my current address", re-authentication as on the
delete-account screen, and the pending change with Cancel.

## Help centre

Nothing yet. The article `sign-in-and-account-security` gains "Change your email
address" with the app's screen, and the privacy policy's §11 says it then.

## Known gaps / TODOs

- No screen in the app yet, so nobody can start a change.
- The sweep's run interval delays a `wait`-mode link by up to one interval after
  the 7 days.

## Related

- [passwords-and-email.md](passwords-and-email.md) — the email links and their limits
- [authentication.md](authentication.md) — sessions, which a change keeps
- [google-sign-in.md](google-sign-in.md) — a returning Google sign-in matches the account's Google ID, not its email
- [account-deletion.md](account-deletion.md) — the other route behind `reauthenticate`, and the sign-up block
- [accounts-and-profiles.md](accounts-and-profiles.md) — the profile the address belongs to
- [reference/data-model.md](../reference/data-model.md#email_change_requests)
- [reference/error-codes.md](../reference/error-codes.md)

## OPEN QUESTIONS

None.
