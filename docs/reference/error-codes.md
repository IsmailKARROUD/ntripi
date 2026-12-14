# API error codes

Every machine-readable error code the backend raises. **72 codes.**

## How the mechanism works

`ApiError` (`social_api/app/errors.py:17`) is an `HTTPException` carrying an
extra stable `code`, plus an optional `extra` dict merged into the JSON body.
A response looks like:

```json
{ "detail": "You do not have permission to modify this itinerary.", "code": "itinerary_not_owner" }
```

`detail` is kept byte-identical to the pre-`code` `HTTPException` messages so web
templates and older tests are unaffected — `code` is purely additive. A plain
`HTTPException` with no code still emits `{"detail": ...}` unchanged.

Two service layers raise their own exception types that routers convert to
`ApiError`, each with its own `http_status` field:
`AuthError` (`services/auth_service.py:46`) and `AppealError`
(`services/appeal_service.py:52`, default status **400**).

**Client resolution order** (`lib/core/api/api_client.dart:313`,
`extractErrorMessage`):

1. Typed edit-lock / stale exceptions, caught before any HTTP branch.
2. Dio transport errors → "no internet".
3. `code == 'text_moderation_rejected'` → `moderationRejectionMessage()`, which
   turns the `categories` in `extra` into plain language.
   `code == 'text_contains_link'` → `textRuleNoLinks(match)`, quoting the link
   the server found (`usernameLooksLikeLink` when `field` is `username`).
4. `localizedApiError(code, l10n)` (`lib/core/api/api_error_codes.dart`) — a
   localized string for **59 of the 72 codes** (re-counted 2026-12-13).
5. Fall back to the server's `detail` when it is a string — **English,
   untranslated**. When it is FastAPI's validation list (a 422 with no `code`),
   never the list itself, which carries each refused text as `input`:
   `validationErrorMessage` names the cap of the first `string_too_long`
   (`textRuleTooLong(ctx.max_length)`), and anything else is `errorInvalidInput`
   (since 2026-11-09; until then the list was printed whole). The app holds
   every cap before a save ([constraints.md](../constraints.md)), so this is
   for builds and fields that do not.
6. Fall back to a generic message.

Step 5 is why the "Client" column below matters: a code with no client mapping
shows English to every user regardless of app language. See
[Unmapped codes](#unmapped-codes).

---

## Codes by area

`—` in the Client column means no `localizedApiError` case: the server's English
`detail` is shown.

### Authentication and session

| Code | Status | Raised at | Client |
|---|---|---|---|
| `not_authenticated` | 403 | `dependencies.py:90` | localized |
| `account_deactivated` | 403 | `dependencies.py:68`, `auth_service.py:92,235,252` | localized |
| `login_invalid` | 401 | `auth_service.py:85` | localized |
| `invalid_grant` | 401 | `auth.py:258` | localized |
| `email_unverified` | 403 | `dependencies.py:122` | localized |
| `incorrect_password` | 401 | `users.py:243` | localized |
| `reauth_required` | 401 | `users.py:281` | — |
| `unauthorized` | 401 | `internal.py:66` | — |
| `not_found` | 404 | `internal.py:52`; `web.py` `_association_file` (the `/.well-known` app-link files, unconfigured) | — |

`not_authenticated` is **403, not 401** — a missing `Authorization` header is
distinguished from an invalid one, and the Flutter `AuthInterceptor` only
refreshes or logs out on *codeless* 401s.

### Google Sign-In

| Code | Status | Raised at | Client |
|---|---|---|---|
| `google_token_invalid` | 401 | `auth.py:201` (×2) | localized |
| `google_account_mismatch` | 401 | `users.py:259` | localized |
| `google_reauth_required` | 401 | `users.py:274` | — |
| `google_email_unverified` | 409 | `auth_service.py:261` | localized; the verify-email banner shows its own `verifyEmailGoogleUnverified` |

`google_email_unverified` is branch 2 of the Google sign-in refusing to let an
unverified Google address into the account that already uses it. Until
2026-12-08 it answered with the default `auth_error`, so every language showed
the server's English `detail`; the `detail` is unchanged, for installed builds.
See [google-sign-in.md](../features/google-sign-in.md#the-three-branches).

### Registration, ToS and age gate

| Code | Status | Raised at | Client |
|---|---|---|---|
| `username_taken` | 409 | `auth_service.py:160` | localized |
| `email_taken` | 409 | `auth_service.py:170` | localized |
| `username_invalid` | 422 | `auth_service.py:139` | — |
| `display_name_invalid` | 422 | `auth_service.py:151` | — |
| `tos_required` | 400 | `auth.py:90`, `auth_service.py:122,292` | localized |
| `underage` | 400 | `auth.py:99,444`, `auth_service.py:132,316` | localized |
| `dob_required` | 400 | `auth.py:435`, `auth_service.py:310` | localized |
| `email_unavailable` | 400 | `auth.py:108`, `auth_service.py:146,286`, `email_change_service.py` | localized |

**Shape errors are 422; policy refusals are 400.** A future or >120-year date
fails the Pydantic validator (422); a real date under 16 answers 400 `underage`
from the router. `DateOfBirthField` refuses both before anything is sent, and a
400 that still arrives is shown in the reader's language via `errorUnderage` /
`errorDobRequired` — see [legal-and-age-gate.md](../features/legal-and-age-gate.md).

### Changing the email address

| Code | Status | Raised at | Client |
|---|---|---|---|
| `email_same_as_current` | 400 | `email_change_service.request_change` | localized |
| `email_change_limited` | 429 | `email_change_service.request_change` | localized |

The request also answers `email_taken` (409), `email_unavailable` (400) and the
re-authentication codes of `DELETE /users/me`. The change-email screen words
`email_unavailable` itself (`changeEmailUnavailable`): the shared string speaks
of creating an account — see [email-change.md](../features/email-change.md).

`email_unavailable` is the address of a suspended account that was erased
(`signup_blocks`), refused by both sign-up paths before any paid moderation
call. Its `detail` never says why — anyone can type any address at sign-up —
see [account-deletion.md](../features/account-deletion.md).

### Correcting the date of birth

| Code | Status | Raised at | Client |
|---|---|---|---|
| `dob_not_declared` | 409 | `dob_correction_service.request_correction` | unmapped until the app's screen (D2) |
| `dob_same_as_current` | 400 | `dob_correction_service.request_correction` | unmapped until the app's screen (D2) |
| `underage_confirmation_required` | 400 | `dob_correction_service.request_correction` | unmapped until the app's screen (D2) |
| `dob_correction_limited` | 429 | `dob_correction_service.request_correction` | unmapped until the app's screen (D2) |

A date in the future or over 120 years ago is a 422 (`validators/date_of_birth.py`).
`underage_confirmation_required` is the server half of the app's warning: a date
under 16 needs `confirm_under_minimum_age` — see
[dob-correction.md](../features/dob-correction.md).

### Follows

| Code | Status | Raised at | Client |
|---|---|---|---|
| `cannot_follow_self` | 400 | `follows.py:105` | localized |
| `not_following` | 404 | `follows.py:194` | localized — except the Following list's row action, which treats it as done (the row was stale) |
| `follow_request_not_found` | 404 | `follows.py:303` (×4 — accept ×2, reject ×2: missing, or no longer pending — re-checked inside the DELETE) | localized |
| `follow_request_already_accepted` | 400 | `follows.py:317` | localized |
| `cannot_reject_request` | 403 | `follows.py:384` | localized |
| `account_private` | 403 | `follows.py:57` | localized |
| `user_not_found` | 404 | `follows.py:115` (×6) | localized |

`DELETE /users/me/followers/{user_id}` raises nothing of its own: removing
someone who does not follow you is the state you asked for, so it answers 204.

### Blocking

| Code | Status | Raised at | Client |
|---|---|---|---|
| `cannot_block_self` | 400 | `users.py:625` | localized |

### Profile

| Code | Status | Raised at | Client |
|---|---|---|---|
| `image_url_not_allowed` | 422 | `users.py` (`update_my_profile`) | — |

`PATCH /users/me` may clear `avatar_url` / `cover_image_url` or resend the value
already stored, never point either somewhere new: the old prefix-only check let
anyone wear another user's avatar, or republish their own taken-down cover. New
images go through the upload endpoints, which scan them.

A blocked or banned profile answers **404 with the same body as a deleted one**,
so the blocked user is never told. There is no dedicated code for it.

### Itineraries and access

| Code | Status | Raised at | Client |
|---|---|---|---|
| `itinerary_not_found` | 404 | `dependencies.py:177` (×4) | localized |
| `itinerary_not_owner` | 403 | `dependencies.py:239` (×6) | localized |
| `itinerary_access_denied` | 403 | `itineraries.py:177` | localized |
| `allowlist_restricted_only` | 400 | `itineraries.py:920` | localized |
| `allowlist_user_exists` | 409 | `itineraries.py:934` | localized |
| `allowlist_user_not_found` | 404 | `itineraries.py:1006` | localized |
| `cannot_save_own_itinerary` | 400 | `itineraries.py:1889` | — |
| `currency_not_supported` | **422** | `validators/currency.py` `refuse_unknown_currency`: both creates and both PATCHes, before the text scan | — |

`currency_not_supported` refuses a currency outside `constants/currencies.py`
(the app picker's ISO codes) — only when the write changes it: a stored value
outside the list passes unchanged. A shape error, so 422.

`itinerary_not_owner` is deliberately the same code and wording whether the
caller was never granted edit rights or was granted them and lost view access.

### Concurrency (ETag / If-Match)

| Code | Status | Raised at | Client |
|---|---|---|---|
| `if_match_required` | **428** | `dependencies.py:189` | localized |
| `itinerary_stale` | **412** | `dependencies.py:201` (×3) | typed exception |

`itinerary_stale` becomes `ItineraryStaleException` in the repository before it
reaches `extractErrorMessage`. See
[etag-concurrency.md](../features/etag-concurrency.md).

### Edit lock and editors

| Code | Status | Raised at | Client |
|---|---|---|---|
| `itinerary_locked` | **423** | `edit_lock_service.py:87` | typed exception |
| `edit_lock_required` | **428** | `edit_lock_service.py:109` | typed exception |
| `edit_lock_lost` | **409** | `edit_lock_service.py:98` | typed exception |
| `editor_cannot_view` | 409 | `itineraries.py:1082` | localized |
| `editor_exists` | 409 | `itineraries.py:1069` | localized |
| `editor_is_owner` | 400 | `itineraries.py:1064` | localized |
| `editor_not_found` | 404 | `itineraries.py:1157` | localized |

**423 and 409 must never be collapsed.** 423 `itinerary_locked` means "you asked
to claim and cannot" — answerable by waiting or taking over. 409
`edit_lock_lost` means "you believed you held it and do not" — protect the
unsaved input. `editor_cannot_view` carries `{visibility, can_fix_with_allowlist}`
in `extra`: it is a question, not an error. Across a block in either direction
`POST /editors` answers **404 `user_not_found`** instead (since 2026-09-28): a
409 naming `visibility: public` could only mean the target had blocked the owner.

### Stops, tracks, segments, legs

| Code | Status | Raised at | Client |
|---|---|---|---|
| `stop_not_found` | 404 | `itineraries.py:1471` (×3) | localized |
| `track_not_found` | 404 | `itineraries.py:400` | localized |
| `rank_collision` | 409 | `itineraries.py:1362` | localized |
| `segment_not_found` | 404 | `itineraries.py:583` | localized |
| `segment_already_exists` | 409 | `itineraries.py:2047` (×2) | localized |
| `leg_not_found` | 404 | `itineraries.py:594` | localized |

### Annotations and ratings

| Code | Status | Raised at | Client |
|---|---|---|---|
| `annotation_not_found` | 404 | `itineraries.py:256` | localized |
| `rating_not_found` | 404 | `itineraries.py:1842` (×2) | localized |

### Moderation

| Code | Status | Raised at | Client |
|---|---|---|---|
| `image_moderation_rejected` | **422** | `itineraries.py:336` `_cover_refusal`, shared by `POST /image` and both form routes; `users.py` ×2 | localized |
| `text_moderation_rejected` | **422** | `text_moderation_service.py:237` | special: `moderationRejectionMessage()` |
| `text_contains_link` | **422** | `validators/links.py` `refuse_new_links`: every itinerary text write (`_scan_itinerary_text`), ratings, `PATCH /users/me`, `/auth/register` | special: `textRuleNoLinks(match)`; `localizedApiError` → `apiErrorTextContainsLink` |

`text_moderation_rejected` ships a `categories` list in `extra`. The client maps
each raw classifier id (`sexual/minors`, `illicit/violent`, …) to a plain-language
phrase and falls back to a generic message for unknown ids, rather than leaking
an internal identifier. **No compose form clears its field on this error.**

`text_contains_link` ships `field` and `match` in `extra`: the field whose new
value holds a link and the exact text found, which the client quotes. **422, not
400**, though it is a policy refusal: the user fixes it by editing one field —
the field-error case the age gate's "shape 422, policy 400" line exists to keep
apart — and both content refusals raised from a route body
(`text_moderation_rejected`, `image_url_not_allowed`) are 422 too. The app's
`text_rules.dart` refuses the same text before Save, so a current build meets
this code only for a field it does not check.

### Reports

| Code | Status | Raised at | Client |
|---|---|---|---|
| `report_own_content` | 400 | `reports.py:90` | localized |
| `report_rate_limited` | **429** | `reports.py:97` | localized |

### Appeals

All raised via `AppealError` in `services/appeal_service.py`.

| Code | Status | Raised at | Client |
|---|---|---|---|
| `appeal_reason_required` | 422 | `appeal_service.py:128` | — |
| `appeal_reason_too_long` | 422 | `appeal_service.py:133` | — |
| `appeal_target_not_found` | 404 | `appeal_service.py:140` | localized |
| `appeal_already_pending` | 409 | `appeal_service.py:155` | localized |
| `appeal_cooldown` | **429** | `appeal_service.py:163` | localized — 30 days after an appeal was decided `upheld` **or `reduced`** (a reduced hide changes nothing, so it used to be re-appealable at once) |
| `appeal_already_decided` | 409 | `appeal_service.py:327` | — |

### Translations

| Code | Status | Raised at | Client |
|---|---|---|---|
| `translation_language_unsupported` | 400 | `translations.py:63` | localized |

A well-formed language code the deployment does not offer
(`TRANSLATION_SUPPORTED_LANGS`) is a policy refusal, so 400; a malformed one
fails the schema's `pattern=` with a 422. The app only ever asks for a language
`GET /translations/config` listed, so in practice this answers a stale client.
With `TRANSLATION_PROVIDERS` unset the endpoint 404s with no code — the feature
is invisible, not refused.

### Google place search

| Code | Status | Raised at | Client |
|---|---|---|---|
| `place_search_rate_limited` | 429 | `places.py:79` | localized |
| `place_search_unavailable` | 503 | `places.py:89` | localized |

The first is the per-user hourly budget (`GOOGLE_PLACES_USER_HOURLY_LIMIT`),
answered with `Retry-After` to the next clock hour; the per-IP slowapi guard in
front answers its own plain 429. The second is Google failing — a timeout, a
non-200, or an answer that is not JSON — after the request was counted. With
`GOOGLE_PLACES_API_KEY` unset the endpoint 404s with no code. See
[places-and-maps.md](../features/places-and-maps.md).

### Bug reports

| Code | Status | Raised at | Client |
|---|---|---|---|
| `bug_report_empty` | 422 | `bug_reports.py:87` | — |

---

## Unmapped codes

These **17** have no `localizedApiError` case. None of them can reach an app
user, which is why they stay unmapped — a string in six languages for a message
nobody can see is dead weight:

| Code | Why the app never sees it |
|---|---|
| `username_invalid`, `display_name_invalid` | `create_user` re-runs the validators as defence in depth, but its only caller is `/auth/register`, whose `RegisterRequest` runs the same validators first and answers a Pydantic 422 |
| `appeal_reason_required`, `appeal_reason_too_long` | `AppealSheet` trims and refuses an empty reason, and caps the field at the same 2000 the server enforces |
| `appeal_already_decided` | raised only by `decide_appeal`, the operator's `/admin` path |
| `bug_report_empty` | the bug-report sheet's Send stays disabled until the message has non-whitespace text |
| `cannot_save_own_itinerary` | the bookmark is not rendered for the owner |
| `currency_not_supported` | the currency picker offers only the codes the server accepts — one list, held equal by `test_currency.py` |
| `google_reauth_required` | the Google delete path always sends a fresh token |
| `reauth_required` | fail-closed branch for an account with neither a password nor a provider |
| `unauthorized`, `not_found` | raised only by `/internal/moderation-sweep`, which has no app client |
| `image_url_not_allowed` | the app never PATCHes an image URL — it uploads through `/users/me/avatar` and `/users/me/cover` |
| `dob_not_declared`, `dob_same_as_current`, `underage_confirmation_required`, `dob_correction_limited` | no app screen asks for a correction yet; D2 adds `/settings/date-of-birth` and maps all four |

If a client change makes one of these reachable, it moves out of this table in
the same commit. `underage`, `dob_required` and `google_account_mismatch` were
here until 2026-09-27; the first two had translated strings in all six `.arb`
files that nothing read.

---

## Rules for adding a code

- Raise `ApiError`, never a bare `HTTPException`, when a client might branch on
  the reason.
- **Shape errors are 422; policy refusals are 400.** The client renders a field
  error for one and a message for the other.
- Keep `detail` stable — web templates and tests read it.
- Add the case to `lib/core/api/api_error_codes.dart` **and** an `apiError*` key
  to all six `.arb` files in the same change, or the code lands in the unmapped
  list above.
- Put machine-readable context in `extra`, never in `detail`.
- Add the row to this file.

---

## OPEN QUESTIONS

- **`user_not_found` (404) vs `appeal_target_not_found` (404) vs `not_found`
  (404)** all mean "the thing is not there" at different call sites, and
  `isGoneError()` on the client keys off the HTTP status rather than the code.
  Whether three codes for one condition is deliberate — each does carry a
  different `detail` — or accumulated is not determinable from the code.
- **`reauth_required` and `google_reauth_required` are both 401 on the
  account-deletion path** (`users.py:274,281`). Since the Flutter
  `AuthInterceptor` passes *coded* 401s through to the caller rather than logging
  out, both reach the screen — but nothing in `lib/` references either string, so
  which one the delete-account screen is meant to distinguish is not visible in
  the code.
