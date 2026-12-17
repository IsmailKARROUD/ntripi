# Correcting the date of birth

**Status:** shipped (2026-12-14): the backend and moderator page, then the app's screen, Privacy 2.9 and the help centre
**Tables:** `dob_correction_requests`; `users.dob_source` gains the value `corrected`
**Config:** none — a sweep driver (`SWEEP_IN_PROCESS` or the scheduler) runs the deletion 30 days after an under-age suspension

## Purpose

A person asks to correct the date of birth on their own account, and a
moderator decides. Moroccan Law 09-08 (Art. 8) and the GDPR (Art. 16) give a
right to have inaccurate data corrected; until this feature only an email to
privacy@ did, and the date was "never overwritten".

The owner's choices (2026-12-13 and 2026-12-14):

- A request in the app, decided by a moderator.
- **No proof of age is ever asked.** An ID copy would be a processing activity
  of its own, and the CNDP calls collecting ID documents "manifestly excessive"
  outside specific needs. The moderator approves an obvious typo and declines
  when unsure; the declared date then stays.
- A date under 16 shows a warning the person must confirm, then reaches the
  moderator marked "under 16". It is never approved: the moderator suspends the
  account, and **the sweep deletes it 30 days later** unless it was restored or
  an appeal is waiting. The privacy policy promises to remove a child's account.
- **At most 2 requests a day.**

## Rules

- **`dob_correction_service` is the only code that changes an existing
  `users.date_of_birth`** (`decide`, on Approve; `dob_source` becomes
  `corrected`). Sign-up and the terms gate's backfill only ever set a missing one.
- **One pending request per account.** A new request cancels the pending one
  (status `cancelled`). The user row is read `FOR UPDATE` first, so two requests
  take turns.
- **Limits:** 2 requests in any 24 hours, counted from the account's rows of
  every status, answered 429 `dob_correction_limited` (said, since the person
  is signed in); the route's slowapi limit is 10 an hour per IP.
- **Refusals:** 409 `dob_not_declared` for an account with no date (it declares
  one at the terms gate); 400 `dob_same_as_current`; 400
  `underage_confirmation_required` for a date under 16 without
  `confirm_under_minimum_age: true` (the server half of the app's warning); 422
  for a date in the future or over 120 years ago (`validators/date_of_birth.py`,
  shared with sign-up and the terms gate).
- **A date under 16 is accepted and marked** (`under_minimum_age`, the day it
  was asked). The decision checks the age again on its own day
  (`age_service.is_old_enough`): someone who turned 16 meanwhile can be approved.
- **The moderator's decisions** (`/admin/dob-corrections`), each once (the
  request row is locked, and a decided or withdrawn one answers an error):
  - **Approve** (16 or over): the account takes the date, `dob_source`
    `corrected`.
  - **Decline**: nothing changes.
  - **Suspend** (under 16 only): `admin_service.suspend_account` — the suspension
    `ban_user` uses, with its `moderation_log` `ban` row
    (`dob_correction_service.UNDERAGE_REASON`) — and the request becomes
    `suspended`. **The account keeps its old date**: an appeal that restores it
    must not leave an active account holding a date under 16.
- **The deletion** (`dob_correction_service.erase_underage`, a sweep job after the
  deferred deletions): 30 days (`UNDERAGE_ERASURE_DELAY`) after a suspension,
  through `account_service.erase_account`, which also blocks the address from
  signing up again (the account is suspended). The request goes with the account;
  the `ban` row stays as the record.
  - An account **restored** meanwhile stays: an unban and an appeal that lifts
    the ban both go through `admin_service.reactivate_account` (the twin of
    `deactivate_account`), which marks the request `restored` at once, so a later
    suspension for anything else, even inside the 30 days, can never bring the
    deletion back. An active account is never erased whatever its request says:
    one reactivated outside the code (an operator's SQL) is marked `restored` by
    the sweep.
  - An **appeal waiting**, or a **legal hold** (`account_service.erasure_blocked`),
    makes the sweep ask again next time.
  - Each erasure commits on its own; one that fails is rolled back and retried.
  - The sweep's answer gains `underage_erasures`.
- **Emails**, in the language the request was made in (`DobCorrectionBody.lang`,
  kept on the row), after the commit (`email_service.Mail`, `send_mails`):
  approved, declined, suspended (with the appeal link, which lasts 30 days like
  the wait), and deleted (with "What stays after deletion"). A withdrawal sends
  nothing.

## Data model

`dob_correction_requests` — `user_id` CASCADE (indexed); `previous_date` and
`previous_source` (what stood when it was asked); `requested_date`;
`under_minimum_age`; `status` (`pending` | `approved` | `declined` | `cancelled`
| `suspended` | `restored`, `ck_dob_correction_status`); `lang`; `created_at`;
`decided_at` (also when a request was withdrawn or replaced); `decided_by` SET
NULL (indexed). Migration `c69ed48493ec`.

**Retention:** kept with the account as the record of what was declared, and
deleted with it (`WITH_OWNER` in `test_retention_coverage.py`).

`users.dob_source` — `self`, `google`, or `corrected`; now on
`UserPrivateProfile` too, after `date_of_birth`.

## API surface

| Method | Path | Auth | Rate | Request | Response |
|---|---|---|---|---|---|
| GET | `/users/me/dob-correction` | Bearer | — | — | `DobCorrectionState`: the pending request, else the latest decision; `null` |
| POST | `/users/me/dob-correction` | Bearer | 10/h per IP | `DobCorrectionBody {date_of_birth, confirm_under_minimum_age, lang}` | 201 `DobCorrectionState` |
| DELETE | `/users/me/dob-correction` | Bearer | — | — | 204, also when nothing is pending |
| GET | `/admin/dob-corrections` | admin | — | — | HTML: the queue, oldest first |
| POST | `/admin/dob-corrections/{id}/decide` | admin | — | form: `decision` (`approve` \| `decline` \| `suspend`) | 303 to the queue |

`DobCorrectionState {requested_date, under_minimum_age, status, created_at,
decided_at}` — a withdrawn request shows nothing.

## Moderator page

`/admin/dob-corrections` ("Birth dates" in the menu, with the queue's count as a
badge, and a tile on the overview). Each row: the waiting time, the account
(username, when it joined, suspended or not), the current date with its age and
source, the date asked for with its age and the "under 16 when asked" marker,
the account's earlier decided requests, and the buttons: Approve and Decline, or
Suspend and Decline for a date under 16 today.

## Flutter surface

- **Where:** the profile editor's **Security** section gains a **Date of birth**
  row (`EditorialRow`, between Email address and Change password) on every
  account that has a date: the date, or "Correction asked for: …" while one
  waits. An account from before the age gate has none, and no row.
- **`DateOfBirthScreen`** (`/settings/date-of-birth`, classified as landable):
  - the date on the account and where it came from (`User.dobSource`: you
    entered it, from your Google account, corrected by a moderator);
  - with nothing waiting: the last decision, if any ("approved on …" /
    "declined on …"), what a correction is (a person checks it, no proof of
    age), `DateOfBirthField` with `refuseUnderMinimumAge: false`, and Ask for
    the correction. The same date is refused on the spot. **A date under 16
    opens a warning first** (`confirmDestructiveAction`: the account is
    suspended, and deleted 30 days later unless the person appeals); Send
    anyway posts `confirm_under_minimum_age: true`;
  - with a request waiting: the date asked for, the under-16 note if it is one,
    and Withdraw the request behind a confirm dialog.
- **State:** `dobCorrectionProvider` (autoDispose, `ReloadKeepsContent`). A
  request or a withdrawal adopts the answer; the screen reads it again on
  opening and on the app's resume, since a moderator decides on the dashboard.
- **Words:** 25 strings in six `.arb` files, the four codes among them
  (`localizedApiError`). `kUnderageErasureDays` (30) and `kMinimumAge` (16) are
  held equal to the server's by `test_dob_correction.py`.
- **Shared on the way:** `formatBirthDate` (beside `DateOfBirthField`, the one
  way a date of birth is written) and `FormErrorBox` (`editorial_widgets.dart`,
  the change-email screen's error box, which had been copied).
- Tests: `test/widgets/date_of_birth_screen_test.dart`, the two Security-row
  cases in `my_profile_screen_test.dart`, `api_error_codes_test.dart`.

## Help centre

`sign-in-and-account-security#age` no longer says the date is "asked once and
not asked again": it says how to ask for a correction, that a person checks it
with no proof of age, and what a date under 16 leads to.
`your-data-and-privacy#requests` sends the correction to the app, and
`#what-is-stored` mentions the requests. What's New 0.4.0 has the entry. Six
languages; `your-data-and-privacy`'s `updated` is 2026-12-14. None of the eight
in-app FAQ answers mentions the date of birth. Privacy 2.9 §2, §10 and §11 say
it ([legal-and-age-gate.md](legal-and-age-gate.md)).

## Known gaps / TODOs

- The suspension email of `ban_user` is English; this path sends its own, in the
  person's language. The appeal page itself is English.
- The sweep's run interval delays a deletion by up to one interval after the 30
  days.

## Related

- [legal-and-age-gate.md](legal-and-age-gate.md) — the 16+ rule, `dob_source`, and the date of record this corrects
- [admin-and-appeals.md](admin-and-appeals.md) — the dashboard, the suspension and its appeal
- [account-deletion.md](account-deletion.md) — `erase_account` and the sign-up block
- [email-change.md](email-change.md) — the other correction asked for in the app
- [reference/data-model.md](../reference/data-model.md#dob_correction_requests)
- [reference/error-codes.md](../reference/error-codes.md)

## OPEN QUESTIONS

None.
