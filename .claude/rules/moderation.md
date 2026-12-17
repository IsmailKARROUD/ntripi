---
paths:
  - "social_api/app/services/*moderation*"
  - "social_api/app/services/report_service.py"
  - "social_api/app/services/admin_service.py"
  - "social_api/app/services/sweep_service.py"
  - "social_api/app/services/block_service.py"
  - "social_api/app/services/appeal*"
  - "social_api/app/routers/admin.py"
  - "social_api/app/routers/reports.py"
  - "social_api/app/routers/appeals.py"
  - "social_api/app/routers/internal.py"
  - "social_api/app/constants/report_reasons.py"
  - "social_api/app/templates/admin/**"
  - "social_api/app/templates/appeal*"
  - "social_flutter/lib/core/moderation/**"
  - "social_flutter/lib/features/reports/**"
  - "social_flutter/web/nsfw/**"
---

# Moderation — text and image moderation, reports, CSAM, sweep, appeals, blocking

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Text Moderation

Provider-agnostic by construction — swapping providers is a config change, never a code edit.

- **Policy is ours, not the provider's.** `app/services/moderation_policy.py` holds the 13 categories with Ntripi's own (review, reject) thresholds; the provider's boolean `flagged` verdict is deliberately ignored. `POLICY_VERSION` is part of the cache key, so bumping it invalidates every cached verdict — **bump it whenever you touch a threshold**.
- **Providers**: `app/services/text_moderation_providers.py`. Chain is `openai → local → pending`. The OpenAI request body carries the text and the model name and **nothing else** — no user id, email, or content id, ever.
- **`text_moderation_cache`** holds no raw text and no user reference; `text_moderation_decisions` is the audit trail *and* the moderator queue (`reviewed_at IS NULL` = queued). Retention purges reviewed rows only.
- **Content state** lives on `itineraries.moderation_status` (shared by the image and text tiers), `itinerary_ratings.moderation_status`, and `users.moderation_status`. Stop / annotation / transport-leg text **rolls up to its parent itinerary** — hiding is itinerary-level, so a per-fragment status would have no read path.
- **Automated writes only ever RAISE severity** (`apply_moderation_status`, order `approved < pending < flagged < hidden < rejected`): a clean caption edit must not clear an unresolved image flag. Moderator and appeal paths assign directly to lower it.
- **An author's rewrite of a profile or review goes through `apply_author_edit_status`**: a whole-text rescan replaces an automated flag, but a takedown (`hidden`/`rejected`) is lifted only by a moderator or an appeal, and a partial profile edit only escalates. The cover endpoints never lower the status either.
- **Any moderation write to an itinerary from outside the owner's own request MUST go through `admin_service.set_preserving_etag` / `moderation_actions.set_status`.** `updated_at` IS the concurrency ETag; moving it 412s the author's open editor over a change they cannot see.
- **A long text is moderated in pieces** — `text_moderation_service.score_text` (a write) and `score_texts` (translation output): at most 2,000 characters and 4,000 UTF-8 bytes per piece, cut at paragraphs, then sentences, then spaces; the highest score per category across the pieces is the verdict (exactly the worst piece's, since each category is judged on its own threshold). A text that fits one piece is still today's single `score()` request. The cache keys on the whole text; `POLICY_VERSION` "2" marks the change.
- **A `hide_escalate` verdict must open a `legal_escalations` row, on every path.** Callers pass `ctx.escalate` to `moderation_actions.escalate_if_flagged` after their flush — the caller is the only party holding the row to point at. The one exception is a *rejected* minors verdict, escalated from `_finalize` against the **author**: nothing was stored, so there is no content row, exactly as a CSAM hash match escalates against the uploader.
- Operator gets an email when the provider chain degrades (fallback, or all-down), throttled to one per hour per level by `operator_alerts.notify_operator` (Shared Helpers) — the helper image moderation's outage alerts use too.

### Reports, thresholds, escalation
- `content_reports` is **polymorphic** (`target_type` + `target_id`, no FK on the id — evidence must survive a hard delete). Canonical reasons: `csam, sexual_content, violence_threat, hate_speech, harassment, other, spam`; legacy wire values (`nsfw`, `violence`, `copyright`) are accepted and normalized by `report_service.normalize_reason` so deployed clients keep working.
- Distinct-reporter counts hide content immediately (`REPORT_HIDE_THRESHOLDS`); the count drops by one (floor 1) when the content is already flagged or a classifier score corroborates the reason. `has_pending_report` idempotency is what makes reporters *distinct*.
- CSAM signals open a `legal_escalations` row, rendered in its own `/admin/legal` lane. The routine dismiss action refuses escalated reports, and closing one demands a written note. **No automated reporting to authorities** — deliberate.
- Automated audit rows (`moderation_log`, `admin_user_id IS NULL`) carry `content_snapshot=None` and no raw text, email, or display name. Operator rows keep their snapshot.

### CSAM takedown (response to a Cloudflare notice)
Detection is Cloudflare's, at serve time; the app's whole job is the response — `admin_service.csam_takedown(db, admin, path)`, driven by the form on `/admin/legal`. `parse_storage_key` normalises whatever the operator pastes (full URL, bare key, `/uploads/` prefix, `?v=` suffix) against the three deterministic key patterns, and **refuses anything it does not recognise** — guessing could suspend an unrelated account. Order is load-bearing: **hash the object before deleting it**, because afterwards the `rejected_csam` row and its SHA-256 are the only evidence (exempt from the 90-day purge via `moderation_service.PRESERVED_ACTION`). Then clear the URL (itineraries via `set_preserving_etag`), `deactivate_account`, one operator `ban` row (so `/admin/log`'s unban still works if a match is ever disputed), `escalate(source='hash_match')` against the **user** (no content row survives to point at), commit — evidence, suspension, and escalation as one transaction — and finally delete the object best-effort. The uploader is never emailed. Procedure and counsel sign-offs: `social_api/docs/csam_response_runbook.md`; pipeline: `media_pipeline_spec.md`.

### Sweep
`app/services/sweep_service.py` — SLA auto-hide, post-outage re-check, and the retention purges `test_retention_coverage.py` lists (since 2026-12-13 also the security log after `SECURITY_LOG_RETENTION_DAYS`, and session and email-link tokens 30 days after they expire; since 2026-12-15 image-check records and reporters' IP hashes, which used to wait for the next scan or report, and — `_purge_moderation_records`, flushing first — the moderation records and reports about what no longer exists, `MODERATION_RECORD_RETENTION_YEARS` after the newest of them, with the trip covers kept as evidence deleted after the commit), and — after the deferred deletions — an account 30 days after its suspension for a date of birth under 16 (`dob_correction_service.erase_underage`). Idempotent by construction; `pg_try_advisory_lock` makes concurrent runs impossible (skipped on SQLite). Invoked by `POST /internal/moderation-sweep` (bearer token, `secrets.compare_digest`, rate-limited, `include_in_schema=False`) or the in-process timer.

### Appeals
`hide` and every automated action (`auto_hide_reports`, `auto_hide_sla`, `auto_reject`) are **appealable** — an auto-hide is provisional and nobody has judged it. Filing an appeal writes its own `appeal_filed` audit row.

### Blocking
`user_blocks` (both FKs CASCADE — a block is a preference, not evidence). `block_service.is_blocked_either_way` is consulted inside `can_view_itinerary`; `blocked_user_ids` filters list queries. Visibility is cut in **both** directions, and a blocked profile 404s identically to a deleted one so the blocked user is never told.

### Frontend rules
- The word-list filter (`lib/core/moderation/text_precheck.dart`) **warns, never blocks**: any failure returns "clean", the submit control stays enabled, and text is never mutated or cleared. The text rules (`shared/widgets/text_rules.dart`) are a different thing: the link check and each field's cap repeat refusals the server makes (422 `text_contains_link`, 422 `string_too_long`), so they do hold Save back, on every field, titles and place names included — and never cut a text.
- The word-list filter is applied to free prose only — **never to titles or place names**. European place names false-positive on wordlists (Bitche, Condom, Sexbierum, Wank); flagging a real destination teaches users to ignore the warning. The backend still moderates titles, where a context-aware classifier can tell the difference.
- `ModerationStatus.fromString` degrades unknown values to `approved` — a newer backend must never crash a deployed client.
- `pending` and `flagged` are internal and are NOT surfaced to the author. Only `hidden` is, with a reason and a one-tap appeal.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`lib/core/moderation/nsfw_precheck.dart` `isLikelyNsfw(bytes)`** — the one NSFW decision for every platform: `nsfw_precheck_io.dart` (TFLite) and `nsfw_precheck_web.dart` (NSFWJS, through `web/nsfw/nsfw_glue.js`) only return the porn / hentai / sexy scores; the facade applies the thresholds and `kNsfwPrecheckBudget` (5 s — a model that cannot answer in time lets the pick through to the backend scan). Call `warmUpNsfwPrecheck()` when an upload field mounts. Until 2026-11-07 each platform decided for itself and the web's model never loaded.
- **`app/services/moderation_service.py` `_PROVIDERS`** — the one seam between `moderate_or_raise` and an image scanner: per `MODERATION_PROVIDER` name, the settings it needs (what the "not configured" alert names) and its scan, which returns a verdict or raises. A new provider is an entry here plus a name in `config.IMAGE_MODERATION_PROVIDERS` — never a second reject / flag / fail-open path. `label_text(label)` beside it is the one rendering of a stored scan label (a level for Cloud Vision, a percentage for Rekognition): the flag email, and both admin pages as the `scan_label` filter.

## Hosting / Deployment

Optional (image moderation — the backend tier): `MODERATION_ENABLED=True` is the master switch, and `MODERATION_PROVIDER` picks the scanner — `rekognition` (default) or `google_vision`; any other value refuses startup. One provider at a time, no fallback chain. Rekognition: `MODERATION_AWS_ACCESS_KEY_ID` · `MODERATION_AWS_SECRET_ACCESS_KEY` · `MODERATION_AWS_REGION` (e.g. `eu-west-1`) · `MODERATION_REJECT_THRESHOLD=80` · `MODERATION_FLAG_THRESHOLD=50` (confidence %, Rekognition only); IAM policy needs only `rekognition:DetectModerationLabels`; set an AWS Budgets $50/mo alert on Rekognition. Google Cloud Vision: `MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON` (the whole service-account JSON, not a path — its own key, never `FCM_SERVICE_ACCOUNT_JSON`'s, so revoking one never stops the other; a real secret) · `MODERATION_GOOGLE_REJECT_LIKELIHOOD=VERY_LIKELY` · `MODERATION_GOOGLE_FLAG_LIKELIHOOD=LIKELY` (SafeSearch levels `POSSIBLE` / `LIKELY` / `VERY_LIKELY`, never percentages; a reject level below the flag level refuses startup). It calls `eu-vision.googleapis.com` with `parent=projects/{project_id}/locations/eu` (the key's own `project_id`), so images are checked in the EU; the project needs the Cloud Vision API enabled and billing on, and Google documents no IAM role for images sent inline. Disabled (default) or a setting of the selected provider missing = uploads stored unscanned, exactly as before — but a missing setting while `MODERATION_ENABLED=True` also emails the operator, naming only that provider's settings, at most once an hour. Scan runs after Pillow processing, before storage: hard-reject (Rekognition: explicit nudity / violence / gore ≥ reject threshold; Cloud Vision: `adult` or `violence` at the reject level) → 422, nothing stored; soft-flag (any Rekognition label ≥ flag threshold; Cloud Vision `adult` / `violence` / `racy` / `medical` at the flag level, `spoof` ignored) → stored + logged + operator-emailed (`OPERATOR_EMAIL`); a failed scan (a provider error, or an answer that is not a verdict) → stored as `pending` (fail-open), and the operator is emailed, at most once an hour. Client-side pre-check (NSFWJS web / TFLite mobile) is a UX/cost optimization only — the backend is the authority; both models are committed, the same network on each platform (see `social_flutter/{assets/models,web/nsfw}/README.md`), and it runs on the picked file before the crop editor opens.

Optional (text moderation): `TEXT_MODERATION_PROVIDER=openai|local|disabled` (default `disabled`) · `OPENAI_API_KEY` · `TEXT_MODERATION_MODEL=omni-moderation-latest` · `TEXT_MODERATION_TIMEOUT_SECONDS=5.0` · `TEXT_MODERATION_CACHE_TTL_DAYS=30` · `TEXT_MODERATION_LOG_RETENTION_DAYS=90`. Startup **fails** if `openai` is selected without a key — a silent downgrade to the wordlist is worse than not booting.

Moderation sweep — **one of the two drivers is required**, or SLA auto-hide and post-outage re-checks never run: `SWEEP_IN_PROCESS=True` (timer in the app process; no token, no scheduler — the single-instance default) **or** an external scheduler running `curl -X POST -H "Authorization: Bearer $SWEEP_TOKEN" https://ntripi.app/internal/moderation-sweep` hourly (keeps a wall-clock schedule across deploys, which restart the in-process timer). Both at once is safe — the advisory lock makes the duplicate a no-op. Also: `MODERATION_SLA_HOURS=20` (≤22, validated) · `SWEEP_TOKEN` (unset ⇒ `/internal/moderation-sweep` 404s) · `SWEEP_INTERVAL_MINUTES=30` (in-process only; floored at 60s).

Optional (reports/safety): `REPORT_HIDE_THRESHOLDS` (comma `category:count`) · `REPORT_RATE_LIMIT=10/hour` · `ABUSE_CONTACT_EMAIL=abuse@ntripi.app` (must match the in-app address AND the store listing).

Optional (moderation records): `MODERATION_RECORD_RETENTION_YEARS=5` (1 to 5) — how long the moderation decisions and reports about a deleted account, trip or review, and a trip's cover kept as evidence, outlive it, counted from the newest of them (the owner's choice, 2026-12-15: a variable, at most five years). Privacy §10 promises at most `privacy.MODERATION_RECORDS_MAX_YEARS` (5): lower the variable freely; a higher one refuses startup — raise the policy first, in six languages, with a new version. Whatever a legal escalation names stays. The default needs no deploy change.

## What NOT To Do

- Do NOT moderate a long text as one input — `score_text` / `score_texts` read it in pieces; one long input dilutes a bad sentence and long non-Latin input has been refused outright
- Do NOT call `moderate_or_422` as a `Depends` — endpoint body only, or a 412 spends a paid moderation call
- Do NOT send anything but the text to a moderation provider — no user id, email, or content id
- Do NOT send Cloud Vision anything but the image, the SafeSearch feature and `parent` — no user id, email, storage key or URL, the same rule as the text providers
- Do NOT read an absent SafeSearch category as unlikely — proto3 JSON omits an enum left at zero, and Google's zero is `UNKNOWN`; an `UNKNOWN` `adult` or `violence` is a failed scan, never an approval
- Do NOT map Cloud Vision's likelihoods onto Rekognition's percentages — the audit row would claim a confidence Google never gave; its labels are `{name, likelihood}`
- Do NOT give Cloud Vision FCM's service-account key, or push the moderation one — one key per job, so revoking either never stops the other
- Do NOT add the `google-cloud-vision` SDK — it is gRPC and bypasses `requests.Session.send`, so a slow scan would vanish from the slow-request log
- Do NOT add a second reject / flag / fail-open path for a new image provider — it is an entry in `moderation_service._PROVIDERS`, whose scan returns a verdict or raises
- Do NOT write an itinerary's moderation state from outside the owner's request without `set_preserving_etag` — it 412s their open editor
- Do NOT assign a text verdict on an author's edit — `apply_author_edit_status`; assigning let any edit un-hide a taken-down profile or review
- Do NOT change a threshold in `moderation_policy.py` without bumping `POLICY_VERSION` — stale verdicts would survive in the cache
- Do NOT consume `ctx.escalate` without calling `escalate_if_flagged` — hiding without the `legal_escalations` row keeps a CSAM signal out of `/admin/legal`
- Do NOT moderate report notes, appeal reasons, bug-report messages, or admin action reasons — rejecting a report that quotes the abuse it reports is a safety regression
- Do NOT put raw content text, emails, or display names in an automated `moderation_log` row
- Do NOT raise `privacy.MODERATION_RECORDS_MAX_YEARS` (or let `MODERATION_RECORD_RETENTION_YEARS` exceed it) without a new privacy version that says the new period in §8 and §10, and the help's `#what-deletion-keeps`, in all six languages — data already kept was promised the shorter period, and keeping data past a declared period is an offence under Law 09-08 (Art. 55); startup refuses a higher variable, and `test_moderation_record_retention.py` names each language's words for the number
- Do NOT bulk-delete or bulk-update from the sweep without `synchronize_session=False`, or after an ORM write without a `db.flush()` first — reconciling the session compares dates in Python against rows SQLite returned without a timezone, and a bulk delete under a pending ORM write fails the whole commit
- Do NOT purge, downgrade, or otherwise touch `rejected_csam` rows in `image_moderation_logs` — the object is deleted in the same action, so the row and its hash are the only evidence and their retention is a legal duty
- Do NOT delete the object before hashing it in `csam_takedown` — the order is the evidence
- Do NOT email the uploader or surface a CSAM-specific message on a takedown — it tells someone whose upload matched a law-enforcement corpus exactly what was detected
- Do NOT decide the NSFW pre-check in a platform file — they return scores, and `nsfw_precheck.dart` decides for both, or a picture the phone refuses goes through on the web
- Do NOT load the web NSFW model without `{ type: 'graph' }`, or load `tf.min.js` beside `nsfwjs.min.js` — the first threw inside a catch and left the web pre-check silently off until 2026-11-07; the second registered every kernel twice (`nsfw_web_assets_test.dart`)
- Do NOT apply the client text filter to titles or place names — European place names false-positive
- Do NOT let a client-side filter block submission, mutate text, or clear a compose field
- Do NOT close only the report in hand when content is hidden or restored — `admin_service.resolve_pending_reports` settles the target's other pending reports, or the SLA sweep re-hides what a moderator restored
- Do NOT approve an itinerary's status from an image review or a clean text re-check while another unreviewed signal stands on it — `approve_flagged` lowers only `flagged`, and the re-check leaves `pending` while an unscanned upload waits in `/admin/flagged`
- Do NOT write two audit rows for one operator hide — pass `admin=` to `moderation_actions.auto_hide`
