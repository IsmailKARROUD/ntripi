# Admin dashboard, appeals and the sweep

**Status:** shipped (**404s entirely unless configured**)
**Tables:** `moderation_log`, `appeals`
**Config:** `ADMIN_BASIC_USERNAME`, `ADMIN_BASIC_PASSWORD`, `ADMIN_SESSION_EXPIRE_MINUTES`, `MODERATION_SLA_HOURS`, `SWEEP_TOKEN`, `SWEEP_IN_PROCESS`, `SWEEP_INTERVAL_MINUTES`

## Purpose

A server-rendered Jinja2 dashboard at `/admin` where an operator works the
moderation queues, a user-facing appeal path for every reversible action, and a
periodic sweep that enforces the review SLA and re-checks content that was let
through during an outage.

## Rules

### Access

- **Two layers.** HTTP Basic is a coarse gate in front of a per-admin session
  login; the session cookie carries `scope="admin"`, which an API access token
  can never have (its claims are `{sub, exp, iat, sv}` only).
- **The cookie carries the account's `sv` too** (since 2026-12-13), checked on
  every page: `user_service.sign_out_everywhere`, which a completed email change
  calls, ends an open dashboard as it ends the app's sessions, and the admin
  signs in again. A cookie made before the claim existed reads as 0.
- **Both Basic credentials unset ⇒ every `/admin` route returns 404** — the panel
  is *invisible*, not merely locked. The router is also
  `include_in_schema=False`.
- **`users.is_admin` is set manually via SQL.** There is no API or UI to promote
  a user — a single-operator model (`models/user.py:80`).
- **`_LANES` is an allowlist** (`admin.py:832`) for the `next` parameter, which
  arrives in a form post and would otherwise be an open redirect off an
  authenticated admin session.
- `nav_counts` is injected in `_page` **only when `"admin"` is in the context**,
  so the login page does not pay for six `COUNT`s.
- **Only queues are badged.** Hidden / Removed / Suspended / Log are outcomes and
  would light permanently.

### Soft state

- `hidden_at` → owner-only. `deleted_at` → invisible to **everyone**.
- **An admin "delete" is a soft delete**; the *owner's* `DELETE /itineraries/{id}`
  is a hard delete. Two different operations behind one word.
- **`itinerary_detail` deliberately bypasses `can_view_itinerary`**
  (`admin_service.py:1022`) — hidden, removed and `only_me` content is exactly
  what a moderator must read. It returns `None` for a purged row, rendering a 404
  shell page. `public_page_live` mirrors the share gate exactly.
- **`_last_takedown_at` is a correlated subquery over `moderation_log`**
  (`admin_service.py:549`) because ratings and profiles have **no `hidden_at`**,
  so the log is the only record of *when*. Ordering by `updated_at` would be
  wrong — an author editing a hidden review would move it.
- `hidden_itineraries` excludes `deleted_at IS NOT NULL` so lanes do not
  double-count, and `overview_counts` mirrors each lane's predicate exactly.

### The moderation log

17 actions, in two groups:

- **Operator** — `dismiss, hide, unhide, undelete, delete, warn, ban, unban,
  appeal_restore, appeal_uphold, appeal_reduce`
- **System** (`admin_user_id IS NULL`) — `auto_reject, auto_hide_reports,
  auto_hide_sla, recheck, appeal_filed, legal_escalate`

`/admin/log` pages by `offset` over `created_at DESC, id DESC`. The `id`
tiebreaker is load-bearing: rows written in one transaction (a takedown and its
ban) share `now()`, so `created_at` alone let a page boundary split or repeat
them.

`HIDE_FAMILY = (hide, auto_hide_reports, auto_hide_sla, auto_reject)` is shared
by the log template (which actions it offers to reverse), `_last_takedown_at`,
and the appeal logic — so the UI and the appeal rules cannot disagree about what
is reversible.

**Automated rows carry `content_snapshot=None`** and no raw text, email or
display name. Operator rows keep their snapshot.

**How long a row lives** (since 2026-12-15, Privacy 2.10 §10). While the
account, trip or review it concerns exists, it stays — Account status, appeals
and repeat offences read it. Once that is gone (`target_type` + `target_id` no
longer names a row in `users`, `itineraries` or `itinerary_ratings`), the sweep
deletes it, with the reports about the same target and a trip's cover kept as
evidence at the erasure, **`MODERATION_RECORD_RETENTION_YEARS` after the newest
decision or report about it** (`sweep_service._purge_moderation_records`).
Anything a legal escalation names, open or closed, stays: how long that evidence
is kept is a lawyer's question ([backlog.md](../backlog.md)). Until then every
row was kept "without a time limit", a deleted account's email and username
included.

**One action, one row.** An operator hide of a rating, a profile or a queued text
flag goes through `moderation_actions.auto_hide(admin=…)`, which writes the single
operator row. Until 2026-09-28 it wrote a system `hide` and then an operator
`hide`, so the author saw the same violation twice.

**Never write an itinerary's moderation state from outside the owner's request
without `set_preserving_etag`** — 13 call sites go through it.

### Appeals

- **`hide` and every automated action are appealable.** `APPEALABLE_ACTIONS` is
  `delete, warn, ban, hide, auto_hide_reports, auto_hide_sla, auto_reject`: an
  auto-hide is provisional and nobody has judged it, so a one-tap appeal is the
  only thing between a false positive and a silenced user.
- **Filing an appeal writes its own `appeal_filed` log row** — proof the contest
  path was available and used.
- **One pending appeal per item.** An **upheld or reduced** appeal locks it for
  `REAPPEAL_COOLDOWN = 30 days`, measured from `updated_at` (the decision time).
  `reduced` counts because reducing a hide changes nothing; left out (before
  2026-09-28) the same appeal could be re-filed the moment it was answered.
- `_owns_target` (`appeal_service.py:83`) is the IDOR guard. A soft-deleted
  itinerary still carries `user_id`, so a removed trip stays appealable.
- **`_action_still_active`**: `ban` → `not user.is_active`; `delete` →
  `deleted_at IS NOT NULL`; `HIDE_FAMILY` → a per-target-type check; **`warn` →
  always true**, because a warning is a permanent record and stays contestable.
- **Three decisions:**
  | Decision | Effect |
  |---|---|
  | `restore` | for a content takedown: clears `deleted_at` + `hidden_at`, sets `approved` via `set_preserving_etag`, clears the classifier queue and dismisses the target's pending reports; for a `ban`: un-bans; for a `warn`: nothing else. A warn or ban appeal no longer un-hides a profile hidden on its own account (possibly under an escalation) |
  | `uphold` | status only; starts the 30-day cooldown |
  | `reduce` | a ban becomes a warning; a `delete` becomes a hide; **already in `HIDE_FAMILY` → honestly says the same as uphold** ("nothing to reduce it to") |
- `appeal.updated_at` is set **explicitly**, because SQLite has no `onupdate`
  semantics for a no-op UPDATE.
- **The log reason is `admin_response or appeal.user_reason`** — the user's own
  words are the reason of record.
- **`user_reason` is deliberately not text-moderated.**
- **A banned user cannot reach `/appeals/*`** — `is_active=False` 403s every
  authenticated request. The **public token form** is their only path: a JWT with
  `scope="appeal"` and a **30-day TTL that equals the re-appeal cooldown**.
  `/web/appeal-request` is enumeration-safe: it always renders the same page, and
  mints a link only if the address exists and has an appealable action.

### The sweep

`app/services/sweep_service.py`. **Idempotent by construction**;
`pg_try_advisory_lock(8215309471002117)` makes concurrent runs impossible
(skipped on SQLite). **The lock is taken and released on a dedicated connection**
held for the run: an advisory lock belongs to one physical connection, and the
sweep's session returns its connection to the pool at every commit — the unlock
used to run on a different one, leave the lock held by an idle pooled
connection, and make most later runs answer `skipped: locked` (SLA hides quietly
stopped).

**One of two drivers is required, or SLA auto-hide and post-outage re-checks
never run:**

- `SWEEP_IN_PROCESS=True` — an `asyncio` timer in the app process, interval
  `max(60, SWEEP_INTERVAL_MINUTES × 60)`. No token, no scheduler. The
  single-instance default.
- An external scheduler POSTing `/internal/moderation-sweep` hourly — keeps a
  wall-clock schedule across deploys, which restart the in-process timer.

**Both at once is safe** — the advisory lock makes the duplicate a no-op. The
loop re-raises `CancelledError`; swallowing it would break Starlette's lifespan.

**Three jobs:**

1. **SLA enforcement** — pending reports older than `MODERATION_SLA_HOURS`,
   oldest first, batch 200. Target gone → close as `auto_hidden`; otherwise
   `auto_hide(action="auto_hide_sla")`. A takedown settles **every** pending
   report on its target and a reversal (unhide, restore, granted appeal) dismisses
   the rest, so the sweep no longer re-hides what a moderator restored — see
   [content-reports.md](content-reports.md).
2. **Post-outage re-check** — `moderation_status == 'pending'` rows across
   itineraries (title, description, period note **and every stop, annotation and
   leg field that rolls up to it**), rating notes and users (username,
   display_name, bio), batch 100 across all three. Until 2026-09-28 only the
   header fields and display_name/bio were re-scanned and the row approved. A
   verdict → `auto_reject`; still pending → leave it; `approved`/`flagged` →
   **assigned, not escalate-only**, because `pending` means there was never a
   verdict to escalate from — except that clean text never approves an itinerary
   whose unscanned cover still waits in the flagged queue.
3. **Housekeeping** — expired `text_moderation_cache`; **reviewed**
   `text_moderation_decisions` past retention (**unreviewed rows are the queue
   and are never purged**); expired bug reports; notifications; idle device
   tokens; dead edit locks; image-check records past 90 days and reporters' IP
   hashes past a day (`moderation_service.purge_expired_logs`,
   `report_service.scrub_expired_ip_hashes` — each scan and anonymous report
   still runs its own, but until 2026-12-15 nothing else did, so a quiet week
   kept them past the policy's periods); and the moderation records and reports
   about what no longer exists, past `MODERATION_RECORD_RETENTION_YEARS` (above).
   That purge flushes first: the SLA step may just have closed a report, and a
   bulk delete under the session's pending write failed the whole commit. The
   covers it frees are deleted after the commit, best-effort
   (`storage.factory.delete_from_sync`).

After the commit, two more, each in its own try/rollback so neither can cost the
moderation work: the yearly Google place-ID refresh
([places-and-maps.md](places-and-maps.md)), then **deferred account
erasures** — deletions asked for at `/delete-account` while a legal escalation
held the account, erased once nothing holds them
(`account_service.erase_deferred`, each its own commit; see
[account-deletion.md](account-deletion.md)).

Emails are collected during the transaction and sent **after** the commit, each
wrapped. **The re-check does not scan images** — a fail-open upload
(`error_allowed`) is listed in `/admin/flagged` as "Not scanned" for a human, and
its itinerary stays `pending` until that review.

`SWEEP_TOKEN` unset ⇒ the endpoint **404s**, and `secrets.compare_digest` runs
**unconditionally** — including for a missing or short header — so response time
reveals nothing.

## Data model

`moderation_log` — `admin_user_id` FK SET NULL (**NULL = automated**),
`target_type`, `target_id` indexed (no FK), `action` CHECK (17 values), `reason`
NOT NULL, `content_snapshot` JSON, `created_at` indexed.

`appeals` — `user_id` FK **CASCADE** (appeals are not evidence),
`moderation_log_id` FK SET NULL, `target_type` CHECK, `target_id` **NOT NULL with
no FK** (denormalised so the one-pending and cooldown rules survive
`moderation_log_id` being nulled), `status` CHECK ∈ `{pending, upheld, restored,
reduced}`, `user_reason` NOT NULL, `admin_response`, `updated_at` (**drives the
cooldown**).

Full columns:
[reference/data-model.md](../reference/data-model.md#moderation_log).
Migrations: `e190f1dcbf2c` created both; `cc74b2080cbf` allowed rating targets;
`eb9d286c54fb` added system actions and legal escalations; `e17d93969953` allowed
`undelete`; `12b6e3451c36` allowed `hidden` on the itinerary status.

## API surface

### Admin — 31 routes, all HTML, `include_in_schema=False`

| Lane | Routes |
|---|---|
| session | `GET/POST /admin/login`, `POST /admin/logout` |
| overview | `GET /admin` |
| reports | `GET /admin/reports`, `POST /admin/reports/{id}/action`, `POST /admin/reports/bulk` |
| flagged images | `GET /admin/flagged`, `POST /admin/flagged/{log_id}/action` |
| text flags | `GET /admin/text-flags`, `POST /admin/text-flags/{decision_id}/action` |
| legal | `GET /admin/legal` (the open escalations, and below them the web deletions they hold — read-only, the sweep erases each once nothing holds it), `POST /admin/legal/takedown`, `POST /admin/legal/{id}/close` |
| appeals | `GET /admin/appeals`, `POST /admin/appeals/{id}/decide` |
| bugs | `GET /admin/bugs`, `POST /admin/bugs/{id}/close`, `POST /admin/bugs/{id}/jira` |
| birth dates | `GET /admin/dob-corrections`, `POST /admin/dob-corrections/{id}/decide` (`approve` \| `decline` \| `suspend`) — [dob-correction.md](dob-correction.md) |
| outcomes | `GET /admin/log`, `/hidden`, `/removed`, `/suspended` |
| itinerary | `GET /admin/itineraries/{id}`, `POST …/unhide`, `…/restore`, `…/remove` |
| reversals | `POST /admin/ratings/{id}/unhide`, `POST /admin/users/{id}/unhide`, `POST /admin/users/{id}/unban` |
| sign-up blocks | `POST /admin/signup-blocks/lift` — from a form on `/admin/suspended`: hashes the address typed in and deletes its block, the only way an erased suspended account's address signs up again |

`bulk_resolve` only accepts `dismiss` / `delete`, silently skips non-pending
rows, and for rating or profile targets calls `hide_reported_target(commit=False)`
— the previous branch closed them as `content_removed` **without touching the
content**. Bulk `dismiss` **skips a report whose target is legally escalated**,
the guard the single-report route already had (the checkbox is on every row), and
bulk `delete` shares `soft_delete_itinerary`'s side effects — the author's
notification and appeal email — which it skipped until 2026-09-28.

**The flagged queue** (`/admin/flagged`) lists soft-flagged scans and uploads the
provider never saw (`error_allowed`, shown as "Not scanned"). Labels render in
the scanning provider's terms through the `scan_label` filter
(`moderation_service.label_text`) — `racy (LIKELY)` for Cloud Vision,
`Suggestive (62%)` for Rekognition — here and in the itinerary page's image
scans. *Approve* clears the
image, not the itinerary: it lowers `flagged` to `approved` only when no other
text flag or queued image stands on it, and leaves `pending` for the sweep.
*Remove* first hashes the object at the key and compares it with the scan's
`image_hash`; a mismatch means the uploader has already replaced it, so nothing
is deleted or rejected and the row is closed with a note.

`sla_class`: `SLA_WARN=12h` → `sla-warn`, `SLA_LATE=24h` → `sla-late`, `None` →
`sla-ok` (neutral, not "freshly actioned").

### Appeals — user-facing

| Method | Path | Auth | Rate | Response |
|---|---|---|---|---|
| GET | `/appeals/violations` | Bearer | — | `ViolationsResponse{violations: [ViolationItem]}` |
| POST | `/appeals` | Bearer | 10/h | `AppealResponse` 201; with `?return=violations`, `ViolationsResponse` 201 |
| GET | `/appeal/{token}` | **none** | — | HTML form, or `token_invalid.html` — **always 200** |
| POST | `/web/appeal` | none | 10/h | `appeal_done.html` |
| GET | `/appeal` | none | — | `appeal_request.html` |
| POST | `/web/appeal-request` | none | 5/h | **always** `appeal_done.html` |

`ViolationItem` = `{id, action, target_type, target_id, item_title, created_at,
active, appealable, appeal_status, cooldown_until}`.
Errors: 422 `appeal_reason_required` / `appeal_reason_too_long`, 404
`appeal_target_not_found`, 409 `appeal_already_pending` / `appeal_already_decided`,
429 `appeal_cooldown`.

### Sweep

| Method | Path | Auth | Rate | Response |
|---|---|---|---|---|
| POST | `/internal/moderation-sweep` | `Bearer $SWEEP_TOKEN` | 10/min | the counters dict, or `{"skipped": "locked"}` |

Counters, in order: `sla_hidden, sla_already_hidden, rechecked, still_pending,
recheck_hidden, cache_purged, decisions_purged, bug_reports_purged,
notifications_purged, device_tokens_purged, security_log_purged,
refresh_tokens_purged, email_tokens_purged, email_change_links_sent,
email_change_requests_purged, edit_locks_purged,
translations_purged, place_search_usage_purged, place_ids_checked,
place_ids_changed, place_ids_missing, deferred_erasures, underage_erasures,
image_logs_purged, report_ip_hashes_cleared, moderation_records_purged,
reports_purged, evidence_images_deleted`. `translations_purged`
covers orphaned translations, translations of removed trips and stale
translation usage counters ([translations.md](translations.md#housekeeping));
`deferred_erasures` is the accounts the run erased
([account-deletion.md](account-deletion.md)); `underage_erasures` the accounts
deleted 30 days after a suspension for a date of birth under 16
([dob-correction.md](dob-correction.md)); the last five are the 2026-12-15
retention purges (above). New counters are appended, so the answer's keys never
move — `test_the_sweep_counters_are_the_last_keys` pins the tail.

## Config

| Var | Default | Notes |
|---|---|---|
| `ADMIN_BASIC_USERNAME` / `_PASSWORD` | unset | **both required, or `/admin` 404s** |
| `ADMIN_SESSION_EXPIRE_MINUTES` | 720 | 12 hours |
| `MODERATION_SLA_HOURS` | 20 | **validated `ge=1, le=22`** — the DSA clock starts when the report is *filed*, and 22 leaves margin for a run missed during a deploy |
| `SWEEP_TOKEN` | unset | **unset ⇒ the endpoint 404s** |
| `SWEEP_IN_PROCESS` | `False` | the in-app timer |
| `SWEEP_INTERVAL_MINUTES` | 30 | in-process only; floored at 60 s |
| `MODERATION_RECORD_RETENTION_YEARS` | 5 | how long moderation records, reports and evidence covers outlive what they concern, from the newest of them; **at least 1, at most `privacy.MODERATION_RECORDS_MAX_YEARS`** (5, what Privacy §10 promises) or startup refuses — lower it freely, raise the policy first |

## Flutter surface

There is no admin client — `/admin` is server-rendered. The user-facing half:

- **`AccountStatusScreen`** — route `/settings/account-status`, the single home
  for violations and appeals. `myViolationsProvider`
  (`AsyncNotifierProvider.autoDispose`, `MyViolationsNotifier`).
- **A long title folds, never cuts** (since 2026-12-04) — a card's title
  (`item_title`: a trip's title, or "Your review" / "Your profile"; the action's
  name when there is none) folds to two lines with "view more"
  (`ExpandableText`), and the status pill beside it stays on its first line.
  Until then a trip title past two lines ended in "…" with no way to the rest.
  Regression test: `test/widgets/appeal_sheet_test.dart`.
- **An appeal answers with the list, which the screen adopts** (since
  2026-10-22). `ProfileRepository.submitAppeal` sends `?return=violations`; the
  server answers the Account status list as it now stands — built by the GET's
  own helper, the appealed row marked pending — and the app adopts it
  (`MyViolationsNotifier.adopt`) where the screen is open, instead of
  downloading the list again. Filed from a hidden banner elsewhere, the screen
  is not open and nothing is adopted. The answer also becomes the list's cached
  GET (`cacheAsGet`). Regression test: `test/widgets/appeal_sheet_test.dart`.
- **Pulling Account status keeps the list** — the pull calls
  `MyViolationsNotifier.refresh()`, through `ReloadKeepsContent`
  ([itineraries.md](itineraries.md)), and waits for it. It used to call
  `ref.invalidate`, which returned at once — the spinner ended before the list
  came back — and let a failed rebuild replace the list with the error view.
- **`SuspendedScreen`** — route `/suspended`, for a banned account.
- A `moderation_action` notification routes here; **appeals must not get a second
  home**.
- `core/utils/appeal_link.dart` builds the public token link.

## Known gaps / TODOs

- **`csam_response_runbook.md` §6 is a decision table with an unticked "Signed
  off" column** (six stances awaiting counsel), §5 of the pipeline spec has two
  open operator steps (the runbook's counsel contact block, and the optional
  NCMEC registration), and §7's readiness checklist is unticked — including
  *"Calendar reminder for a quarterly dry run"*. See [backlog.md](../backlog.md).
- **`MODERATION_LOG_SYSTEM_ACTIONS` declares `"recheck"` but nothing writes it** —
  `_hide_after_recheck` writes `auto_reject`.
- **No admin-provisioning UI** — `is_admin` is SQL-only, consciously, until a
  second operator exists.
- `appeal_already_decided`, `appeal_reason_required` and `appeal_reason_too_long`
  have no client localization.
- `/web/appeal-request` imports the private `auth_service._email_html`
  (`web.py:405`).
- `moderation_actions.py:119`: itineraries are deliberately not fully handled
  there — their restore must also clear `hidden_at`/`deleted_at`, so those callers
  go through `admin_service._reverse_takedown` instead. Documented asymmetry, and
  a refactor candidate.
- Tests: `test_admin_auth.py`, `test_admin_moderation.py`,
  `test_admin_text_queues.py`, `test_appeals.py`, `test_auto_hide_appeals.py`,
  `test_moderation_sweep.py`, `test_csam_takedown.py`,
  `test_moderation_record_retention.py` all run.

## Related

- [content-reports.md](content-reports.md) — what fills the queues
- [text-moderation.md](text-moderation.md) · [image-moderation.md](image-moderation.md) — the other two queues
- [visibility-and-access.md](visibility-and-access.md) — what hiding does
- [etag-concurrency.md](etag-concurrency.md) — `set_preserving_etag`
- [notifications.md](notifications.md) — `moderation_action`, and why `ban_user` sends none
- [bug-reports.md](bug-reports.md) — the `/admin/bugs` lane and Jira
- [accounts-and-profiles.md](accounts-and-profiles.md) — `is_active`, `is_admin`
- [passwords-and-email.md](passwords-and-email.md) — the shared email plumbing
- `../../social_api/docs/csam_response_runbook.md`
- [places-and-maps.md](places-and-maps.md) — the sweep's yearly place-ID refresh
- [account-deletion.md](account-deletion.md) — the sweep's deferred erasures, the Legal lane's waiting deletions, the sign-up block lift
- [dob-correction.md](dob-correction.md) — the Birth dates queue, the under-16 suspension (`admin_service.suspend_account`) and its deletion
