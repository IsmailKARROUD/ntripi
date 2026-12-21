# Decision log

Append-only. Oldest first, newest last. **Never edit or delete an entry** — a
reversed decision gets a new entry at the bottom that supersedes the old one and
links to it.

Dates come from git history (438 commits, 2026-03-12 → 2026-09-02) and from the
date each Alembic revision was **first added**, which dates the schema decision
behind it. Where no commit anchors a decision it is marked **undated** rather
than guessed at. Two gaps in the history — 2026-05-26 → 2026-06-11 and
2026-08-18 → 2026-08-29 — are why interpolation is refused.

---

### 2026-03-12 — Monorepo with a strictly separated backend and frontend

**Context.** One person building a FastAPI backend and a Flutter app for three
platforms.
**Decision.** One repository, `social_api/` and `social_flutter/`, sharing **no
code** — HTTP/JSON only. UUID primary keys everywhere, carried as `String` in
Dart.
**Consequences.** The two halves version and deploy independently; every contract
change has to travel over the wire, which is what makes the API shape matter so
much later. UUIDs cost index size but remove any need for id-guessing defences.
**Alternatives rejected.** Two repositories (coordination overhead for one
person); a shared codegen layer (would reintroduce coupling and require
build_runner, rejected separately).

---

### 2026-03-13 — Accounts are private by default

**Context.** A social app whose content is people's travel plans.
**Decision.** `users.is_private` defaults `True`. New itineraries default
`only_me`.
**Consequences.** Every new account starts invisible, so growth depends on
deliberate sharing. The private→public flip needs a bulk auto-accept path, which
now lives in `update_me`.
**Alternatives rejected.** Public by default with an opt-out (the usual choice,
and the wrong one when the content is somebody's itinerary and home city).

---

### 2026-03-15 — Four-level visibility replaces the `is_public` boolean

**Context.** `is_public` could not express "my followers" or "these five people".
**Decision.** `visibility` ∈ `public | followers | restricted | only_me`, with
`itinerary_allowed_users` backing `restricted`. One function,
`can_view_itinerary()`, owns the ladder.
**Consequences.** Every read path in the project calls that one function, and the
edit ladder later delegates to it rather than duplicating it — the single most
load-bearing structural decision in the codebase. The column shipped without a DB
CHECK, which is still true.
**Alternatives rejected.** A boolean plus a separate share table (cannot express
`followers`); per-stop visibility (no read path would have been cheap enough).
Migration `c3d2e1f0a9b8`.

---

### 2026-04-19 — GDPR deletion keeps ratings by anonymising them

**Context.** A hard account delete would erase ratings other people rely on to
judge a trip.
**Decision.** `itinerary_ratings.user_id` is `ON DELETE SET NULL`. The account and
its own content are hard-deleted; a documented set of evidence columns keep their
rows with a NULL user.
**Consequences.** A trip keeps its score after a reviewer leaves. `rating_count`
stays honest. The deletion path has to decrement other users' counters *before*
the cascade, and nulls `user_id` explicitly as belt-and-braces.
**Alternatives rejected.** Cascading ratings away (would silently re-score every
trip a departing user had rated); soft-deleting accounts (a GDPR erasure request
is not satisfied by a flag).

---

### 2026-04-22 — Community ratings replace the owner-declared `safety_rating`

**Context.** `itineraries.safety_rating` was set by the trip's author.
**Decision.** Drop the column. Introduce `itinerary_ratings` with a required
overall score and five optional dimensions (safety, experience, accessibility,
family-friendly, and later crowdedness), one row per user per trip.
**Consequences.** The number means something. Averages must be computed in SQL,
the aggregate has to exclude moderated reviews, and each rating needs its own
`moderation_status` so an abusive review cannot take down the trip.
**Alternatives rejected.** Keeping both (two numbers called "safety" on one
screen); a single overall score only (loses the dimension that travellers
actually ask about). Migrations `07035928fd6c`, `a1b2c3d4e5f6`, `b7c8d9e0f1a2`.

---

### 2026-04-23 — `CLAUDE.md` as the conventions file, and a portability rule set

**Context.** Most of the code is written with an AI assistant, and conventions
were being re-derived every session.
**Decision.** One root `CLAUDE.md` holding architectural rules and a "What NOT To
Do" list, plus five portability rules: env-var config, a single root Dockerfile,
no platform-specific features, storage behind an abstraction, and no shared
backend/frontend code.
**Consequences.** The rules held — there is not one `Color` literal outside
`app_theme.dart`, and the storage abstraction made the R2 migration a config
change. The file also grew to 1,011 lines with no navigation, which is why
`docs/` now exists beside it.
**Alternatives rejected.** Per-directory convention files (an agent reads the root
first); documenting nothing and relying on code review (there is one reviewer).

---

### 2026-04-27 — Conservative username policy with `username_lower` as the key

**Context.** Case-insensitive uniqueness, and handles that appear in share URLs.
**Decision.** `username_lower` is UNIQUE and **the only lookup key**; `username`
keeps display casing. Pattern `^[a-zA-Z][a-zA-Z0-9_.]{2,28}[a-zA-Z0-9]$`, no
consecutive `.`/`_`, a 68-entry reserved list. A separate free-Unicode
`display_name`.
**Consequences.** `User.username == …` is a bug anywhere it appears. Usernames
became immutable, because `build_profile_share_url` depends on it.
**Alternatives rejected.** `LOWER(username)` functional index (easy to forget at
a call site); allowing Unicode usernames (homoglyph impersonation in a share URL).
Migration `d4e5f6a7b8c9`.

---

### 2026-05-02 — Filesystem storage → Cloudflare R2

**Context.** Railway's filesystem is ephemeral; images vanished on redeploy
without a mounted volume.
**Decision.** Add an R2 backend behind the existing `Storage` ABC. Keep filesystem
as the local-dev and rollback path.
**Consequences.** Because the abstraction already existed, this was a config
change plus one class. R2 later became a **compliance dependency**: Cloudflare's
CSAM scanning only sees images served through the zone, so `STORAGE_BACKEND=r2`
with any `R2_*` var missing now raises at startup, and an `r2.dev`
`R2_PUBLIC_URL` logs a warning. Filesystem `public_url` returns a relative path,
which is why `absolute_storage_url` exists.
**Alternatives rejected.** A Railway persistent volume (works, but keeps images
off the CDN and out of the CSAM scan); presigned direct-to-R2 uploads — rejected
in writing at `media_pipeline_spec.md:70`, because the server would never see the
bytes it is supposed to scan and strip EXIF from.

---

### 2026-05-04 — Place types become 11 purpose-based categories; `destination` → `arrival`

**Context.** The original place taxonomy described venue kinds rather than what a
traveller goes there to do.
**Decision.** 11 camelCase values in `stops.place_type`: `eatDrink, sleep, pray,
learnSee, buy, playWatch, nature, travel, healBathe, entertainment, sight`. The
final stop role is renamed `arrival`.
**Consequences.** `PlaceType.fromString()` must handle legacy values and return
null for unknowns — it is the only permitted way to read the field. `travel` was
later renamed `transport` (2026-07-04, `c78a28a2e02f`). The column still has no DB
CHECK; the Pydantic regex is the only gate.
**Alternatives rejected.** A venue-type taxonomy (users do not think in venue
types); a free-text tag (unfilterable).

---

### 2026-05-05 — Stop role is derived from position, not stored

**Context.** Users were being asked to label a stop as origin / waypoint /
arrival, which is information the list order already carries.
**Decision.** Drop `stops.type`. Derive the role client-side in
`Itinerary._parseTracks()`: one track → all `origin`; two or more → first
`origin`, last `arrival`, rest `waypoint`.
**Consequences.** Reordering can never produce an inconsistent labelling, because
there is nothing to keep in sync. `Stop.fromJson` sets a placeholder and the real
role is assigned after deserialisation. The model file says "Never add it back".
It also broke the share page — `794725c` (2026-05-20) fixed a 500 from a leftover
`stop.type` access, which a live `test_share.py` would have caught.
**Alternatives rejected.** Keeping the column and recomputing on write (two
sources of truth); a DB trigger (same problem, further from the reader).
Migration `f1e2d3c4b5a6`.

---

### 2026-05-07 — Fractional indexing with first-class tracks

**Context.** Integer stop positions meant a mid-list insert rewrote every row
above it — 25 UPDATEs in a 50-stop trip — and those writes raced with concurrent
edits. Parallel alternatives ("Hotel A or Hotel B") had no representation at all.
**Decision.** `tracks` becomes a real table. `tracks.rank` and `stops.rank` are
lexicographic base-62 strings, `TEXT COLLATE "C"`. `services/ordering.py` owns
`key_between` / `n_keys_between`. A track exists only while it holds ≥1 stop,
enforced in application code.
**Consequences.** An insert or a move writes **one** row. `COLLATE "C"` is
required so SQL order matches Python order. `_two_phase_renumber` with `!`-prefixed
temporary ranks exists to dodge the UNIQUE constraints during a full rewrite, and
`add_stop` needs a 3-attempt retry on rank collision. Out-of-order anchors answer
**412**, not 422 — they mean the client's list is stale. The clean-slate migration
wiped stops, segments and annotations. **The same commit skipped six test files
with `"rewriting after fractional-indexing refactor"`, and they are still
skipped** — see [backlog.md](backlog.md).
**Alternatives rejected.** Integer positions with gaps (still rewrites on
exhaustion, and the gap size is a guess); a linked list (no `ORDER BY`); a
`parallel_position` column, which had shipped the day before (2026-05-06,
`c5d6e7f8a9b0`) and was replaced by tracks a day later. Migration
`d5e6f7a8b9c0`.

---

### 2026-05-12 — The cache ETag is split from the concurrency ETag

**Context.** `If-Match` on itinerary mutations already used `updated_at` as an
ETag. Bandwidth on repeated GETs was the separate problem.
**Decision.** Add `ETagMiddleware`, which hashes any JSON GET body to a 16-char
opaque token and answers 304 on `If-None-Match`. **It leaves an endpoint-set
`ETag` alone**, so `GET /itineraries/{id}` keeps emitting the ISO concurrency
token and the 304 round-trip still works against it.
**Consequences.** Two mechanisms share a header name and a normalisation function
but not a value format. `_normalize_etag` has to absorb Cloudflare's `W/` weak
prefix and Dart's `Z` vs Python's `+00:00`. Later designs are shaped by it: the
edit-lock GET carries absolute timestamps and **no** remaining-seconds field
specifically so its body is byte-stable and the 304 fires on every poll.
**Alternatives rejected.** Reusing `updated_at` for caching too (wrong for every
endpoint that is not one itinerary); `Last-Modified` (second resolution is too
coarse). Commits `71078a2`, `3968f71`, `eea9554`.

---

### 2026-05-14 — Alembic migration rules, after five revision-ID collisions

**Context.** The placeholder revision id `a1b2c3d4e5f6` had been hand-written for
**three different migrations** and `42f3ed3997b2` for two. Each collision forked
the chain and crashed the deploy, producing eight separate head-fixing commits
between 2026-04-27 and 2026-05-14.
**Decision.** Never hand-write a revision id — generate it. Always verify a single
head with `alembic heads` before committing. Never keep two files with the same
id. `down_revision` must be read from `alembic heads`, not guessed from filenames.
Written into `CLAUDE.md`.
**Consequences.** No collision since. Later additions: adding an index to a
populated table needs `CREATE INDEX CONCURRENTLY` inside an
`autocommit_block()`, guarded on the dialect — which forfeits the migration's
atomicity in exchange for not holding a write lock through a deploy.
**Alternatives rejected.** A CI check on head count (would have worked; nobody had
CI); sequential integer revisions (Alembic's own docs advise against it for
branching). Commit `e360f99`.

---

### 2026-05-19 — `StatefulShellRoute` replaces the hand-rolled `_AppShell`

**Context.** Switching tabs rebuilt each tab's widget tree, losing scroll position
and refetching.
**Decision.** `StatefulShellRoute.indexedStack` with five branches — `/search`,
`/profile/me`, `/itineraries`, `/saved`, `/feed`.
**Consequences.** Each branch's tree stays alive, so keep-alive providers render
their previous data on a second visit — which is why several screens now refetch
explicitly on open. `/profile/:userId` must be declared *after* the shell so
`/profile/me` wins.
**Alternatives rejected.** An `IndexedStack` inside one route (loses per-branch
navigation); `AutomaticKeepAliveClientMixin` per screen (per-widget, not
per-branch). Commit `4d869bd`.

---

### 2026-06-12 — Short access tokens plus rotating refresh tokens

**Context.** A 24-hour JWT was the whole session. A leak meant a day of access,
and there was no revocation.
**Decision.** `ACCESS_TOKEN_EXPIRE_MINUTES=15`; a rotating refresh token with a
`family_id`, 30-day inactivity expiry, stored only as a SHA-256 hash. **Replaying
a revoked token revokes the whole family.** `revoke()` no-ops on an unknown token
so it cannot become a validity oracle. The client refreshes transparently.
**Consequences.** Every write path can now be invalidated — password change and
reset both call `revoke_all_for_user`. The access token deliberately carries no
`scope` claim, and that *absence* is what the admin session and the appeal token
check against. `rotated_to` and `user_agent` are captured and still unread.
**Alternatives rejected.** Long-lived JWTs with a denylist (needs the same table
plus a check on every request); server-side sessions (gives up statelessness for
a mobile client). Migration `340e256514b7`.

---

### 2026-06-20 — Google Sign-In, and email verification effectively via Google

**Context.** Verifying email addresses needed an email provider and a flow;
high-value actions needed *some* verification signal.
**Decision.** `POST /auth/google` with manual `aud` and `iss` checks after
`verify_oauth2_token`. Three branches: sign in, link to an existing email account
(**only if Google reports the address verified**), create new.
`require_verified_email` gates nine write endpoints.
**Consequences.** Dual-method accounts exist and can delete themselves with
either credential. All three client ids empty means Google sign-in is silently
off. The server later became the only place that knows whether a token means
signup or sign-in, which forced consent-on-demand. `/auth/register` does email a
verification link, so `require_verified_email`'s "only via Google" message is now
stale.
**Alternatives rejected.** Email-only verification (a provider dependency on the
critical signup path); trusting the Google token's `aud` without checking it
(accepts tokens minted for any app). Migration `0a2c5b2f918e`.

---

### 2026-07-27 — Image moderation as a two-tier, fail-open pipeline

**Context.** User-uploaded cover images and avatars are served publicly.
**Decision.** AWS Rekognition `DetectModerationLabels` inside
`process_and_store`, **after** Pillow processing and **before** storage. Hard
reject (≥80) → 422 and nothing stored; soft flag (≥50) → stored, logged,
operator emailed; **AWS error → stored as `pending` (fail-open)**. A client-side
pre-check is a UX/cost optimisation only.
**Consequences.** An AWS outage cannot block every upload; the `pending` status is
what the sweep's post-outage re-check looks for — though the re-check only
re-scans *text*, so a fail-open image is never looked at again. Off by default, so
a missing credential degrades to "stored unscanned". The client pre-check is still
inert on both platforms because neither model file is vendored.
**Alternatives rejected.** Fail-closed (an AWS outage becomes an app outage);
scanning before Pillow (EXIF and resizing would change the bytes that were
scanned); client-side only (trivially bypassed). Migration `b858424a1092`.

---

### 2026-07-28 — Moderation is soft state, and moderator writes preserve the ETag

**Context.** Hiding or removing content had to be reversible and appealable, and
`updated_at` was already the concurrency ETag.
**Decision.** `hidden_at` (owner-only) and `deleted_at` (invisible to everyone,
owner included) as soft state on `itineraries`. **`admin_service.set_preserving_etag`
is the only way to write an itinerary's moderation state from outside the owner's
request.**
**Consequences.** 13 call sites go through it. Without it a moderator action would
412 the author's open editor over a change they cannot see. An admin "delete" is a
soft delete while the *owner's* `DELETE /itineraries/{id}` is a hard delete — two
operations behind one word. Ratings and profiles have no `hidden_at`, so
`moderation_log` is the only record of *when*, which is why `_last_takedown_at` is
a correlated subquery.
**Alternatives rejected.** Hard deletion (destroys evidence and makes appeals
impossible); a separate moderation table (the visibility check would need a join
on every read). Migration `e190f1dcbf2c`.

---

### 2026-07-30 — Text moderation with our own policy, not the provider's verdict

**Context.** Provider APIs return a boolean `flagged` plus per-category scores.
The boolean encodes someone else's thresholds.
**Decision.** `moderation_policy.py` holds 13 categories with Ntripi's own
`(review, reject)` thresholds; **the provider's `flagged` is ignored**.
`POLICY_VERSION` is part of the cache key. Provider chain `openai → local →
pending`, selected by config. `moderate_or_422` is called from the endpoint
**body**, never as a `Depends`. `text_moderation_cache` stores no raw text and no
user reference; `text_moderation_decisions` is both the audit trail and the
moderator queue.
**Consequences.** Swapping providers is a config change. Bumping a threshold
requires bumping `POLICY_VERSION` or stale verdicts survive. Four text fields are
**deliberately not** moderated — report notes, appeal reasons, bug-report
messages, admin action reasons — because a 422 there would block someone reporting
hate speech who quotes it. Stop, annotation and leg text rolls up to the parent
itinerary, because hiding is itinerary-level.
**Alternatives rejected.** Using the provider's boolean (a threshold change on
their side silently changes our policy); a `Depends` (spends a paid call before
the 412); per-fragment moderation status (no read path). Migration
`4bdacee286ac`, one commit with six migrations (`8365e10`).

---

### 2026-07-30 — Blocking cuts visibility in both directions

**Context.** A one-sided block would let the blocked user keep reading someone who
asked to be left alone.
**Decision.** `is_blocked_either_way` is the predicate, consulted inside
`can_view_itinerary` and as a SQL `NOT IN` in `public_listing_criteria`. **A
blocked profile 404s identically to a deleted one.** Blocking severs follows both
ways; unblocking does not restore them. Both FKs CASCADE, because a block is a
preference, not evidence.
**Consequences.** Twelve surfaces consult it. Search and the follow lists filter
**in the query**, not after, or `limit`/`offset` would silently shrink pages. You
can block someone who has already blocked you, which needs a bare `db.get` rather
than the blocked-aware helper.
**Alternatives rejected.** One-directional blocking (the failure above); a
distinct 403 for blocked (tells the blocked user the account exists). Migration
`9dcbd2b7d34c`.

---

### 2026-07-30 — The client text filter is a hand-written list; `safe_text` is removed

**Context.** Lifted from the commit body of `e56c9be`, which is the fullest
written rationale in the repository:

> `ModerationHint` built `safe_text`'s ~21,700-entry trie synchronously on the UI
> isolate the first time any compose screen opened. Its Aho-Corasick preprocessing
> dequeues with `List.removeAt(0)` — O(n) per node, so **O(n²)** over the
> ~150k-node trie: **2,889 ms on a desktop JIT, tens of seconds on a phone**. That
> is the "Ntripi isn't responding" dialog users hit while editing an annotation…
> Search was never implicated (0.05 ms/call), so the per-keystroke debounce was not
> the problem.
>
> Precision was the second reason to drop it, not just cost. Those lists are
> scraped, not curated: *beach, queue, fish, after, el, ce, eg* and the bare pronoun
> *i* are all in them, so **roughly a third of ordinary travel prose flagged**. No
> minimum-length cutoff fixes that — *beach* is five letters — and a hint that fires
> on "Beautiful beach" teaches people to ignore every hint.

**Decision.** A short hand-written list we own: pure Dart, no assets, no plugin,
no isolate, hash-set lookups over leet-normalised tokens. **Whole-token matching**,
so Scunthorpe and Cockermouth are structurally safe. Stretched spellings (`fuuck`)
collapse onto the list, **but only for tokens that actually stutter, or squeezing
would put *Niger* onto a slur**. Slurs with common innocent readings in the app's
own six languages are **omitted on purpose** (`spic, chink, pedo, negro, con,
cono`) — the backend classifier reads context and catches those.
**Consequences.** `looksOffensive` keeps its signature, so the six call sites are
untouched; `warmUpTextPrecheck` is gone. **The never-block contract is
unchanged**: any failure still reads as clean, the submit control stays enabled,
and text is never mutated. 42 new tests, 26 of them benign prose across all six
languages plus the documented place-name traps — **they exercise the real list for
the first time**, because the old implementation always degraded to "clean" under
`flutter test` when its assets could not load. The filter is never applied to
titles or place names.
**Alternatives rejected.** Keeping `safe_text` with a background isolate (does not
fix the ~⅓ false-positive rate); a minimum token length (*beach* is five letters);
blocking submission on a client verdict (the backend is the authority).

---

### 2026-08-03 — CSAM detection at the Cloudflare edge, serve-time, with a stated accepted risk

**Context.** Known-CSAM hash matching needs a corpus no application can hold.
**Decision.** Cloudflare's CSAM Scanning Tool, enabled by a dashboard toggle with
**no app config**, scanning at **serve time** on R2 behind a proxied custom
domain. The app's whole job is the response: `admin_service.csam_takedown`, driven
from `/admin/legal`.
**Consequences.** The order inside the takedown is the evidence — **hash the
object before deleting it**, then clear the URL, deactivate the account, write one
operator `ban` row, escalate against the *user*, commit, and only then delete the
object. `rejected_csam` rows are exempt from the 90-day purge and must never be
touched. `parse_storage_key` refuses anything it does not recognise, because
guessing could suspend an unrelated account. The uploader is never emailed. A
`pub-*.r2.dev` `R2_PUBLIC_URL` silently disables the entire layer.
**Accepted risk, stated in writing** (`media_pipeline_spec.md:23`): *"because
detection is serve-time and the digest is daily, a matched image will have been
stored and possibly served before you learn of it. Upload-time hash matching
(PhotoDNA) is the only thing that prevents that, and it was consciously traded
away for operational simplicity."*
**Alternatives rejected.** PhotoDNA at upload time — *"needs a Microsoft
application and NCMEC ESP paperwork that a solo operator cannot sustain"*;
detection of *new, unknown* CSAM — out of scope, *"services that attempt it exist
and need their own legal review"*; automated reporting to authorities, rejected in
the model file itself: *"the requirement is that this category cannot be silently
closed, not that the app files reports on its own."* Migration `7f6e757d452c`.

#### The six stances awaiting counsel sign-off

Reproduced from `csam_response_runbook.md` §6 **with the sign-off column intact**
— all six are still unticked.

| Decision | Stance | Rationale | Signed off |
|---|---|---|---|
| Detection timing | **Serve-time only** (Cloudflare); no upload-time hash matching | PhotoDNA needs a Microsoft application and NCMEC ESP paperwork a solo operator cannot sustain. **Accepted risk: matched content is stored and may be served before detection.** | ☐ |
| Notification latency | **Daily digest accepted** | Cloudflare's cadence; not configurable. The filing clock starts at the notice, not the upload. | ☐ |
| Uploader notification | **None** — no email, no distinct error | A notice confirms what was detected to the person who uploaded it | ☐ |
| Reporting to authorities | **Manual only** | Neither Ntripi nor Cloudflare files automatically; the requirement is that these cannot be silently closed | ☐ |
| Account suspension | **Immediate, on the operator's takedown** | A hash match does not guess; reversible via the standard unban if ever disputed | ☐ |
| Evidence retention | **Indefinite** for `rejected_csam` rows | Preservation duties; the object is deleted, so nothing else survives | ☐ |

---

### 2026-08-06 — Notifications are structured references, never rendered text

**Context.** Six locales, and display names that moderation may later hide.
**Decision.** A row is `(type, subtype, actor_id, entity_type, entity_id)`; the
sentence is built client-side from `AppLocalizations`. **`notification_service.notify`
is the only writer**, and it does `db.add()` and nothing else — no commit, no
flush — so a notification lands in the same transaction as the event that caused
it.
**Consequences.** Its three suppression rules (self, muted, blocked) hold only
because there is one door. Preferences are three booleans on `users` checked at
**write** time, so a muted type writes no row at all. Adding a type alters the
`type` CHECK regardless, which is why a separate preferences table would buy
nothing. `moderation_action` carries the action in `subtype` and **no actor** —
naming the reporter would out them.
**Alternatives rejected.** Storing the rendered sentence (wrong in five of six
locales, freezes a name moderation may hide, needs a backfill to reword); a
preferences table; committing inside `notify()` (would take the caller's write
with it). Migration `8cd9a4fe3396`.

---

### 2026-08-08 — A 16+ age gate, with the arithmetic in one place

**Context.** The ToS had asserted a minimum age for a release before anything
asked for one.
**Decision.** `users.date_of_birth` + `dob_source`, enforced on all three write
paths. `age_service.py` is the single source of truth — `MINIMUM_AGE = 16`,
`MAX_PLAUSIBLE_AGE = 120`. **Shape errors are 422; policy refusals are 400
`underage`.** The check runs **before** `moderate_or_422`.
**Consequences.** 16 clears GDPR Art. 8 in every member state, so no
parental-consent path is ever needed — but it does not imply contract capacity,
which is why the ToS keeps a separate age-of-majority clause. The comparison is a
tuple compare, which is what makes a 29 February birth turn 16 on 1 March, and
`DateOfBirthField.isOldEnough` mirrors it. `date_of_birth` is nullable and **never
backfilled**; existing accounts declare at the re-acceptance gate, and an existing
date is never overwritten.
**Alternatives rejected.** A checkbox ("I am over 16") — not evidence; storing a
derived age (goes stale daily); backfilling a plausible date (fakes the evidence
the gate exists to produce); 13+ (would need a parental-consent path in most of
the EU). Migration `2ddec1197cc9`.

---

### 2026-08-08 — Google supplies the birthday when it can; the consent sheet is the fallback

**Context.** Google ID tokens carry **no birthdate claim**.
**Decision.** Read it from the People API with the `user.birthday.read` sensitive
scope and an access token, **requested only after the server answers
`tos_required`** — that 400 is the only signal the token means signup rather than
sign-in. `dob_source` records which source stood behind the account. The consent
sheet is the guaranteed fallback.
**Consequences.** `fetch_birthdate` must verify `resourceName == "people/{sub}"`,
because the access token is a separate credential and without the check a caller
could pair their own ID token with an access token minted for a different Google
account. A birthday with no `year` is unusable. The lookup never raises. **This
half is blocked on OAuth verification** — a 100-test-user cap until it clears — and
the sheet fallback is what lets everything else ship.
**Alternatives rejected.** Prompting before the Google picker (re-prompts every
returning user at every sign-in); trusting the client's People API read (it is a
prefill hint; the server re-reads).

---

### 2026-08-13 — Editors, and an edit lock identified by a rotating token

**Context.** An itinerary needed more than one author, and two people writing at
once had nothing stopping them.
**Decision.** `itinerary_editors` mirrors the allowlist. **`can_edit_itinerary()`
delegates to `can_view_itinerary()` first**, so edit rights are re-derived, not
stored. `itinerary_edit_locks.itinerary_id` is the **PRIMARY KEY**, so "at most
one holder" is a database invariant. **The claim is identified by a rotating
opaque token, never by `user_id`** — every takeover mints a fresh one, and that
rotation is the entire mechanism behind "the displaced device cannot save". One
guard, `require_edit_access`, re-checks permission + lock + `If-Match` on all 17
mutating endpoints, and `test_edit_guard_coverage.py` proves the coverage
structurally.
**Consequences.** A block, a visibility change, a moderator hide, a banned owner
or a soft delete revokes editing the moment it revokes viewing — no rows to clean
up, no sweep. **The lock check sits above the `If-Match` check**, because after a
takeover the ETag has usually moved too and 412 would send the user to reload into
a screen they still cannot save from. 409 and 423 must never be collapsed. There
is no `expires_at` column, so raising the TTL affects existing claims. A heartbeat
must never touch `updated_at`. A new mutating endpoint fails the suite until
somebody classifies it.
**Alternatives rejected.** Identifying the claim by `user_id` (cannot tell a
displaced device from the same person on a new one); checking only at acquire time
(the whole point is the re-check); a second access ladder for editing (edit rights
would outlive view rights); letting editors grant edit rights (the grant is the
owner's trust decision and does not carry the power to delegate it). Migrations
`192d73531acf`, `393a6b3179ce`.

---

### 2026-08-13 — FCM push as a latency improvement, dispatched after commit

**Context.** A 60-second poll was the only delivery channel; a hot restart was the
only way to see a new row.
**Decision.** FCM HTTP v1 with **zero new backend dependencies** — `google-auth`
(already installed for Sign-In) mints the bearer, so `push_service.py` is a
`requests.post`. **Dispatched from an `after_commit` listener, never from inside
`notify()`**: `notify()` appends a frozen `PendingPush` snapshot to
`Session.info`, and an `after_soft_rollback` listener clears the queue. The
dispatcher uses its **own** session. It **fails open**.
**Consequences.** **Push is never load-bearing** — `NotificationPoller` stays,
and stays unconditional, because gating it on push would inherit push's failure
modes. Suppression is inherited from `notify()`, so there is no fourth preference
column: the OS permission is the master switch. `device_tokens.token` is UNIQUE
**globally, not per user**, because FCM reassigns a token across accounts — so
registering moves the row. Sign-out must delete the token before discarding the
access token. Dead tokens are pruned only on `UNREGISTERED` / `INVALID_ARGUMENT`.
Locale lives on the device, not the user. Web push is deliberately excluded.
**Alternatives rejected.** Sending inside `notify()` (would push for transactions
that roll back — and a push cannot be un-sent); the Firebase Admin SDK (a new
dependency for one HTTP call); committing on the request session inside
`after_commit` (re-enters the listener that called it); holding an ORM row in the
snapshot (expired attributes lazy-load on a session between transactions).
Migration `dfb62a1759d8`.

---

### 2026-08-15 — The Edit Itinerary screen reopens to editors, minus the owner-only controls

**Context.** Two days after editors shipped, `1d3cf4a` had restricted the whole
"Edit Itinerary" screen to the owner. That also refused the title, currency and
recommended period, which an editor may already change.
**Decision.** Reverses `1d3cf4a` the same day. **The screen opens on `mayEdit`;
each owner-only control inside gates on `isOwner`** and is hidden rather than
offered and left to 403. An editor's branch of the danger zone is
`EditorAccessRow` — removing themselves, the way out that *is* theirs.
**Consequences.** `visibility` must be **absent** from the PATCH body for a
non-owner, because the server refuses the key's presence, so an explicit null 403s
exactly as a real value does. `_CannotEditNotice` fires **only on evidence** — a
still-loading profile falls through to the form, or a cold deep link would lock the
owner out of their own trip. Regression test:
`test/widgets/itinerary_edit_form_access_test.dart`.
**Alternatives rejected.** Keeping the screen owner-only (refuses three fields an
editor may change); showing owner-only controls and letting them 403 (teaches the
user the app is broken). Commits `1d3cf4a` then `4ccbf4d`, `0db613a`.

---

### 2026-08-16 — `shared-with-me` as a durable surface, reusing the feed schema

**Context.** The grant notification could not be the only way back to a shared
trip: a `restricted` itinerary is in no feed and no search, and notifications are
purged at 90 days read / 365 hard.
**Decision.** `GET /itineraries/shared-with-me`, reusing `ItineraryFeedItem` and
`_to_feed_item`. **`ItinerarySummary` gains no `can_edit`** — that would churn the
JSON key order of `/me`, `/saved` and `/feed` for a flag only this list needs.
**Consequences.** It is the only query that reads `itinerary_editors` by its
trailing column, which is what `ix_itinerary_editors_user` was created for. Two
filters: `public_listing_criteria` in SQL, then `can_edit_itinerary` **per row**,
because the SQL half does not cover the visibility ladder. Mine and Shared are
disjoint by construction. On the client `sharedWithMeProvider` stays a **separate**
provider, so a dead `shared-with-me` cannot blank the Mine segment, and the scope
selector lives **inside** the list so a failure cannot strand the user on a scope
they cannot leave. A row's **provenance**, not an id comparison, gates the
owner-only chrome.
**Alternatives rejected.** Adding `can_edit` to `ItinerarySummary` (reorders three
existing payloads); a new schema (summary + owner is exactly
`ItineraryFeedItem`); one merged provider (one dead endpoint blanks both
segments). Commit `62608f2`.

---

### 2026-08-30 — Follow counters become atomic SQL; hot-path FKs get indexes

**Context.** `bump_follow_counters` read the count into a Python int and wrote it
back. Under READ COMMITTED two people following one account in the same moment
both read N and both write N+1, and **the count drifts low forever**. Separately,
several FK columns had no index — including the trailing halves of two composite
primary keys.
**Decision.** The arithmetic moves **into the `UPDATE` statement**, clamped with a
`case()` expression, `synchronize_session=False`, then `db.expire()` on the
attribute. `bump_follow_counters` becomes **the only** way to touch either
counter. Index the hot-path FKs with `CREATE INDEX CONCURRENTLY` in an
`autocommit_block()`, and drop the redundant `ix_notifications_user_id` (a prefix
of `ix_notifications_user_created`).
**Consequences.** `GREATEST` cannot be used — the suite runs on SQLite. The one
permitted exception is `delete_my_account`'s bulk UPDATEs.
`ix_saved_itineraries_user_id` and `ix_itinerary_allowed_users_user_id` exist
because a trailing composite-PK column cannot serve `WHERE user_id = ?`. The eight
remaining unindexed FKs are all `SET NULL` audit columns with no hot read and are
deliberately left alone. `a681984a1a04` is now the reference implementation for
concurrent index creation, at the cost of the migration's atomicity.
**Alternatives rejected.** `SELECT … FOR UPDATE` then write (serialises every
follow); a periodic recount job (the count is wrong in the meantime, and this is a
profile's headline number); a plain `CREATE INDEX` (holds a write lock through the
deploy). Commit `2e8e5c6`, migration `a681984a1a04`.

---

### undated — Single-operator admin model

**Context.** One person operates the service.
**Decision.** `users.is_admin` is set **manually via SQL**. There is no API or UI
to promote a user. `/admin` sits behind HTTP Basic *and* a per-admin session whose
cookie carries `scope="admin"`, and **404s entirely when the Basic credentials are
unset**.
**Consequences.** No privilege-escalation surface exists, because there is no
grant path. Adding a second operator means a SQL statement and, at that point,
probably a provisioning UI. The 404-when-unconfigured pattern was reused for the
sweep endpoint, the Jira button and push.
**Alternatives rejected.** A role table (nothing to model yet); 403 instead of 404
when unconfigured (advertises that a dashboard exists). Undated because the
`is_admin` column and the dashboard arrived in different commits and the
single-operator reasoning appears only as a code comment.

---

### undated — No automated reporting to authorities

**Context.** CSAM and other legal escalations.
**Decision.** Stated in `models/legal_escalation.py:13`: *"Deliberately NOT
implemented here: automated reporting to authorities. The requirement is that this
category cannot be silently closed, not that the app files reports on its own."*
**Consequences.** `legal_escalations` gets its own `/admin/legal` lane, the routine
dismiss action refuses escalated reports, and closing one demands a written note.
The CyberTipline filing (24h from a Cloudflare notice), removal and preservation
are all manual and documented in
`../social_api/docs/csam_response_runbook.md`.
**Alternatives rejected.** Automated filing (a false positive filed with law
enforcement is not reversible, and an ESP registration carries duties a solo
operator cannot sustain). Undated — the stance predates the file that records it.

---

### 2026-09-26 — An author's edit can no longer lift a takedown

**Context.** `PATCH /users/me` and the rating upsert *assigned* the text-moderation
verdict to `moderation_status` rather than escalating it, on the reasoning that
rewritten profile or review text is new content (recorded in
[text-moderation.md](features/text-moderation.md) and
[accounts-and-profiles.md](features/accounts-and-profiles.md) as the deliberate
exception to escalate-only). Two holes followed. With the default
`TEXT_MODERATION_PROVIDER=disabled` the verdict is always `approved` and nothing
is scanned, so any edit un-hid a profile or review a moderator or a report
threshold had taken down. And the profile scan covers only the submitted fields,
so renaming alone brought back a still-offensive bio.
**Decision.** Both paths now call `apply_author_edit_status`
(`text_moderation_service.py`). A rewrite that was rescanned whole still
*replaces* an automated flag. It only escalates when the record is under a
takedown (`hidden` / `rejected`) or when the rewrite was partial (a stored
`display_name` or `bio` left out of the request).
**Consequences.** A takedown is lifted only by a moderator or an appeal — the path
the help centre already describes. An author who cleans up a *flagged* (not
hidden) review or full profile still clears the flag. A partial profile edit on a
flagged profile leaves it flagged until a moderator reviews it.
**Alternatives rejected.** Escalate-only for every author edit (a cleaned-up
flagged bio would stay flagged forever); rescanning the stored-but-unsent field on
every profile edit (spends a paid provider call on text nobody changed, and could
422 a rename over an old bio judged under an older policy).

---

### 2026-09-26 — The rating aggregate does not move the itinerary's ETag

**Context.** `rating_count` / `rating_avg` live on the `itineraries` row, and
`updated_at` has `onupdate=now()` and *is* the `If-Match` concurrency token.
`recalculate_rating` assigned the two columns directly, so every stranger's
rating — and every moderator hide or restore of a review — bumped `updated_at`
and 412'd the owner's open editor with "itinerary modified, please reload" over a
change they could not see.
**Decision.** `recalculate_rating` writes through
`admin_service.set_preserving_etag`, the same helper moderation writes use.
Imported lazily, because `admin_service` imports `itinerary_access`.
**Consequences.** The detail GET's cache validator is that same `updated_at`, so
a viewer holding a *cached* detail can see a stale average until the next content
edit or a pull-to-refresh (which uses `CachePolicy.refresh` and skips the
conditional GET). The rater's own post-submit refresh is forced, so they always
see their rating counted, and the ratings page carries a body-hash ETag and is
always fresh. Moderation writes have accepted the identical trade-off since they
started preserving the ETag.
**Alternatives rejected.** Keeping the bump (the owner's editor keeps 412ing on
every rating); a separate cache validator on the detail GET (changes the header
the Flutter client and the test helpers echo back as `If-Match`); moving the
aggregates to their own table (a migration and a join on every feed read, for a
number that tolerates being a minute stale).

---

### 2026-09-28 — The detail GET's cache validator carries a body hash

Supersedes the *Consequences* and the rejected "separate cache validator" of
[2026-09-26 — The rating aggregate does not move the itinerary's ETag](#2026-09-26--the-rating-aggregate-does-not-move-the-itinerarys-etag).

**Context.** `GET /itineraries/{id}` set `ETag = updated_at`, and `ETagMiddleware`
answered `If-None-Match` with 304 against it. The rating aggregate, moderator
hides and the owner's hidden state all change the body without moving
`updated_at` (by design, so the owner's editor does not 412), so every device
that had the detail cached kept the old average and the old hidden flag until
somebody edited the content. The earlier entry accepted this as "a minute stale";
in practice it was stale until the next content edit, indefinitely. The Flutter
client builds `If-Match` from the body's `updated_at` (`itinerary.dart`), not from
the header, so the header was never the client's concurrency token.
**Decision.** When an endpoint sets its own ETag, the middleware emits
`"<endpoint token>;<sha256[:16] of body>"` and compares `If-None-Match` against
that composite. `require_etag` reads only the part before `;`
(`_concurrency_token`), so a consumer that echoes the GET header as `If-Match` —
the test helpers do — keeps working.
**Consequences.** A 304 now means the body really is unchanged, and the detail
keeps its bandwidth saving. Tests that asserted the GET header survives a
moderation action compare the concurrency half (`conftest.concurrency_part`)
instead.
**Alternatives rejected.** Never 304-ing the detail (correct, but ships the
largest payload in the app on every open); bumping `updated_at` on ratings and
hides (412s the owner — the reason the earlier entry exists).

---

### 2026-09-28 — If-Match is compared as an instant, not a string

**Context.** `_normalize_etag` collapsed quotes, `W/` and `Z` ↔ `+00:00`, then
byte-compared. Dart's `toIso8601String()` drops the sub-millisecond digits when
they are zero (`.123Z`) where Python writes `.123000+00:00`, so about one save in
a thousand produced an itinerary the app could never save again — a reload
returns the same `updated_at`.
**Decision.** `require_etag` parses both sides with `datetime.fromisoformat` and
compares instants, falling back to the normalised string for anything that is not
a datetime. The middleware keeps its string compare (its values are hashes).
**Alternatives rejected.** Normalising the fractional digits by string surgery
(one more format edge each time a client changes its serializer).

---

### 2026-09-28 — The client IP comes from CF-Connecting-IP

**Context.** `ProxyHeadersMiddleware(trusted_hosts="*")` makes uvicorn 0.41 take
the **leftmost** `X-Forwarded-For` entry. Cloudflare appends to a client-supplied
header rather than replacing it, so any caller could name its own IP and walk
past every per-IP rate limit (login, register, forgot-password, reports,
appeals).
**Decision.** `ClientIPHeaderMiddleware`, just inside ProxyHeaders, sets
`request.client` from `CLIENT_IP_HEADER` (default `cf-connecting-ip`), which
Cloudflare overwrites. Absent or unparseable, the X-Forwarded-For answer stands
(local dev, a non-Cloudflare deploy). ProxyHeaders stays for `X-Forwarded-Proto`.
**Consequences.** Behind the proxied zone the key every limit uses is the real
client. A request that reaches Railway directly, bypassing Cloudflare, can still
forge either header — closing that is edge configuration, not app code.
**Alternatives rejected.** A trusted-proxy CIDR list for uvicorn (standards-based,
but a wrong or stale list puts every user behind one IP and one rate-limit
bucket, and the Railway ranges are not published as a contract).

---

### 2026-09-28 — Linking Google to an unverified password account drops the password

**Context.** Registration needs no email verification, so anyone could register a
password on someone else's address. When the real owner later signed in with
Google, step 2 of `google_sign_in` linked the account and marked it verified,
keeping the squatter's password and sessions — a pre-account takeover.
**Decision.** Linking onto an account whose email was never verified clears
`password_hash`, revokes every refresh token and records
`unverified_password_dropped_on_google_link`. A verified account keeps both
methods, as before.
**Consequences.** A legitimate user who registered with a password but never
verified, then signs in with Google, loses the password and their other
sessions; forgot-password (now deliverable, the email being verified) sets a new
one.
**Alternatives rejected.** Refusing to link (strands the real owner behind an
account they cannot prove is theirs); keeping the password but demanding it on
first Google sign-in (the squatter knows it; the owner does not).

---

### 2026-09-28 — The HTTP cache is partitioned by account

**Context.** The Hive-backed Dio cache (7-day `maxStale`) keyed entries by URL
alone, and was never cleaned. `/users/me`, `/itineraries/me` and
`/notifications` are the same URL for everybody, and the interceptor's offline
branch always falls back to the cache, so the next person to sign in on a device
was served the previous account's profile (email, date of birth), private trips
and notifications. Sign-out also reset only seven of the ~20 keep-alive
user-scoped providers, and a session ending on the interceptor's forced path
(expiry, suspension) reset none.
**Decision.** Cache keys are `<JWT sub>:<url key>` (`core/api/cache_key.dart`),
the account stamped by AuthInterceptor on every request — from the expired token
too, so offline still finds the account's own entries. Sign-out also
`clean()`s the store. One list of user-scoped providers is reset on sign-in and
on sign-out, and `hasSessionProvider` re-reads storage whenever tokens are wiped
(`sessionEnded`).
**Alternatives rejected.** Cleaning the store only on sign-out (misses the forced
paths); cleaning on every sign-in (throws away the offline warm cache when the
same person signs back in after an expiry).

---

### 2026-09-28 — Hiding or restoring content settles every pending report on it

**Context.** `auto_hide` resolved only the report that tipped the threshold, and
un-hide, restore and a granted appeal resolved none. The rest stayed `pending`,
so ~20h later the SLA sweep hid content a moderator or an appeal had just
restored.
**Decision.** Any takedown resolves every pending report on the target
(`auto_hidden` for the system, `content_hidden` / `content_removed` for an
operator); a reversal resolves the rest as `dismissed`. A target under an open
legal escalation keeps its reports — they close from the Legal lane, with a note.
**Consequences.** A report filed after a restore is new evidence and still acts.

---

### 2026-09-28 — Account deletion erases the account's images, except evidence

**Context.** `DELETE /users/me` cascaded the rows but left every stored image
(avatar, profile cover, itinerary covers) publicly reachable at its stable URL.
**Decision.** After the commit, best-effort, the avatar, the profile cover and
the cover of every owned itinerary are deleted from storage — except while the
account is under an open legal escalation (nothing is deleted), and except the
cover of any itinerary that was taken down or is escalated in its own right.
**Alternatives rejected.** Deleting everything (destroys what the CSAM runbook
requires preserved); leaving the objects (the "permanent deletion" the privacy
policy describes would not be true).

---

### 2026-10-01 — The shell consumes the keyboard inset; nothing below it compensates

**Context.** The bottom-nav shell rebuilt its tabs' MediaQuery with
`MediaQuery.removePadding(context: context, …)` from its own build context —
above its Scaffold — which put back the keyboard inset that Scaffold had just
consumed (f871566, 2026-05-11). Every tab saw the keyboard twice and lifted a
second time, so e3404d2 set `resizeToAvoidBottomInset: false` on 18 screens and
c86c105 wrote the comment "inner screens use false … without double-counting".
When 3a822fb moved the itinerary routes to the root navigator, those screens
kept `false` and lost keyboard avoidance entirely: the stop form's notes, the
description editor and the annotation editor were typed blind. Sheets failed
the same way: rate, report and leg padded by the inset *inside* their scroll
view under a 0.7 height cap, which cancels it.
**Decision.** One contract, in `shared/widgets/keyboard_avoidance.dart`, held by
`test/keyboard_avoidance_guard_test.dart`. Whoever lifts content above the
keyboard removes the inset from what it passes down (the shell now calls
`.removeViewInsets`). Screens keep the default `resizeToAvoidBottomInset` — only
the map picker and the crop overlay may not, each with a stated reason. Sheets
lift through `KeyboardSafeSheetBody` / `AboveKeyboard`. A field and the text that
belongs to it are revealed as one unit by `RevealTogether`, a render object that
widens the field's own `showOnScreen` request in transit — the move the
framework's pinned headers make — and stands aside when the group is taller
than the viewport, so a long note keeps its caret.
**Consequences.** All 19 compensating flags are gone. A screen pushed on both
navigators (the markdown editor: the description from detail, the bio from the
profile tab) is right on both. A sheet opened from a tab no longer pads for a
keyboard the shell has already accounted for.
**Alternatives rejected.** A `scrollPadding` number per field (tuned for one
screen, explains nothing, drifts). Flipping flags per screen (cannot serve a
screen pushed on two navigators). A global focus listener calling
`Scrollable.ensureVisible` (races EditableText's own reveal — the last request
wins). A keyboard package (a new dependency, and the shell would still leak).

---

### 2026-10-07 — Production runs Python 3.14, the development interpreter

**Context.** The runtime image was `python:3.11-slim` while the development venv
ran 3.14, so the suite never ran on the interpreter that shipped. Translating
user content needs source-language detection with `lingua-language-detector`:
its current release (2.2.0) requires Python ≥3.12, and the last release that
supports 3.11 (2.1.1) has no 3.14 wheel — no single version served both. A 3.14
image could not install `alt-profanity-check==1.6.1` either: it pins
scikit-learn 1.6.1, which has no cp314 wheel, which is also why the moderation
fallback had never been installed in the dev venv at all.
**Decision.** The runtime stage moves to `python:3.14-slim`, and
`alt-profanity-check` to 1.9.1 (it pins scikit-learn 1.9.1, which ships cp314
wheels).
**Consequences.** Every requirement and every transitive dependency resolves to a
prebuilt manylinux x86_64 wheel for cp314 — nothing compiles at build time. The
local moderation classifier now actually runs in development; before, every
fallback attempt there raised and fell through to `pending`. The suite passes
both on the dev venv and on a venv holding exactly what the image resolves
(1898 passed, 4 skipped). Transitive dependencies are still unpinned — see
[backlog.md](backlog.md#idea--transitive-dependencies-resolve-fresh-on-every-build).
**Alternatives rejected.** Staying on 3.11 with another detector (py3langid,
fast-langdetect — weaker than lingua's high-accuracy mode on short titles).
Pinning lingua 2.1.1 (no 3.14 wheel, so the dev venv could not install it).
`python:3.13-slim` (works, but keeps development and production on different
interpreters, the gap that hid this in the first place).

---

### 2026-10-07 — Source language is detected at save time; translations cascade from their itinerary

**Context.** Translating user content needs two things before any provider is
called: knowing which language a text is in (to decide whether a reader is
offered "See translation" without asking anyone), and a cache whose rows can
never outlive the text they were made from — a translation of a deleted review
is a copy of deleted personal data. Six tables hold translatable prose, so the
cache key has to be polymorphic, and a polymorphic key cannot carry a foreign
key. Meanwhile a stop delete removes its annotations and its segments' legs
through database cascades the application never sees.
**Decision.** Language is detected locally with `lingua-language-detector`
(all 75 languages, high-accuracy mode, minimum relative distance 0.1) on every
write and stored as `source_lang`; an undetected text stays NULL. Translations
live in `content_translations`, keyed by `(content_type, content_id, field,
target_lang, source_hash)` — the source text itself is never stored. Every row
also carries `itinerary_id` as a real FK with `ON DELETE CASCADE`, because every
translatable row belongs to exactly one itinerary. An edit calls
`sync_translations`, which deletes the translations whose hash its new text no
longer matches; a delete below the itinerary calls
`purge_orphans(db, itinerary_id)`, which deletes whatever lost its content row.
**Consequences.** Deleting a trip or an account removes its translations in the
database, so no future delete path can forget them. The seven delete paths below
the itinerary make one call each and never need to know what cascaded. Stale
translations are unreachable even before they are deleted, because lookups match
the current hash. Detection costs about 66 MB of resident memory with every
language loaded (measured on macOS against a 14-language sample) and a few
milliseconds per save. On short trip titles about one confident answer in forty
is wrong and a quarter are left undetected, which errs toward offering the
button.
**Alternatives rejected.** Explicit per-type deletes on every path (a stop
delete would have to enumerate what the database cascaded, and the next new
delete path would forget). Detecting through the translation provider on first
request (every reader would pay a request just to learn whether to show a
button). A minimum relative distance of 0.0 (about one wrong answer in ten on
short titles). A detection list limited to the six app languages (other
languages get forced onto a neighbour, and a wrong match hides the button).

---

### 2026-10-07 — User content is translated on the server: OpenAI first, Azure as fallback

**Context.** Readers need trips and reviews in their own language on iOS,
Android and web. A translation of a public trip is read by many people, so
whatever produces it should do so once, the same way for everyone, and be
cheap. User text can also carry instructions aimed at whatever model reads it.
**Decision.** Translation runs on the backend behind a `Translator` protocol
(`services/translation_providers.py`), with engines and their order chosen by
`TRANSLATION_PROVIDERS`. The primary engine is a small OpenAI model
(`TRANSLATION_MODEL`, default `gpt-6-luna` — OpenAI's model for cost-sensitive,
high-volume work at the time) called through the Responses API with a strict
JSON schema built from the batch, `store: false`, and the texts under opaque
keys; the fallback is Azure AI Translator v3 on its free tier. Every output must
pass `translation_validation` — and, with text moderation on, the moderation
policy — before it counts; a field that fails moves to the next engine, and a
field every engine fails is answered as unavailable and never cached.
**Consequences.** Swapping or adding an engine (DeepL) is a class and a config
value. A model coaxed by a hidden instruction into producing something else
fails the checks and falls through to Azure, which does not follow
instructions. Output moderation fails closed: during a classifier outage
nothing new is translated, and readers keep the original. `OPENAI_API_KEY` is
shared with moderation, and both now call OpenAI through
`services/openai_http.py`.
**Alternatives rejected.** On-device translation (ML Kit) — unavailable on
Flutter web and different output per device. On-device language models — the
same, plus their size. DeepL, for now — Azure already covers the fallback role, and the
interface makes DeepL one class and a config value whenever it is wanted.
Translating everything automatically on write — most of it would never be read
in most languages. Trusting the model's output unchecked — it is served to
every later reader from the cache.

---

### 2026-10-07 — Translation cost is capped in Postgres; public titles are translated ahead of time

**Context.** Every translation that misses the cache is a paid call, and a
reader or a script could ask for thousands. The feed shows many titles at once,
and translating each card on demand would cost a request per card.
**Decision.** Two caps, both counted by one atomic conditional upsert
(`INSERT … ON CONFLICT DO UPDATE … WHERE total + n <= limit RETURNING`): fields
per reader per clock hour, counting only cache misses, and characters per
engine per UTC day. A refused reservation counts nothing; an engine past its
budget, or reporting its own quota spent, is skipped until midnight UTC; with
every engine spent the reader keeps the original. Public trip titles are
translated into `TRANSLATION_PRETRANSLATE_LANGS` by a FastAPI background task
when the title first becomes readable to strangers — a public trip created, a
trip published, a public title changed — and the feed carries the cached
translation for `?lang=`.
**Consequences.** Spend is bounded per reader and per day without Redis, and the
counters survive restarts and would hold across instances. Drafts default to
`only_me`, so editing one never spends a translation. A background task is lost
if the process restarts mid-flight; the reader's tap is the fallback. The feed
does one extra query per page.
**Alternatives rejected.** Counting in slowapi's in-memory store (lost on every
deploy, wrong across instances, and it cannot tell a cache hit from a miss).
Check-then-increment in Python (two concurrent requests both pass a cap they
jointly exceed). Pre-translating on every save (collaborative editing saves
often, and most of those trips are private drafts). Pre-translating every
field (most descriptions are never read in most languages). `Accept-Language`
for the feed (the client caches by URL, so a language change would serve the
previous language's titles).

---

### 2026-10-07 — One "See translation" per content group; the feed decides by spoken languages

**Context.** A trip header is up to four translatable fields plus any number of
one-line note chips with no room for a link of their own; a toggle per field
would litter the screen and spend a request per tap. The feed shows many titles
at once. And a reader's app language is not the only language they read.
**Decision.** One toggle per content group — a trip's header with its trip-wide
notes, a stop with its notes and annotations, one review — backed by a
keep-alive `contentTranslationProvider` family keyed by the group's anchor and
the target language. The target is always the app language. The client keeps
only final answers (translated, same language, empty), each with the text it was
made from: an edited text falls back to its original, and a transient failure —
unavailable, rate limited, a failed request — is asked again on the next tap. A
404 or 400 from the POST re-reads the config, which removes the button. Feed
titles never cost a request: a title in one of the reader's profile `languages`
shows as written with a toggle; any other shows translated with a lit marker.
**Consequences.** One tap is one request for a whole section of a page, and a
failure never sticks. Unsetting `TRANSLATION_PROVIDERS` takes every button away
within one request. Both providers are reset on sign-in and sign-out, so one
account's translations never reach the next. A feed card's flip lives in the
card and resets when the card is rebuilt.
**Alternatives rejected.** A toggle per field (a request per field, and chips
have no room). Translating everything into the app language automatically (it
pays for text nobody asked to read in translation, and replaces the author's
words by default). A separate translation-language setting (a second language
control before anyone asked for one — backlog). Keeping failures in the client
state (a dropped connection would hide the button until sign-out).

---

### 2026-10-07 — Privacy 2.3 discloses translation in §4 and §5; the ToS stays at 3.1

**Context.** Translation sends user text to OpenAI and, as fallback, Microsoft.
Privacy §5 is the list of every processor and §4 already describes what the
moderation calls carry. ToS §12 names categories of third-party services and
defers to the Privacy Policy for the list. Only `TOS_VERSION` is recorded per
user, so a ToS change sends everyone through the re-acceptance gate.
**Decision.** Privacy 2.3, in all six languages: §4 becomes "Automated content
moderation and translation" and says what a translation request carries, what
each engine keeps (OpenAI: not used for training, kept up to 30 days for abuse
monitoring; Microsoft: no-trace), that translations pass the same moderation
check, and that taken-down content is never sent; §5 adds Microsoft (Azure AI
Translator) and widens OpenAI to moderation and translation; §10 says when a
translation is deleted. The ToS is untouched.
**Consequences.** Section numbers stay put — §5 and §11 are cited by number
inside the bodies. ToS §12's category list now misses translation, as it
already missed push notifications, until a ToS change that needs a version bump
anyway. `test_privacy_names_every_translation_engine` fails any language that
drops Microsoft.
**Alternatives rejected.** A new "Translation" section with every later
section renumbered (six languages of cross-references to keep in step). Bumping
`TOS_VERSION` to add one word to §12 (every user re-accepts a document whose
list defers to the Privacy Policy anyway).

---

### 2026-10-08 — Editing from the stop page enters the trip's edit mode

**Context.** The stop page had no edit mode. Its pencil and long-presses ran
through `_withClaim`, which took the edit claim for one edit and handed it back,
so a stop could be edited while the trip itself sat in read mode, and a trip
someone else held answered with a snackbar that named them and offered no way
forward. Meanwhile the trip page's edit mode was already, in all but name, this
device holding the claim: `_editMode` is seeded from `holdsClaim`, entering
acquires it, leaving releases it.
**Decision.** Edit mode is the claim, wherever it was taken. The stop page keeps
its pencil and long-presses for owners and editors; using one from read mode
acquires the claim and **keeps** it (`_inEditMode`), exactly as a read-mode
long-press on the trip page does. The trip page follows a claim taken while it
was covered (`ref.listen` on the acquire edge). A refused claim opens a pop-up
naming the holder in the banner's words (`editLockCopy`), offering the takeover
the banner would — owner always, own other device always, an editor once the
server says `takeable` — or, when it may not, `ConfirmDialog.inform` with when it
will be. Taking over opens nothing; the user taps Edit after. The stop page
attaches to the claim like the trip page, and a claim that lands after every
screen has gone starts the detach grace.
**Consequences.** The user returns from a stop to a trip still in edit mode and
leaves it with ✓. Takeover can now start from two places under one rule, and the
pop-up is its confirmation. The stop page inherits the read-mode-only rule for
translation. A new `ok` string (all six languages): the existing `dismiss` reads
"discard" or "ignore" in four of them, wrong beside an editing session.
**Alternatives rejected.** Hiding the pencil unless the trip was already in edit
mode (the first proposal — in read mode the only visible way to edit a stop
would have been back on the trip page). A message-only pop-up sending the user back to the trip page's banner to
take over (three screens for one decision). Keeping claim-per-edit (editing
outside edit mode is what this fixes). A separate edit-mode provider (a second
source of truth beside the claim, free to disagree with it).

---

### 2026-10-08 — Transport-leg thoughts are shown to readers and translated by the toggle already on screen

**Context.** A leg's notes — "Thoughts" in the leg form — were stored,
moderated and, since 0.4.0, translatable on the server, but no reader screen
showed them: both transit views rendered mode, line, time and cost only.
Showing them meant folding long text, and "view more" already existed twice as
private copies (`stop_card.dart`, `ratings_page_screen.dart`) whose overflow
check was a bare `TextPainter` — no inherited style (the theme's DM Sans), no
text scaler, no bold text — so under large accessibility text a note rendered
ellipsised with no link to the rest of it.
**Decision.** Thoughts show under each leg on both surfaces — the trip page's
read-mode transit card and the stop page's Transit section — through one
widget, `LegThoughts`, folded to two lines by a new shared `ExpandableText`
whose check measures with everything `Text` renders with. They are plain text,
never markdown. Translation adds no toggle: the trip's "See translation" covers
every leg's thoughts on the trip page, and a stop's covers its inbound and
outbound legs. `TranslatableText` now returns one tree shape while translation
is offered, so a swap leaves an unfolded thought unfolded. Both private copies
of "view more" now use `ExpandableText`.
**Consequences.** The trip's toggle can be offered when only a leg's thoughts
are in another language, and a tap then changes text further down the page
rather than under the toggle; a trip's tap also spends more of the reader's
200-fields-an-hour allowance. Stop-card and review notes gained the measurement
fix and a button role on the link. The editable transit card still shows no
thoughts — the leg's form holds them. Authors who wrote thoughts before today
never saw them published; the field's help text always described them as
advice for the reader, and they reach only those who can already read the trip.
**Alternatives rejected.** A "See translation" inside each transit card (one
more control per card; one tap for the whole trip matches how trip-wide notes
already work). Showing the thoughts on the stop page only (the trip page is
where a reader plans the journey). Rendering them as markdown (the form is a
plain field, so a typed `#` would become a heading). A third private copy of
"view more" (the extract-on-second-occurrence rule, and the two copies were
already measuring wrong).

---

### 2026-10-10 — Leaving edit mode waits for the saves that carry the claim; leg thoughts show while editing

**Context.** ✓ (and Back) left edit mode at once and released the edit claim.
A leg save still on its way carried that claim: when the release reached the
server first, the save was refused — and the editable card that showed its
spinner, and would have shown its error, had already been swapped for the
read-mode one, so the change was lost without a word. Separately, the
2026-10-08 entry kept a leg's thoughts out of the editable transit card, so
they vanished the moment the author started editing, which read as a bug.
**Decision.** Every write that carries the claim goes through
`ItineraryDetailNotifier._write`, which hands it the token — readable nowhere
else — and counts it until it and its refresh are done. ✓ and Back go through
`_requestExitEditMode`: with nothing running it leaves at once; otherwise the
page goes under `SavingOverlay` with a message, takes no new edit, and leaves
once every write has landed. A write that failed keeps edit mode and the claim,
under that write's own error and then one line saying why the page is still
editing — the only word on it when the save came from the stop page, which has
no screen left to report on. The editable transit card shows each leg's
thoughts as written; a tap on them opens the leg, only the link unfolds them.
This supersedes the 2026-10-08 entry's "the editable transit card still shows
no thoughts".
**Consequences.** The guard covers every write that carries the claim on the
trip page — leg saves, adding or removing a transport, deleting a note, the
best-time-to-visit save, reorders — and any future one, which cannot reach the
token another way. A flow that saves twice in a row (deleting orphaned
segments, then opening the stop form) can still be cut between its writes; it
is recorded as a known gap. The overlay blocks the whole page while it waits,
usually for about a second.
**Alternatives rejected.** Refusing ✓ with "try again in a moment" (it makes
the user do the waiting the app can do itself). Leaving edit mode at once and
finishing the save in the background (the read-mode card shows the old values
until the save lands, and a failure surfaces after the user has moved on).
Guarding leg saves only (every claim-carrying write had the same race). A
counter that each call site keeps (one forgotten site reopens the race; routing
the token through `_write` makes skipping it a compile error).

---

### 2026-10-15 — A claim the app could not hand back is handed back on the next look

**Context.** Reported from a test device: enter Edit mode, close the app, reopen
the same trip, and the banner said "You're editing this on another device". The
claim token lived only in `EditLockNotifier`'s memory, so it died with the app
while the claim stayed on the server. The relaunched app held no token, the
server's `is_you` was all it had to go on, a plain Edit was refused with 423, and
**Continue here** warned about "your other device" — until the row was purged,
`TTL × 24` after the last heartbeat (two hours by default). A web reload did the
same, and so did a release that failed offline.
**Decision.** `EditClaimJournal` (`features/itineraries/data/edit_claim_journal.dart`)
writes each claim down — itinerary id, token, account — from the moment it is
taken until a release is known to have landed: secure storage on a device, the
tab's `sessionStorage` on the web. Before its first look at a trip and before
every claim, `EditLockNotifier` hands back any journalled claim that is not the
one it holds live, and forgets it on 204, 403 or 404; a transient failure keeps
it for the next look. Sign-out hands back every entry of the account and empties
the journal. On the server, a token-bearing `DELETE /lock` now ends only the
claim that token names, the owner's included; a token-less one from the owner
still force-releases. This supersedes the 2026-08-13 entry's memory-only token.
**Consequences.** A journalled token is only ever sent to `DELETE /lock` — never
adopted for a save or a heartbeat — and a stale one is a no-op server-side, so
nothing can resurrect a session; the rotation that ejects a displaced device is
untouched. Reopening a trip the app was closed editing lands in read mode with no
banner, and Edit claims without a takeover. The server change also closes a race
that predates the journal: an owner's ✓ on a device just displaced, before its
next heartbeat noticed, ended the claim that had displaced it. Deploy the backend
first — a new client against the old server would reopen that race on every late
release. A web tab closed while editing still leaves its claim behind (its
`sessionStorage` goes with it); recorded as a known gap.
**Alternatives rejected.** Resuming edit mode on relaunch (re-holds a lock the
user walked away from, blocking collaborators — and the app restarts at home
anyway). A device id stored on the claim (a migration, a header and a response
field, and on the web it still needs a per-tab identity, to answer what one
DELETE settles). Releasing on `paused`/`detached` (neither is delivered on a
swipe-kill, and releasing on every backgrounding would hand the trip away during
a copy-paste). Journalling in `localStorage` on the web (a second tab would hand
back the first tab's live claim). Rewording the banner alone (honest, but the
stale claim, the 423 and the takeover dialog would all stay).

---

### 2026-10-18 — Removing a follower: silent, idempotent, accepted-only

**Context.** A follow could end only from the follower's side (Unfollow) or with
a block, which also cuts visibility both ways — a heavier tool than "this person
should stop seeing what I share with followers". Nothing on the server let the
followed account end someone's follow, and `UserPublicProfile` carried only the
viewer→target direction, so a profile could not tell whether its owner follows
*you*.
**Decision.** `DELETE /users/me/followers/{user_id}` ends `user_id`'s **accepted**
follow of the caller, keyed by user id because neither the list item nor the
profile carries a follow id. It is **idempotent** — nothing to remove answers
204 — and **silent**: no notification, no push. A pending request is left
alone. `UserPublicProfile.follows_you` (appended last) lets the profile's ⋯ menu
offer **Remove follower** only when it applies; the own Followers list gets a
**Remove** pill per row and, asked for in the same change, the own Following
list a **Following** pill that unfollows. `user_service.delete_follow` becomes
the only way to delete a follow row — unfollow, remove, decline and the block
sever — deleting with `RETURNING status` and decrementing only when *this* call
removed a row that was accepted *when it went*; `only_if=` makes decline's
delete conditional on `pending`. `edit_lock_service.release_claims_lost_by`
drops the claims a person holds on an owner's trips once they can no longer
edit them, after a follower removal and after a block (both directions). The
client refetches the owner's profile for the counts rather than subtracting one,
and `FollowListNotifier.removeLocally` steps the paging offset back by one.
**Consequences.** Access to followers-only trips — and editing them — ends the
moment the row goes, with nothing to clean up but a stranded claim, which is
released in the same transaction. On a public account the removed follower can
follow again at once; the confirm dialog says so and points at Block. Three
latent races close: a block racing an unfollow decremented twice (the sever used
ORM `db.delete()`); a request accepted between a cancel's read and its delete
went without its decrement; and an accept landing between Decline's status
check and its delete was deleted anyway. A blocked editor's claim no longer
stands until the TTL. The unfollow dialog's message, which the Following pill
now shows too, was corrected in all six languages: it promised the trips would
leave "your feed", which is public-only and never depended on a follow.
**Alternatives rejected.** A 404 `not_a_follower` (a stale list row would show
an error for a state the user asked for, and a new code needs strings in six
languages for nothing actionable). Keying by follow id (the client has none to
send; adding one would change `FollowerListItem`'s contract). Letting Remove
delete a pending request (a stale Remove would decline a request the owner has
not seen — Decline exists for that). Telling the removed follower (a decline
and a block are silent for the same reason). Labelling the menu item
"Unfollow", as first asked — that word already means the other direction on
the Following button. Swipe-to-remove (it fights the TabBarView's own
horizontal swipe, and is undiscoverable). A local `followersCount - 1` (counts
twice when the row was already stale). Leaving the stranded claim to the TTL
(CLAUDE.md: never leave a revoked editor's claim standing).

---

### 2026-10-18 — A notification tap never opens a screen with nothing beneath it

**Context.** A tray tap while the app was in the background navigated with
`go()`, which replaces the whole stack. Six of the eight types open a
root-level route, so the tapped screen became the only page on the root
navigator: the profile's back arrow (`maybePop`) did nothing, the AppBar
screens drew no back button, Android's back closed the app, and the screen the
user had left was destroyed, unsaved text included. The cold start meant to
avoid this — splash's `go('/profile/me')`, then a `push` one frame later —
raced the redirect: `push()` builds on the stack as it stands at the call,
`go()` lands only after the redirect's async secure-storage reads, and
splash's loader keeps frames coming, so the push could fire first and stack
the tap on the splash page. The destinations' own exits had gaps too: the
profile's and the trip's error states had no way back, and the profile's
"account unavailable" page hid Go back exactly when there was nothing to pop —
the state a notification about a since-deleted account produces.
**Decision.** Two primitives in `core/router/navigation_ext.dart`, beside
`popOr`. `GoRouter.pushOverHome` opens a route with `/profile/me` beneath it as
**one** navigation — `routeInformationProvider.push` with an explicit base from
`configuration.findMatch` — and the cold start uses it. `GoRouter.openFromOutside`
is the warm tap: a root-level destination is pushed over the screen the user
left, so Back returns there and their input survives; a destination inside the
tab shell opens over home. `openTappedRoute` (`push_gateway.dart`) gates it: a
tap while splash still owns the first navigation is handed to splash
(`deferTapToSplash`), and one on a signed-out screen (`kPublicRoutes`, hoisted
out of the redirect so the two cannot disagree) is dropped. On the way out,
every screen `notificationRoute` can open leaves through `popOr` in every
state, to the page that would have been underneath: the profile hero gains
`onBack`, its error state and the unavailable page a Go back, the trip's error
state a Go back outside edit mode, the ratings and Account status AppBars an
explicit `BackButton`, and `EditorialTopBar` an `onBack`.
`tap_routing_test.dart` runs every notification type through both paths — the
cold one on the real `SplashScreen`, pumped at 60 Hz — and pins each
destination to the root or the Profile tab;
`notification_destinations_exit_test.dart` pumps each destination alone and
fails until a new one has a case.
**Consequences.** Back from a tapped screen returns to where the user was, or
to home after a cold start, on both platforms, and an unsaved stop note
survives a tap of every type but two: Follow requests and Account status still
close whatever sat above the tabs, as `go()` did. A warm tap in the instant
after splash took its parked route is lost to home. A tap after the session
died in the background pushes the redirect's `/login` over the screen rather
than replacing it; signing in resets the stack. The cold-start race shows only
when frames outrun the redirect, which `pumpAndSettle`'s 100 ms steps never
do — hence the 60 Hz pump.
**Alternatives rejected.** Swapping `go` for `push` alone (pushing
`/follow-requests` over a root-level page appends a second shell — the
duplicate-key assertion `app_router.dart` already records). Always opening over
home, Android's synthetic back stack (one rule, but it keeps destroying the
screen the user left). Moving the two shell routes to the root (takes the
bottom bar off both screens, a change nobody asked for). Waiting for `go()` to
land and then pushing (a delegate listener never fires when `go` targets the
current configuration, so from home the push would never come). A home
fallback inside `EditorialTopBar`'s default arrow (on a screen alone it would
bypass a `PopScope`'s unsaved-changes guard).

---

### 2026-10-18 — Shared links open the app, and say plainly when they can't

**Context.** With TestFlight and Play internal testing live, a shared link
(`/share/i/{id}`, `/share/u/{username}`) still always opened the server-rendered
page, even on a phone with the app: nothing native claimed the domain. The pages'
**Open in app** pointed at `ntripi://…`, a scheme the app never registered, and
their store buttons were `href="#"`. Three more gaps lay on the same path. The
private page for a followers or specific-people trip put its title, `@owner` and
cover photo on the page and into the chat preview, while the help centre
promised such a link shows none of that. A malformed id answered a browser with
FastAPI's raw JSON 422, and a dead profile link said "This itinerary is not
available". In the app, a trip someone may not open, or one that was deleted,
showed an error with a Retry that could never succeed.
**Decision.** iOS Universal Links and Android App Links for **share links only**,
through Flutter's own deep linking — no plugin. The server serves
`/.well-known/apple-app-site-association` and `assetlinks.json` from settings
(404 until set; `_validate_app_links` refuses malformed ids and fingerprints).
The manifest claims `https://ntripi.app/share/i/` and `/share/u/` with
`autoVerify`, the entitlements `applinks:ntripi.app`; a guard test holds them to
the release `SHARE_BASE_URL` and to `appLinkLocation`. A link never lands as it
arrives: a cold start is parked by the redirect and opened over home by splash;
a link while running opens over the current screen (`openFromOutside`); one that
arrives during splash or while signed out is parked, and the next landing opens
it (`landHome`, called by splash and every sign-in path). Android moves to
`launchMode="singleTask"`. A link that cannot be opened gets exactly two answers
— **no access** (the API's single 403) and **not available** (404, or a link
`appLinkLocation` cannot read) — neither saying why and neither with a Retry. On
the web every share page offers the app first (Android's `intent://` **Open in
app**, the store buttons with the waitlist as their fallback, the iOS Smart App
Banner once the app is live) and **Continue on web** second. The private page
keeps saying the trip is private but names nothing about it, enforced by the
router passing the template no trip; the owner chose this over both
alternatives below.
**Consequences.** Links open the app on store-signed builds once the association
files are live; the files must be deployed before a build is installed, since
devices fetch them at install. Launch day is a variable change for every share
page's download buttons, though not yet the homepage's. A link tapped while
signed out survives the sign-in, where a tray tap is dropped. A cut-short link
can never open the create-trip form (`/share/i/new`). Previews already cached in
chats keep a private trip's old card. iOS has no in-page **Open in app**: a
same-domain link never opens an app. `singleTask` means one instance: a system
picker left open may close when the app is relaunched from its icon.
**Alternatives rejected.** The `app_links` plugin (needs Flutter's deep linking
off; the engine already handles both lifecycles, UIScene included). Repairing
the `ntripi://` scheme (hijackable by any app, and an error dialog in Safari
without the app). Claiming `/*` (would capture emailed reset, verification and
appeal links, which are web forms). Letting go_router land the link as it
arrives (skips splash on a cold start, destroys the stack on a warm one).
Redirecting mobile visitors without the app to a store (the page must stay
readable; the app is offered, never forced). For the private page, the owner
weighed two other options: revealing nothing at all, identical to a missing trip
(the link would look dead even to someone who can open it in the app), and
keeping the details (the title and cover reached everyone in the chat, against
the help centre's promise). Keeping `singleTop` (a link from Gmail started a second copy of the
app in the caller's task).

### 2026-10-19 — Share pages become a teaser; the full trip needs an account

**Context.** A signed-out visitor who opened a shared link got a server-rendered
page with the whole trip on it — stops, transport, costs, notes, reviews, the
owner — in a design of its own (forest green on the trip page, indigo on the
other four), so their first sight of Ntripi did not look like Ntripi. Search
engines and AI bots read the same page. The owner wanted visitors to sign up or
install first, and asked that a reader without an account reach the teaser and
nothing else, demonstrably. Before launch every store button leads to the
waitlist, so "install first" could not be the way in yet.
**Decision.** Every share page shows a teaser, the same to a person, a chat-card
crawler and a search engine: a public trip's title, cover, rating and
description; a profile's display name, @username and avatar (private accounts
the same, `noindex`). The chat card says what the page says. The routes pass the
templates those fields and never the row. The way in is **See the full trip** /
**See the full profile** into the web app, which parks the link through sign-in
or sign-up — a line above the sign-in forms says what is waiting — and, once a
phone's store is live, that store comes first with "tap the link again once
installed"; a desktop keeps the web first. All five pages share one layout in the
app's own tokens, light only. `/share/*` is rate-limited per IP (120/minute,
HTML 429), `/openapi.json` is off in production, and `test_public_surface.py`
classifies every route reachable without sign-in and fails on any non-teaser
field seeded into a response. This supersedes the 2026-10-18 entry's rejected
alternative "the page must stay readable; the app is offered, never forced".
**Consequences.** The help article `share-a-trip-link` and What's New were
rewritten in all six languages; the Terms are untouched (their sentence — a
public trip's link works without an account and may be crawled — stays true,
and a change would bump `TOS_VERSION` and gate every user). A trip without a
description is thin for a search engine. The anonymous report dialog stays on
the teaser — the title, cover and description can still be what someone needs
to report, and the EU DSA expects a notice mechanism open to non-users. The
audit found image keys derived from published ids (a private trip's cover sits
at `itineraries/<id>.jpg`), approved as step 2; the sitemap and the crawler
policy follow as step 3. Nothing reads `Stop.outgoing_segment` now.
**Alternatives rejected.** A hard wall naming nothing about the trip (the link
would look dead, and before launch the only way in is a sign-up form), skipping
the page straight to the web app's sign-in (the visitor sees nothing of what
they were sent), and keeping the full page restyled (the owner wanted the
content behind an account). For search: the full trip in the HTML hidden by CSS
under paywall markup (a cosmetic gate, readable in view-source), and the full
trip to a verified Googlebot only (on the cloaking line, and answer bots would
retell it without the click). The trip's stop names as an outline on the
teaser, and the owner, duration, cost and stop count on it — the owner chose
the four fields. Bio, counts and a trip list on the profile teaser.

### 2026-10-19 — A phone is offered only its own store; the app's first language walks the device's list

**Context.** Every share page offered both store badges on every device, and the
homepage hero did the same; the page script only moved a live store first. It
also missed iPads: since iPadOS 13 their Safari reports a Mac, and the app ships
for iPad. The owner asked that an Android phone see only Google Play and an
iPhone only the App Store, in the device's language. The page already followed
the device's language list (`resolve_lang`), but the web app behind **See the
full trip** read only the list's first entry, so a phone set to Portuguese then
French got a French page and then an English sign-in screen.
**Decision.** `platform_head` (`_app_links.html`) decides the platform once, in
`<head>` before the body is parsed, onto `<html data-platform>` — `android`,
`ios` (an iPad: `Macintosh` plus touch points), or nothing — and one CSS rule
hides the other store's `[data-store]` button. Every share page gets it through
`app_links_head`, the homepage calls it itself, and `app_links_script` reads its
answer instead of the User-Agent. A laptop, an unknown device and a browser
without JavaScript get both, and both stay in the HTML. `test_app_links.py` pins
the templates that render store buttons and checks each page's `<head>`. In the
app, `firstSupportedLocale` walks the device's whole list, as `resolve_lang`
walks `Accept-Language`.
**Consequences.** Googlebot renders as an Android phone, so its rendered page
shows Google Play only; the HTML keeps both. An Android tablet in desktop mode
reports a Linux desktop and gets both, the safe default. The waitlist still
records the platform of the button pressed.
**Alternatives rejected.** Choosing on the server from the User-Agent: the HTML
would vary by User-Agent, an iPad cannot be told apart there, and the page's
other platform choices already live in its script. Hiding the other badge from
the end-of-body script: a phone would see both badges flash first.

### 2026-10-20 — Postgres moved to the API's region

**Context.** Saves took 3.6–5.7 s for the owner in Belgium: create a trip 3.63 s,
add a stop 5.65 s, edit the description 4 s, add a trip note 5 s, rate 4.41 s.
The network was not the cause: a page that runs no query answered in ~0.11 s
through Cloudflare's Brussels edge, while the same share page with one
primary-key lookup answered in ~0.59 s, so one query cost ~0.48 s. A local
replay — the real backend against Postgres behind a proxy that adds a fixed
round-trip delay — reproduced that single-query cost at 120 ms per round trip,
and at that delay reproduced the owner's save timings; at 2 ms the same flows
took 0.07–0.17 s of server time. Each request makes 8–20 database round trips
one after another (its statements plus the pool's ping, BEGIN and COMMIT), and
the app sends a save and then a full reload in sequence. The owner found the
Postgres service had been created in a US region while the API ran in EU West;
a region is set per service, so moving the API had never moved the database.
**Decision.** Postgres runs in the API's region, EU West (Amsterdam), moved on
2026-10-20. The rule is in constraints.md (Portability) and CLAUDE.md (Hosting),
with a check that needs no sign-in: `/share/i/not-a-uuid` (refused before any
query) and `/share/i/<random uuid>` (one query) answer in the same time when the
two services share a region.
**Consequences.** Timed the same way, saves dropped to 1.0–1.5 s, and the
share-page check shows no gap. What remains is not database distance: the
OpenAI moderation call on every text save, whose replies come from across the
Atlantic; first requests after a restart; the client's reload after each save
and its animations; and, on a rating, the inline push. The owner set the bar at
under one second per action — tracked in backlog.md and measured with the
request-timing log in the next entry. The privacy policy already disclosed US
processing (section 13), so the old location was a speed problem, not a
compliance one.
**Alternatives rejected.** Moving the API to the database's region instead:
a save would cross the Atlantic once rather than 8–20 times, but every request
from a user in Europe would pay that crossing, and the database would stay in
the US. Cutting round trips in code first: no code change could have closed a
gap that size, and it is now optional work measured against the one-second bar.

### 2026-10-20 — Request timing is a log line, never a response header

**Context.** Postgres sat in another region for weeks and nothing said so:
Railway shows WARNING lines only and the app never configures logging, so no
request duration was ever recorded. With saves at 1.0–1.5 s against a
one-second bar, the next fixes need to know where each request's time goes —
the database, OpenAI, Firebase, or the app itself.
**Decision.** `RequestTimingMiddleware` (`app/middleware/request_timing.py`),
innermost in the stack, times every request except `/health` and the static
mounts. One slower than `SLOW_REQUEST_LOG_MS` (default 1000; `0` logs every
request) logs one WARNING line: method, route template, status, total, database
time and query count, outbound HTTP time per host, and the remainder. Database
time comes from class-level `Engine` cursor-execute listeners; outbound time
from wrapping `requests.Session.send` and botocore's `URLLib3Session.send`, the
two seams every integration already passes through, with a redirect timed once.
The record rides a `ContextVar`, which anyio copies into the worker thread of a
sync endpoint, and the clock stops at the last body chunk, so a background task
is not counted.
**Consequences.** A slow request now leaves a trace in Railway's logs, split
between Postgres, each outside service, and the app. Logging the route template,
never the path, keeps ids and usernames out of the log. An HTTP client library
outside `requests` and botocore stays invisible until it gets a hook. COMMIT,
ROLLBACK and the pool's ping are not cursor executes, so `db` slightly
undercounts round trips. `test_request_timing.py` pins the line, the template
rule, the exclusions, the redirect counted once and the config bound.
**Alternatives rejected.** A `Server-Timing` response header, which browsers
show in DevTools: a query count or a duration in the response tells any caller
whether an account or a trip exists, undoing the timing-safe login and the
identical 404 pages. Tagging each outbound call site by hand (OpenAI, Azure,
FCM, Google, Resend, HIBP, Jira, R2, Rekognition): ten places to remember, and a
new integration would stay invisible until someone did. OpenTelemetry: a
collector and new dependencies for one log line.

### 2026-10-21 — The itinerary form saves its fields and its cover in one request

**Context.** The Edit itinerary form saved in two requests: the cover first
(`POST` or `DELETE /itineraries/{id}/image`), then `PATCH /itineraries/{id}`
with the `If-Match` the form had read before either. The cover endpoints are
`OWNER_ONLY` — no lock, no `If-Match` — and a cover write that changed the row
(a first cover, a removal, a scan that flagged or errored) moved `updated_at`,
so the PATCH behind it answered 412. The production log of 2026-10-20 showed
`POST /itineraries/{itinerary_id}/image 200` followed by
`PATCH /itineraries/{itinerary_id} status=412`, twice: the cover saved, the
other fields did not, and every retry failed the same way until the trip was
reloaded. Replacing a cover after a clean scan rewrites the same URL, changes
nothing and never failed, which is why it went unseen. Creating a trip with a
cover took two requests as well.
**Decision.** One request carries the form's fields and its cover change,
checked once by `require_edit_access`. `PATCH /itineraries/{id}/form` —
multipart: `fields` as JSON validated with `ItineraryUpdate`, an optional
`image`, an optional `remove_cover` — serves every save of the Edit itinerary
form, editors included; `POST /itineraries/form` (`ItineraryCreate` and a
required `image`) creates a trip with its cover. The paths name what they
serve, the form's save, beside the JSON pair, which stays as it was for the
description editor, the period picker, the visibility screen and creates
without a cover. On the edit route: guard → field validation → the owner-only
parts and a verified email → text scan → the cover processed, scanned and
stored → verdicts, cover and fields applied → `sync_translations` → one commit,
with a removed cover's object deleted after it. Both routes are sync `def`:
FastAPI parses the multipart body before calling them, and they reach the async
image pipeline through `anyio.from_thread.run`. The app's save is one notifier
call through `_write`, and the answer's stamp is adopted in place.
**Consequences.** On this path the cover changes under the edit lock and
`If-Match`, like the fields beside it, and a save is one request in the timing
log. Each moderation reject commits the session for its audit row, so the
itinerary is not touched until both checks pass — and a text verdict commits
with a refused cover: harmless for `approve`, a moderator-queue entry for text
never saved on `review`, and on `hide_escalate` an escalation against the
author, as for a rejected minors verdict. On create, the cover's audit row
cannot name the trip before its row exists (a real foreign key, and a reject
commits it), so `moderation_service.attach_itinerary` links it after the flush.
A refused cover at create now creates nothing and keeps the form open; the
trip used to be created without it. The cover object is still written to its
stable key before the commit — per-upload keys (share teaser, step 2) would end
that. `POST`/`DELETE /image` stay unchanged until no build in testing calls
them, and the app no longer has code for them. The suite's SQLite stamps
`updated_at` in whole seconds, which hid this kind of 412 from it; the tests
about the ETag moving now backdate the row.
**Alternatives rejected.** Writing the cover endpoints through
`admin_service.set_preserving_etag`: the cover would leave the version check and
the edit lock, so the owner's two devices could overwrite each other's cover,
and a save would still take two requests. Keeping two requests and re-reading
the ETag between them: a second round trip on every save, with the cover still
changed outside the lock. One route taking JSON or multipart by content type:
the JSON PATCH had to stay exactly as installed builds call it.

### 2026-10-21 — A trip save answers with the whole trip, and the app never reloads after it

**Context.** With Postgres in the API's region, the owner still timed 1.0–1.5 s
per action on a Play internal-testing (release) build, against a bar of one
second. The request-timing log (`SLOW_REQUEST_LOG_MS=0`, 2026-10-20) showed
every stop, note and rating save followed by a forced
`GET /itineraries/{itinerary_id}` that the form waited on before closing: a stop
save took 129–487 ms of server time plus a 55–57 ms reload, a note save
391–885 ms plus 43–68 ms, a rating 71–83 ms plus 55–58 ms — each reload a second
round trip in sequence. During it `ItineraryDetailNotifier.refresh()` set
`AsyncLoading`, which Riverpod 3.4.2 turns into a reloading state, and the trip
screen's `itineraryAsync.when(...)` rendered that as the full-screen
`NTripiRouteLoader` (`skipLoadingOnReload` defaults to false): the whole trip
view was rebuilt from scratch after every save. `applyReorder` already received
the full trip from `POST /reorder`, ignored it, and downloaded the trip again.
**Decision.** The owner's: a save's answer carries the whole updated trip —
exactly the body `GET /itineraries/{id}` would give that caller at that moment —
and the app replaces its copy with it, merging nothing. It is opt-in per
request, as the query parameter `?return=itinerary`: every `EDIT_GUARDED` route
(18 since the form route of the same day) then answers
`ItineraryEditResponse {itinerary, created_id}` with the concurrency ETag;
asked nothing, each answers exactly as before. The trip is read back after the
route's last commit and built by `_viewer_detail` — the helper the GET now uses
too, which sets the caller's `can_edit` — and wrapped by `_trip_edit_answer`;
the reorder's inline copy of the GET went the same way. `created_id` names what
a create made, and deletes answer 200. A rating's answer carries the trip's
aggregate: `POST /ratings` appends `rating_avg` and `rating_count` (a subclass
of `RatingResponse`, so `GET /ratings/me` is unchanged) and
`DELETE /ratings/me?return=aggregate` answers them. In the app every trip edit
sends the parameter and `_adopt` sets the answered trip as the state; a rating
adopts the aggregate into a trip already loaded. `refresh()` stays for
pull-to-refresh, Retry and an editor who removed themselves; its blanking is a
separate fix.
**Consequences.** A save is one request: a stop with two queued notes is three
requests and no GET, and no save puts the trip view behind the loader. A write
counted by `_write` ends when its answer is adopted, so ✓ waits for the save
alone. The reload had also refreshed the HTTP cache's copy of the trip — what
the app shows when it starts offline — so the answered trip is written there
instead (`cacheAsGet`), under the account's key and with no validator; the next
online open downloads it once rather than answering 304. After a rating the
offline copy keeps the old average until the next download. The answer's
`itinerary` is null only when the save itself took the caller's view away
(moderation hiding an editor's text on the spot); the app then makes the one GET
whose 403 says so. **Deploy the backend first**: the app asks for the trip and
does not fall back to the old answers. `test_trip_edit_answers.py` compares
every route's answer, for the owner and an editor, with a GET made right after,
and fails on a new trip edit until it has a case. The help centre is unchanged:
nothing a reader sees changes but the speed.
**Alternatives rejected.** Answering with only what changed and merging it in
the app: about a dozen merge paths, each free to drift from the server — kept as
an idea, tracked in Jira ([backlog.md](backlog.md#idea--delta-answers-merged-in-the-app)).
Closing the form first and reloading afterwards: still a full download after
every save. A request header for the opt-in: it would need an entry in CORS's
explicit `allow_headers` list, where a query parameter needs nothing. Leaving
the offline copy as of the last download (the owner chose to keep it current):
a trip edited at home and opened offline later would show without the edits.

### 2026-10-22 — A write answers with what the screen shows next; the app never re-downloads after its own write

**Context.** After `10435ce` made every trip edit answer with the whole trip,
the owner asked whether the same had been done everywhere time could be saved,
and whether "fix it in one place" held. An audit of the app's writes found five
waits after a write:
- the Itineraries tab's lists downloaded again after a save;
- an editor grant or revoke reloading the owner's trip, because it moved
  `updated_at` (next entry);
- a create downloading the trip it had just made;
- follows and blocks re-reading `/users/me` for two counters;
- FCM pushes sent inside the request (the entry after).

It found three smaller re-downloads too: accepting the terms re-read
`/users/me`, an appeal re-read the Account status list, and a rating made on
the Ratings page re-read the page. And it found duplication: sixteen save
methods repeated the same request-and-adopt lines, with `_listsChanged()`
placed by hand — so segment saves left the tab's totals stale — and
`_HeldClaim` was copied into five test files.

**Decision.** The owner's, as a project-wide rule: **a write answers with what
the screen must show next, and the app never re-downloads after its own
write.** The named exceptions:
- content an answer cannot carry — someone's trips or followers after an
  unfollow or removal, the feed after a block or unblock, a new row in the
  Following list;
- pull-to-refresh and Retry;
- sign-in, sign-out and token exchanges;
- invalidating data no open screen shows, which loads when its screen opens.

Server:
- `return_requested(*representations)` in `app/dependencies.py` is the one
  opt-in factory (`?return=…`, pattern-checked, 422 for anything else). Asked
  nothing, every route answers byte for byte as before.
- The two creates take `?return=itinerary` and answer
  `{itinerary, created_id}`, with `created_id` the new trip.
- Follow and accept always append `counts` (`FollowWriteResponse`, a subclass
  of `FollowResponse`). Unfollow, remove follower and block answer 200
  `FollowCounts` when asked with `?return=counts`, 204 otherwise.
  `user_service.follow_counts` reads both counters after the commit and
  computes nothing.
- `POST /ratings?return=ratings_page` appends the page, and
  `DELETE /ratings/me` takes `aggregate|ratings_page`. One builder,
  `_ratings_page`, serves the GET and both writes.
- `POST /appeals?return=violations` answers the Account status list.
- `POST /auth/accept-tos` already answered the profile.

App:
- Every trip save goes through `ItineraryDetailNotifier._save`, which also
  replaces the trip's row in Mine or Shared with me from the answer
  (`_syncListRows`).
- A create's trip waits in `tripSeedsProvider`, which the trip's first build
  takes, so the new trip opens with no GET.
- Follow writes adopt their counts through `adoptMyCounts` and
  `adoptTheirFollowState`.
- Accepting the terms adopts the answered profile, an appeal the answered list,
  and a rating made with the Ratings page open the answered page.
- An answer that replaces a whole GET body — the trip, the profile, the
  violations list, the ratings page — is also written into the HTTP cache as
  that GET's entry (`cacheAsGet`), as on 2026-10-21.

Three refinements came out of reading the code:
- **`counts.them` is null wherever `GET /users/{id}` would 404 for the caller**:
  an unknown or suspended account, or a block in either direction. Remove
  follower answers even when there was nothing to remove, and a count there
  would tell a blocked user that the account behind the block still exists.
- **Asked for the ratings page, `DELETE /ratings/me` checks view access before
  deleting** (403 `itinerary_access_denied`). The page is the GET's, which
  refuses, and the refusal writes nothing.
- **The answered profile is cached as `/users/me`.** Otherwise an offline start
  after accepting the terms read `tos_current: false` from the cache and
  raised the gate again.

**Consequences.**
- Segment saves now update the Itineraries tab's totals.
- Accepting a follow request now updates my followers count, which nothing
  refreshed before.
- A block made from a review or a trip now updates my counts; only a block from
  a profile refreshed them before.
- Counts and list rows are partial answers, so their offline copies stay as of
  the last download.
- **Deploy the backend first**: the app asks for the new answers and has no
  fallback.
- Server tests: `test_trip_edit_answers.py` (creates, ratings page),
  `test_follows.py` and `test_blocks.py` (counts), `test_appeals.py` (the list).
- App tests assert the absent GETs exactly: `trip_edit_adoption_test.dart`,
  `editors_notifier_test.dart`, `follow_counts_answer_test.dart`,
  `tos_gate_test.dart` and `appeal_sheet_test.dart`.
- Test support lives in `test/support/`: `HeldClaim`, `RecordingDio`, the trip
  JSON builders and `kZeroCounts`.

**Alternatives rejected.**
- A local ±1 on the counts: it counts twice from a stale row, which is why the
  profile was re-read in the first place.
- Answering the counts on the 204 routes without being asked: installed builds
  have always been sent an empty 204 there.
- Asking for the ratings page on every rating: the app asks only while it holds
  the page, and otherwise the server would build a page nobody looks at.
- Writing a new trip straight into the detail provider: reading a family member
  builds it, which is the GET, and a provider may not change another while it
  builds — hence the seeds holder.

### 2026-10-22 — Granting or revoking edit rights no longer moves `updated_at`

Supersedes the rule in
[2026-08-13 — Editors, and an edit lock identified by a rotating token](#2026-08-13--editors-and-an-edit-lock-identified-by-a-rotating-token)'s
implementation that every editor endpoint calls `_touch_itinerary`.

**Context.** `add_editor` and `remove_editor` bumped `updated_at` so that a
revoked editor's cached detail would not keep offering them a pencil:
`can_edit` rides in the detail, whose ETag was `updated_at`. Since
[2026-09-28 — The detail GET's cache validator carries a body hash](#2026-09-28--the-detail-gets-cache-validator-carries-a-body-hash),
the validator is `"<updated_at>;<body hash>"`, so a changed `can_edit` already
fails a cached copy's 304. All the bump still did was move the owner's
`If-Match`, and the app reloaded the trip after every grant or revoke to learn
the new stamp.

**Decision.** The editor endpoints leave `updated_at` alone, like the
allowlist, and the comment in each says why. The app no longer reloads after a
grant or revoke. An editor who leaves sets `can_edit` false on their own copy
(`ItineraryDetailNotifier.editRightsEnded`) and drops the trip from Shared with
me in place, through `EditorsNotifier.leave`.

**Consequences.** The owner's If-Match from before a grant or revoke still
saves (`TestTheStampStays`), and a revoked editor's conditional GET answers 200
with `can_edit: false`. Their next save is still refused by the guard, which
re-derives the right on every write, and `remove_editor` still releases their
claim.

**Alternatives rejected.** Keeping the bump and answering the grant with the
new stamp: the stamp would still move under any editor who had the trip open,
and they would get a 412 for a change to the editor list they cannot see.

### 2026-10-22 — Pushes leave the request

**Context.** Since
[2026-08-13 — FCM push as a latency improvement, dispatched after commit](#2026-08-13--fcm-push-as-a-latency-improvement-dispatched-after-commit),
the `after_commit` listener sent each push itself, on the request's thread,
between the commit and the response. Every follow, accept, rating, save or
editor grant that notified someone waited on FCM — up to one timeout when it
did not answer — and the request-timing log counted that time as the
request's. The backlog's performance list named the rating's push.

**Decision.** The listener still drains the queue after commit, and a rollback
still clears it. It now hands the batch to one module-level worker
(`ThreadPoolExecutor(max_workers=1, thread_name_prefix="push")`) through
`_submit`, which runs it in an empty `contextvars.Context`. The worker opens its
own session and sends exactly as before.

**Consequences.**
- No write waits on FCM, and `ext=fcm.googleapis.com` no longer appears in a
  request's timing line.
- One thread keeps sends in order. A stalled FCM delays the pushes queued
  behind it, never a user's write, which is why an unreachable FCM still
  abandons the rest of that notification's devices.
- Pushes still queued when the process stops are sent before it exits,
  within the platform's shutdown grace.
- Tests run the batch inline through a patched `_submit`. One test proves a
  follow answers while its push is still blocked.

**Alternatives rejected.**
- FastAPI `BackgroundTasks`: the `after_commit` listener, and the services
  that call `notify()`, hold no request to attach a task to.
- One thread per push: unbounded under a burst, and sends out of order.
- An external queue: a new dependency for something the poll already backs up.

### 2026-10-25 — A reload never blanks the content on screen

Completes the separate fix that
[2026-10-21 — A trip save answers with the whole trip, and the app never reloads after it](#2026-10-21--a-trip-save-answers-with-the-whole-trip-and-the-app-never-reloads-after-it)
left to `refresh()` ("its blanking is a separate fix").

**Context.** Pulling to refresh the trip page swapped the trip for the
full-screen loader until the new copy landed, and brought it back rebuilt with
every "view more" closed; a failed reload replaced it with the error view,
although the copy on screen had been fine a second earlier. Riverpod 3 (3.3.2
installed) routes every `state =` through `asyncTransition`, which merges the
previous value into an `AsyncLoading` or `AsyncError` (`copyWithPrevious`), and
`AsyncValue.when()` defaults to `skipLoadingOnReload: false` and
`skipError: false`: it still draws the loader and the error view, and the data
subtree is unmounted either way. Eleven `refresh()` methods wrote
`AsyncLoading` unconditionally; the two that kept the rows during the load
(follow requests, notifications) still wrote a failure over them. Reading the
code found three more of the same:
- `MyProfileNotifier.updateProfile` wrote a failed save into the profile, so a
  refused bio replaced the profile screen — the edit form and its typed text
  included — with the error view, and the form's own catch never ran;
- Account status pulled with `ref.invalidate`, which returns at once (the
  spinner ended before the list came back) and let a failed rebuild replace
  the list;
- on iOS and Android a forced reload that timed out or got a 5xx was answered
  by the HTTP cache with its stored copy, as a success — so no failure could be
  reported, and the copy could be older than the screen, because list rows,
  follow counts and the rating average are adopted from write answers in
  memory only.

**Decision.** One mechanism, `ReloadKeepsContent`
(`core/providers/reload_keeps_content.dart`): a mixin on `AsyncNotifier` whose
`reloadKeepingContent(fetch, onApply:)` is the only place a notifier writes
`AsyncLoading` or `AsyncError`.
- Nothing on screen (no value, or the error view): the loader, then the answer
  or the error — a first load and Retry, unchanged.
- Content on screen: it stays mounted. An answer replaces it in place after
  `onApply` (paging bookkeeping) — unless something else wrote the state while
  the reload was in flight, and then that newer state stands: the GET may
  predate a save, a dismissal or a removal answered meanwhile, and applying it
  would undo the user's own action on screen (on the trip page, put back an
  old `updated_at`, so the next save 412s). The owner chose this over always
  applying the answer.
- A refusal — `refusesContent`, the `kNeverServeStaleFor` statuses
  401/403/404/410 — replaces the content with the error view: a deleted,
  blocked or no-longer-shared trip must not stay on screen.
- Any other failure leaves the content and is returned as a `ReloadFailure`.
  The screen that started the reload shows it with `reportReloads`
  (`shared/widgets/reload_report.dart`: a SnackBar of `extractErrorMessage`,
  only while that screen is mounted); a reload the app starts drops it.
  `refresh()` never throws, so nothing reaches a `RefreshIndicator` as an
  error.

All thirteen `refresh()` methods use it, and `MyViolationsNotifier` gains one
for Account status's pull. `ItineraryDetailNotifier._adopt`'s GET — after a
save answered with no trip — goes through it too. `updateProfile` throws on
failure and leaves the profile. Forced reads (`forceRefreshOptions()`) no
longer fall back to the stored copy on a transient error, and the four reloads
that were not forced (my profile, a profile, the places map, Account status)
now are; first loads keep the fallback, which is what shows content offline.

**Consequences.**
- A pull keeps the scroll position and every opened "view more"; its spinner
  is the only sign of the reload. A failed pull keeps the content and shows the
  reason; a refused one shows the screen's error or unavailable view, as
  before.
- The two ratings screens draw from `.value`, which an `AsyncError` still
  carries, so their error check became `hasError` alone: an error state now
  only ever means "show the error".
- The follow lists and the notification feed stay scrollable during a pull, so
  a `loadMore` page requested before a reload landed is dropped (a generation
  counter) rather than appended to the new first page at the old offset.
- A notification-settings switch whose save fails shows a SnackBar and stays
  where it was, instead of the settings list being swapped for an error; the
  profile edit form's existing catch now runs and keeps the text.
- A timeout on the GET that follows a save answered with no trip keeps the trip
  on screen, and the save reports the error to its caller. The refusal that
  GET exists for still shows the no-access view.
- The edit-lock status read is forced as well: a failed one now returns
  nothing rather than a claim that had decayed in the cache, and `peek()`
  already treated a failure as nothing.
- Tests: `reload_keeps_content_test.dart` (every notifier held, answered, timed
  out, 5xx and 404; the in-flight write; the dropped page; `_adopt`;
  `updateProfile`), `trip_reload_keeps_content_test.dart` (the trip page with an
  open "view more" through an answered and a failed pull),
  `cache_error_test.dart` (a forced read is never answered from the cache) and
  `reload_keeps_content_guard_test.dart`, which fails on a loading or error
  write, an `AsyncValue.guard` or a `refresh()` outside the mechanism. Its one
  allowlisted class is `PlaceSearchNotifier`: a new query must not keep
  showing the previous query's results.
- The help centre is unchanged: no article describes what a screen shows
  during a reload, and the "please reload" troubleshooting entry stays true.

**Alternatives rejected.**
- `skipLoadingOnReload: true` / `skipError: true` at every `when()` call site:
  31 sites, each a place to forget, and `skipError` would also keep the content
  over a 403 or 404 — a trip deleted or taken away would stay on screen.
- A guard copied into each notifier: the two copies that existed already got
  the failure case wrong.
- Always applying the reload's answer: simpler, but with the content usable
  during a reload, the user's own write could be undone on screen.
- Keeping the cache's stale-on-error fallback for reloads: it hides every failed
  reload on a phone and can put back a copy older than the screen.
- Keeping the stored copies of partial answers current by patching cached list
  bodies: a bigger change that still would not reveal a failed reload.

### 2026-10-26 — A shared link opens where the reader already is; Copy link copies the link alone

Supersedes one consequence of
[2026-10-18 — Shared links open the app, and say plainly when they can't](#2026-10-18--shared-links-open-the-app-and-say-plainly-when-they-cant):
"iOS has no in-page **Open in app**".

**Context.** The owner reported five confusing behaviours. A share link opened in
a browser already signed in to the web app showed the teaser and its "free
account needed" gate: the server-rendered page had no way to know about the
session, whose tokens flutter_secure_storage keeps encrypted. On a phone with the
app, the page — reached by pasting the link, which no OS hands to an app — offered
the app only on Android, as a second button, and on an iPhone not at all. In the
web app, `/app/share/u/name` opened home (the app reads only the part after
`#`), and `/app/#/share/u/name` showed the profile under `#/profile/me`: go_router
never writes a pushed screen into the address bar, so a reload or a copied URL
lost every pushed trip and profile. And the share sheet's Copy copied the caption
with the link, where the owner wanted the link alone.
**Decision.**
- **Signed in on the web → straight in.** The web app keeps one plain
  localStorage entry while a session lasts, `ntripi_web_session_until` — the
  session's end, nothing else — written by `saveTokens` and removed by
  `clearAllTokens`. Each teaser page reads it in `<head>` and leaves with
  `location.replace` before the body is drawn.
- **A phone gets "Open in Ntripi".** On Android, Chrome's installed-app check
  (`getInstalledRelatedApps`, through `asset_statements` in the app and
  `/manifest.webmanifest` on the site) puts it first and drops the store badges
  when the app is installed, and hides it when it is not; an installed app also
  wins over a web session. On an iPhone it links a second host,
  `APP_OPEN_HOST` (`open.ntripi.app`), claimed beside `ntripi.app`: a tap across
  hosts is what iOS hands to an app. Without the app, Safari loads it and the
  host sends it back to the page with `?app=missing`, which says the app did not
  open. That host serves its association files and nothing else.
- **The web address bar shows the screen on top**
  (`GoRouter.optionURLReflectsImperativeAPIs`). Two rules follow: the app never
  starts on an editing form (a reload lands on what it edits), and a trip or
  profile URL opened signed out is parked through the sign-in like a shared
  link. Every route is classified one way or the other by a test. A page load of
  `/app/<path>` is redirected to `/app/#/<path>`.
- **The phone's own share popup gets a Copy link row**, through a method channel
  (`ntripi/share`): a `ChooserAction` on Android 14+, a first target before it, a
  `UIActivity` on iOS. The owner chose this over a sheet of the app's own. The
  web, whose popups take no row, gets a two-item menu — or, with no popup at
  all, the link copied at once. Sharing passes the tapped button as the popup's
  origin, which also fixes sharing on iPad.
**Consequences.**
- The app gains its first custom native code; a build without it falls back to
  share_plus without the row.
- The iPhone button waits on infrastructure: a Railway custom domain, a proxied
  CNAME, Apple's CDN serving the host's AASA, a build with the second
  `applinks:` entry, then `APP_OPEN_HOST`.
- iOS cannot tell a page that an app is installed, so an iPhone signed in on the
  web goes to the web app when a link is pasted into Safari, and readers without
  the app see the iPhone button too.
- A signed-in owner sees their own teaser only in a private window.
- A `/app/#/…` address still never opens the app; the app's Share and Copy link
  always hand out the `/share/` form, which does.
- The help article `share-a-trip-link` and What's New changed in all six
  languages.
**Alternatives rejected.**
- A server-side redirect keyed on a cookie the web app sets: the HTML would vary
  by cookie, and the app's session lives in localStorage anyway.
- Reading flutter_secure_storage's own localStorage keys from the page: a
  private format of a plugin, which a plugin update can move.
- Opening the app from script on page load: browsers refuse an intent or a
  cross-host navigation without a tap.
- A custom URL scheme: rejected on 2026-10-18 — any app can register one.
- The path URL strategy: every `/app/#/…` link already sent, in emails, help
  pages and share pages, would land on home.
- Leaving the address bar as it was: a reload and a copied URL keep losing the
  screen.
- A sheet of the app's own with Copy link and Share via…: the owner preferred
  the phone's own popup with one row added.

### 2026-10-25 — Image moderation tells the operator when it cannot scan

Extends
[2026-07-27 — Image moderation as a two-tier, fail-open pipeline](#2026-07-27--image-moderation-as-a-two-tier-fail-open-pipeline):
fail-open stays, and stops being silent.

**Context.** In production every image scan failed for days and nobody knew.
The AWS account behind Rekognition had been closed, every
`DetectModerationLabels` call answered `UnrecognizedClientException`, and
`moderate_or_raise` failed open exactly as designed: a logged traceback, the
upload stored, an `error_allowed` row waiting in `/admin/flagged` as "Not
scanned". Nothing told anyone. A log line reaches only someone already reading
the logs, and a queue only someone who knows it is filling. Text moderation has
emailed the operator when its provider chain degrades since
[2026-07-30](#2026-07-30--text-moderation-with-our-own-policy-not-the-providers-verdict),
at most once an hour per level; images had nothing like it. Scanning switched
on with a credential missing was quieter still: a WARNING per upload, and every
upload stored as approved with no row at all.

**Decision.**
- `moderate_or_raise` emails the operator in two situations, each at most once
  an hour: a scan that raised (the fail-open branch), and
  `MODERATION_ENABLED=True` with a credential missing. `MODERATION_ENABLED=False`
  stays silent — a choice, not a failure. What is stored and logged is
  unchanged in both.
- The hook is where `moderate_or_raise` decides the outcome
  (`_notify_unscanned`), not in the provider client: Rekognition is about to be
  replaced, and the alert must outlive it. The provider's error code is read
  from botocore's shape by duck typing, so a new provider needs no change there.
- The hourly throttle, its WARNING line, the `OPERATOR_EMAIL` guard and the
  swallowed mail error move out of `text_moderation_service` into
  `operator_alerts.notify_operator`, which both tiers call. Text's subjects,
  bodies, levels and WARNING lines are unchanged. The check-and-claim now holds
  a lock: callers run on threadpool workers, and two could pass the check at
  once.
- The alert names the exception's class and the provider's error code, never
  the message or traceback — a provider's HTTP client can put the request URL,
  key included, in its message — and never the image, its key, the uploader or
  any content.
- Every image-tier operator email, the existing flag email included, is built
  on the event loop and sent with `asyncio.to_thread`. `moderate_or_raise` runs
  on the loop and `send_email` is a blocking `requests.post` with a 10 s
  timeout, so each flag email stalled every request on the server for as long
  as the mail provider took.

**Consequences.**
- With the dead key, the first upload emails `ops@` once and the uploads after
  it in that hour send nothing.
- The throttle is in memory, like slowapi's store, on the same single-process
  assumption. A restart or deploy re-arms it, so each deploy during an outage
  sends one more email.
- The upload that takes the hour's slot, and each flagged upload, still waits
  for its own send — at worst Resend's 10 s timeout. The loop never does, so no
  other request waits with it.
- An upload stored while scanning is unconfigured still leaves no audit row and
  never reaches `/admin/flagged`; the alert is its only trace.
- Text moderation's defensive "degradation email failed" log line is now the
  helper's, which names the key. `send_email` catches its own errors, so
  neither line has ever fired.

**Alternatives rejected.**
- Failing the upload when the scan cannot run: an outage at the provider would
  block every legitimate user. Fail-open was deliberate on 2026-07-27 and
  stays; what was missing was telling someone.
- Refusing to start when the provider is unreachable: a boot cannot know that
  without spending a paid call on every deploy, and it changes after boot —
  this key died while the app was running, which a startup check would never
  have seen. A refused boot would also take the whole app down over a degraded
  safety layer. The missing-credential case likewise keeps its documented
  storage behaviour and gains the alert, not a startup refusal.

### 2026-10-25 — Image moderation gains Google Cloud Vision; one variable picks the scanner

Extends
[2026-07-27 — Image moderation as a two-tier, fail-open pipeline](#2026-07-27--image-moderation-as-a-two-tier-fail-open-pipeline)
and
[2026-10-25 — Image moderation tells the operator when it cannot scan](#2026-10-25--image-moderation-tells-the-operator-when-it-cannot-scan).

**Context.** The AWS account behind Rekognition was closed, so every image scan
in production fails: each upload is stored as `error_allowed` and waits in
`/admin/flagged`, and since the entry above the operator is emailed about it
once an hour. A new key cannot revive a closed account, and nothing else could
scan.

**Decision.**
- Google Cloud Vision SafeSearch becomes a second image scanner beside
  Rekognition, and `MODERATION_PROVIDER` (`rekognition`, the default, or
  `google_vision`) picks which one runs. An unknown value refuses startup, like
  `TEXT_MODERATION_PROVIDER`. `MODERATION_ENABLED` stays the master switch.
  Rekognition's code, thresholds and variables are unchanged, so a deploy that
  sets nothing new behaves exactly as before.
- Each provider sits behind one seam in `moderation_service` (`_PROVIDERS`) that
  returns a verdict or raises, so `moderate_or_raise` keeps a single reject /
  flag / approve / fail-open path, and the "not configured" alert names only the
  selected provider's settings.
- Cloud Vision is one `requests.post` to `eu-vision.googleapis.com` with
  `parent=projects/{project_id}/locations/eu`, so images are stored and
  processed only in the EU. The body carries the image, the feature and
  `parent`, nothing else. The bearer is minted by google-auth from a key of its
  own, `MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON`, with the `cloud-vision` scope.
  The call and its token request get Rekognition's budget: 3 s to connect, 3 s
  to read, one attempt.
- The verdict is read on Google's levels: reject on `adult` or `violence` at
  `MODERATION_GOOGLE_REJECT_LIKELIHOOD` (`VERY_LIKELY`), flag on `adult`,
  `violence`, `racy` or `medical` at `MODERATION_GOOGLE_FLAG_LIKELIHOOD`
  (`LIKELY`), `spoof` ignored. Every answer that is not a verdict — an
  exception, a non-2xx status, a body that is not JSON, a per-image error, a
  missing annotation, an `UNKNOWN` or omitted `adult` or `violence` — goes to the
  fail-open branch and is never an approval.
- For Cloud Vision the alert's error code is Google's `error.status` plus the
  first `details[].reason` (`PERMISSION_DENIED/SERVICE_DISABLED`), read by
  `_provider_error_code` beside botocore's shape. The message is never read:
  Google's names the project and links to its console.
- `image_moderation_logs.provider` records the scanner on every scan row
  (`a989b5ce5994`; earlier scan rows backfilled `rekognition`, `rejected_csam`
  rows NULL). Google labels are stored as `{name, likelihood}`, and one
  formatter, `label_text`, renders both shapes in the flag email and on the
  admin pages.
- The service-account parsing, the PEM check and the cached token move out of
  `push_service` into `google_service_account`, keyed by variable and scope,
  with one lock per key. Push's log lines and its fail-open token handling are
  unchanged.
- Privacy 2.4 names Google Cloud Vision in §4 and §5, in all six languages,
  claiming only what Google's data-usage FAQ says; pinned by
  `test_privacy_names_every_image_moderation_provider`.

**Consequences.**
- Switching the scanner is a variable change. Production moves to Cloud Vision
  by setting the key and `MODERATION_PROVIDER=google_vision` once this is
  deployed, and Rekognition can come back the same way.
- The two providers' signals are not the same. SafeSearch has no self-harm or
  gore class of its own, and five levels are coarser than a percentage: by
  default only `VERY_LIKELY` rejects and `LIKELY` flags.
- An audit row's labels now come in two shapes, and whatever reads them must
  handle both — today that is `label_text`. Rekognition's flag email lists its
  labels as `Suggestive (60%)` instead of `Suggestive: 60.0%`, and a takedown's
  evidence row no longer renders as `csam_hash_match (0%)`.
- Rekognition's answer is now read inside the fail-open `try`, so a malformed
  one fails open instead of returning a 500.
- The Cloud Vision token is minted inside an upload about once an hour.
  google-auth still makes up to three attempts on a 5xx from the token
  endpoint, each bounded to 3 s + 3 s.
- The translated privacy texts, the 2.4 paragraphs included, still need counsel
  review; English is authoritative.

**Alternatives rejected.**
- A fallback chain across providers, as text moderation has: each image would
  reach a second processor exactly when the first was failing, the audit row's
  provider would depend on an outage, and with the AWS account closed the second
  tier would fail too. Text's chain falls back to a free local wordlist; images
  have no such tier. One variable keeps which processor saw an image a
  deliberate choice.
- The `google-cloud-vision` SDK: gRPC and a large dependency, and it bypasses
  `requests.Session.send`, so a slow scan would never show in the slow-request
  log.
- Mapping Google's levels onto percentages, to reuse the `MODERATION_*_THRESHOLD`
  pair: the audit row would claim a confidence Google never gave.
- Reusing FCM's service-account key: one key per job, so revoking either never
  stops the other.
- Sightengine: its finer gore and self-harm classes did not outweigh EU-only
  routing being available on its Enterprise plan only.
- Hive: US-only.
- OpenAI's image moderation: US.

### 2026-10-25 — The app keeps its connection to the API open for two minutes

**Context.** A request needs an open, encrypted connection to ntripi.app, and
opening one costs a TCP and a TLS handshake: from Belgium, through Cloudflare's
Brussels edge, 90–125 ms to the first byte on a new connection against
40–60 ms on one already open (2026-10-24). Dio's own adapter
(`IOHttpClientAdapter`, dio 5.10.0) closes an unused connection after 3 s — it
overrides dart:io's 15 s default — and the app never set its own. So nearly
every save, every 30 s lock heartbeat and every 60 s notification poll opened
a new connection, and `bareDio` (token refresh, logout, the retry after a 401)
kept a pool of its own.

**Decision.** `createDioClient` and `createBareDio` both install one adapter,
`apiConnectionPool` (`core/api/api_connection_pool_io.dart`), whose
`HttpClient` keeps an unused connection for `kApiConnectionIdleTimeout`, 120 s.
That is longer than the heartbeat and the poll, so either keeps the connection
warm, and shorter than Cloudflare's HTTP/1.1 keep-alive (400 s, not
configurable), so the app always closes first. `main.dart` retires the pool
when the app is hidden and when the device moves to another network
(`networkChanges()`, `core/connectivity/connectivity_service.dart`): later
requests open a new connection, and requests under way finish on theirs, which
then close. Retiring sets the old client's `idleTimeout` to zero instead of
closing it. The value is a constant in code, because it follows Cloudflare's
limit, which is the same for every build. The web is unchanged: the browser
keeps its own connections.

**Consequences.**
- A save, heartbeat or poll within two minutes of the previous request skips
  the handshake: about 50 ms on good Wi-Fi, more on mobile data, where each
  round trip is slower. While the app is open and signed in, the poll keeps one
  connection open the whole time.
- After every return to the app and every network switch, the first request
  opens a new connection, which is what any request after a 3 s pause did
  before.
- dart:io drops a pooled connection only when its socket reports closing. It
  never checks one before reusing it and never retries a request. Before, the
  pool was almost always empty when the app left the screen or the network
  changed; with two minutes and the 60 s poll, it almost never is. Retiring at
  those two moments is what keeps a connection that died meanwhile (the phone
  asleep, the app suspended, another network) from failing the next save.
- Still possible: a connection the network drops silently while the app is
  open, with no network change reported, fails the request sent down it.
- The server's timing line cannot show the gain, because it starts after the
  handshake. On a phone, DevTools' Network tab shows two saves a minute apart
  on the same local port.

**Alternatives rejected.**
- **400 s, Cloudflare's own limit**: both ends would close an idle connection
  at the same moment, and a request sent then fails instead of being slow.
- **An env var or a `--dart-define`**: the value follows Cloudflare's limit,
  which is the same for every build.
- **`HttpClient.close()` to retire the pool**: even with `force: false` it
  cancels a request still opening its connection, so a save tapped just before
  leaving the app would fail. `api_connection_pool_test.dart` fails if retiring
  closes the client.
- **Retrying a request that fails on a reused connection, as OkHttp does**: a
  POST cannot safely be sent twice, and Dio does not say whether a connection
  was reused.
- **The same timeout for the geocoding, People API and link-preview clients**:
  their servers' idle limits are unknown, and a client that keeps a connection
  longer than its server can lose a request to the server's close.

---

### 2026-10-27 — Arrange mode replaces the per-stop reorder and move buttons

**Context.** Edit mode carried three ways to change a trip's structure: a
`⇄ reorder` pill on a track with alternatives (the order of the alternatives),
a `⇅ move` pill on every stop (which track it belongs to, or a new track at any
gap), and an icon-only **Reorder tracks** button in the stop list's header (the
order of whole tracks). "Reorder" and "move" read as the same word, `⇅` looked
like the trip-order button, and on a track with one stop Move's new-track rows
did exactly what Reorder tracks did — yet Move was the only way to make a lone
stop another track's alternative, so it could not simply go. The owner, who
built them, kept confusing them. Each of the three was its own sheet and its own
save.

**Decision.** One mechanism. The header's button (four arrows, **Arrange
stops**) opens arrange mode in place on the trip page: the stop cards give way
to compact rows, one per track, with a chip per stop; everything else on the
page is dimmed and ignores touch; and the button's place is taken by ✕ and
**Save**. A stop moves by dragging its handle (or holding the chip), or by a tap
on it and a tap on its destination: a gap between tracks gives it a track of its
own (a stop alone in its track moves the track instead, so no track is created
for nothing), a track takes it as its last alternative, and another stop takes
it in front of itself — which inside its own track is the reorder of
alternatives. A track's number drags the whole track. Nothing is sent until
Save, and Save is one request: `POST /itineraries/{id}/reorder` gained
`layout`, the whole trip as it should stand — tracks in order, each with its
stops in order, a null `track_id` for a track to create — validated against the
current stops before anything is written and applied in one transaction, with
the transit segments the layout breaks in the same request's
`segments_to_delete`. Those segments are computed on every move
(`computeOrphansForLayout`), marked under their track and summed up above the
rows while the user arranges, and confirmed on Save. The per-stop pills, the
three sheets and `moveStop`/`applyReorder` are gone; `ItineraryDetailNotifier`
saves an arrangement through `applyArrangement`, which adopts the answered trip
like every other save.

**Consequences.**
- Every structural change of a trip happens in one place, under one Save, and
  lands all at once or not at all. A user can try an order and back out with ✕
  (asked first when something would be lost).
- `layout` is exclusive with `stop_orders` and `track_order`, which stay for
  installed builds. Deploy the backend first: an older one ignores `layout`
  and would apply only `segments_to_delete`.
- `_apply_layout` writes only what moved — stop ranks of tracks whose list
  changed (moved stops parked on `'!'+id` first, as `_two_phase_renumber`
  does), track ranks only when the sequence changed — and deletes emptied
  tracks before renumbering, since a kept track's new key can be one a leaving
  track still holds. It expires each leaving track's `stops` collection before
  deleting it: `Track.stops` cascades delete-orphan, and a collection loaded
  before the moves would delete the moved stops with it
  (`test_a_loaded_track_does_not_take_its_moved_stop_with_it`).
- The layout's four new 422s carry no error code, like the endpoint's six old
  ones; they mean a client bug, because a matching `If-Match` means the server
  holds exactly the trip the client arranged.
- There is still no server-side cap on alternatives per track; arrange mode
  refuses a drop on a full track (`Track.maxParallelStops`, 4) client-side.
- While arranging, the lock banner sits above the rows rather than atop the
  page: a lost claim is why Save went grey, and taking it back keeps the
  arrangement.

**Alternatives rejected.**
- **Keeping the buttons and renaming them** ("order" ⇄ for alternatives, "join"
  or "split" for moving, purpose-specific icons): smaller, but still three
  mechanisms that each save on their own, and the overlap with the track-order
  button only shrinks.
- **An arrange sheet** over the trip page: a second copy of the trip in a modal,
  and the sheet's height capped how much of a long trip fits.
- **Saving an arrangement as a sequence of stop PATCHes and a reorder**: not
  atomic — a failure halfway leaves a half-arranged trip — and every request
  moves the ETag the next one must carry.
- **Dragging alternatives inside the full-size cards**: a track shows one
  alternative at a time (the others are a swipe away), and a stop that cannot be
  seen cannot be dragged.

### 2026-10-27 — In arrange mode, a tap on another stop picks it instead

**Context.** The arrange-mode entry above made a tap on another stop a
destination: with a stop picked, tapping a second one put the picked stop in
front of it, as dropping it there does. People read the second tap the other
way — as a change of mind about which stop to move. Where the picked stop
already stood right in front of the one tapped (Museum before Market), the move
changed nothing and only cleared the pick, so the tap seemed to do nothing but
unselect; anywhere else it silently moved a stop the user had stopped thinking
about.

**Decision.** A tap picks; it never places a stop onto another. With a stop
picked, a tap on another stop picks that one instead, as a tap on a track's
number already did, and a tap on the picked stop puts it down. A tap places on
two kinds of target only: a gap between tracks (**New track here**) and a
track — its free space or its **Add as alternative** tag — which takes the stop
as its last alternative. A drag keeps all three targets: dropped on a stop, a
stop goes in front of it. This supersedes the 2026-10-27 arrange-mode entry's
"another stop takes it in front of itself" for taps.

**Consequences.**
- By tap, a stop can no longer be put in front of a particular alternative;
  inside its own track, a tap on the track's free space sends it last. Precise
  ordering of alternatives is a drag.
- A stop and a track's number, the two things a tap picks, now behave alike: a
  tap on one picks it, on the picked one puts it down, on any other switches.
- Regression test: `test/widgets/arrange_mode_test.dart`, "with a stop picked,
  a tap on another stop picks that one instead and moves nothing".

**Alternatives rejected.**
- **Switching only when the tapped stop's track could not take the picked
  one**, as a full track already did: one gesture meaning two things depending
  on a count the user is not looking at.
- **Tap targets between the chips while a stop is picked**, to keep putting a
  stop in front of a particular alternative by tap: more targets on every row
  of a compact view, for a precision the drag already gives.

### 2026-10-28 — One radius scale for the app and the web

**Context.** In the trip page's edit mode, Best time to visit and Description
had 4 px corners among boxes of 16 and 18. Both rows had copied
`MarkdownNotesEditor`'s bordered look; the editor later moved to 14, the field
radius, and the copies stayed at 4. No radius in the app had a name: 247
corners were typed as 18 different numbers in 70 files, the documented scale
(card 18 · input 14 · icon pill 9) was enforced by nothing, and one job wore
several numbers — banners at 12, 14 and 16, filled buttons at 16 beside
outlined ones at 14, sheet tops at 20, 24 and 28. The web pages carried a second
copy of the problem: 76 `border-radius` declarations and two `--radius`
variables that disagreed (14px in `_base.html`, 12px in admin).

**Decision.** One named scale, one token per job: `NtripiRadius` in
`social_flutter/lib/core/ui/app_radii.dart` — card 18, field 14, button 14,
tile 12, icon 10, toggle 12, inset 8, pill 999, modal 28, checkbox 4. Every
corner in the app takes the token of its job, and values that did the same job
were merged into one. Sheets, dialogs, the date picker, popup menus and
`SegmentedButton` take their corners from the theme, never from a `shape:` per
call. The web pages mirror the scale in `social_api/app/templates/_radius_tokens.html`,
which all four layouts include, and every declaration uses `var(--radius-*)`.
The trip page's two info-box pairs share one frame each — `_EditableInfoBox` at
`card` for edit mode, `_InfoBox` at `tile` for read mode — so the next change to
one box is a change to both.

**Consequences.**
- What moved: the edit-mode Best time to visit and Description 4 → 18 (read
  mode stays at 12); every button and the FAB to 14 (the theme's filled,
  elevated and FAB were 16); every sheet top and dialog to 28 (`ConfirmDialog`
  was 26, nine sheets 20 or 24); banners and small tiles 14 → 12; icon badges
  12/9/8 → 10, `EditorialRow`'s icon pill included; the trip page's map
  16 → 18; the List/Map toggle's track 10 → 12; the three `SegmentedButton`s
  from pill to 12; popup menus 4 → 12. On the web: buttons from pill to 14, the
  email button too; the homepage's CTA band 28 → 18; the waitlist and report
  dialogs to 28; admin cards 12 → 18, its inputs and buttons 8 → 14.
- `test/radius_scale_guard_test.dart` fails on a typed radius, a per-call sheet
  or dialog `shape:`, and an `OutlineInputBorder` without a radius.
  `social_api/test/test_radius_scale.py` is the first test that reads across
  the two codebases: it parses `app_radii.dart` and fails when the CSS partial
  disagrees with it, when a template types a `border-radius`, and when the
  email button — a literal, since email clients drop CSS variables — is not
  `button`.
- Exempt as artwork drawn to scale: `loaders.dart` (by name), the homepage's
  phone mockup and help articles' inline code (by selector). Circles stay
  `50%` / `CircleBorder`.
- The copies of shared chrome found on the way now draw their corners from the
  scale but are not yet replaced by the shared widgets — see
  [backlog](backlog.md#planned--replace-the-remaining-copies-of-shared-chrome).

**Alternatives rejected.**
- **One radius for every box**: a box nested in another needs a smaller one or
  its corners look pinched — the 12 transit rows inside the 18 stop list — and
  pills and drag handles cannot share a box's radius.
- **One token per number in use**: it names the drift instead of ending it.
- **Radii on `NtripiColors` (`context.nt`)**: radii do not change between light
  and dark, and a theme extension needs a `BuildContext` at every corner and
  turns `const` decorations non-const.
- **Top-level `kRadius…` constants**: a scale is picked from; a class lists the
  whole of it in one autocomplete.
- **Each codebase pinning its own copy of the table**: a change made on one
  side only fails nothing.
- **Pill buttons on the web**: the share pages' buttons and store badges
  already matched the app's 14, and one look across the app and the web won.

### 2026-10-29 — A sheet's buttons stay on screen; the bug reporter asks for the message first

**Context.** Shaking the phone opened the bug reporter with **Send report** out
of sight, and people could not tell how to send. The button was the last item
of the sheet's scrolling list, and the `feedback` package opens that sheet at
`feedbackSheetHeight` (0.45 of the screen) — about 380 px on a phone, against a
form of about 520 — so Send started below the fold on every phone. The
package's own `StringFeedback` pins its button below the list; our custom sheet
had moved it inside. The audit found the same mechanism in every
`KeyboardSafeSheetBody` sheet — report content, rate a trip, transport leg,
appeal: the button row was the body's last child, so it sat under the keyboard
while a field was in use, and below the fold once the body outgrew the 70 %
cap (a short phone, or the rate sheet once its dimensions show).

**Decision.** A sheet's buttons never scroll with its content. `SheetActionBar`
(`shared/widgets/editorial_widgets.dart`) is the one pinned bar: a top hairline,
the sheet's error above the buttons (`error:`), and the bottom safe area — the
home indicator replaces its bottom gap rather than adding to it.
`KeyboardSafeSheetBody(actions:)` pins it below the scroll view, inside the cap
and above the keyboard; the bug reporter pins it under its own list. The bug
reporter now asks for the message first and offers the optional category after
it: Send stays disabled until something is typed, and a pinned but greyed-out
Send over a list of categories would only have moved the confusion.

**Consequences.**
- The four modal sheets keep their buttons, wording and behaviour; only where
  the row sits changed. Report content, rate and the bug reporter show their
  error in the bar; the appeal keeps its error on the field, and now builds its
  own `KeyboardSafeSheetBody` so its state reaches the pinned button.
- The cap now bounds body and bar together, so no sheet grew taller.
- `test/keyboard_avoidance_guard_test.dart` fails on a `KeyboardSafeSheetBody`
  call without `actions:` (an allowlist takes a sheet with no buttons, with its
  reason). `keyboard_avoidance_test.dart` holds the primitive: the bar above a
  keyboard on a short phone with the focused field above it, and on screen at
  rest under a body taller than the cap. The bug reporter's tests open the real
  `BetterFeedback` on a phone-size view; the report-content and appeal tests
  type with the keyboard up. Each of these failed on the old layout.

**Alternatives rejected.**
- **A Send in the reporter's drawing bar** (✕ / Navigate / Draw / colours): the
  bar is the package's, with no hook for a button, so it meant vendoring about
  2,500 lines and re-applying the patch on every upgrade — for a button that
  would sit disabled until the field in the sheet below was filled.
- **A second, compact Send beside the sheet's title**: two buttons for one
  action, once the bottom row can no longer leave the screen.
- **A taller `feedbackSheetHeight`**: a number tuned to today's form and phone;
  it shrinks the screenshot being drawn on, and the keyboard still covers the
  end of the form.
- **Send always enabled, explaining an empty message on tap**: with the field
  first, the disabled Send explains itself, and the contract the sheet's tests
  pin (disabled until typed) stands.

### 2026-10-29 — The trip's route in Google Maps asks where it starts

**Context.** The directions arrow above a trip's stops opened the trip in
Google Maps with no `origin`, so every route started at the device location.
That is right on the road, where Google then offers Start, turn-by-turn. From
home it put the drive to the first stop in front of the trip, and there was no
way to see the trip on its own.

**Decision.** A bottom sheet asks every time: **From my location** sends no
`origin`, as before; **From the first stop** sends the trip's first point as
the `origin`. The sheet only returns the choice (`RouteStart`); the trip screen
opens the route, and `MapsLauncherService.routeUri` builds both links.

**Consequences.**
- One more tap before Google Maps opens.
- From the first stop a link carries 11 stops instead of 10 — Google's nine
  waypoints exclude the origin and the destination — and the truncation notice
  names the cap of the start chosen (`MapsLauncherService.maxRouteStops`).
- From the first stop, Google shows a route preview rather than Start; that is
  what "just the trip" asks for.
- Regression tests: `test/services/maps_launcher_service_test.dart`,
  `test/widgets/itinerary_route_start_test.dart`.

**Alternatives rejected.**
- **Remembering the last choice**: the right start depends on the moment —
  planning at home or on the road — and a remembered one needs a second
  control to change it.
- **A popup menu on the arrow**: lighter, but with no room to say what each
  start shows.
- **Always from the first stop**: it would take turn-by-turn away from the
  person standing at the start of the trip.

### 2026-10-31 — A stop's place: OpenStreetMap first, Google Places as the fallback, only a place ID kept

**Context.** OpenStreetMap's gazetteer misses many places, so people pasted
Google Maps links: they left Ntripi, found the place in Google Maps, copied the
link and came back. Google Places Autocomplete would find the place in the
form, but it is billed (10,000 requests a month free, then about $2.83 per
1,000), and Google's terms let an app store a place ID and nothing else from
Places — no name, address or coordinates beyond 30 days — and never show Places
content on a non-Google map.

**Decision.** The second segment of the stop form's location becomes "Google
Maps": one search box that asks OpenStreetMap first and Google after — a
**Search on Google Maps** row under OSM's results, and a switch of its own when
a submitted OSM search is empty — plus the paste-a-link field. Once on Google,
suggestions follow the typing (500 ms, 3+ characters). Google is reached only
through our server (`POST /places/google/autocomplete`): the key stays there,
each user has 60 requests an hour, and the answer is neither logged nor cached.
No Place Details call is ever made: a suggestion already carries its place ID,
and a session ended by a paid Details call still bills every request plus the
call, while one ended by the free IDs-only call is billed like no session. A
pick stores `google_place_id` and the text the user typed; the user types the
stop's name. Past 10,000 requests a month the app pays, watched by a Google
Cloud budget alert — the user chose that over a hard stop, and declined an
operator email.

**Consequences.**
- A Google place has no coordinates, so it never appears on an OSM map; it
  appears on Google's embeds (see the next two entries).
- The search text is stored user text: moderated with the stop, and visible to
  readers' devices as the fallback query of Open in Google Maps.
- `place_source` records where each location came from, and the stop page
  credits it — so a reader, or Google, can tell OSM data from Google's.
- Regression tests: `test_places_proxy.py`, `TestPlaceSource`,
  `stop_form_google_segment_test.dart`, `google_places_domain_test.dart`.

**Alternatives rejected.**
- **One search box above the two segments**: Google would no longer be a
  segment of its own, which the user did not want.
- **The app calling Google directly**: the key in every binary, rotated only by
  a release, and no per-user cap.
- **A monthly hard stop at the free tier, or an operator email when billing
  starts**: declined by the user.
- **Re-finding a lost place automatically** (Text Search IDs-only is free): it
  takes the first match, and a closed "Chez Marcel" matches another one
  elsewhere with nobody told. See the refresh entry below.

### 2026-10-31 — The stop form never fetches a pasted link; only a place ID is ever read from one

**Context.** Pasting a link made the phone fetch Google's page (desktop-Chrome
User-Agent, five redirects) to unfurl a name and coordinates, and the form
saved both: the coordinates as the stop's `lat`/`lng`, the name into an empty
name field. That is scraping, and the coordinates are Google's content.

**Decision.** The form never fetches a link and shows no preview; the user
types the name. Nothing is read out of a link but a `ChIJ…` place ID, which the
server takes from the link's own text into `google_place_id`
(`services/stop_location.extract_place_id`). `services/stop_location.normalize`
drops coordinates sent beside a link from every client — installed builds still
send them — and `ck_stops_link_no_coords` holds the table to it. A one-time
data step cleared the coordinates of every existing link stop (short links
carry no place ID, so nothing was backfilled). The stop page keeps its unfurled
preview: the user chose to keep it there.

**Consequences.**
- A short link (`maps.app.goo.gl`) names no place, so it cannot appear on the
  trip's route map; the form says so when one is pasted and suggests searching.
- Old link stops lost their profile-map points and their place on the trip map
  — the coordinates cannot be restored by the downgrade.
- `test/stop_form_link_fetch_guard_test.dart` fails if the form reaches the
  fetcher.

**Alternatives rejected.**
- **Removing the stop page's fetch too**: offered; the user kept it.
- **Keeping coordinates parsed from the link's text** (no fetch involved):
  they are still Google's content, stored and drawn on OSM maps.
- **Resolving short links on the server** at save time: still fetching.

### 2026-10-31 — Every Google map is one page on our server

**Context.** The Maps Embed key was a build constant typed into the Dockerfile
and six scripts — committed and rotatable only by a release (backlog). Phones
built the embed from an HTML string with no web address behind it, so Google
saw no referrer, and a referrer-restricted key could not have worked there.

**Decision.** `GET /embed/place|point|search|directions` render a tiny page that
frames Google's free Maps Embed API with the backend's `GOOGLE_MAPS_EMBED_API_KEY`.
Phones load the page in a WebView, the web app frames it, and `GoogleEmbed` is
the app's only builder of those addresses. Every parameter is validated and the
query never echoed; the language parameter is `language`, because `?lang=`
writes the site cookie. `/embed/*` is the one path family our own pages may
frame (`frame-ancestors` from `EMBED_FRAME_ANCESTORS`), and the key left every
build file.

**Consequences.**
- One small extra request before each map, cached a day by URL.
- The key can be rotated with a Railway variable; the old one stays alive until
  old builds age out (backlog).
- `/places/config` tells the app whether maps are on; unset key → no map.

**Alternatives rejected.**
- **The web app framing Google directly**: the key would have stayed in the web
  build.
- **`X-Frame-Options: SAMEORIGIN` alone**: it cannot admit a local web build on
  another port; browsers obey `frame-ancestors` over it anyway.

### 2026-10-31 — The trip page's map becomes Google's route

**Context.** The Map view was an OSM `flutter_map`: a marker per stop with
coordinates and one straight line through every stop, alternatives included. A
Google place can never be on it. Ntripi has no days, so "a day's route" is the
trip's route.

**Decision.** The Map view shows the Maps Embed API's directions through one
point per track — the alternative on screen, as the route link — up to 22
points, travel mode left to Google; a stop nothing locates is left out and
counted. The route link carries place IDs. This supersedes, for the trip page,
the frontend rule "OSM via `flutter_map` only": maps Ntripi draws itself stay
OSM, and a Google map appears only through `/embed/*` (never the SDK).

**Consequences.**
- Alternatives off screen have no marker; swiping one redraws the route.
- With no embed key the List/Map toggle is hidden.

**Alternatives rejected.**
- **Keeping the OSM map and putting the route embed in the route sheet**:
  Google places would never appear on the trip's map.

### 2026-10-31 — Place search on submit; the trip's stops steer both searches

**Context.** The OSM search ran as the user typed (400 ms pause, no minimum
length), which Nominatim's usage policy forbids — and Nominatim does not match
half-typed words, so "OSM empty → ask Google" would have billed a request for
almost every keystroke.

**Decision.** Every OSM search box — both form segments and the map picker —
searches when submitted. Both searches are biased toward the trip: the
alternative in the same track, else the nearest earlier track's stop, else the
first stop with coordinates (`domain/search_bias.dart`). Only a trip with no
coordinates falls back to the device's position, rounded to 0.1°; the server
rounds Google's bias again. The Privacy Policy discloses it.

**Consequences.**
- No suggestions while typing on the OSM side.
- Nominatim's one request per second is still for the whole app (backlog: a
  geocoder for real traffic).

**Alternatives rejected.**
- **Photon (komoot) for search-as-you-type**: a new third party on a free
  public server with no guarantees.
- **No bias on a trip's first search**: the user chose the device's area,
  disclosed.

### 2026-10-31 — Google place IDs refreshed yearly; a lost one goes to an editor

**Context.** Google recommends refreshing place IDs older than 12 months; the
IDs-only Place Details call is free. An ID can come back `NOT_FOUND` when the
place closed, moved or merged.

**Decision.** The sweep confirms IDs checked more than a year ago, 100 per run,
after its own commit and with writes conditional on the ID it read; it never
moves `itineraries.updated_at`. A changed ID is stored. A dead one is marked
(`google_place_missing_at`): readers search its stored text in Google Maps, and
an editor sees "Google can't find this place anymore" with the search
pre-filled. It is never re-found automatically.

**Consequences.**
- An outage or a quota answer stops the batch; the next run continues.

**Alternatives rejected.**
- **Re-finding with the free Text Search**: the first match can be another
  place of the same name.

### 2026-10-31 — Terms 3.2 and Privacy 2.5 name Google Maps Platform

**Context.** Google's Places policies require an app's terms and privacy
policy to incorporate Google's. Ntripi's Terms credited only OpenStreetMap,
and the Privacy Policy named neither the Embed API (already loaded from Google)
nor any place search — and said "we do not store your raw search queries".

**Decision.** ToS §12 names the Google Maps/Google Earth Additional Terms of
Service and the Google Privacy Policy by URL, and its service list gains maps
and place search — and push notifications and translation, which were missing
and had been waiting for the next version bump. Privacy §2, §4, §5, §9 and §10
say what Google and Nominatim receive, the rounded device position, the search
text kept with a Google place, Google's cookies in its frames and how long the
ID and the words are kept — in all six languages. `TOS_VERSION` 3.2 sends every
user through the re-acceptance gate once.

**Consequences.**
- Every installed build already has the gate, so the bump works without a
  release.

**Alternatives rejected.**
- **Adding the clause without a version bump**: nobody interrupted, but no
  record of which users accepted it.

### 2026-10-31 — A pick folds the place search list away instead of deleting it

**Context.** A Google pick left Google's list on screen under an emptied field.
The form emptied the search box's field from outside, a change the box never
hears, so the box stayed on Google and kept drawing the answer — and the next
search typed went to Google, billed, instead of OpenStreetMap first. An OSM
pick deleted its results, so choosing again meant searching again, and OSM
results left without a pick lived in a keep-alive provider: the next stop form
opened on them.

**Decision.** `PlaceSearchBox` owns what a pick does, for both of its lists:
the list folds away, the field keeps the words, the answer stays in memory, and
the list comes back when the user is in the field again — a tap, or focus,
since a screen reader's activation and Tab focus the field without calling
`onTap`. The map picker's list already collapsed on a pick; it now comes back
on focus too. The form no longer touches the box on a pick; only the map
picker's pin, which did not come from the list, empties it. The form's OSM
results become `autoDispose` (`placeSearchProvider`), like Google's.

**Consequences.**
- Choosing another place from the same search sends no request — to Google
  (billed) or to Nominatim (one a second for the whole app).
- Both answers go with the form, Google's with the Google Maps segment too.
  Google's lives only in that provider, as the list on screen does, and is
  never written to the HTTP cache (a POST answered `no-store`), a log or
  storage.
- Regression tests: `place_search_box_test.dart` ("after a pick"),
  `map_picker_search_test.dart`, `stop_form_google_segment_test.dart`.

**Alternatives rejected.**
- **Deleting the answer on a pick** (what OSM picks did): a second choice cost
  a new search, billed on Google.
- **Showing the list only while the field has focus**: the keyboard's Search
  key takes the focus away, so a submitted search would hide its own answer.

### 2026-10-31 — Feed and Profile at the ends of the bar; the Profile tab shows your photo

**Context.** The bottom bar ran Search, Profile, Itineraries, Saved, Feed — the
order the 2026-05-19 `StatefulShellRoute` entry records. The owner asked for
Feed and Profile at the two ends, and for the Profile tab to show the user's
photo, with the person icon as the fallback.

**Decision.**
- The bar is Feed, Search, Itineraries, Saved, Profile. The shell's branches
  are reordered with it, so a branch's index is still its tab's position and
  `currentIndex` / `goBranch` need no mapping. Supersedes the order in the
  2026-05-19 entry; nothing else in it changes.
- The Profile tab draws the photo with `ProfileTabIcon`, inside the icon's own
  24 px box: the bar sizes a tab by its icon (`Align(heightFactor: 1.0)`), and
  a bigger box puts the Profile label lower than the others. The photo is 20 px,
  the visual weight of the other glyphs, and the 2 px margin is where the open
  tab's ring goes — a photo cannot turn green like an icon, so the ring takes
  the bar's selected color (the owner's choice).
- The fallback is exactly today's icon — outlined, filled when open — with no
  photo, while it loads, when it fails, and signed out.
- The shell reads `avatarUrl` under `TosGate`'s gate, which already loads the
  profile app-wide, so the photo costs no request.
- The image comes from `cachedImageProvider`, a provider for the same reason as
  `imageCacheEvictionProvider`: the real cache cannot run under test. The
  stored-URL rule (relative `/uploads/…` on filesystem storage) became
  `absoluteImageUrl`, replacing seven inline copies; `UserAvatar`, which used
  the raw URL, goes through it too.

**Consequences.**
- The app still opens on the Profile tab: home is `/profile/me` by path
  (`pushOverHome`, splash, `popOr` fallbacks), never by index, so it is now the
  rightmost tab (leftmost in Arabic).
- A new photo (cache-busted with `?v=`) or a removed one shows on the tab at
  once, through the state the profile adopts; `myProfileProvider` is reset on
  sign-in and sign-out, so the next account never sees this photo.
- Help centre: `getting-started` and `app-map` list the new order and the photo
  in all six languages, the `bottom-nav` diagram draws the order, and 0.4.0's
  release notes say so. The Arabic list reads right to left, as the bar does.
- Tests: `profile_tab_icon_test.dart` (fallbacks, box, ring, label alignment in
  a real bar) and `app_shell_tabs_test.dart` (branch order, label order, the
  photo reaching the tab, no profile read signed out).

**Alternatives rejected.**
- **Reordering only the bar's items over the old branches**: two orders to keep
  in step, with an index map in `onTap` and `currentIndex` that a later tab
  change could miss.
- **`UserAvatar` as the tab icon**: its failed load draws an empty circle, not
  the bar's icon, and it ignores the bar's colors.
- **A bigger photo, or a ring outside the icon's box**: either moves the Profile
  label below the others.
- **Showing the open tab by the label alone, or fading the photo when another
  tab is open** — offered; the owner chose the ring.

### 2026-11-03 — An account can be deleted without the app; one function erases it

**Context.** Google Play's Data safety form needs a web URL where someone who
no longer has the app can get their account deleted. The only erasure was
`DELETE /users/me`, written inline in the router after re-authentication. A
suspended account could not reach even that (every request from it answers
403), and no admin route erased anything: Privacy §11 told people to write to
privacy@, and an operator had nothing but SQL to act on it. While writing what
such a page must say is kept, two promises in the documents turned out false:
ratings kept "score only" (a review's text and its translations survive), and
moderation records "deleted after 90 days" (only the scan records are; the
moderation log, with an operator's copy of what it concerned, and reports are
never purged).

**Decision.**
- **Self-service on the web, at `/delete-account`** — the owner's choice over
  an operator action. An address goes in; a single-use link (`email_tokens`,
  purpose `account_delete`, one hour) comes out; the page it opens says what
  will go, and only its button erases. **The request route takes no database
  session**: the lookup, the token and the email run in a background task after
  the response, so the page and its timing are the same for every address. The
  confirm GET reads the token with `peek` and never spends or erases it — mail
  scanners open links.
- **One erase function, `account_service.erase_account`** — steps 2–5 of
  `delete_my_account` moved, not copied — plus a row lock, so two erasures of
  one account never both decrement the counters, and the sign-up block.
  `DELETE /users/me` keeps its re-authentication and answers byte for byte as
  before.
- **Under an open legal escalation** on the account, a trip it owns or a review
  it wrote, **the web route defers** (the owner's choice):
  `users.erasure_requested_at` / `erasure_request_lang`, a per-event email to
  the operator, and a page that says only that the deletion will happen. The
  sweep erases the account once every escalation on it is closed and emails the
  address in its language; `/admin/legal` lists what waits.
- **Suspended accounts may be erased this way** — it is their only route — and
  **their address is then blocked from signing up again** (the owner's choice):
  a keyed hash (HMAC on `SECRET_KEY`, the report IP-hash precedent) in
  `signup_blocks`, kept until an operator lifts it at `/admin/suspended`, with
  no expiry, as a ban has none. Both sign-up paths answer 400
  `email_unavailable`, before any paid moderation call.
- **Reviews keep their text, and the documents change, not the code** (the
  owner's choice): Terms 3.3 and Privacy 2.6, in all six languages, which also
  name the web page (ToS §7, Privacy §10–11, and §11's real in-app path), the
  two email processors §5 never named (Resend, Google Workspace), the
  moderation-record retention as it is, the sign-up block and the deferral.
- **Storage deletes from sync code go through `storage.factory.delete_from_sync`**
  (`asyncio.run`): `anyio.from_thread.run`, which `delete_my_account` used,
  raises on the `asyncio.to_thread` thread the in-process sweep runs on, so
  every deferred erasure would have kept every image.
- The email body builder moved from `auth_service._email_html`, which six
  modules imported privately, to `email_service.branded_email_html`, public and
  translatable (`lang=`, right to left for Arabic); English output is byte for
  byte what it was. It now escapes the link: the deletion link is the first to
  carry a second parameter, and a raw `&lang=` is the entity `&lang;` to some
  mail clients, which turn the URL into `…〈=en`.
- **The deletion forms answer a rate limit with a page**, in the reader's
  language, where every other form post keeps slowapi's JSON: a person can reach
  5 requests an hour, retrying while the email is slow or from a shared address.

**Consequences.**
- Play Console's deletion URL is `https://ntripi.app/delete-account`; the page is
  in the sitemap.
- The Terms bump asks every user to accept once more, only days after 3.2.
- Anyone who types an address at sign-up learns that it "can't be used" — a
  weaker signal than "banned", and registration already says whether an
  address has an account (`email_taken`).
- Rotating `SECRET_KEY` lifts every block; aliases of one mailbox (`+tag`) are
  not recognised.
- The in-app path still erases under an escalation, keeping only the images, and
  an operator still has no erase action for someone who lost the mailbox — both
  in [backlog.md](backlog.md), with the counsel question of how long a deferral
  may last.
- Tests: `test_account_service.py` and `test_account_deletion_web.py` (new);
  `test_legal_documents.py` re-pins the ratings clause and gains three
  per-language checks; `test_radius_scale.py` reads the button radius from
  `email_service.py`.

**Alternatives rejected.**
- **An operator action in `/admin`** (email privacy@ from the account's address,
  the operator verifies and erases): every request manual and days long — the
  web flow is the same proof of the mailbox, automated.
- **Refusing under an escalation and handing it to a person**, or **erasing as
  the app does** (rows gone, images kept) — the owner chose deferral.
- **A plain-address block list** (keeps more than the block needs, and is a
  readable roster of banned people's addresses), and **a fixed-term block**.
- **Clearing the review text on deletion** so that "score only" became true —
  the owner chose to keep the text and amend the documents.
- **A link that erases on GET** (a mail scanner would delete the account), and
  **a request route that looks the address up before answering** (the timing
  difference `/auth/forgot-password` has).

### 2026-11-03 — A blocked address is refused ahead of Google's consent sheet

**Context.** The account-deletion entry above blocks the address of an erased
suspended account, and `POST /auth/google` checked that block behind its ToS gate.
The app's first Google post never carries `tos_accepted`, so a blocked person was
answered `tos_required` first. The app then asked Google for the birthday scope
and showed the consent sheet, and only the second post said the address could not
be used. Nothing failed, so the suite did not notice; writing the app's tests for
that path did.

**Decision.** On the new-account branch the block is the first check, ahead of
`tos_required`. The password form keeps its order (ToS, age, block), because it
sends the acceptance and the date with its first post and nobody is walked through
anything.

**Consequences.**
- A blocked person sees the refusal at once, with no sheet, no birthday prompt and
  no second post. The People API is never called for them.
- Every brand-new Google post costs one primary-key lookup on `signup_blocks`.
  Sign-in and linking never reach it.
- It discloses nothing new: the post carries an ID token Google signed for that
  address, so the only person who can get this answer is the one who holds it.
- The login screen reaches the plugin through `googleSignInServiceProvider`, which
  is how `test/widgets/signup_blocked_address_test.dart` drives this flow. The
  other callers of `GoogleSignInService.instance` are unchanged.

**Alternatives rejected.**
- **Leaving the check behind the gate**: it asks someone who cannot sign up for a
  date of birth, an agreement and a sensitive Google scope, then refuses them.
- **Having the app ask first**: only the server knows whether a token means sign-in
  or sign-up, the same reason the consent sheet waits for `tos_required`.

### 2026-11-07 — Width decides the layout: one centred column, and the tabs move down the side when they fit

**Context.** On a wide window the bottom bar spent height and looked like a phone
layout stretched out: on a 1440 px laptop its five tabs sat 288 px apart above a
480 px column. The owner asked for the bar to move into the side space whenever
there was room, following the width, because a browser window can be resized at
any moment. The column itself was a platform check, not a width check:
`isDesktopWeb()` capped content at 480 px in a desktop browser only, so an iPad
or an Android tablet, in the app or in a browser, stretched every screen edge to
edge and had no side space at all. Nine screens had no cap even on the desktop.
The portrait lock in `main.dart` no longer held on tablets either: Android 16
ignores it on large screens for apps targeting SDK 36, and iPad ignores it while
the app can multitask (`UIRequiresFullScreen` is not set).

**Decision** (the owner's choices, one by one).
- **Width alone decides, on every device**, live while a window is resized; no
  setting. `core/ui/app_layout.dart` holds `kContentMaxWidth`, `kSideBarWidth`
  and `sideBarFits`, re-exported by `app_theme.dart` like the radius scale.
- **One centred column of 600 px on every device**, replacing the 480 px
  desktop-only cap. "As much space as it needs" was weighed and rejected: the
  trip card's cover is a fixed 120 px strip, so a laptop without a cap would show
  about a sixth of each photo scaled past its 1200 px, lines would run near 190
  characters instead of about 80, and no side space would be left for the bar.
- **The column holds everything on a wide screen.** Screens take it through
  `ContentColumn`, or through `ContentPage` — the whole Scaffold in the column,
  the sides painted — where an `AppBar` or a floating button sits in the
  Scaffold's slots (thirteen screens use a Material `AppBar`; a body-only column
  left it spanning the window). The nine uncapped screens got it, the New
  itinerary button sits at the column's corner, snackbars on a window wider than
  the column are as wide as its content (`columnSnackBars`), and sheets are
  capped at 600. Full-window screens keep the window, each listed with its
  reason in `test/content_column_guard_test.dart`.
- **The side bar shows only when it fits beside the column**: a window of at
  least 600 + 2 × 80 = 760 px. The gap opposite the bar matches it, so the column
  stays centred on the window — exactly where a trip page, which has no bar,
  puts it — and is never squeezed.
- **Same screens as the bottom bar**: the shell only. Trip, stop, form, ratings
  and other-profile pages stay full-screen with their back arrow.
- **It looks like the bottom bar**: the same five tabs from one list, labels
  under icons, the open tab green with no pill, the photo and its ring, the open
  tab resetting on tap; 80 px wide, a hairline on its inner edge, against the
  window's leading edge (the right in Arabic). It scrolls in a short window.
- **Tablets turn and resize; phones stay portrait.** `OrientationPolicy` locks
  portrait under a shortest side of 600 logical px (Android's sw600dp) and frees
  every orientation from there; `MainActivity.kt` applies the same line before
  the first frame, and the manifest no longer locks anything.
- **Plain sides**: the column has no edge lines.

**Consequences.**
- Desktop browsers get a wider column (600 instead of 480); iPads and Android
  tablets get a column where they had none. Every screen already rendered wider
  than 600 on a tablet, so nothing was laid out for less.
- The iPad mini in portrait (744 pt) and a phone browser turned sideways under
  760 px keep the bottom bar, with the column centred.
- Crossing 760 px never remounts the open tab: the shell's Row keeps its three
  slots in both layouts, and go_router's branch keys would carry the state across
  anyway (a mutation of the slots alone still passed the remount test).
- Beside the side bar nothing reserves the home-indicator inset, so the tabs keep
  it; under a banner the side bar drops the status-bar inset the banner took, as
  the tabs already did.
- The help centre (`getting-started`, `app-map`, the 0.4.0 notes) says so in all
  six languages; the `bottom-nav` diagram still draws the bottom bar, and its
  legend adds the side.
- Tests: `content_column_guard_test.dart` (new guard), `content_column_test.dart`,
  `orientation_policy_test.dart`, side-bar cases in `app_shell_tabs_test.dart`,
  `app_shell_keyboard_test.dart` and `profile_tab_icon_test.dart`.
  `arrange_mode_test.dart` measured "the free end of its track" as 500 px from a
  stop, which a 600 px page no longer reaches; it measures from the view's edge.

**Alternatives rejected.**
- **Deciding by platform** (desktop web, iPad, tablet): a browser window, a
  tablet in Split View and a rotated tablet all change size at any moment.
- **A bar that pushes the column over** (the side bar from 560 px): the column
  would jump 40 px whenever a trip opened or closed.
- **The side bar on reading pages too** (trip, stop, ratings), or **on every
  screen**: those pages have no bar to give back height from, and a bar there
  needs navigation above the router plus guards against leaving a trip in edit
  mode — moved to the backlog.
- **A wide bar with labels beside the icons**, a **New itinerary button in the
  bar**, and **the bar next to the column** instead of at the window's edge.
- **Hairlines down the column's sides**: cards already carry their own.
- **Forcing portrait on tablets** (`UIRequiresFullScreen`, Android's SDK 36
  opt-out): both are going away, and the first takes Split View from iPad users.

### 2026-11-07 — The orientation line is measured on the screen, not the window

**Context.** A Nexus 7 emulator (Android 12L, 1920 × 1200 at 2 — exactly
sw600dp) opened sideways showed the app as a phone, letterboxed in the middle of
the screen. `MainActivity.kt` read `smallestScreenWidthDp` (600) and left it
free, but `OrientationPolicy` read the app's window, and Android 12L's taskbar
takes 120 px off it: 540 dp, a "phone", so it locked portrait. Once locked,
Android letterboxes the app into a phone-sized window, so the policy could never
see a tablet again.

**Decision.** `OrientationPolicy` measures `FlutterView.display` — on Android
the maximum window metrics, the whole screen, refreshed on every configuration
change (a foldable opening) — the same thing `smallestScreenWidthDp` measures.

**Consequences.** The Dart and native halves agree on every device. A tablet in
split screen, under a taskbar or letterboxed is still a tablet. The layout is
unchanged: it still follows the window's width (`sideBarFits`).

**Alternatives rejected.**
- **Leaving the decision to `MainActivity.kt` on Android**: iOS would still need
  the Dart half, and two deciders measuring two different things is how this
  happened.
- **Subtracting the system insets from the window**: a split-screen window would
  still read as a phone.

### 2026-11-07 — Wide windows put side by side what a phone stacks, and two things leave the column

**Context.** With the column and the side bar in place
([the entry above](#2026-11-07--width-decides-the-layout-one-centred-column-and-the-tabs-move-down-the-side-when-they-fit)),
the owner looked at a wide window and asked for five changes, adding that they
"may not respect the fixed width": the side bar's tabs spread over its whole
height; New itinerary at the far right, off the list, unless there is no room;
the Itineraries title and All / Mine / Shared in one row, unless there is no
room; the profile's name and its Followers / Following counts in one row,
unless there is no room; and Passport, Lives in and Speaks not held to the
column — "a row from the side bar to the end of the screen". Reaching the
screen's real edge meant giving the tabs the 80 px strip that mirrored the side
bar; asked, the owner chose that, with every sheet opening over the whole app so
it stays centred.

**Decision.**
- **The side bar is drawn by hand** (`core/router/side_tab_bar.dart`): each tab
  an equal share of its height, as each is an equal share of the bottom bar's
  width, scrolling when the window is too short; announced the rail's way.
- **"Unless there is no room" is one widget**, `SideBySideWhenFits`
  (`shared/widgets/side_by_side_when_fits.dart`), deciding from the children's
  own intrinsic widths at every layout. Stacked, it is the phone layout
  unchanged.
- **The tabs reach the window's far edge.** The shell passes the bar's width
  down as `SideBarInset`; `ContentColumn` leaves as much free at its end, so the
  column is still centred on the window. `SliverContentColumn` holds one sliver
  to the column, for a scroll view that spans the screen; `ColumnFabLocation`
  puts a floating button in the far corner when the room beside the column
  holds it, at the column's corner otherwise.
- **Every sheet opens on the root navigator** (`useRootNavigator: true`, held by
  the guard test).
- **The profile scrolls across the whole screen**, the column applied to each
  section, so its Passport / Lives in / Speaks row can run from the side bar to
  the far edge.
- **The tabs are their own semantics container.** Every page in a tab sits on a
  route barrier that drops, for screen readers, what was painted before it in
  the same container; since `dc9858f` that had been the whole side bar.

**Consequences.**
- On a phone nothing moves but the four sheets opened from a tab (Settings, the
  language picker, Report, Appeal): they now cover the bottom bar, as a trip
  page's sheets always did, and the bar can no longer be tapped under them.
- On the web the profile's scrollbar sits at the window's edge, and its
  pull-to-refresh spinner centres on the tab area — 40 px right of the column's
  centre beside the side bar.
- New itinerary, at the far corner, can be 400 px from the list on a very wide
  window: the owner's call.
- A full-window page pushed inside a tab (the photo viewer, the visited-places
  map) now reaches the window's far edge instead of stopping 80 px short.

**Alternatives rejected.**
- **`NavigationRail` with padding computed to spread its tabs**: the padding
  depends on each tab's height under the text scale, which only layout knows.
- **Width breakpoints, or measuring strings with `TextPainter`**: a breakpoint
  is wrong in German and at a large text size; a re-measured string misses the
  inherited style, the scaler and bold text — the mistake `ExpandableText`
  already cost once.
- **Keeping the 80 px strip** and stopping the button and the row short of the
  edge: the owner asked for the edge.
- **Leaving sheets on the tabs' own navigators**: beside the side bar they sat
  40 px off the column's centre, with the bar tappable under them.

### 2026-11-07 — The counts beside the name read inline and spread evenly; the travel identity row is centred; New itinerary takes the corner whenever it clears the list

**Context.** On a tablet the owner looked at
[the wide-window round](#2026-11-07--wide-windows-put-side-by-side-what-a-phone-stacks-and-two-things-leave-the-column)
and asked for three changes:
- the Passport / Lives in / Speaks row should be centred;
- beside the name, each count and its label should sit on one line (pointing
  at Instagram's "124,464 posts   7M followers   5 following"), spread so the
  spaces between them are even, with the least room between a count and its
  label;
- New itinerary still sat on the list on the 960 px tablet.

That last one was the button rule: it asked for a 16 px margin on both sides of
the button, and the 180 px beside the list held the 155 px button plus one.

**Decision.**
- **New itinerary.** `ColumnFabLocation` puts the button in the far corner
  whenever it clears the column. The list keeps its cards 16 px inside the
  column, so the second margin bought nothing.
- **The counts.** `SideBySideWhenFits` gains two options:
  - `expandEnd`: the end piece takes all the room left in the row, so its two
    flexible gaps of at least 24 px space the name, Followers and Following
    evenly;
  - `stackedEnd`: the phone keeps each count above its label, a form the shared
    row does not use.

  Both forms stay built. Only the one shown is painted, hit-tested and read out.
- **Counts and @handle level.** Both stand `_identityFoot` (6 px) above the
  row's foot. Baseline alignment was not used: the avatar's lock badge and its
  placeholder icon carry baselines of their own, so the counts would have lined
  up with the avatar, not the name.
- **The travel identity row.** It is centred on the window once it is wider
  than the column, with its band mirroring the side bar's width so the centre
  matches the column's. In the column, on a phone, it keeps its start
  alignment.

**Consequences.**
- On a phone nothing changes.
- On a wide window the profile header reads as one line: name, counts.
- The button reaches the corner from a window about 50 px narrower than before.

**Alternatives rejected.**
- **Inline counts on phones too**: not asked for, and the phone's row of
  numbers above labels is how the profile has always looked.
- **Aligning the counts on the name's baseline**: see the avatar's baselines
  above.
- **Centring the identity row on its own band rather than the window**: beside
  the side bar it would sit 40 px right of the cover and the name above it.

### 2026-11-07 — The NSFW pre-check decides once for every platform, within 5 s; the web loads its model as a graph model; a picture the crop editor cannot decode is reported

**Context.** The owner reported that on the web a picture that isn't allowed
"just keeps loading", while Android says at once that it isn't allowed. The
release web build, run in a headless browser against the backend with its image
scanner stubbed, showed:
- the web pre-check had never run. `nsfw_glue.js` loaded the vendored *graph*
  model without `{ type: 'graph' }`, NSFWJS read it as a layers model, and the
  load threw inside a catch. Every picture went on to the crop editor, and only
  the backend refused it, at save — which the web does report;
- a picture the browser cannot decode (a HEIC photo) left the crop editor's
  loader spinning forever, Done disabled, its error unhandled. The web picker
  hands over the file as it is; the phones' re-encodes it;
- each platform decided for itself: the phones also refused `sexy > 0.999`
  (`9d57ebf`), the web never read sexy;
- the web loaded TensorFlow.js twice — `nsfwjs.min.js` already bundles it.

**Decision.**
- `nsfw_glue.js` loads the model with `{ type: 'graph' }`, and only
  `nsfwjs.min.js`; `tf.min.js` is deleted.
- The platform files return the porn, hentai and sexy scores, and
  `nsfw_precheck.dart` decides once for both: porn or hentai above 0.6, or sexy
  above 0.999 — the phones' rule.
- `kNsfwPrecheckBudget` (5 s): a model that cannot answer in time lets the pick
  through to the backend scan.
- `_CropScreen` reports a failed decode, `openImageCropOverlay` closes and
  throws, and both pickers say "Could not load image. Please try another." —
  the profile photo's used to swallow every failure.
- `test/core/moderation/nsfw_web_assets_test.dart` holds the glue to
  `model.json`'s format and to the vendored files.

**Consequences.**
- On the web a picture the model flags is refused at the pick, as on a phone.
  Checked on the release build: explicit-level scores injected at the JS
  boundary gave the message under the cover; the real model ran and let a
  neutral picture through; the server's refusal still showed at save; HEIC gave
  "Could not load image" on the cover and the profile photo. No explicit image
  was used.
- The web downloads what it already did (the failing load fetched the weights
  before it threw), minus `tf.min.js`'s 1.3 MB — and now for a working check.
- A pick made before the model is ready skips the instant check; the backend
  still refuses the picture at save.

**Alternatives rejected.**
- **Waiting for the model however long it takes**: on a slow connection the
  picker would spin through a 20 MB download — the symptom reported.
- **Skipping the check whenever the model is not loaded yet**: a pick right
  after the form opens would nearly always skip it; the budget lets a model
  that is almost ready answer.
- **Decoding before the crop editor opens**: it would change when the editor
  appears for every picture to cover a rare failure; reporting from the editor
  keeps the existing timing.
- **Converting HEIC in the browser**: a decoder library for a format the help
  article can explain ("save it as a JPEG").

### 2026-11-07 — A picked picture's format is read from its first bytes and an unsupported one is named at once; in a browser an AVIF is re-encoded by the browser

**Context.** The owner reported two failures the same evening:
- a HEIC picked on the web still loaded before failing: the cover field's
  loader through the NSFW model's wait (up to 5 s), then the crop editor's own
  loader, then the generic *"Could not load image"*
  ([the entry above](#2026-11-07--the-nsfw-pre-check-decides-once-for-every-platform-within-5-s-the-web-loads-its-model-as-a-graph-model-a-picture-the-crop-editor-cannot-decode-is-reported));
- an AVIF never opened in Edge: the full-screen crop editor's loader spun
  forever.

Reproduced in Edge 157, headless and in a normal window, with six AVIF files
(Pillow 8-bit, with alpha and 4032×3024; heif-enc 8-bit and 10-bit; ffmpeg
libaom) and a heif-enc HEIC:
- WebCodecs' `ImageDecoder` refuses every AVIF at once: `tracks.ready` rejects
  with *"InvalidStateError: Failed to retrieve track metadata."*, though
  `isTypeSupported('image/avif')` answers true. Flutter 3.44.2's web engine sends
  AVIF there in a Chromium browser (`skiaInstantiateImageCodec` →
  `CkBrowserImageDecoder`), so `instantiateImageCodec` throws in 0–2 ms;
- `createImageBitmap`, drawn on an `OffscreenCanvas` and encoded to PNG, opens
  all six in 40–1545 ms; `<img>` opens them too, which is why the NSFW
  pre-check let them through;
- nothing in Edge opens the HEIC;
- nothing hung. With `94f5497` the crop editor closes on the AVIF and says
  *"Could not load image"* (after 101 ms headless, 394 ms in a window). The
  spinner the owner saw came from the build before it: production serves
  `/app/main.dart.js` with `Cache-Control: max-age=14400` (Cloudflare's browser
  TTL; the origin sends none for static files), so the browser was still running
  that build ([backlog.md](backlog.md)).

**Decision.**
- **`pickImageToCrop` (`core/media/image_pick.dart`) is the one way the app
  picks a picture.** The cover field and the profile photo share it, and
  `test/image_pick_guard_test.dart` fails on an `image_picker` import anywhere
  else.
- **The format is read from the file's first bytes** (`sniffImageFormat`,
  `core/media/image_format.dart`), never its name. The list is fixed and the
  same everywhere (the owner's choice): JPEG, PNG, WebP, GIF and BMP, which
  Flutter decodes itself, and AVIF (the owner: "everywhere"). Anything else is
  refused before the size check, the NSFW model or the crop editor, naming the
  format when the bytes say it — *"HEIC images can't be opened here. Choose a
  JPEG, PNG or WebP image."* (`imageFormatUnsupported`, `imageFormatUnknown`).
- **In a browser, an AVIF is re-encoded to PNG by the browser's own decoder**
  before the NSFW check and the editor (`browser_reencode_web.dart`, capped at
  the phones' 2400 px). A browser that cannot open it refuses it as AVIF. On a
  phone the picker has already re-encoded it.

**Consequences.**
- Through Edge's real file chooser, a HEIC is named 250 ms after it is picked.
  Each of the six AVIF files opens in the editor, and Done hands the field a PNG
  cover.
- Safari 17+ can decode HEIC itself and refuses it now, like every other
  browser.
- On a phone nothing changes: the picker re-encodes HEIC and AVIF on Android
  12+ and iOS 16+. An older Android hands an AVIF over as it is, and the editor
  says it cannot load it.
- The profile photo still has no size cap; only the cover field caps the file
  as picked (10 MB).
- A damaged file — the right first bytes, a broken body — still reaches the
  editor, which says *"Could not load image"*.

**Alternatives rejected.**
- **The name or the MIME type**: Android's picker writes a JPEG under the
  original `.heic` name.
- **Test-opening what is not on the list**: it would keep HEIC in Safari, but
  the answer would depend on the browser; the owner chose one list.
- **The picker's `accept` attribute**: image_picker has no parameter for it, and
  a file hidden in the dialog says nothing about why.
- **Converting HEIC in the browser**: still rejected (the entry above).
- **Refusing AVIF in a browser**: the browser opens it itself, and the owner
  wants it everywhere.
- **Re-encoding every web pick**: every picture would wait on a decode and an
  encode it does not need, the timing change the entry above rejected.
- **A time budget on the editor's decode** (planned, dropped): no decode was
  found that never answers. The spinner was a stale build, and a timeout with no
  failure behind it is not a fix.

### 2026-11-07 — A trip's cover opens full screen on a tap, in the profile's viewer

**Context.** A profile's cover and photo open full screen on a tap, through
`showFullscreenImage` (`shared/widgets/fullscreen_image_viewer.dart`). A trip
page's cover did nothing when tapped: only the "No cover image" placeholder
answered, with the owner's add-cover hint. The hero cuts the cover to fit a
240 px banner, so the whole picture could not be seen anywhere in the app. The
owner asked for the trip's cover to open the way the profile picture does,
through the same widget.

**Decision.**
- `_CoverHero` wraps the cover it shows in a tap that calls
  `showFullscreenImage` with the tap point — the profile's own call. It works for
  anyone who can open the trip, in read and edit mode: looking at the picture
  changes nothing, and the profile's owner opens their own cover the same way.
  While arranging, the hero stays deaf to touch.
- The tap belongs to the cover only. The placeholder — no cover, or one that
  failed to load — keeps its own tap (the owner's hint, nothing for anyone
  else): it says "No cover image", so opening a viewer from it would contradict
  it.
- For a screen reader the cover is a button named `coverImageLabel` ("Cover
  image", already in all six languages), whose tap opens the viewer from the
  centre. The pointer's `GestureDetector` is excluded from semantics because a
  screen reader's tap reaches `onTapUp` with no position and the viewer would
  grow out of the top-left corner.
- Neither the viewer nor the profile changes.

**Consequences.**
- The viewer asks for the cover's `CachedNetworkImageProvider` key, the one the
  hero drew, so it opens at once from memory, offline too.
- A long press keeps opening the details form for the owner and an editor; the
  gesture arena gives a press to one gesture or the other.
- The viewer is a pageless route on the root navigator: no URL, and on the web
  the browser's Back leaves the trip as it leaves a profile's viewer.
- A tap on the title or the visibility badge, drawn over the cover, still opens
  nothing: they hit-test themselves, as they always did for the placeholder.
- A profile's cover and photo remain unlabelled for a screen reader
  ([backlog.md](backlog.md)).
- Help centre: `trip-cover-photos` gains *See the whole cover* in all six
  languages, and 0.4.0's release notes say so.
- Tests: `test/widgets/itinerary_detail_cover_tap_test.dart` (renamed from
  `itinerary_detail_cover_hint_test.dart`, whose placeholder cases it keeps)
  seeds Flutter's in-memory image cache under the hero's key, since the real
  disk cache cannot run under test.

**Alternatives rejected.**
- **A tap layer over the whole hero, as the profile has**: it would have to sit
  between the title and the buttons, and decide again at tap time what the
  placeholder's own detector already decides.
- **Opening the viewer from the placeholder**: the placeholder says there is no
  cover image.
- **A routed page (`/itineraries/:id/cover`)**: a URL to classify in
  `landing_routes_test.dart` for a picture nobody links to, where the
  profile's viewer has none.
- **A viewer of its own for covers**: the owner asked for the same widget, and a
  second viewer would drift from the first.

### 2026-11-08 — A stop's map link must be one Google Maps makes; links stored before are cleared once, by hand

**Context.** A stop's `map_url` is the one user-supplied link a reader can tap
("Open in Google Maps"). The check on it (`validate_google_maps_url`, mirrored
by the app's `isGoogleMapsUrl`) only looked at the host: any path on
`maps.google.com` or `maps.app.goo.gl` passed, and any path *starting* `/maps`
on `google.com`. So `https://maps.google.com/url?q=https://phish.example` —
Google's own redirect page, a documented phishing route for years (Sophos 2018,
Cofense 2024, Mimecast 2026) — passed both checks, and so did
`google.com/maps/../url?q=…`, which a browser resolves to `/url`. Python's
`urlparse` also reads the host of `https://evil.example\@maps.google.com/` as
`maps.google.com`, while a browser goes to `evil.example`. And the stop page
opened a stored link even when the app's own check refused it (the fallback
branch of `onOpenInMaps` tested `stop.mapUrl != null`). The owner raised the
redirect route while the long-texts plan was being settled and chose to fix it
first, as its own change.

**Decision.**
- One check, `app/validators/map_link.py` `is_google_maps_link`, mirrored rule
  for rule by `isGoogleMapsUrl`: only the shapes Google Maps produces —
  `maps.app.goo.gl/<code>`, `goo.gl/maps/<code>`, `(www.)google.com/maps…` and
  `maps.google.com[/maps…]` — with a bare host (no userinfo, no port), no dot
  segment raw or escaped (ASCII escapes decoded up to three rounds), no
  backslash, no whitespace or invisible character, and no web address in the
  query or the fragment. Escaped slashes stay legal inside a place link's
  `data=` (`…!16s%2Fg%2F…`), where Google writes them.
- Both sides read one sample list, `social_flutter/test/support/map_link_samples.json`
  (`test_map_links.py`, `google_maps_links_test.dart`), the way
  `test_radius_scale.py` reads across the two codebases.
- The stop page opens a link only when the check accepts it, and the trip's
  route ignores a stored link it refuses (`mapPointOf`).
- Links already stored are cleared once, by hand:
  `scripts/clear_unsafe_map_links.py`, dry run first (it lists every link and
  rolls back, so its count is exact), the owner reviews the list, then the real
  run. It clears each refused link the way an edit removing it would
  (`stop_location.normalize`): the link, the place ID read from its text,
  `place_source` and the refresh stamps; the stop keeps its name and notes. A
  Core `UPDATE` on `stops` only, so `itineraries.updated_at` never moves.

**Consequences.**
- A link pasted from Google Maps' Share sheet, a place, search, directions,
  viewport or My Maps link still saves. Country Google domains
  (`google.fr/maps`) were never accepted and still are not.
- The refusal stays the Pydantic 422 on `map_url`; the app's field validator
  refuses the same links before a save.
- Installed builds still accept any `maps.google.com` path in their own form,
  but the server refuses it, and once the clean-up has run there is no stored
  one left for them to open.
- Deploy order: backend, then the clean-up (dry run, review, run), then the app.

**Alternatives rejected.**
- **Keeping the host check and blocking `/url` alone**: the dot-segment and
  backslash routes stay open, and Google has more redirect pages (`/amp/s/…`).
- **Resolving short links on the server to see where they lead**: a fetch per
  save, for links only Google's own share sheet can mint.
- **An Alembic data migration for the clean-up**: logic in a migration runs
  untested, would have to import the app or redo the decoding in SQL, and a
  failure would stop the deploy. **The sweep**: a permanent scan for a one-time
  job, which would also clear links silently on any later rule change, without
  the count the owner asked to see first.

### 2026-11-08 — Text safety: no link in user text, no image in formatted text, long texts moderated in pieces, and the server moderates everything users write

**Context.** The owner asked for far longer texts — a 10,000-character
description and a 4,000-character "Why this time?" note (the next change) — and,
while that was settled, for three rules: the server moderates everything people
write ("ask me first if a rule says otherwise"), no text field accepts a link
except a stop's Google Maps link, and nothing a user writes may load an image.
What the code did then: the formatted-text widget (`InertMarkdownBody`) passed
no `imageBuilder`, so `![](https://…)`, `data:` and `file:` images in a
description, a stop note, a review or a bio were loaded and shown — never
image-scanned, outside the CDN and Cloudflare's CSAM scan, and telling their
host who was reading. Typed links were inert but storable anywhere. The share
page printed a description's Markdown source as plain text. And moderation sent
each save as one document: the title, description and note together (up to
14,200 characters once the new caps land), and the sweep's re-check a whole trip
at once — a community report (not OpenAI's documentation) has the moderation
endpoint refusing inputs of about 6,000 characters, mostly non-Latin, with a
429, and one long input dilutes a single bad sentence.

**Decision.**
- **No user text carries a link** (`validators/links.py`, app twin
  `core/text/link_rule.dart`, one sample list): an address scheme (`x://`,
  `http:`, `https:`, `javascript:`, `vbscript:`, `mailto:`, `data:` before a
  type/subtype), `www.`, markdown link/image syntax and reference definitions,
  e-mail addresses, and bare site names — labels ending in a real TLD from
  IANA's list (`constants/tlds.py`, generated with the app's `tlds.dart` by
  `scripts/update_tlds.py`), a letter before it. The owner chose the strictest
  reading and accepted its false alarms (`lunch.Tours`, `notes.md`), so the
  refusal quotes the exact text found. Usernames too: `anna.paris` is refused at
  sign-up, with a message of its own.
- **Refused only in a field whose value changed** (`stored`): a link saved
  before stays until its own text is edited — the trip form re-sends the note on
  every save. Operator-only texts (report notes, appeal reasons, bug reports)
  keep accepting links: a reporter pastes one as evidence.
- **422 `text_contains_link` `{field, match}`**, though it is a policy refusal:
  the user fixes it by editing one field, the case the age gate's "shape 422,
  policy 400" line keeps for field errors, and both content refusals raised in a
  route body (`text_moderation_rejected`, `image_url_not_allowed`) are 422.
- **One app mechanism** (`shared/widgets/text_rules.dart`): `RuledField`,
  `TextRulesNote` under the field, `TextRulesGate` around Save — Save is off
  while a field breaks a rule, and nothing typed is ever changed or cut. On
  every field that stores user text: trip title, description, the note, stop
  name/address/notes, annotations, leg line/direction/notes, review, profile
  name and bio, and sign-up (form validators there). The search box never
  searches a link: a pasted Google Maps link is offered as the stop's own link.
- **Formatted text never loads an image**: `InertMarkdownBody` draws the alt
  text. The share page renders the description formatted through
  `markdown_render.USER_MD` (links, images, autolinks off; headings demoted) and
  its chat card from the plain text.
- **Moderation in pieces**: `score_text` / `score_texts`, at most 2,000
  characters and 4,000 UTF-8 bytes a piece, the strongest score per category
  across the pieces deciding; a text that fits one piece is still the same
  single request. `POLICY_VERSION` "2".
- **The rule, written down** (`constraints.md`, CLAUDE.md): the server
  moderates everything users write, with seven named exceptions — report notes,
  appeal reasons, bug-report messages (with device details and screenshot),
  admin-written text, waitlist email/WhatsApp, a session's User-Agent. The owner
  kept the first four on the safety reasoning and added the last three.

**Consequences.**
- The audit behind the rule found gaps the owner chose to close in their own
  change, right after the long texts (backlog.md): the Google sign-up username
  and photo, a stop link's words, a trip's currency, a hidden trip's title in
  notifications; and a design question — a flagged @username cannot be hidden.
- Installed builds keep loading Markdown images and only show the 422's English
  `detail` for a link; the server refuses the link either way.
- Cached verdicts are re-scanned once (a new policy version); OpenAI's
  moderation is free. The piece bounds are to be checked against the live API
  with long Arabic and Chinese texts.
- An automatic spam check stays an idea: with links refused and never tappable,
  spam has little to carry.

**Alternatives rejected.**
- **Capping texts at 6,000 characters instead of moderating in pieces** (the
  owner's first proposal, as each text is saved on its own): the reported limit
  counts tokens, so Arabic and Chinese reach it sooner; any client may send
  title, description and note together; and the sweep's re-check already sends
  a whole trip as one text.
- **Web addresses only, or web addresses and e-mails**: the owner wanted bare
  site names refused too.
- **Scanning the operator-only texts without ever refusing them**, or
  moderating them like the rest: a refused report that quotes abuse is a safety
  regression, and a scan nobody acts on is a cost with no reader.
- **Cleaning the links out of stored texts, or hiding them on screen**: it
  rewrites people's words without asking; they are inert and go at the next
  edit.

### 2026-11-09 — Long texts: description 10,000, best-time note 4,000, every field held to its cap in the app without cutting, long texts folded

**Context.** The owner asked for a best-time note ("Why this time?") much longer
than its 200 characters, in the description's editor; the description went to
10,000 in the same grill (2026-11-08). The 200 had been chosen as "a one-line
justification, not a second description" (`_MAX_PERIOD_NOTE`); that reasoning
is superseded here. Long texts were made safe first — moderation in pieces, no
links, no images (the entry above). What the change found on the way: of the
app's text fields only four had a cap at all, each as a `maxLength` that cut a
paste at the cap without a word; every other field met the server's 422, whose
`detail` the app printed — a list carrying the whole refused text as `input`.
A report about a stop or a note had a reference prepended after the field's
own 2,000-character cut, so a full note was refused.

**Decision.**
- **Caps**: `_MAX_DESCRIPTION` 10,000, `_MAX_PERIOD_NOTE` 4,000. Both columns
  are `Text`; no migration. Moderators see the note on the admin trip page and
  in an action's evidence snapshot.
- **Every text field the server stores is held to its cap in the app — shown,
  never cut** (the owner's "allow over, block Save"): one number per field in
  `lib/core/text/text_limits.dart`, read by `test_text_limits.py` against the
  API's own OpenAPI document; `text_rules.dart` counts code points of the
  trimmed text (what the server counts), shows the count from 90% of the cap,
  red past it with "Too long — N characters at most.", and holds Save, Done or
  Send off while over. No `maxLength` anywhere; `text_rules_guard_test.dart`
  fails on one, and on a file that draws a text field without naming its
  rules. The operator-only texts (report, appeal, bug report) take the cap but
  keep their links. A report's room is the cap less its reference
  (`ReportTarget.notesRoom`). The place search names a text past its cap and
  sends it nowhere.
- **A 422 is never printed raw**: a `string_too_long` becomes the same
  "Too long" sentence with the server's cap, anything else "check what you
  entered".
- **The note is written in the description's editor** (`MarkdownNotesEditor`,
  bold, lists, headings, Preview) and read like it (`InertMarkdownBody`).
- **Folding**: on the trip page the description folds to about three lines and
  the note to two (the owner's numbers), "view more" opening each in place.
  Folded, a text shows its words without the markup
  (`markdown_plain_text.dart`); a text short enough to need no fold shows
  formatted at once — which also fixes stop-card and review notes, whose short
  texts showed `**` and `#` as typed because only "view more" formatted them.
  Edit-mode rows and the form's Best time row show plain previews.

**Consequences.**
- Installed builds keep the note's `maxLength: 200`: opening a longer note in
  one and typing cuts it to 200, and its Done saves the cut. They show the
  note's markup and the whole description, and name a 422 by its raw list.
  The server cannot tell them apart; they age out.
- The count follows the server's way of counting, so an emoji counts once and
  trailing blanks not at all — what the user sees is what the server checks.
- A search box gets no count, only the "Too long" line past its cap: what it
  holds is a question, not text written for others.

**Alternatives rejected.**
- **A `maxLength` per field** (Flutter's own counter): it cuts what is pasted,
  and counts graphemes where the server counts code points.
- **Counting from the start, or only past the cap**: a count on every field is
  noise for texts nobody comes near; one that appears only when it is too late
  gives no warning. The owner chose 90%.
- **Folding to six and three lines** (the first draft): the owner chose three
  and two.
- **Showing a long text in full on the trip page**: 10,000 characters push the
  stops, the trip's substance, screens away.

### 2026-11-09 — A trip's recommended time to spend: one minimum, set on the wheel, shown wherever the trip's length shows

**Context.** The owner asked for "how much recommended minimum time to spend"
on a trip (the 2026-11-08 grill). A trip had no length of its own: the only
figure was `total_duration_min`, which the server adds up from every stop —
parallel alternatives included, so a trip with two options for one afternoon
counts both — plus the transport. It shows on the trip page, on trip cards, in
the share caption and in the Itineraries tab's total.

**Decision.**
- **One minimum, not a range** (the owner's choice): `itineraries.
  recommended_duration_min`, minutes, nullable; 1 … 527,039 — what the shared
  days/hours/minutes wheel can pick (365 d 23 h 59 min), enforced by the
  request schema as a stop's duration is. Null = not set. Not text, so neither
  moderated nor translated. The owner and editors set it.
- **It replaces the computed length everywhere a trip's length shows**, marked
  as a minimum — "3d+" (each language its own way: "3ي فأكثر", "3天以上") — and
  the computed length shows, unmarked, only when the author set none. One
  helper decides it (`TripLength.of` / `ofAll`); `Itinerary.formattedDuration`
  is removed so there is no second path. The Itineraries tab's total counts
  each trip its own way and is marked as soon as one trip is a minimum.
- **Set on its own row under Best time**, in the form and on the trip page in
  edit mode, reusing the app's never-used `recommendedTimeLabel` ("Recommended
  time to spend"). Every wheel at zero clears it. The rows spell it out —
  "At least 3 days", plural forms per language (`formatDurationLong`).
- **Every trip answer carries it, as its last key.** The thirteen summary
  fields moved into a private `_ItinerarySummaryFields`; `ItinerarySummary`,
  `ItineraryFeedItem` and `ItineraryDetail` each extend it and declare the
  field last. Field order is JSON key order, and a field added to the shared
  summary class would have landed in the middle of the feed's and the detail's
  bodies — what installed builds parse.

**Consequences.**
- Installed builds ignore the key: they show the computed length and their
  form neither shows nor sends it, so a save from one leaves it as it was.
- The trip page shows readers no row of its own — the length chip is it.
- Sorting or filtering the feed by length is an idea in the backlog.

**Alternatives rejected.**
- **A range (minimum and maximum), or a number of days only**: the owner chose
  one minimum on the existing wheel.
- **Showing it beside the computed length**: two lengths for one trip, and the
  computed one is the less true of the two once an author has said.
- **A field on `ItinerarySummary` inherited by the other two**: it reorders the
  feed's and the detail's JSON.
- **Its own read-mode row on the trip page**: the chip already says it, where
  readers look for a length.

### 2026-11-09 — The moderation gaps of 2026-11-08 closed: Google sign-ups, map-link words, currency, takedown titles

**Context.** Writing down "the server moderates everything users write"
(2026-11-08) found four places where user-supplied content still reached other
people unchecked, and the owner chose to close them in their own change, right
after the long-texts work:
- a Google sign-up's username, built from the e-mail address and permanent,
  was never scanned or held to the link rule — and its photo was stored as
  Google's URL, outside every image check and outside the CDN Cloudflare's CSAM
  scan covers;
- the words in a stop's map link (`/maps/search/<words>`) show in the map's
  search box, and no scan read them;
- a trip's currency took any three characters, shown on every card;
- a hidden or removed trip's title kept showing in the notification feed and
  went out in push text.

**Decision.**
- **A Google sign-up is checked, never refused.** The username is held to the
  link rule — a local part that reads as a site name (`anna.paris`) has its dots
  turned into underscores, which no site name can hold — and scanned with the
  Google name in one request. On a reject the name is dropped and the username
  rescanned alone: kept if it passes, else the `traveler` fallback. A Google
  name holding a link is dropped.
- **The Google photo is copied in like an upload**: fetched once at sign-up
  from Google's photo host only (https, no redirect, under the upload limit),
  asked for at 800 px, and stored through `process_and_store` — EXIF stripped,
  scanned, the account's own avatar key. Refused or unreachable → no photo.
  Existing accounts are copied by a one-off script with a dry run.
- **A map link's words go with the stop's text, in the same request**
  (`map_link_words`), not held to the link rule; the sweep's re-check reads them.
- **A currency is a code from the ISO list the app's picker offers**,
  `constants/currencies.py`, held equal to the app's `currencies.json` by a
  test. 422 `currency_not_supported`, refused only when the value changes.
- **A taken-down trip is named in no notification, to its owner neither**: the
  feed names a trip only while `public_listing_criteria` lists it, and the push
  snapshot applies the same rule to the row in hand. Every type falls back to
  its untitled sentence.

**Consequences.**
- A Google sign-up costs one fetch and one image scan more, and at least one
  text scan (two after a reject).
- A takedown notice no longer says which trip, in the tray or the feed; the
  owner finds it on Account status, where the notice leads.
- A currency stored before the rule outside the list stays until someone changes
  it; no clean-up was run, since only a direct API call could have stored one.
- The flagged-username question (a username moderation cannot hide) stays an
  idea in the backlog, for the owner.

**Alternatives rejected.**
- **Refusing a Google sign-up whose username or name is rejected**: neither was
  typed on Ntripi, so the person could not fix it.
- **One scan for the pair, dropping both on a reject**: the username is
  permanent, and the name alone is usually what a reject is about.
- **`traveler` for every site-name username**: `anna_paris` keeps the person's
  own name and cannot read as a site.
- **Keeping Google's photo URL and scanning it**: still served from outside the
  CDN, unstripped, and changeable on Google's side after the scan.
- **Holding a link's words to the link rule**: a search for a hotel named after
  its site is a search, not a link in a text.
- **Accepting every ISO 4217 code, metals and test codes included**: `XXX` or
  `XAU` on a card is not a price; the server accepts what the picker offers.
- **Naming a taken-down trip to its owner**: the title is often what was taken
  down, and a push shows on a lock screen.

### 2026-11-09 — The bug reporter's pens are the same in both themes; one `BetterFeedback` configuration

**Context.** Shaking a Pixel to test the bug reporter froze the app, and Android
then reported it as not responding. The phone was in dark mode, and the app was
set to Light. The phone's own ANR report showed the Dart isolate paused, not
busy: the VS Code debugger had stopped on a failed assertion. On Android,
Flutter runs Dart on the main thread, so a paused isolate is an ANR.

The assertion is the `feedback` package's own. Version 3.2.0 takes its pen once,
when its layer is first built: `drawColors[0]` of the theme in force then. Its
draw controls then assert that the pens on offer still include that pen. The app
gave the package a different set of pens per theme.

The layer is first built before the saved theme mode lands. `themeModeProvider`
answers `system` until the keystore answers over its platform channel. So the
pen came from the phone's dark theme, and the shake offered the light pens. The
same thing happens if the phone flips dark mode while the app follows the
system, if the user switches the theme in Settings, and if a pen was picked
before any of those changes.

Without a debugger, the error replaced the whole app with the red error screen.
Release builds have no assertion, so they never froze; they only showed no pen
as selected. Every reporter test used a hand copy of `main.dart`'s
`BetterFeedback` with the light theme fixed, so none saw it. 3.2.0 is the
package's latest release.

**Decision.**
- **One set of pens for both themes**: `NtripiBrand.markerPens` holds red
  `#BA1A1A`, gold `#C89030` and green `#089000`. The owner chose these three
  because each reads on a light screenshot and on a dark one. The ink pen went:
  near-black disappears on a dark screen, and off-white on a light one.
- **One `BetterFeedback` configuration**: `NtripiFeedback`
  (`features/bug_report/presentation/ntripi_feedback.dart`). `main.dart` mounts
  it, and so do the reporter's tests. `test/feedback_mount_guard_test.dart`
  fails on any other `BetterFeedback(` in `lib/`.
- **Tests for the whole class**, in
  `test/features/bug_report/bug_report_theme_change_test.dart`:
  - every way the theme can change between launch and a shake, plus controls
    where it doesn't;
  - the theme changing under an open reporter;
  - a pen kept across openings;
  - the language landing after launch;
  - the pens' invariant.

  The real preference providers run on a keystore faked at its platform channel.
  The fake answers once the app is up, as a phone's keystore does. With the
  in-memory mock, the saved choice landed first and the user's case passed;
  every test that changes the theme failed on the old pens.

**Consequences.**
- The reporter offers three pens instead of four, the same shades in both
  themes. No help article or app string named them.
- A theme change can no longer reach the package's pen state, whatever happens
  after launch.

**Alternatives rejected.**
- **Forking or vendoring `feedback` to reset the pen on a theme change**: we
  would maintain a fork to keep pens that differ by theme.
- **Keying `BetterFeedback` on the brightness**: a new key remounts its child,
  which is the whole app, and every screen's state would be lost on a theme
  change.
- **The four light-theme pens in both themes**: the ink pen (`#1A2A1E`) is
  invisible on a dark screenshot, at 1.4:1.

### 2026-11-14 — Order by distance: on the device, in straight lines, from stored coordinates only

**Context.** The only way to put a trip's tracks in a sensible order was by
hand, in arrange mode. The owner asked for a button that suggests the shortest
way through them, worked out on the phone from the stops' coordinates, shown
first and saved or cancelled. A grill session settled the design with the owner
before anything was built.

**Decision.**
- **In arrange mode**, the one place a trip's structure changes: **Order by
  distance**, from three tracks. **Nothing is worked out until it is tapped**.
- **On the device, in straight lines, in whole metres.** It runs on phones and
  the web alike, with no backend change. It reads only coordinates a stop
  stores itself: never a Google place, and never a link's coordinates, which
  are Google's content (2026-10-31). Those stops, and any without a location,
  stay after the track before them.
- **Whole tracks move**: each track is measured from its first alternative with
  a saved location, and the first track stays first.
- **The sheet asks only what changes the answer**: where the trip ends (the
  last track, or wherever fits best), and whether tracks joined by a transit
  segment stay together. It shows **no distances**: a straight line cannot say
  what the traveller gains on the road.
- **A read-only preview**: "N of M tracks move", a "was N" tag on each track to
  move by hand, a note on tracks without a location, and arrange mode's own
  banner for segments to delete. Its **Save saves at once** through arrange
  mode's single `layout` request, without asking about segments again. Cancel
  and Back leave arrange mode as it was.
- **The solver**:
  - exact Held-Karp up to 12 movable blocks, with ties going to the user's
    order through `d × 256 + popcount`;
  - above that, local search (Or-opt, 2-opt, swaps) from the input and the
    nearest-neighbour order, then 100 double-bridge kicks that keep the best
    strictly shorter order;
  - deterministic: a fixed non-zero seed, a hand-written xorshift32 and no
    time limit;
  - a suggestion only when it is at least 200 m and 3% shorter.

  The owner wrote the solver's specification (`order-by-distance.md`).

**Consequences.**
- No new table, column, endpoint or error code. The help article
  `plan-alternative-options` gains a step in all six languages, and What's New
  an entry.
- A trip built from Google picks cannot be ordered: a tap says how few tracks
  have a saved location.
- Big trips take a moment: 40 tracks took about 0.17 s in release builds
  (AOT and dart2js), 60 about 0.6 s. The work yields between kicks, so the
  screen keeps drawing.

**Alternatives rejected.**
- **Google Routes `optimizeWaypointOrder` through the server**: it measures
  Google picks, with road distances, but it is billed beyond 5,000 a month and
  needs the backend. It is a backlog idea.
- **OpenRouteService's free tier**: a new processor, a daily quota shared by
  the whole app, and still no Google picks.
- **The OSRM demo and FOSSGIS routing servers**: they are not for production
  apps.
- **Reading a link's `@lat,lng`**: those coordinates are Google's content, and
  often the map's centre rather than the place.
- **Distances in the sheet or after**: the owner's reason — a straight line
  cannot tell what the user gained.
- **Applying the suggestion in place with an Undo**: the owner wanted nothing
  applied before Save.
- **A button shown only when it can help**: that meant checking after every
  move, which is costly on a big trip, and the button came and went without a
  reason. The owner chose to show it always and compute on the tap.
- **Reordering the alternatives inside a track by distance**: their order is
  the author's preference, and the traveller visits only one of them.

### 2026-11-14 — Order by distance asks where the trip starts, too

**Context.** When the owner tried Order by distance on a trip, the app asked
nothing about its start or end and went straight to the suggested order. That
followed the entry above: the first track always stayed first (the grill
option "Ask each time" said so), and the end was asked about only when its
two answers gave different orders. On that trip they did not.

**Decision.** This supersedes "the first track stays first" in the entry above.
- **The start is a question too**, worded like the end's: at the first track,
  or wherever fits best ("Would start at ‹name›"). Its default is the careful
  answer, the first track.
- **Every question still shows only when its answer changes the order**, for
  the start, the end and the transit segments alike. The owner chose this over
  asking about the start and the end on every tap, knowing that a trip where
  no answer changes anything still goes straight to the preview.
- **When the sheet opens, it covers both the start and the end.** One it does
  not ask about is stated under the title ("Starts at ‹first›, which stays
  first." / "Ends at ‹last›, which stays last.").
- **A first track without a saved location stays first.** Nothing says where
  else it would go, so the start is never asked about in that case.
- **"Too few located" means fewer than three tracks with a location.** With a
  free start, two points are as short in either order. The old rule ("fewer
  than two after the first") answered "already in order" when only the first
  track lacked a location and two others had one.

**Consequences.**
- Each tap works out up to eight combinations instead of four: four with no
  live transit segment, and half that when the first track has no location.
  A 40-track trip went from 0.15 s to about 0.35 s in release builds, and 60
  tracks take 1.4–2 s. The work still yields between kicks, and Back stops
  it.
- Six new strings in each of the six languages. The help step
  `order-by-distance` now says the start is asked about too.
- The search itself is unchanged. A free start is a virtual node that costs 0
  to leave, the same convention as a first track nothing locates.

**Alternatives rejected.**
- **Asking about the start and the end on every tap**: the owner chose to keep
  asking only what changes the order.
- **Asking first and working the order out afterwards**: it would work out one
  combination instead of eight. But the sheet could give no "would start at"
  hint, and a fully answered sheet could still end in "nothing better".

### 2026-11-15 — Order by distance: no limit on a trip's size; Cancel while it works

**Context.** The owner sent a 35-item test specification for the solver. One
item asked to time "the biggest section the app allows", and Ntripi sets no
limit on a trip's tracks. On this Mac's release builds, all four choices took
0.33 s at 40 tracks and 1.2 s at 60, growing about with the cube of the size,
and twice that with a live transit segment.
Two problems surfaced:
- The local search gave the screen a turn only between its 100 kicks, so on
  a big trip its first climb ran for seconds with the spinner stopped and
  Back unheard.
- Each turn was a zero-length timer, which a browser stretches to at least
  4 ms once timers nest: 100 of them took 0.46 s in Edge, against 8 ms on the
  VM. Every trip above 12 blocks lost about half a second per choice on the
  web.

**Decision.**
- **No cap.** Any trip can be ordered by distance; asked to choose between
  40, 60 or no limit, the owner chose none.
- **While it works**, the button shows a spinner, "Working out an order…"
  and a **Cancel**. Everything else waits: the dimmed page above, the rows,
  and the header's ✕ and Save. Cancel, like Back, stops the work and leaves
  arrange mode as it was.
- **The screen gets a turn about once a frame** (`kOrderYieldEveryMs`,
  16 ms): the local search pauses between moves as well as between kicks,
  and a pause yields only once 16 ms have passed. The clock decides when the
  screen gets a turn, never how much is worked out, so answers stay the same
  everywhere. The golden file and the pinned 30-track order are unchanged.
- **For the tests**:
  - The cost table has one builder, `PathCosts.of`.
  - The moves (`orOptStep`, `twoOptStep`, `swapStep`) take a `MoveProbe`
    that shows each move's own arithmetic. The separate copy of the 2-opt
    formula, `twoOptChange`, is gone.
  - The exact search takes up to 16 blocks as a test oracle; the app still
    switches at 12.
  - `straightLineMetres` and `bestOrder` are public.
  - `integration_test` joins the dev dependencies, so the same golden days
    run on a phone.

**Consequences.**
- On the web, the idle time between turns falls from about 0.46 s per
  choice to a few milliseconds; on the VM nothing measurable changes.
- A very long trip still takes long, about 10 s at 100 tracks on a
  laptop-class CPU and longer on a phone, but it can be cancelled at any
  moment.
- The tests answer the specification item by item:
  - `order_by_distance_solver_test.dart` and `order_by_distance_test.dart`;
  - the golden check on the VM, in the browser, and on a phone through
    `integration_test`;
  - a speed check kept apart behind `--dart-define=ORDER_SPEED=true`.
- Item 34 (a fixed-time block in the middle of the day) does not apply:
  Ntripi has no fixed-time blocks.

**Alternatives rejected.**
- **A cap at 40 or 60 tracks**: the owner chose no cap, with Cancel.
- **A turn at every pause**: a browser's minimum timer delay made it cost
  half a second per choice.
- **Testing a copy of each move's formula**: a copy proves nothing about the
  scan that runs. The probe shows the scan's own numbers.

### 2026-12-04 — Nothing a person wrote is cut off with no way to the rest

**Context.** On the trip page a trip-wide note longer than its chip was cut to
one line, and in read mode a tap on it did nothing. Only someone who could edit
the trip could read the rest, in the note's editor. A note holds up to 2,000
characters.

The owner asked for two things:
- the note opens in place on a tap and folds back on a tap on it or anywhere
  else;
- every other text cut the same way is fixed too.

The audit found:
- a long profile name ran off the screen;
- a long trip title climbed into the cover's buttons and off its top;
- Follow requests cut a requester's name to one line;
- a transit leg's line ran off its card;
- Account status cut a title to two lines, and the stop form cut "Searched:
  “…”" to two lines;
- Register's header ran off a narrow phone at large text (from the backlog).

A review note folded to one line ended in "… view more", on a line of its own.

**Decision.**
- **A one-line fold has no link** (the owner's rule: one line shows only
  "…"). `ExpandableText` with `maxLines: 1` ends the line in "…". A tap on it
  opens it, and a tap on it or anywhere else on its page folds it. Folds of two
  lines or more keep "view more" / "view less".
- **A tap elsewhere must be a tap, not a touch.** `TapRegion` hears the
  pointer go down, and the pointer router follows it to its lift: the text
  folds only if the pointer lifts within the touch slop. These fold nothing:
  - a scroll or a drag;
  - a tap in a sheet or dialog above;
  - a route or tab out of sight;
  - **See translation** (`KeepFoldsOpen`);
  - the selection's toolbar and handles.
- **Three choices from the owner:**
  - Edit mode is unchanged: a tap on a chip opens the note's editor.
  - See translation leaves an open note or review open.
  - An open review stays selectable: its own taps move the selection, and it
    folds on a tap elsewhere.
- **Every fold brings the text's top back into view** when it has scrolled
  off.
- **The other texts wrap or fold:**
  - the profile name and the requesters' names wrap;
  - the cover grows with its title, from 240 px;
  - a transit line wraps beside its mode;
  - Account status titles and "Searched" fold to two lines with "view more";
  - `AuthHeader` puts the pickers under the logo through
    `SideBySideWhenFits`, which gains `runSpacing`;
  - `AuthFieldLabel` wraps a field's label beside its "?".
- **Chips are keyed by their note**, so an open chip stays with its note
  through a reload or a removal.

**Consequences.**
- One widget decides how every fold behaves.
- A chip resizes over 180 ms whenever its text changes length: opening,
  folding, and a translation swap. Never at zero: an `AnimatedSize` at a zero
  duration asserts inside its own layout.
- While a one-line text is open, a tap elsewhere on its page does two things:
  whatever it hits, and the fold.
- `AuthFieldLabel` replaces a private copy in Login and one in Register.
- Two things are left for later, in [backlog.md](backlog.md):
  - no reader sees a leg's direction;
  - the cover's shading does not follow a very tall title.

**Alternatives rejected.**
- **A "view more" inside each chip, or under it**: a one-line chip has no room
  for one, and links under a Wrap of chips do not say which note they open.
- **Stretching the chip in edit mode**: a tap there opens the editor, which
  shows the whole note.
- **Folding on pointer-down**: a scroll that starts elsewhere would fold the
  note being scrolled to.
- **Folding an open review on its own tap**: a tap moves the selection, so
  copying would fold the text being copied.
- **Animating only while opening or folding, at zero otherwise**: the zero
  duration asserts.

### 2026-12-07 — The shake gesture is detected by our own code; the `shake` package is gone

**Context.** Building the 0.3.12+23 release on Flutter 3.44.2 printed two
warnings: the app applies the Kotlin Gradle Plugin (KGP), and so does the
`sensors_plus` plugin. Flutter is moving Android builds to AGP 9's built-in
Kotlin and says KGP support "will be removed in a future version", with no date.
Flutter's guide says turning built-in Kotlin on needs AGP 9 and Flutter 3.47 or
later, so the app's own half waits for the next Flutter upgrade (recorded in
[backlog.md](backlog.md)). The plugin half would not wait out an upgrade:
`sensors_plus` came in through `shake` 3.0.0, which allows only
`sensors_plus ^6.1.1`, and 6.x always applies KGP. sensors_plus 7.1.0 added
built-in Kotlin support. `shake` has had no release since 2025-04-02.

**Decision.**
- Drop `shake`; depend on `sensors_plus ^7.1.1` directly.
- `ShakeDetector` (`features/bug_report/domain/shake_detector.dart`) applies
  `shake` 3.0.0's rule unchanged — over 2.7 g is a spike, a spike within 500 ms
  of the last is ignored, the count starts over after 3 s — at the same 200 ms
  sampling, now pinned in `accelerometerEventsProvider`.
- It measures the readings' own sensor times rather than arrival time, and its
  `start()` is idempotent.
- AGP goes from 8.11.1 to 8.13.2: sensors_plus 7 needs 8.12.1 or later.
- `ShakeToReport` listens to the Settings switch from mount and runs the
  accelerometer only while the gesture is on and the app is in front. The new
  widget test found that the switch was first read on the first shake, which
  answered the default (on) while the saved "off" loaded, so a switched-off
  gesture opened the reporter on the first shake after every launch.

**Consequences.**
- Nothing in the app keeps it on a KGP-only plugin; the built-in Kotlin
  migration is now Flutter, AGP 9 and the app's own Gradle files.
- Both KGP warnings still print until that migration: the app applies KGP, and
  sensors_plus 7.1.1 does too while `android.builtInKotlin=false`.
- The `shake` package's leak is gone: its `startListening()` replaced a live
  subscription without cancelling it, so an app resuming while it listened —
  possible at launch — kept an accelerometer listener nothing could stop.
- A switched-off gesture no longer reads the accelerometer.
- Tests drive the gesture with `test/support/fake_accelerometer.dart`.

**Alternatives rejected.**
- **`dependency_overrides` forcing sensors_plus 7 under `shake`**: one line, and
  `shake`'s call still exists in 7.1.1, but it runs a package on a version it
  never declared, pub warns on every `pub get`, and the app keeps depending on
  an abandoned package.
- **Waiting for `shake`'s author**: no release in 20 months.
- **Doing it with the Flutter upgrade**: possible, but it is independent of the
  SDK, and the upgrade is smaller without it.

### 2026-12-07 — No country's flag for a language, no one faith's building for prayer

**Context.** The app's two language lists, Settings ▸ Language and the pill on
the sign-in and register screens, drew a country's flag beside each language:
🇬🇧 for English, 🇨🇳 for 简体中文, 🇪🇸, 🇩🇪, 🇫🇷, and a 🌐 for Arabic alone,
because it "spans many countries". So did the others. The owner asked for the
flags to go, since many countries speak the same language. The Pray place type
was drawn as `Icons.church`, although its own hint reads "church, mosque,
temple, synagogue, shrine". The owner asked for two raised hands instead.
Material Icons has no hands-in-prayer glyph. Font Awesome, already a
dependency, has praying hands (🙏) and open palms facing up (`handsHolding`),
but no dua glyph.

**Decision.**
- No flag in either language list. Each language is named in its own words,
  as every locale already did (`localeLabel`). The pill shows the Settings ▸
  Language row's globe (`Icons.language_rounded`), then the code. This was the
  owner's choice over the code alone and over code badges in the lists.
- Pray is raised palms, 🤲: Font Awesome's `handsHolding`, the closest it has
  to the dua gesture. This was the owner's choice over 🙏 `handsPraying`.
- `PlaceTypeIcon` (`features/itineraries/presentation/widgets/place_type_icon.dart`)
  is the one way a place type's glyph is drawn, and `PlaceType` loses its
  `IconData` getter. Font Awesome's glyph is 1.25 em wide and fills its em box,
  so it is fitted into the middle 20 of 24 px, where Material draws its own
  icons.

**Consequences.**
- The Settings language rows lost their 32 px tile. Each row keeps Material's
  48 px touch target (`kMinInteractiveDimension`).
- The language sheet is capped at 9/16 of the screen and never scrolled. It
  overflowed in a 600 px test window, and by the same arithmetic it cut off its
  last rows on a 667 pt iPhone SE even at the usual text size. Its list now
  scrolls (`language_picker_test.dart`).
- A new place type fails to compile until `PlaceTypeIcon` gives it a glyph.
  `place_type_icon_test.dart` pins the other ten Material icons and where the
  palms sit.
- No new dependency: font_awesome_flutter 11 was already used for the map apps'
  logos, and release builds keep only the glyphs in use.
- The help article's place-type block no longer says the icon shows on the
  map: no map has drawn it since the trip's Map view became Google's route on
  2026-10-31. The block now names the eleven types as the app does
  (Transport, not Travel).

**Alternatives rejected.**
- **🙏 `handsPraying`**: the sign most widely read as "pray"; offered, not
  chosen.
- **Code badges (EN, FR…) in the lists**: offered, not chosen. The name alone
  already says which language it is.
- **Font Awesome's glyph straight into `Icon`, through `FaIconData.data`**: a
  glyph wider than its square is laid out from the start edge and spills over
  one side, off-centre and on the other side in Arabic. font_awesome_flutter
  11 wraps its icons in `FaIconData` to stop exactly that.
- **The Material Symbols package**: a new dependency for one glyph, and it has
  no dua glyph either.
- **One icon per faith** (`Icons.mosque`, `Icons.synagogue`,
  `Icons.temple_hindu`…): Pray is one category, so choosing among faiths would
  need a new field and would still leave shrines and others out.

### 2026-12-07 — An exact day at one end of a window fills in the other

**Context.** In Best time to visit, a tap on a window opens the Exact days
sheet: Starts on and Ends on, each "Whole month" until a day is picked. With a
start day picked, the end still read "Whole month", an exact day beside a
whole month, and the window's label read "Jun 15 – Aug" ("Jun 15 – Jun" for a
one-month window). The data was right all along: a null day means the
month's 1st at the start and its last day at the end, in the API
(`RecommendedPeriodWindow`) and in the app (`PeriodWindow`). Only the screen
said otherwise. The owner asked that an end the user has not chosen follow the
other: a start day shows the month's last day as the end, and an end day shows
the 1st as the start.

**Decision.**
- An end not picked in the sheet shows the day its null already means, as soon
  as the other end has a day. `PeriodWindow.lastDay` (`toDay ??
  daysInMonth(toMonth)`) and `firstDay` (`fromDay ?? 1`) are the one place
  that decides it.
- February's end is the 29th, the owner's choice: a window has no year, and the
  day picker already offers the 29th.
- Shown, never stored. Done saves only what was picked, so a filled-in end is
  null on the wire, and it goes back to Whole month the moment the end it
  follows does, in this session or a later one.
- "Picked" means touched: an end set to Whole month on purpose stays Whole
  month.
- Labels never mix the two forms: a window with any exact day reads with a day
  at both ends ("Jun 15 – Aug 31"). Whole months are unchanged.

**Consequences.**
- No backend change and no migration: the API already took one-sided windows,
  and they mean what the sheet now shows.
- Windows saved earlier with one exact day read with a day at both ends too,
  and their sheet opens with the other end filled in.
- Builds from before the change still label such a window "Jun 15 – Aug"
  ([itineraries.md](features/itineraries.md), Known gaps).
- The one-month check (start ≤ end) reads the days shown, so a start after a
  filled-in end turns Done off.

**Alternatives rejected.**
- **Storing the filled-in day**: it would stop following its start. A later
  start back to Whole month would leave the reverse mix (Whole month to the
  31st), and one window would have two spellings, so Done with nothing picked
  would look like a change.
- **Filling in over a Whole month the user picked**: the owner's rule is that
  the fill applies only while the user has not chosen the other end.
- **Normalising on the server**: the stored data was never wrong; only what the
  sheet and the labels showed was.
- **February 28 as the end**: offered; not chosen.

### 2026-12-07 — Opening and closing a trip: one tap each

**Context.** The owner cut the trip page's two sounds: `Open_itinerary.wav`
from 2,445 to 471 ms and `fold-a-map.wav` from 1,488 to 334 ms. Their haptics
were 17 taps over 2,000 ms (`Haptic.open`) and 9 taps over 1,040 ms
(`Haptic.fold`), timed to the old sounds, so each ran four and three times as
long as its new sound. The taps could not simply be squeezed: 17 taps in under
half a second fall below the 60 ms spacing at which taps smear into one.

**Decision.**
- Each is one tap as its sound starts, the owner's choice: "one vibration tap
  is enough". Open is heavy, because its sound's strongest accent is low and
  dull; close is medium, because its accent is loud but bright.
- `scripts/analyze_sfx.py` derives both. Each cue now carries the most taps it
  may have, one for open and close, and the existing pick of the strongest
  accents gives these two weights.
- They are `HapticFeedback` taps, like every cue but the star rating's, so the
  phone's own haptics setting governs them as well as the app's switch.

**Consequences.**
- The star rating's buzz stays the only cue on the vibration package, the one
  Android's own vibration setting does not reach.
- `test/services/haptics_service_test.dart` reads each sound's length from its
  WAV header and fails when a cue outlasts it, so the next trimmed sound fails
  the suite until its cue is re-derived.

**Alternatives rejected.**
- **Squeezing the taps into the shorter sounds**: 17 taps in 471 ms are 28 ms
  apart, under the 60 ms floor, so they blur into one.
- **One buzz held as long as the sound** (400 and 300 ms): built first, then
  the owner chose a single tap. It would also have bypassed Android's own
  vibration setting, like the star rating's buzz.
- **A few taps on the sound's accents**: offered; not chosen.

### 2026-12-07 — A tap on the trip's map opens it in Google Maps; Google's maps stay still

**Context.** The owner asked whether Google's embedded maps should be tappable
and zoomable. They are display-only by design (2026-10-31): they sit in
scrolling screens, and the trip page's Map view was meant to open the route
sheet on a tap, as the arrow above the stops does. That tap had never worked.
`GoogleMapEmbed` put the map under `IgnorePointer`, so nothing under the finger
was hit, and `_TripRouteMap`'s `GestureDetector` (the default `deferToChild`)
answers only a tap on a hit child. The stop page's card worked only because its
`InkWell` is opaque.

**Decision.**
- Google's maps stay still: no zoom and no pan, the owner's choice ("let it as
  is").
- `GoogleMapEmbed` absorbs pointers instead of ignoring them (`AbsorbPointer`):
  the WebView or iframe still gets none, but the box counts as hit, so
  whatever holds a map hears the tap.
- A tap on the trip's Map view opens the trip in Google Maps, in read and edit
  mode: the route sheet, as the arrow does. A map of one place has no route and
  no arrow, so its tap opens that place (`MapsLauncherService.openPoint`: by its
  place ID, else its coordinates, as the route link reads its points).
- For a screen reader the map is one button, named as the arrow
  (`openRouteInMaps`) or, for one place, `linkPreviewOpensInMaps`. Google's
  frame is excluded, as the trip cover's picture is (2026-11-07).

**Consequences.**
- The stop page's card and the stop form's maps behave as before.
- A test can now build a Google map: `test/support/fake_webview_platform.dart`
  is a WebView platform for tests, which brings
  `webview_flutter_platform_interface` in as a dev dependency.
- Tests: `test/widgets/google_map_embed_test.dart` (a plain `GestureDetector`
  around a map hears a tap; no pointer reaches the map; a drag over it still
  scrolls), `test/widgets/trip_route_map_test.dart` (the route sheet, the one
  place, the screen reader), `test/services/maps_launcher_service_test.dart`
  (`openPoint`).
- Help centre: `add-locations-from-google-maps` says what a tap on the map
  does, in all six languages, and 0.4.0's release notes say so.

**Alternatives rejected.**
- **A full-screen map on a tap, to zoom and move**: offered first. The Maps
  Embed API keeps Google's own phone rule even full screen — two fingers move
  and zoom the map, and one finger only shows "Use two fingers to move the
  map" — and the API has no setting to change it. The owner chose to keep the
  map still.
- **A map zoomable in place**: on the web the mouse wheel stops scrolling the
  page while the pointer is over the map (its events stay in Google's frame),
  and a WebView inside a scrolling page needs its own gesture handling on both
  phones.
- **The Maps JavaScript API**, which can let one finger move the map: billed
  per map load, where the Embed API is free.
- **`HitTestBehavior.opaque` on the trip page's one detector**: it fixes that
  caller only, and the next detector around a map would be deaf again.

### 2026-12-07 — A trip's recommended time is picked in days and hours; the duration wheels tick on Android too

**Context.** The owner asked for two things. First, the recommended time to
spend (2026-11-09) "just days and hours": it opened the shared duration sheet
with three wheels, and a minimum for a whole trip in minutes ("at least 2 days,
3 hours, 25 minutes") is false precision. Second, the vibration an iPhone's
timer gives as its wheels turn. The wheels already ticked, but only on an
iPhone: the wheel was rewritten from CupertinoPicker (for legible rows) and
kept its rule of ticking on iOS alone, so nothing was felt on Android.

**Decision.**
- **The recommended time has no minutes wheel**, in the form and on the trip
  page: `showDurationPickerSheet` with `minutes` left out draws days and hours
  and answers `minutes: 0`. A stop's Time to spend and a transport's Duration
  keep their minutes — a 45-minute viewpoint or a 1 h 20 train are real
  answers.
- **A minimum saved with minutes is left as it is.** It shows as saved, and its
  sheet opens on its whole days and hours (`durationPartsOf` already splits
  them), so Done saves what the wheels show; Cancel keeps it.
- **The server is unchanged.** It still takes 1 … 527,039 minutes; only the
  comment on `_MAX_RECOMMENDED_DURATION_MIN` changed.
- **Every row a duration wheel passes ticks, on every platform**
  (`Haptic.selection` through `HapticsService`, so the app's Haptics switch
  governs it). On Android `selectionClick` plays `CLOCK_TICK`, the light tick
  of Android's own clock picker, meant to repeat value after value; on the
  web, the browser's 10 ms vibrate where there is one.

**Consequences.**
- Builds from before 2026-12-07 still show a minutes wheel for the recommended
  time, and tick on an iPhone only.
- Tests: `test/widgets/duration_picker_sheet_test.dart` (the two-wheel sheet;
  one tick per row passed, tapped or dragged, on Android and iOS at 60 Hz —
  at pumpAndSettle's 100 ms a row is skipped, and its tick with it),
  `test/widgets/itinerary_edit_form_access_test.dart` (no minutes wheel in the
  form; a value saved with minutes opens on its whole hours on the trip page).
- Help centre: `plan-a-trip-itinerary` says days and hours, `app-settings`
  says Haptics covers the wheels' tick, and 0.4.0's release notes say both, in
  all six languages.

**Alternatives rejected.**
- **A whole-hours rule on the server**: it would refuse saves from installed
  builds that still have the minutes wheel, and a trip's computed length has
  minutes anyway, so no display would gain from it.
- **Rounding an old value to the nearest hour when the sheet opens**: the wheel
  then shows a value nobody saved; opening on the whole hours already shown is
  simpler, and Done saves what is on the wheels.
- **Keeping CupertinoPicker's iOS-only rule**: Flutter judged Android's
  vibration motors unfit for a tick per row, but `CLOCK_TICK` is Android's own
  tick for a value changing under the finger, and the phone's own haptics
  setting still decides whether it is felt.
- **A firmer click on Android** (`lightImpact`, Android's `VIRTUAL_KEY`):
  Android's own picker tick comes first; the device check decides whether it
  is strong enough.
- **The iPhone picker's tick sound** (`SystemSoundType.tick`, which
  CupertinoPicker plays on iOS): not asked for.

### 2026-12-08 — A failed Google sign-in says what happened and what to do

**Context.** A question about an emulator's logcat (`Google Play services out of
date … Requires 252400000`: androidx.credentials 1.6.0 probing for a newer path
and falling back, which fails nothing) showed that every Google sign-in failure
other than a cancel read "An error occurred. Please try again." — "Something
went wrong" on the delete screen — whether or not trying again could help, and
was logged nowhere: on 2026-10-15 a wrong client ID failed exactly that way and
left no trace. Separately, the server's refusal to let an unverified Google
address into the account that already uses it (branch 2) answered 409 with the
default `auth_error`, so every language showed its English `detail`, which
named only the password.

**Decision.**
- `GoogleSignInService.obtainIdToken` classifies a failure once:
  `providerConfigurationError` → `GoogleSignInUnavailableException` (Android: no
  usable Google Play services; iOS: a keychain or device-management error),
  `interrupted` → `GoogleSignInInterruptedException` (Android: a network error
  or a dropped connection to Play services), `canceled` → null, anything else
  rethrown. Every failure but a cancel is logged with Google's code and
  description (`logGoogleSignInFailure`, never `details`), the web button's too.
- Each screen names the way in that still works there: email and password on
  login; the verification email on the verify-email banner; on the delete
  screen the password, or for an account without one the web page that deletes
  by emailed link (`kDeleteAccountPageUrl`). An interrupted sign-in says to
  check the connection and try again. Any other failure keeps the screen's
  generic message.
- The refusal keeps its 409 and its `detail` and gains
  `code="google_email_unverified"`, worded in all six languages: verify the
  address in your Google account and try again, or sign in with your password.
  The verify-email banner, whose reader is already signed in, has its own
  wording that points to the verification email.
- `googleSignInServiceProvider` is the one way to the service, so the banner and
  the delete screen are driven in tests like login.

**Consequences.**
- Installed builds keep their old messages; the code is additive, so the
  backend ships first.
- The device log carries one line per failed sign-in.
- A Google-only account on a device that cannot run Google sign-in still cannot
  sign in to the app there: it has no password, and forgot-password sends
  nothing to an account without one. The help centre's troubleshooting article
  sends it to a browser.
- Tests: `test/core/auth/google_signin_service_test.dart` (a fake
  `GoogleSignInPlatform`; `google_sign_in_platform_interface` became a dev
  dependency), `test/widgets/google_sign_in_failures_test.dart`,
  `test/widgets/delete_account_screen_test.dart`,
  `test/core/api/api_error_codes_test.dart`,
  `social_api/test/test_google_auth.py`.
- Help centre: `troubleshooting` answers both messages, and 0.4.0's release
  notes say so, in all six languages.

**Alternatives rejected.**
- **Letting an unverified Google identity into the existing account**, the way
  an unverified Ntripi account is let in: anyone could create a Google account
  on someone else's address and take over that person's Ntripi account. When no
  account uses the address, branch 3 already creates one with
  `email_verified = False`.
- **A second account on the same address**: emails are unique.
- **Checking Play services before showing the Google button**: a check of our
  own (the plugin offers none), run on every login for a rare case, when the
  plugin's own failure already says it at the moment it matters.
- **Naming Google Play services in the in-app message**: on iOS the same code
  means a keychain or device-management error, and the fix differs by device.
  The message says what to do instead; the help centre explains the Android
  cause.
- **Showing Google's own description**: English only, and written for
  developers. It goes to the device log instead.

### 2026-12-08 — One brand green, and the launch screens show it

**Context.** `flutter build ipa` warned "Launch image is set to the default
placeholder icon". The iOS launch screen was still Flutter's template, a white
view around a 1×1 transparent `LaunchImage`, so an iPhone opened on white and
then on the splash's green. Checking the other launch screens showed that the
green itself had split. On 2026-07-20, `57843db4` ("refactor(theme): dedupe
repeated color literals into a private primitive palette") changed the app's
brand green from #1F5E3A to #1F6E3A. It was the only value that commit changed,
so almost certainly a typo. From then on the app used #1F6E3A, and so did the
share pages, the help diagrams and Android's Copy link icon, all written later.
The homepage, the other web pages, the favicons, the emails, Android's launch
screen and the web manifest kept #1F5E3A. Each was a copy typed by hand, and
nothing compared it with the app's value.

**Decision.**
- #1F6E3A, the app's green, everywhere: the owner's choice.
- The launch screens are that green and nothing else. The iOS storyboard is one
  sRGB view in it, and the placeholder `LaunchImage` is deleted. Android's
  `ntripi_forest` takes the app's value, and so do the web manifest's
  `background_color` and `theme_color`.
- One source on each side, held by a test.
  - The app: `NtripiBrand.forest`. Android's launch screen and Copy link icon
    paint `@color/ntripi_forest`; the icon had its own literal until now.
    `test/brand_green_copies_test.dart` holds the storyboard, `ntripi_forest`,
    the manifest and the favicon to the Dart value.
  - The server: `app/constants/brand.py` `FOREST`. Every template reads it as
    the Jinja global `brand_forest` (CSS variables, favicons, inline SVG), and
    `branded_email_html` imports it.
  - `test/test_brand_green.py` reads `app_theme.dart` and fails when `FOREST`
    differs from the app's value. It also fails when any template, module or
    static file types the green or the former #1F5E3A, and when a template names
    a `brand_*` global that does not exist, since Jinja would render it empty.
    It renders the homepage, a web page, a share page, the help diagrams and the
    email.

**Consequences.**
- The emails, the homepage, the other web pages and the favicons turn the app's
  slightly lighter green. White text on it has a contrast of 6.27:1 instead of
  7.72:1, still above AA's 4.5:1.
- Changing `NtripiBrand.forest` now fails both tests until `FOREST` and the
  native and web copies follow, so a commit that moves the brand green has to
  show every copy moving with it.
- A backend deploy carries the website and the emails. The launch screens ship
  with the next app builds. iOS keeps a picture of an app's launch screen, so a
  phone that already had the app may keep showing the white one until the app
  is reinstalled.
- The homepage's phone mockup and the share layout still copy the app's other
  light-theme colours by hand. All of them matched on 2026-12-08, but nothing
  tests them ([backlog.md](backlog.md)).
- Not yet checked on a device: the background of Android 12's own splash
  ([web-and-platform.md](features/web-and-platform.md#known-gaps--todos)).

**Alternatives rejected.**
- **#1F5E3A, undoing the typo**: the original April green, darker, with better
  contrast. The owner kept the green the app has shown for five months.
- **A logo on the launch screen**: it could not sit exactly where the splash
  draws its own on every screen size and language, so it would jump at the
  first frame.
- **`flutter_native_splash`**: a generator and a dev dependency, to set one
  colour on three platforms.
- **A CSS-variable partial, as `_radius_tokens.html` is for corners**:
  data-URI favicons, SVG attributes and email styles cannot read a CSS
  variable, so the green would still be typed in those places. A Jinja global
  reaches all of them.

### 2026-12-08 — When Google sign-in can't run, the login screen also names a browser

Supersedes one decision of
[2026-12-08 — A failed Google sign-in says what happened and what to do](#2026-12-08--a-failed-google-sign-in-says-what-happened-and-what-to-do):
"email and password on login".

**Context.** An account created with Google has no password, and
forgot-password sends nothing to an account without one. On a device that
cannot run Google sign-in, the login message named only email and password, a
way in that account does not have. Only the help centre's troubleshooting
article named the one it does: Google sign-in in a browser, which needs no
Play services.

**Decision.** `googleSignInUnavailableLogin` reads "Sign in with your email and
password, or with Google in a browser at {address}", in all six languages.
`{address}` is the web app's host and path (`kWebAppUrl`, `$kApiBaseUrl/app`;
`ntripi.app/app` in a release build), written as text like the deletion page's
on the delete screen. One helper, `addressAsTyped` in
`core/api/api_endpoints.dart`, builds both addresses.

**Consequences.**
- One sentence serves both kinds of account: the login screen cannot know which
  one is trying.
- The app still cannot sign such an account in on that device; the browser is
  its way in.
- The help centre already said so in all six languages and is unchanged.
- Test: `test/widgets/google_sign_in_failures_test.dart`.

**Alternatives rejected.**
- **A separate sentence only for accounts created with Google** ("If you signed
  up with Google…"): longer, and the reader would have to work out that their
  account has no password.
- **Naming the help article instead of the address**: someone at the sign-in
  screen needs where to go, not where to read about it.

### 2026-12-09 — Every download on the web follows the store URLs

**Context.** Ntripi is on Google Play, but no download button on the web led
there. The web app's banner ("For a better experience, download the Ntripi
app.") showed its **Download** only for a build given `ANDROID_DOWNLOAD_URL`,
which the Dockerfile never passed, so production had no button. The homepage's
**Google Play**, **App Store** and **Download the App** opened the waitlist under
"Coming soon on iOS & Android", and the help centre's Download landed there too.
Only the share pages followed `PLAY_STORE_URL` / `APP_STORE_URL` (2026-10-18),
and the backlog already planned the homepage's turn.

**Decision.** The two settings are the one source for every download button on
the web; launch day for a store stays a variable change.
- **The homepage** reads `app_links.store_links(settings)`, as the share pages
  do. Each store button is its listing once set, else the waitlist. The badge
  has four states: coming soon on both, now on Android, now on iOS, or now on
  both (`home_coming_soon`, `home_now_on_android`, `home_now_on_ios`,
  `home_now_on_both`).
- **`/#get-the-app` decides on the homepage**, from `<html data-platform>`. A phone
  whose store is live leaves for it from `<head>` with `location.replace`. A
  computer, with a store live, is shown the two store buttons. Anyone else gets
  the waitlist. The help centre's Download, the share pages' **Get the app** on a
  computer and **Download the App** all go through it, so none of them needs the
  settings or the platform.
- **The web app reads the two URLs from its own `index.html`.** `_SPAStaticFiles`
  writes them into two `<meta>` tags at serve time, as it already wrote
  `GOOGLE_WEB_CLIENT_ID`. `downloadUrlFor` (`lib/core/api/store_links.dart`)
  sends Android to Google Play and iOS to the App Store, each only once live
  and only an https URL. A computer, or a store not yet live, goes to the
  homepage's `#get-the-app`. The banner, now `DownloadAppBanner`
  (`shared/widgets/download_app_banner.dart`), always shows Download.
- `ANDROID_DOWNLOAD_URL` is retired on both sides. The backend's setting had been
  read by nothing since the homepage lost its APK button.

**Consequences.**
- With `PLAY_STORE_URL` set, Google Play is offered on Android everywhere. An
  iPhone keeps the waitlist until `APP_STORE_URL` is set, and that change needs
  no deploy either.
- With neither set, every button is the waitlist, as before. The web app's
  banner now has a Download that opens it.
- The web app's tags and the server's names are a contract held by
  `test_web.py` and `store_links_test.dart`.
- Tests: `test_app_links.py` `TestHomepageStores`, `test_web.py`
  `TestStoreLinksInjection`, `store_links_test.dart`,
  `download_app_banner_test.dart`.

**Alternatives rejected.**
- **A `--dart-define` in the Dockerfile**: a second copy of the URL, and the web
  app and the site would disagree from a variable change until the next deploy.
- **The web app's Download always to `/#get-the-app`**: an extra page between an
  Android phone and the Play Store app. Chrome hands a tapped Play link to the
  store app; a script's redirect may stop at the Play web page.
- **Google Play for every visitor**: an iPhone cannot install from it. A phone
  is shown its own store only, as on the share pages.
- **A JSON config endpoint**: a request at every launch and a new public route
  to classify, for two strings `index.html` can carry.

### 2026-12-09 — Emailed links are limited per account, counted from `email_tokens`

**Context.** The password-reset and deletion-link requests were limited per IP
only (slowapi: forgot-password 3/hour, the deletion request 5/hour), in the
process's memory. Every deploy reset the count, and nothing stopped someone
asking from many connections for one address — an inbox flood under our name.
`POST /auth/forgot-password` also looked the address up and sent the email
inside the request, so a known password account answered as slowly as the mail
provider and an unknown address at once.

**Decision.** The owner's limits, per account: **at most 2 password-reset links
an hour and 5 in 24 hours, and at most 2 deletion links in 24 hours**. The
deletion link keeps its 1-hour life.
- **`email_token_service.within_limits(db, user_id, purpose, limits)`** is the
  one email-link limit. It counts the account's rows of that purpose in
  `email_tokens` younger than each window. Every emailed link is a row there and
  none is ever deleted (a retired link is only stamped used), so the rows are
  the record: no table, no migration, rolling windows, and a deploy resets
  nothing.
- **Over a limit, nothing is minted or sent, and the answer does not change.**
  The page and the API's 200 stay the same as for a sent link or an unknown
  address, so the limit never confirms that an account exists. The deletion
  page, the app's "check your email" text and both help blocks state the limit,
  so a third request that brings nothing is explained without saying why.
- **The sender reads the user row `FOR UPDATE` before counting**, so two
  requests for one account take turns; under READ COMMITTED the second count
  sees the first's committed link.
- **`forgot-password` sends from a background job**, like the deletion request:
  the route takes no database session, and `auth_service.send_password_reset`
  opens its own (`_session_factory`), never raises and never logs the address.
- The per-IP limits stay, unchanged, as the outer guard.

**Consequences.**
- No timing or content difference between an unknown address, a sent link and a
  limited request, on either route.
- A person who asks too often waits: up to an hour for a third reset link, a day
  for a sixth, a day for a third deletion link. The texts say so.
- Tests: `test_password_reset.py` (the third within the hour, the sixth within
  the day across connections, other purposes not counted, no session on the
  route, a failing provider), `test_account_deletion_web.py` (two a day, the
  window rolling).

**Alternatives rejected.**
- **Only changing slowapi's numbers**: per IP, so a typo'd first request would
  use up the day, people on one mobile network or office would share a count,
  and a deploy would reset it.
- **`reserve_within_limit` with a usage table**: built for counter columns and
  clock windows ("since midnight", not "the last 24 hours"), and two windows
  would mean two reservations that can half-succeed. The rows here already are
  the record.
- **A 429 for a limited account**: it would tell anyone that the address has an
  account.

### 2026-12-09 — Railway Pro, for scheduled database backups

**Context.** The owner asked whether Railway's Hobby plan was enough to publish.
It runs the app: one instance by design, images on R2 (not a Railway volume),
EU West, and usage above the included $5 is billed rather than cut off. But
Railway's staff say scheduled volume backups and restores are Pro-only, and the
project had no backup of its own — no `pg_dump` anywhere. Losing the Postgres
volume would lose every account and trip and the `rejected_csam` evidence rows
the law requires us to keep.

**Decision.** The workspace moves to **Pro** ($20 a month, $20 of usage
included). The Postgres service keeps **daily, weekly and monthly** backups
(kept 6, 27 and 89 days), switched on by hand — a database created on Hobby
starts with no schedule. A restore is proved once before launch with a logical
copy restored locally, never by a Railway restore on production, which mounts
the backup in place of the live volume.

**Consequences.**
- Logs are kept 30 days instead of 7, a deploy can be rolled back for 120 hours
  instead of 72, and the volume can grow past 5 GB.
- Railway's backups live with the volume: wiping it deletes them, and they go
  with the project or the account. An occasional encrypted `pg_dump` kept
  outside Railway is the owner's own insurance.
- A deleted account stays in backups until they expire (up to 89 days), and a
  restore brings back accounts deleted since the backup. The Privacy Policy does
  not mention backups yet (backlog).
- The API stays at **one replica** whatever the plan allows: the slowapi limits,
  the alert throttle and the sweep timer live in the process's memory.

**Alternatives rejected.**
- **Staying on Hobby**: no scheduled backups.
- **Hobby plus a nightly `pg_dump` to R2**: cheaper, but code and operations to
  keep working, and a restore path nobody exercises.

### 2026-12-09 — No Sign in with Apple button until it works

**Context.** App Review's first answer on the iOS submission was Guideline 2.1,
Information Needed. It asked for a screen recording on a physical iPhone,
starting at launch and covering sign-up, sign-in, account deletion, reporting
and blocking. It also asked about the app's purpose, demo access, outside
services, regions, regulation and In-App Purchase. Checking the answers against
the code found two problems:
- On an Apple device the login screen offered **Continue with Apple**, which
  only showed a "Coming soon" snackbar.
- The help centre said, in six languages, that you could sign up with Apple.

The recording starts on that screen, and a control that does nothing is a
standard 2.1 rejection.

**Decision.** (The owner's choice.) The button goes, and the recording is made
on a new build:
- `login_screen.dart` offers Google and email on every platform. Deleted with
  the button: `core/utils/apple_platform*.dart`, `NtripiBrand.appleFill` /
  `appleInk`, and the `comingSoon` string, which nothing else used.
- `test/widgets/login_sign_in_options_test.dart` holds the screen to Google and
  email on the host, iOS and macOS. It failed on the old code, since
  `flutter test` on a Mac drew the button.
- The help centre says two ways to sign up (`getting-started`,
  `sign-in-and-account-security`), in all six languages. The same pass moves
  Delete account from "under Security" to **Danger zone** in `app-settings`,
  `your-data-and-privacy` and `sign-in-and-account-security`. That is where the
  edit screen shows it; Security appears only on an account with a password.
  `sign-in-and-account-security` also stops making two promises the code has
  never kept: that an account created with Google can add a password later, and
  that Forgot password gives a new one to someone whose unverified password a
  Google sign-in dropped. Since 2026-06-21 the reset sender skips any account
  without a password. Whether that should change is an open question in
  `features/passwords-and-email.md`.
- The reply and App Review's Notes field name a demo account
  (`reviewer@ntripi.app`), and the services list names what production runs,
  translation included: OpenAI, with Azure as the backup, and "AI is used only
  for moderation and translation". Production runs with
  `TRANSLATION_PROVIDERS=openai,azure`. That was read from the API container's
  environment, because the Railway variables list the owner checked did not show
  it. Its `content_translations` holds 77 OpenAI translations (the latest
  2026-12-08) and 7 from Azure (the latest 2026-10-15).

**Consequences.**
- On iOS, people sign in with Google or email. No screen or help article offers
  a sign-in that does not exist.
- Guideline 4.8 is still open. Google sign-in with no private-email equivalent
  can still be refused, so Sign in with Apple is a planned item, with its cost
  written down in the backlog.
- Privacy Policy §10 and §11 still say "under Security" in six languages. The
  legal text waits for its next revision (backlog).
- There is no What's New entry: a button that never worked going away is not
  news. This is the same call as `79a0c39`.

**Alternatives rejected.**
- **Build Sign in with Apple before replying.** It needs a server flow, a new
  column, registration with Apple's email relay, token revocation on deletion,
  and legal and help text in six languages. The reply needed none of that.
- **Reply with the placeholder in place.** The recording would show a button
  that does nothing, and the reviewer would tap it.

### 2026-12-11 — Staging first, then production through a pull request

**Context.** Every push to `main` deployed to real users, so trying a change on a
server meant trying it on them, and no test ran before a deploy. A second Railway
environment alone would not have helped: the Dockerfile typed
`https://ntripi.app` into the web build, so a staging web app would have read and
written production. The repository is private on GitHub's free plan, which has no
branch rules for private repositories.

**Decision.** (The owner's choice.) One long-lived staging environment in the
same Railway project, deployed from `Dev`. `main` receives a change only through
a pull request from `Dev`, merged with a merge commit after the backend tests
pass.
- The web build takes its address from the build argument `SHARE_BASE_URL`, with
  no default, so an image without it fails to build instead of calling
  production.
- A GitHub Action runs the backend suite on the pull request and again on
  `main`. Railway's Wait for CI holds the production deploy on that second run,
  and a health check on `/health` holds back a version that cannot start.
- `SEARCH_INDEXING`, on by default, is off on staging: every answer then carries
  `X-Robots-Tag: noindex, nofollow`.
- A pre-push hook on the developer's machine refuses a push to `main`.
- `scripts/android.sh` and `ios.sh` run a phone against staging unless given
  `prod`.
- Staging has its own Postgres, photo bucket, R2 token and `SECRET_KEY`.

**Consequences.**
- A release takes two steps more, and the tests run twice for it.
- Nothing on GitHub stops a merge while the tests still run. Wait for CI is what
  keeps a failing version away from users.
- Staging is billed by use, and starts with no data: every migration runs there
  first, on a database of its own.
- A release that carries a migration cannot be rolled back with Railway's
  Rollback (backlog).
- The suite runs in parallel on GitHub, so a test's name may hold no random
  value. One did (`test_csam_takedown.py`), and it stopped the run before the
  first test.

**Alternatives rejected.**
- **An environment per pull request**: each one has another address, and Google
  sign-in, the photo bucket's CORS policy and the maps key all need a fixed one.
- **A second Railway project**: the same isolation, with the settings to keep in
  step by hand and no way to compare them side by side.
- **Paying for GitHub Pro to lock `main`**: worth it for a second developer. For
  one, the hook and Wait for CI cover the same mistakes.
- **A Railway variable `API_BASE_URL`**: always equal to `SHARE_BASE_URL`, and
  one more value to get wrong.
- **Production's address as the Dockerfile's default**: a staging build with the
  variable missing would look healthy and write to production.
- **Blocking crawlers in `robots.txt`, or a Cloudflare header rule**: a blocked
  crawler never reads the noindex, and a rule in a dashboard is not in the
  repository and has no test.

### 2026-12-12 — The API runs on Railway without a volume

**Context.** At a release on 2026-12-11, production gave no answer for about
25 s while the new version replaced the old one (17:40:05–17:40:30 GMT, watched
from outside). The API service still had a volume, `ntripi-volume`, mounted at
`/app/uploads` from when photos were stored on the server; with
`STORAGE_BACKEND=r2` the app never touches that folder. Railway's health-check
page explains the gap: "To prevent data corruption, we prevent multiple
deployments from being active and mounted to the same service. This means that
there will be a small amount of downtime when re-deploying a service that has a
volume attached, even if there is a healthcheck endpoint configured." So the
live version was stopped before the new one started, and the health check of the
[2026-12-11 entry](#2026-12-11--staging-first-then-production-through-a-pull-request)
could not hold back a version that cannot start: nothing was left running to
fall back to. Staging's API had a volume too.

**Decision.** Detach the volume from the API in both environments (2026-12-12),
and never attach one again. Nothing on it was in use: no stored photo address
pointed to `/uploads`. Detaching keeps the data; the volume itself stays until
the owner deletes it (backlog).

**Consequences.**
- Railway starts the new version beside the old one and switches only once
  `/health` answers. Staging proved both halves: a deploy with
  `SWEEP_INTERVAL_MINUTES=broken` failed at startup and Railway marked it
  failed, while the old version answered every check; the next deploy took over
  with no check unanswered.
- The deploy that the detach starts still has the gap, once: production's had
  about 25 s at 12:03 GMT. The four Redeploys after it, watched from outside
  (the last three with a check every second, 547 checks in all), left no check
  unanswered.
- The filesystem storage backend is for local development only, and the move to
  R2 is one-way (`media_pipeline_spec.md` §5).
- Nothing in the repository describes Railway's volumes, so no test can hold
  this: the rule is written in `CLAUDE.md` and [constraints.md](constraints.md).

**Alternatives rejected.**
- **Keeping the volume**: about 25 s without an answer on every deploy, variable
  change and restart, and no protection from a version that cannot start.
- **Railway's overlap and draining settings**: they act once the new version is
  active, and with a volume the old one is stopped before that.
- **Deleting the volume at once**: a deleted volume can be restored for 48 hours
  only, and a delete may reach both environments at once; detaching ended the
  gap without losing anything.

### 2026-12-13 — The homepage's waitlist is removed

**Context.** The homepage's waitlist (`POST /waitlist/join`, since 2026-05-16)
took an email address or a WhatsApp number from anyone who tapped a store button
before that store was live. A review against Moroccan Law 09-08 and the GDPR —
the owner will soon run Ntripi from Morocco — found that it collected contact
details with no notice at collection and no link to the privacy policy, that the
policy never mentioned it, and that nothing ever deleted a row (09-08 Arts. 5
and 3.1.e; GDPR Arts. 13 and 5(1)(e)). Android is on Google Play, and the iOS
app ships once Apple's review is done. The table was empty.

**Decision.** Remove it (the owner's choice): the form, the route, the
`waitlist` table (`5fb6421fc58a`), the `waitlist_contact_required` code and its
strings. A store not yet live now has no button anywhere on the web: the
homepage's hero and the share pages' badges show only live stores, which
supersedes the "waitlist for a store not yet live" half of the
[2026-12-09 entry](#2026-12-09--every-download-on-the-web-follows-the-store-urls).
Every link that names no store — the help centre's Download, the share pages'
**Get the app**, the web app's banner — still leads to `/#get-the-app`
(`app_links.GET_THE_APP_PATH`, renamed from `WAITLIST_PATH`), which is now the
hero: its badge says which store is live and which is coming soon.

**Consequences.**
- Nobody is told when the iOS app ships: the badge says "coming soon on iOS"
  until `APP_STORE_URL` is set, and then the App Store button appears with no
  deploy.
- The migration refuses while the table holds a row. The form stays live until
  the release that drops it, so a late sign-up stops that deploy (the running
  version stays) instead of being dropped unseen; the message gives the count,
  never an address.
- The web app's banner is unchanged: on an iPhone before `APP_STORE_URL` is
  set, its Download lands on the hero saying iOS is coming soon.
- The moderation exceptions go from seven to five, and the privacy policy needs
  no waitlist paragraph.
- `test_app_links.py` holds it: no store button for a store not yet live on the
  homepage or any share page, every live store in the HTML, no `openWaitlist`,
  and `POST /waitlist/join` answering 404.

**Alternatives rejected.**
- **Keeping the waitlist, with a notice and a purge**: a notice at collection,
  a privacy-policy paragraph in six languages, a retention period and a sweep
  purge, for a list that was empty and would have been used once.
- **Removing the form but keeping the table**: personal data with no purpose
  left. Keeping data no longer needed is the retention breach either way.
- **Hiding the web app's banner where there is nothing to download**: a second
  rule for one surface. The banner already leads where every link that names no
  store leads, and the gap closes when `APP_STORE_URL` is set.

### 2026-12-13 — A store not yet live keeps its button, which says the app is coming soon

**Context.** The [waitlist's removal](#2026-12-13--the-homepages-waitlist-is-removed)
took the button of a store not yet live away with it, on the homepage and the
share pages: an iPhone was shown a badge saying iOS is coming soon and no App
Store button at all. The owner asked for the button back as it was, with a
message saying the app is coming soon where the waitlist form used to open.

**Decision.** Every store keeps its button, live or not (the owner's choice),
which supersedes the "no button for a store not yet live" half of the
waitlist's entry; the removal itself stands. A store not yet live is marked
`data-coming-soon`, and a tap opens one native `<dialog>` where it was tapped:
"Coming soon", one sentence naming that store (`soon_ios`, `soon_android`, or
`soon_both` for a computer while neither is live) and **OK**. It asks for
nothing and sends nothing. `_app_links.html` holds it (`coming_soon_style` in
`<head>`, `coming_soon` in the body); the homepage and `_share_layout.html` each
render it once, and only while a store is not live. `/#get-the-app` is the
store buttons again (`.hero-downloads`) and decides as it did before the
removal, with the message where the form opened: a phone whose store is live
goes to it, a computer with a store live is shown the two buttons, anyone else
is told the app is coming soon. A share page's **Get the app**, on a phone whose
store is not live, opens the same message in place.

**Consequences.**
- On an iPhone before `APP_STORE_URL` is set, the App Store button — on the
  homepage, on a share page, or reached through the help centre's Download or
  the web app's banner — says the app is coming soon to the App Store. Launch
  day is still setting `APP_STORE_URL`, with no deploy: the button becomes a
  link, and the message is no longer rendered.
- The dialog carries only the sentences true today, so no page says a live
  store is coming soon, not even in hidden markup a crawler reads.
- Without JS, or in a browser with no `<dialog>`, a store not yet live is a
  link to `/#get-the-app`, as it was before the waitlist went.
- The homepage's `scroll-padding-top` (the sticky nav's 64 px, plus air) keeps
  an arrival at `#get-the-app` out from under the nav.
- What's New had kept saying an iPhone is asked for an email or a WhatsApp
  number (0.4.0, "Get Ntripi on Google Play"); in all six languages it now says
  the app is coming soon there and asks for neither.
- `test_app_links.py` holds it (`TestComingSoon` and the store tests): both
  buttons on every page with store buttons, `data-coming-soon` exactly on the
  stores not live, one dialog per page and none once both are live, only the
  true sentences, all six languages, no `<form>` or `<input>` on the homepage,
  and `POST /waitlist/join` still answering 404.

**Alternatives rejected.**
- **No button for a store not yet live** (the waitlist entry's rule): an iPhone
  had no way to the App Store at all, only a badge; the owner wanted the button.
- **Sending a share page's taps to the homepage, as its badges did while the
  waitlist lived there**: the form needed the homepage, the message does not,
  and the reader would leave the trip they were reading to learn one sentence.
- **A message that offers to tell you when**: that is the waitlist again, with
  the notice, the policy paragraph and the retention it lacked.

### 2026-12-13 — Every table has a stated retention period; old security-log rows and spent tokens go

**Context.** Checking Ntripi against Moroccan Law 09-08 (Art. 3.1.e) and the
GDPR (Art. 5(1)(e)) — personal data is kept no longer than its purpose needs —
found three tables that kept rows for as long as the account existed:
`security_audit_log` (the IP address and browser of every password event),
`refresh_tokens` (the browser of every sign-in, long after the session ended)
and `email_tokens` (every link ever emailed). Nothing listed how long each
table keeps its rows, so a new table could repeat it unnoticed.

**Decision.**
- **The sweep deletes a security-log row `SECURITY_LOG_RETENTION_DAYS` after the
  event** — a new setting, default 365, at least 1: long enough to answer a
  "was that me?" months later.
- **The sweep deletes a session or email-link token 30 days after it expires**
  (`token_util.EXPIRED_TOKEN_KEPT`; `refresh_token_service.purge_expired`,
  `email_token_service.purge_expired`).
  - Theft detection loses nothing: `rotate()` refuses an expired token before
    it reads `revoked_at`, so only an unexpired row can revoke a family, and the
    sweep never touches one. An unknown token and an expired one both answer
    401 `invalid_grant`.
  - The email-link limits lose nothing: their longest window is 24 hours, and
    `within_limits` raises on any window longer than `EXPIRED_TOKEN_KEPT`.
    This supersedes one clause of
    [the 2026-12-09 entry](#2026-12-09--emailed-links-are-limited-per-account-counted-from-email_tokens):
    a row is no longer kept forever, only long enough for every window that
    counts it.
- **`test_retention_coverage.py` classifies every table exactly once**:
  - purged after a period, naming the tests that prove it (13 tables);
  - deleted with its owner, checked as an ON DELETE CASCADE path to `users`
    (16 tables);
  - kept for a stated reason (5 tables).
  A new table fails the suite until it is classified, like
  `test_public_surface.py`.

**Consequences.**
- Writing the list found the place-search counters' purge untested; it has a
  test now (`test_places_proxy.py`).
- Three tables keep personal data with no end date: `moderation_log`,
  `content_reports` and `legal_escalations`. Their period is the owner's call,
  ideally with a lawyer; the test names them, and the backlog holds the item.
- Two purges run only when the next row is written: image moderation logs, and
  an anonymous reporter's IP hash. Moving them to the sweep is a backlog idea.
- Privacy §10 still says account data is kept until it is deleted, which stays
  true: these rows now go sooner. The next policy version states the periods.

**Alternatives rejected.**
- **A setting for the 30 days**: it is a margin past a token's expiry, not a
  policy choice, and the email-link limits depend on it; a constant beside the
  token helpers keeps the two together.
- **Deleting a token as soon as it expires**: support could no longer see the
  browser of a session that ended yesterday, or answer "I asked for a link
  last week"; a month costs little.
- **Listing retention in the docs only**: a list nothing checks drifts the first
  time someone adds a table.

### 2026-12-13 — The privacy policy names who runs Ntripi, and its rights say how they really work (2.7)

**Context.** Checked against Moroccan Law 09-08 (Art. 5) and the GDPR's
information duties (Arts. 12–13), Privacy 2.6:
- named no operator ("Ntripi is the operator");
- promised an in-app export that never existed;
- gave no reply time and named no authority to complain to;
- said unread notifications are kept, although the sweep deletes them after a
  year.
It also left out the security log and the session records, and the periods
the sweep has kept them for since
[the retention entry](#2026-12-13--every-table-has-a-stated-retention-period-old-security-log-rows-and-spent-tokens-go).

**Decision.** The owner's answers:
- §1 names **Ismail KARROUD** as the person who runs Ntripi and is the
  controller. The contact stays **privacy@ntripi.app alone**: no postal address
  on the site, and no personal mailbox.
- §11 says what the app does: see, correct and delete; delete the account in
  the app or at ntripi.app/delete-account. Everything else goes to privacy@:
  - a copy of the data;
  - corrections to the email address, username or date of birth;
  - restriction and objection.
  Requests are **free and answered within one month**, two more for a complex
  one, with notice inside the first.
- A complaint goes to the **Belgian Data Protection Authority**, named because
  Ntripi is run from Belgium, or to the authority where the user lives or
  works. Naming it does not conflict with a CNDP filing, which describes the
  processing to be run from Morocco. At the move, the CNDP takes Belgium's
  place ([backlog.md](backlog.md)).
- §2 and §10 add the security log and the session records, with their periods,
  and correct what they said about unread notifications.
- Version 2.7. The Terms do not change, so nobody is asked to accept again. The
  help article and What's New say the same in six languages.

**Consequences.**
- Two tests hold every language: no in-app export; and the operator,
  privacy@ntripi.app and the Belgian authority named.
- The operator's name is public on the site in six languages, which the GDPR
  requires (the controller's identity).
- The CNDP filing will still need a street address; the policy does not.

**Alternatives rejected.**
- **The owner's personal email address as the contact**: privacy@ already
  reaches them, and an address on a public page draws spam.
- **A postal address on the site**: the GDPR asks for the controller's contact
  details, which the email address gives; the owner chose not to publish one.
- **Naming no authority, only "your country's"**: true, but less useful. The
  Belgian authority is the competent one while Ntripi is run from Belgium.

### 2026-12-13 — The email address changes in the app: both addresses agree, or a 7-day wait

**Context.** Nobody could correct their own email address; only privacy@ could
(Privacy 2.7 §11). The GDPR (Art. 16) and Moroccan Law 09-08 (Art. 8, within 10
days) give a right to correction. Changing an account's address is also the
classic takeover step: whoever holds the address holds the password resets.

**Decision.** The owner's design:
- **Both addresses agree.** The old address approves and the new one confirms,
  each from its own link, within 24 hours.
- **The old inbox is lost: a 7-day wait.** The old address is told and can
  cancel, and so can the app; then the new address gets its link.
- **Limits:** two requests a day, one completed change a day.
- **Re-authentication first**, through `user_service.reauthenticate`, now
  shared with account deletion.
- **The old address only ever sees the new one masked** (`n***@example.com`).
- **What a change does:**
  - the new address becomes verified;
  - the links that went to the old address are retired;
  - both addresses are told;
  - sessions stay signed in.
- **How it is built:**
  - `email_change_service` is the only code that changes `users.email`;
  - its links are `email_tokens` rows (`email_change_old`, `email_change_new`)
    tied to an `email_change_requests` row;
  - the sweep sends the `wait`-mode link, and deletes requests 30 days after
    they close.
- This entry is the backend (E1). The app's screen and Privacy 2.8 follow.

**Consequences.**
- The deletion route's re-authentication moved into `user_service.reauthenticate`
  unchanged; tests that fake Google's check now patch `user_service`.
- The security log gains three events. Privacy §2 names them in 2.8, with the
  screen.
- `_deletion_message` became `_message_page`, and its template `message.html`,
  shared by both flows.
- The ASCII-only email check moved to `validators/email.py`, shared by sign-up,
  the password reset and the email change.

**Alternatives rejected.**
- **Confirming the new address only**, the common pattern: a leaked password
  would be enough to take the account. The old inbox is the owner's alarm.
- **No change without the old inbox**: someone who lost it would depend on
  privacy@. The wait gives the real owner a week to see the warning and cancel.
- **Signing out every session after a change**: the owner's own devices would be
  signed out by their own change. The two emails are the alarm instead.
- **A silent limit, like the password reset's**: that one hides whether an
  address has an account from anyone who types it. Here the person is signed in
  and asking about their own account, so the 429 says so.
- **The pending address on `users`**: a row of its own keeps the request's
  state and its links together, and the sweep can delete it.

### 2026-12-13 — The email change in the app; the policy names the screen's own labels (Privacy 2.8)

**Context.** The backend for the email change shipped earlier the same day
([the email-change entry](#2026-12-13--the-email-address-changes-in-the-app-both-addresses-agree-or-a-7-day-wait)).
Privacy 2.7 §11 still sent email corrections to privacy@, and §10–11 put Delete
account "under Security", a section the edit screen had stopped using for it,
and showed only on password accounts.

**Decision.**
- **The Security section of the profile editor shows on every account**, with an
  **Email address** row: the address, or "Changing to …" while a change is open.
  Change password stays on password accounts only. Both rows are the shared
  `EditorialRow`, no longer a hand-built row.
- **`ChangeEmailScreen`** (`/settings/change-email`):
  - re-authenticates as the delete-account screen does;
  - shows the change in progress, which it reads again on opening and on the
    app's resume, since the change completes in a browser;
  - cancels behind a confirm dialog.
- **Privacy 2.8:**
  - §11 sends the address change to the app; privacy@ keeps the username and
    date-of-birth corrections;
  - §2 and §10 add the email-change events and how long a request is kept;
  - §10–11 put Delete account under Danger zone.
- **`test_privacy_names_the_apps_own_labels`** reads the app's `.arb` files and
  fails a language whose policy does not name the screen's labels. It found the
  Chinese policy quoting 删除账户 where the button says 删除账号.

**Consequences.**
- The help centre answers "How do I change my email address?" in six
  languages, and What's New has the entry.
- The backlog item on "under Security" is done. The sentence on backups, waiting
  on counsel, stays out.

**Alternatives rejected.**
- **A new "Account" section for the email row**: Security already holds what
  proves who you are, and a section on every account costs nothing.
- **Checking the labels by eye at each revision**: the "under Security" mistake
  survived three policy versions that way.

### 2026-12-13 — A completed email change signs every session out, at once

**Context.** The email change kept every session signed in
([the email-change entry](#2026-12-13--the-email-address-changes-in-the-app-both-addresses-agree-or-a-7-day-wait)).
The owner asked for the opposite: once both addresses confirm, every open
session ends, and the old address no longer signs in, before or after the new
one does. Revoking the refresh tokens, as the password reset does, ends a device
only when it next renews its session. Its access token keeps working until it
expires: 15 minutes by default, 24 hours in the Railway list `CLAUDE.md` gives.

**Decision.** This supersedes "sessions stay signed in" in that entry.
- **`users.session_version`** (migration `e7603efc783c`, default 0) is written
  into every access token as the `sv` claim.
- **`get_current_user` refuses a token whose `sv` is older**, with the codeless 401
  of an expired token. The app then renews, which the revoked refresh token
  refuses, and signs out.
- **`user_service.sign_out_everywhere`** is the one way to end every session:
  - `session_version` goes up, by an atomic UPDATE;
  - every refresh token is revoked;
  - the push registrations go, since no signed-in device remains.
- **The email change calls it** when both ends agree. Nothing is signed out
  while the change waits.
- **The admin dashboard's cookie carries `sv` too**, checked on every page, so
  an admin's open dashboard (12 hours, `ADMIN_SESSION_EXPIRE_MINUTES`) ends with
  the rest. Pinned in `test_admin_auth.py`.
- **Login matches the email exactly**, so the old address no longer signs in.
  Pinned by `TestSignOut` in `test_email_change.py`, which fails without the
  call. The emails, the page, the app's intro and the help answer say it.

**Consequences.**
- The access token claims are `{sub, exp, iat, sv}`, still with no `scope`.
- A token made before the claim existed reads as version 0, which every
  account started at, so the deploy signs nobody out.
- Token renewal reads the account row, to put its version in the new token.
- The password reset still ends sessions only at their next renewal. The
  backlog holds it for the owner to decide.

**Alternatives rejected.**
- **Revoking the refresh tokens alone**: each device keeps working until its
  access token expires.
- **A cutoff time instead of a version**: token times are whole seconds, so a
  token made in the same second as the change, the test's or a quick sign-in
  again, falls on the wrong side either way.
- **Checking the refresh-token family on every request**: one more query on
  every authenticated request, where the version needs none; the account row is
  already read.

### 2026-12-14 — A completed email change ends the Google sign-in too

**Context.** The owner found that after a completed email change, "Continue
with Google" with the old address's Google account still opened the account.
It stopped only once Google with the new address had signed in. Google sign-in
finds an account by the Google account's ID (`users.google_sub`,
`auth_service.login_or_register_google` step 1), never by its address.
`email_change_service._apply` changed the address and kept the ID. Step 2,
which links by address, then replaced the ID at the new Google account's first
sign-in. The
[sign-out entry](#2026-12-13--a-completed-email-change-signs-every-session-out-at-once)
said the old address no longer signs in, but its test checked email and
password only, and `google-sign-in.md` described the old Google account working
after a change as normal. The owner called it a bug.

**Decision.** This completes "the old address no longer signs in" in that entry.
- **`_apply` clears `google_sub`** in the same commit as the address. From the
  change on, the old Google account finds no account: the app offers it a new
  one ("You're creating a new Ntripi account"), and Cancel creates nothing.
- **Google with the new address links itself** at its first sign-in, through
  step 2 as before: the address matches, and both Google and the change have
  verified it. A password stays.
- **An account that signed in with Google alone** is then left with neither a
  password nor Google. `auth_service.send_password_reset` now sends it the
  reset link, and the password it sets is its way back in (the owner's
  choice). An account linked to Google with no password still gets nothing.
- **The person is told**, only when the account had Google: before, under the
  change-email form's intro; after, on the last link's page and in the new
  address's email. Each says one of two things: sign in with your password, or,
  without one, choose a password with "Forgot password?".

**Consequences.**
- Nothing about the old Google account is kept. It can sign up like any
  unknown Google account, with the old address, which is now free.
- No production account needs a fix: the email change has not reached `main`.
  On staging, an account changed before this fix keeps the link it has now.
- Tests: `TestGoogle` in `test_email_change.py` (the old Google account before
  and after the new one signs in; a Google-only account's password through
  forgot-password; the words) and `change_email_screen_test.dart`. Each fails
  without its fix.
- Help centre: `sign-in-and-account-security` (the intro, `forgot-password`,
  `changing-email`) and the 0.4.0 entry, in six languages.

**Alternatives rejected.**
- **Checking the token's address in step 1** instead of clearing the link: the
  old Google account would still match by its ID and need a refusal of its
  own, and a Google account whose address changes at Google would stop signing
  in.
- **Refusing the old Google account with a message of its own**: Ntripi would
  have to keep the old Google ID to recognise it.
- **A password on the new address's confirmation page**, for an account without
  one: the password would have to wait on the request until both addresses
  agree, and it would be asked even when the new address is a Google account.
- **Keeping the Google link for accounts without a password**: the old address
  would go on signing in for exactly the accounts that use Google.

### 2026-12-14 — A moderator can correct a date of birth; a date under 16 suspends the account, and the sweep deletes it 30 days later

**Context.** A date of birth was "never overwritten": a declaration of record,
which re-declaring on demand would defeat (the age-gate entries). Moroccan Law
09-08 (Art. 8) and the GDPR (Art. 16) give a right to have it corrected, and
until now only an email to privacy@ did. The owner chose a request in the app,
decided by a moderator, with no proof of age ever asked, and a date under 16
shown with a warning the person must confirm, then marked for the moderator.
The plan said such an account would be suspended, but the privacy policy
promises to remove a child's account, and a suspended account keeps all its
data.

**Decision.** This narrows "an existing date is never overwritten" to: except a
correction a moderator approves.
- **`dob_correction_service`** owns it, with `dob_correction_requests` (migration
  `c69ed48493ec`): one pending request per account, a new one cancelling it, at
  most 2 a day (429 `dob_correction_limited`, the owner's choice).
- **Approve** sets the date and `dob_source` `corrected`; **Decline** changes
  nothing. No proof of age is asked: the moderator approves an obvious typo and
  declines when unsure.
- **A date under 16 is never approved.** It needs `confirm_under_minimum_age`
  (400 `underage_confirmation_required` without), and the age is checked again
  on the day of the decision.
- **Its Suspend** goes through `admin_service.suspend_account`, now the shared
  steps of `ban_user`, and **the sweep deletes the account 30 days later**
  (`erase_underage`, through `account_service.erase_account`, which blocks the
  address from signing up again) — the owner's choice over suspending only or
  deleting at once. A restored account stays (its request becomes `restored`);
  an appeal waiting or a legal hold makes the sweep ask again. The account keeps
  its old date while suspended, so a restore never leaves an active account
  holding a date under 16.
- **A suspension ends only through `admin_service.reactivate_account`**, the
  twin of `deactivate_account`, which the unban and an appeal that lifts a ban
  now share. It marks an under-age request `restored` at once: marked by the
  sweep instead, a restore and a new suspension inside the 30 days would still
  have deleted the account.
- **The person is emailed each decision in their language**: approved,
  declined, suspended (with the appeal link), deleted.

**Consequences.**
- `UserPrivateProfile` gains `dob_source`, last, for the app's screen.
- The requests are kept with the account and deleted with it (`WITH_OWNER`).
- `email_service` gains `Mail`, `send_mails` and `web_app_link`, which the email
  change and the appeal email had as private copies; the date-of-birth shape
  check moves to `validators/date_of_birth.py`.
- The sweep's answer gains `underage_erasures`, appended last.
- The app's screen, Privacy 2.9 and the help centre follow in D2; until then
  the four new codes are unmapped.
- Tests: `test_dob_correction.py` (23), each rule proven to fail without its
  check; `test_retention_coverage.py` classifies the table.

**Alternatives rejected.**
- **Asking for proof of age** (an ID copy): a processing activity of its own,
  which the CNDP calls "manifestly excessive" outside specific needs.
- **Suspending only**: a child's data would stay until someone deleted the
  account, against the policy's promise to remove it.
- **Deleting at once**: a mistaken date could not be appealed.
- **Writing the under-16 date onto the suspended account**: an appeal that
  restores the account would leave an active account holding it.
- **Writing the deletion to `moderation_log`**: its actions are a fixed list,
  and the suspension's `ban` row already stays as the record.

### 2026-12-14 — The date-of-birth correction in the app; Privacy 2.9

**Context.** D1 gave the date-of-birth correction its backend and moderator
page ([the D1 entry](#2026-12-14--a-moderator-can-correct-a-date-of-birth-a-date-under-16-suspends-the-account-and-the-sweep-deletes-it-30-days-later));
no screen asked for one, and the policy still sent the correction to privacy@
and said nothing of an under-16 account's deletion.

**Decision.**
- **A Date of birth row in Security**, on every account that has a date,
  opening `DateOfBirthScreen` (`/settings/date-of-birth`): the date and where it
  came from, the last decision, and the form — or, while a request waits, the
  date asked for and Withdraw.
- **A date under 16 is sent only after a warning the person confirms**: the
  account is suspended and deleted 30 days later unless they appeal. Confirming
  sends `confirm_under_minimum_age`, the server's half of the same warning.
  `DateOfBirthField` gains `refuseUnderMinimumAge`, false on this screen only:
  everywhere else a date under 16 is refused on the spot.
- **Privacy 2.9**, six languages: §11 says the correction is asked for in the
  app (Security, Date of birth), checked by a person with no proof of age, and
  that a date under 16 suspends the account and deletes it after 30 days unless
  the person appeals; privacy@ keeps only the username correction. §2 adds the
  corrected source and that a request is kept with the account; §10 the
  requests' retention and the under-16 deletion. No ToS bump.
- **Help centre**, six languages: the age answer, the requests answer, "what
  is stored", and What's New 0.4.0.

**Consequences.**
- The four codes are localized; the unmapped list is back to 13.
- `test_privacy_names_the_apps_own_labels` reads the row's label
  (`dobCorrectionTitle`) too.
- `formatBirthDate` and `FormErrorBox` are shared; the change-email screen's
  private error box is gone.
- `kUnderageErasureDays` and `kMinimumAge` are held equal to the server's by
  `test_dob_correction.py`, which reads the Dart source.
- Tests: `date_of_birth_screen_test.dart` (10), two Security-row cases in
  `my_profile_screen_test.dart`, `api_error_codes_test.dart`; the field
  accepting a date under 16, the warning and the same-date check are each
  proven to fail without their code.

**Alternatives rejected.**
- **Refusing a date under 16 in the field**, as the other three places do: the
  person may be telling the truth, and the policy promises to remove a child's
  account, not to keep it behind a refusal.
- **Sending a date under 16 without a warning**: the person would lose their
  account over a mistyped year.
- **Keeping the correction at privacy@**: an email per typo, answered by hand,
  where the app can say what happens next.

### 2026-12-14 — A person's photo opens their profile; yours opens your Profile tab

**Context.** The owner asked that wherever a profile photo is shown, a tap on it
opens that person's profile. Most photos opened nothing: a trip's owner on a
feed card, a Shared card and the trip page, a notification's sender, a follow
request, the editors list and the "is editing" banner. The rows that did open a
profile — a review, a follow list — pushed `/profile/<id>` whatever the id, so
your own row showed a stranger's view of you, with a Follow button the server
refuses (`cannot_follow_self`). Each surface drew its photo its own way: the
trip page by hand, the rest through `UserAvatar` or `AvatarInitials`, which did
not know whose photo they drew.

**Decision.**
- **One way to open a profile from a person**: `openProfile(context, userId,
  {base})` (`features/profile/presentation/open_profile.dart`). Someone else's
  is pushed at `/profile/<id>` — at `/search/profile/<id>` from the Search tab,
  which keeps the bar. **Your own opens your Profile tab** (`go('/profile/me')`,
  the owner's choice); from a full-screen page such as a trip, that page is
  left behind. It knows who you are from `myProfileProvider` only when that is
  already loaded, so a tap sends no request.
- **The photo is the tap target.** `UserAvatar`, `AvatarInitials` and
  `OwnerAttributionRow` take a **required, nullable** `userId`; `OpensProfile`
  turns it into a tap target read out as a "View profile" button — a ripple
  over a photo alone, or photo and name as one target in an owner's row.
  Required, so the compiler makes every call site decide; a null carries its
  reason on its line.
- **Where a photo opens nothing**: the profile's own photo (it opens full
  screen), the edit form's (a tap changes it), the add-editor dialog (a tap adds
  the person), Blocked accounts (a blocked profile cannot be opened), a deleted
  account, and a photo inside a row that opens the profile itself.
- **In a notification the photo opens the sender**; the rest of the row still
  opens what the notification is about.
- `test/profile_photo_guard_test.dart` fails on a `CircleAvatar` with a picture
  anywhere but `UserAvatar`, so a new photo cannot skip the rule.

**Consequences.**
- Your own review, your row in someone else's follow list and your account
  found by a search open your Profile tab, no longer the stranger's view.
- The trip page's owner row is drawn with `AvatarInitials` (`size: 36`): with no
  photo it shows the name's initials on the colours the feed already uses,
  where it showed one letter on `nt.mist`.
- `AvatarInitials` split a name on single spaces, and a display name may hold
  two in a row (the server trims only its ends): the empty word between them
  threw a RangeError and the feed card failed to build. It now splits on any
  run of spaces and takes whole characters (`avatar_initials_test.dart`).
- New string `openProfileTooltip` ("View profile") in the six languages.
- Tests: `profile_photo_opens_profile_test.dart` — the self-branch tests fail
  without the self check, the tap tests without the tap target — and the guard,
  which fails on the trip page's former hand-drawn photo.
- Help centre: `follow-and-private-accounts` and the 0.4.0 entry, in six
  languages.

**Alternatives rejected.**
- **Pushing your own profile like anyone else's** (`/profile/me` over the
  current page): from a root-level page such as a trip, its settings rows push
  routes inside the tab shell, and go_router appends a second shell whose
  navigator keys collide (`navigation_ext.dart`).
- **Your own photo opening nothing**: the same photo would answer for everyone
  but you, with nothing on screen to say why.
- **An optional `userId`, null by default**: a call site that forgets it still
  compiles and opens nothing, which is where seven surfaces stood.
- **The whole notification row opening the sender**: the row opens what
  happened (the rating, the request); only the photo is the person.

### 2026-12-14 — The feed opens on Top

**Context.** The owner asked that the feed open on the top trips rather than
the most recent. `FeedSortNotifier` started on Recent, and the sort was not
among the providers reset between accounts, so a choice of Recent outlived a
sign-out.

**Decision.**
- **The app opens the feed on Top** (`FeedSortNotifier.build`): best-rated
  first, Recent one tap away. Only the app's start changes: `GET
  /itineraries/feed` keeps `recent` as its own default, and the app always
  sends `sort`, so installed builds open as before until they update.
- **Always Top, with no fallback** (the owner's choice). While no trip has
  `FEED_TOP_MIN_RATINGS` ratings (3 by default), Top is empty and says so
  ("Not enough rated trips yet — check Recent.").
- **`feedSortProvider` is reset with every account's data**
  (`_userScopedProviders`), so whoever signs in next opens on Top too.

**Consequences.**
- A young catalogue can open on an empty feed. Lowering
  `FEED_TOP_MIN_RATINGS` on Railway is the lever, with no release.
- Tests: `feed_default_sort_test.dart` — the first request asks for Top, Recent
  is one tap away, an empty Top stays on Top, and a new sign-in starts on Top.
  Each fails without its change.
- Help centre: `save-trips-and-find-new-ones` (`top-vs-recent`) and the 0.4.0
  entry, in six languages.

**Alternatives rejected.**
- **Falling back to Recent when Top is empty**: the reader would be told the
  feed opens on Top and see something else, with nothing on screen saying why.
- **Changing the endpoint's default instead**: installed builds always send
  `sort`, so it would change nothing for them, and it would change the API's
  answer for any caller relying on the default.
- **Remembering the reader's last choice across launches**: the owner asked
  for Top as what the feed opens on; a remembered Recent would undo that from
  the second launch on.

### 2026-12-15 — "Forgot password?" answers an account without a password, in the app's language

**Context.** The owner reported that "Forgot password?" never reached their
Gmail and asked whether that was a feature or a bug. Their account was made
with Google: `send_password_reset` sent nothing to an account linked to Google
with no password, by a rule as old as the feature ("Google-only accounts have
none"), while the screen said a link was on its way. The silence read as a
bug. It also left a documented gap: a Google-only account on a phone that
cannot run Google sign-in had no way in but a browser. And every reset email
was English: the request carried the address alone.

**Decision.**
- **Every active account gets a link** (the owner's choice over an email that
  only says "sign in with Google"). With a password, the reset email; without,
  "Choose a password", worded for the case — the account signs in with Google
  and needs none (the email quotes the sign-in screen's own "Continue with
  Google"), or it lost Google with an email change. The password sits beside
  Google; both sign in. Unknown, suspended and over-the-limit addresses stay
  silent, as before.
- **In the app's language.** `ForgotPasswordRequest.lang` (optional; missing or
  unknown → English, so installed builds get today's email), six languages in
  `app/i18n.py`, `&lang=` on the link so the reset page follows.

**Consequences.**
- Reverses "an account linked to Google without a password gets nothing"
  ([the 2026-12-14 entry](#2026-12-14--a-completed-email-change-ends-the-google-sign-in-too)).
  The gap in `google-sign-in.md` is closed: a phone without Google sign-in
  takes the password.
- The three emails share the reset limits (2 an hour, 5 a day) and the
  30-minute single-use link.
- Help centre, six languages: `sign-in-and-account-security` (intro,
  `#forgot-password`), `troubleshooting#google-unavailable`, What's New 0.4.0.
- Tests: `test_password_reset.py` (the Google account's link and the password
  it sets, the language, English for no or an unknown language, the shared
  limit), `TestGoogle` in `test_email_change.py`, and
  `test/widgets/forgot_password_screen_test.dart`; the old rule and an ignored
  language each fail them.

**Alternatives rejected.**
- **An email that only says the account signs in with Google**: it ends the
  silence but leaves a phone without Google sign-in with no way in.
- **Telling the screen which case applied**: the answer must not say whether an
  address has an account, or how it signs in.

### 2026-12-15 — Moderation records end five years after what they concern is gone; Privacy 2.10

**Context.** Privacy §10 kept moderation decisions "without a time limit", with
the reports behind them, a moderator's copy of what they were about — a
deleted account's email address and username — and the photos kept as evidence
at an erasure. The GDPR (Art. 5(1)(e)) and Moroccan Law 09-08 (Art. 3.1.e;
keeping data past its period is an offence, Art. 55) ask for a period. Asked how
many years, the owner chose a variable they can change like a request limit
(step 4 of the Morocco plan). Two smaller purges — image-check records after 90
days, a reporter's IP hash after a day — ran only on the next scan or report,
so a quiet week kept them past the periods the policy states.

**Decision.**
- **While an account, trip or review exists, its records stay with it**
  (Account status, appeals, repeat offences). **Once it is gone**, the sweep
  deletes its `moderation_log` rows, the `content_reports` about it and a trip's
  cover kept as evidence, **`MODERATION_RECORD_RETENTION_YEARS` after the newest
  decision or report about it** (`_purge_moderation_records`). "Gone" is
  `target_type` + `target_id` naming no row; the clock is the newest of a row's
  `created_at` and a report's `resolved_at`.
- **Whatever a legal escalation names stays**, open or closed, and so does a
  report an escalation points at (`report_id` is SET NULL on delete): every
  escalation is a possible child-safety offence, and how long that evidence
  lives is the lawyer's question in the Morocco entry. The known-illegal-image
  match records stay as before.
- **The variable is bounded by the policy.** Privacy 2.10 promises "at the
  latest five years" (`privacy.MODERATION_RECORDS_MAX_YEARS`); the variable
  (default 5, at least 1) may be lower and the policy stays true, and a higher
  one refuses startup — data already kept was promised the shorter period, so
  raising it is a new policy version first.
- **The sweep runs the two next-write purges too**
  (`moderation_service.purge_expired_logs`,
  `report_service.scrub_expired_ip_hashes`).
- **The storage keys have one builder each** (`app/storage/keys.py`): the purge
  would have been the fifth copy of the trip-cover key, so all thirteen inline
  copies of the three key shapes went.

**Consequences.**
- Privacy 2.10, six languages: §10's moderation paragraph and §8's report
  sentence. Help: `your-data-and-privacy#what-deletion-keeps` (also on
  `/delete-account`) and What's New 0.4.0, six languages. `/admin/log` and the
  admin itinerary page say how long a snapshot lasts.
- `test_retention_coverage.py`: `moderation_log` and `content_reports` move from
  KEPT to PURGED; five sweep counters are appended.
- The purge flushes first and its bulk statements skip in-session
  reconciliation: a test found that a report the SLA step had just closed was
  deleted under the session's pending write and the whole sweep failed on
  commit, and SQLAlchemy's in-Python date comparison raised on SQLite's naive
  datetimes.
- Production: nothing is old enough to go yet; the first deletions come five
  years after the first erasures.
- Tests: `test_moderation_record_retention.py` (the rule, the clock, the
  escalation holds, the variable and its bound, the six policy texts, the
  admin page, the two purges); eight rules each proven to fail its test when
  removed.

**Alternatives rejected.**
- **A number typed into the policy only**: the owner wants to change it without
  a release; a variable the policy could silently contradict would be worse.
- **Rendering the configured number into the policy**: the policy's version and
  date would not move when the period did, and a longer period is a change
  people must be told about.
- **Clearing only the copy (`content_snapshot`) and keeping the rows**: the
  `reason` keeps personal data too (an appeal's own words, an operator's note),
  and a row about something gone serves nothing after the period.
- **Counting from the decision regardless of whether the target exists**: an
  account's own history (warnings, appeals) would vanish while it is still in
  use.

### 2026-12-15 — Law 09-08 as a project skill; the record of processing and the CNDP filing kit

**Context.** Steps 5 and 6 of the Morocco plan: Ntripi needs a record of its
processing (GDPR Art. 30, required now) whose content is also what the CNDP
declaration asks for (Law 09-08 Art. 15), and a way to file it before the move.
The owner asked that the law itself be in the `.claude` folder, so that Claude
reads it before a change and Ntripi stays legal.

**Decision.**
- **The law is a project skill**, `.claude/skills/moroccan-law-09-08/`: the
  French text of Articles 1–67 word for word (extracted from the PDF the owner
  supplied: 9,273 words, every one checked against the PDF, and Articles 31–67
  against the owner's pasted copy), the CNDP's two forms decoded once
  (`cndp-forms.md`), and `SKILL.md` — when the law applies, where Ntripi's
  compliance lives, an English map of the articles, a checklist for a change
  that touches personal data, and the questions for a Moroccan lawyer. A skill,
  not a plain file, because Claude Code offers a skill by its description: a
  personal-data change brings the law up without anyone remembering it exists.
  `CLAUDE.md`'s "before any feature work" list points to it.
- **One register serves both laws**: `docs/reference/processing-register.md`,
  in the order of the CNDP's standard declaration (F-211) with its French labels
  — the controller, twelve processing activities, the processors (named exactly
  as Privacy §5 names them) and transfers, every table's retention, the security
  measures in F-211 §IX's rows, and the filing kit (F-211, F-118 per recipient
  abroad, the attachments, the numbers, the lawyer, and the policy edits after
  the receipt).
- **Held to the code** by `test_processing_register.py`: every table in the
  models and every processor Privacy §5 names must appear in it.

**Consequences.**
- A new table or processor fails the suite until the register says what it
  holds and who receives it; `docs/README.md`, `CLAUDE.md` and
  `constraints.md` say a new purpose, data category or retention period goes
  there in the same change.
- What only the owner knows (regions, DPAs, two-factor sign-in, disk
  encryption, mailbox retention) is under the register's OPEN QUESTIONS, not
  guessed.
- The filing itself, the lawyer and the DPAs stay the owner's; the policy edits
  after the receipt stay in the backlog's Morocco entry.

**Alternatives rejected.**
- **The law as a plain file in `.claude/`**: read only by someone who already
  knows it is there.
- **A translated law**: the French text is the one the CNDP and a lawyer read;
  an English map points into it instead of replacing it.
- **Separate documents for the GDPR record and the CNDP declaration**: the same
  facts in two places drift apart; the F-211 order serves both.

### 2026-12-17 — The rules split by area: a short root `CLAUDE.md`, and rule files that load with their code

Supersedes the rejected alternative "per-directory convention files" of
[2026-04-23 — `CLAUDE.md` as the conventions file, and a portability rule set](#2026-04-23--claudemd-as-the-conventions-file-and-a-portability-rule-set).

**Context.** `CLAUDE.md` had grown to 1,447 lines and 253,768 characters (about
60–70k tokens), all of it loaded into every session: 12k characters in May, 134k
in September, 254k in December, across 132 commits. Each feature added its rules
to the one file, often twice — a section, then a "What NOT To Do" bullet saying
it again (360 bullets, about 72% restating a rule above them). Anthropic's
guidance for these files is under 200 lines, because a longer file costs context
and lowers adherence: most of every session's context was rules for other areas,
and their length weakened the ones that applied. The 2026-04-23 entry rejected
per-directory files because an agent reads the root first; Claude Code now loads
a path-scoped rule file by itself when a file it covers is opened.

**Decision.**
- **The root keeps only what holds for every change**: the overview, the
  docs-first workflow, the tech stack, portability, code comments, the
  help-centre rule (its how-to moved to `help-centre.md`) and the ten
  "Do NOT"s that hold everywhere — plus a table of the rule files. 168 lines,
  12,069 characters.
- **Everything else moved word for word into 18 files in `.claude/rules/`**,
  one per area. Each opens with a `paths:` list of globs, and Claude Code loads
  it when it reads, writes or edits a matching file. `backend/core.md` and
  `flutter/core.md` cover every file of their side, so any backend or Flutter
  file brings at least its side's core.
- **Two new lines in the root**: read the rule file of each area a change
  touches before planning it (a plan is made before the code is opened); a new
  rule goes in the file whose `paths` cover the code it governs, the root only
  if it holds for every change.
- Nothing was reworded. Merging the bullets that say a rule twice is a later,
  separate step.

**Consequences.**
- A session starts with 12,069 characters of rules instead of 253,768 (−95%).
  Opening a file adds its area's files: `routers/itineraries.py` brings the
  total to 27% of the old size, `push_service.py` to 22%,
  `itinerary_detail_screen.dart` to 39%.
- Checked before the commit: each of the old file's 1,213 lines of content
  appears in the new files as often as before; every glob matches a tracked
  file; a headless session that read one file per area received each rule file
  right after that read and none at launch; after `/compact` the root came back
  at once, and a rule file with the next read that matched it.
- Rule files load only for files inside the session's own checkout. A session
  that edits another worktree through an added directory gets no rule file —
  neither its own nor the worktree's, even with
  `CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1`, which brings only the
  worktree's root `CLAUDE.md`. Work on a worktree starts inside it.
- Code comments and skills that say "see `CLAUDE.md`" still lead there: the
  root's table names the file that holds the rule.

**Alternatives rejected.**
- **`@` imports from the root**: an imported file loads at launch, so it saves
  nothing.
- **The rules in `docs/` or a skill**: either reaches Claude only when Claude
  decides to read it; a rule file arrives with the code it governs.
- **One `CLAUDE.md` per side**: many rules span both sides — an endpoint's
  answer and the screen that reads it — and each side's file would still bring
  every area of that side to every task.
- **One file, trimmed**: merging the duplicates helps, but every task would
  still load every area's rules.

### 2026-12-17 — A guard test holds the rules' layout

**Context.** The split of
[the entry above](#2026-12-17--the-rules-split-by-area-a-short-root-claudemd-and-rule-files-that-load-with-their-code)
fails without a sound in three ways: the root grows back and every session pays
for it; a rule file whose header Claude Code cannot parse loads in every session
(checked: a header with an unquoted `**/*.py` loaded its rule at launch); and a
glob that a rename left behind matches nothing, so opening the renamed file no
longer brings its rules.

**Decision.** `social_api/test/test_claude_rules.py`, in the backend suite every
pull request runs:
- the root stays within 200 lines (Anthropic's guidance) and 25,000 characters
  (about twice its size at the split) and is the repository's only `CLAUDE.md`;
  a rule file stays within 40,000 characters (the largest was 29,319);
- each rule file opens with one header shape — `---`, `paths:`, a
  `  - "<glob>"` line per glob, `---` — read by the test's own parser;
- each glob, and each `{a,b}` alternative of it, matches a file of the
  repository: tracked or new, never ignored (`git ls-files`; a copy without
  `.git` is walked instead). A wildcard does not match a leading dot — the strict
  reading — so a dot-file is named outright;
- no `@path` outside code names a file: an import would load beside the file
  that names it, outside the budgets;
- the root's table lists exactly the files in `.claude/rules/`. The root names
  the test, so a session that adds a rule file knows its row is due.

**Consequences.** A rename that orphans a glob, a header that would not parse, a
second `CLAUDE.md`, an import and a root that regrows each fail the suite, naming
the file and what to do. Checked by breaking seven things at once in a throwaway
worktree: each failure named its file.

**Alternatives rejected.**
- **PyYAML to read the header**: not in `requirements.txt`, so CI has none; and
  one fixed shape is easier to hold than everything YAML accepts.
- **A check outside the suite** (a git hook, a separate CI step): `.githooks/`
  runs only in a clone where someone installed it, and the suite is what every
  pull request already waits for.

### 2026-12-19 — A rule file states each ban once, where a reader sees it

**Context.** The rule files of
[the split](#2026-12-17--the-rules-split-by-area-a-short-root-claudemd-and-rule-files-that-load-with-their-code)
were the monolith's sections moved word for word, and most ended with a "What
NOT To Do" list whose bullets restated, as bans, rules already written above
them: 349 bullets. Each bullet that had a twin was then folded into it — its
reason, names and numbers moved into the rule, the bullet removed — which left
66 and took the rule files from 260,728 to 224,263 characters. A question on
2026-12-19 about two deployment bullets that seemed to have gone showed what the
fold cost: the ban on a volume for the API service had become a clause in the
middle of a long paragraph. A review by hand of every folded ban in a rule of
800 characters or more found 73: 23 in the rule's bold opening, 11 in bold
further on, and 39 in plain text mid-rule, 5 of them enforced by a test or a
startup check.

**Decision.** A rule file states each ban once, where a reader sees it: in the
rule's bold opening, or in a bold sentence of its own beside its reason — never
again as a "Do NOT" bullet that repeats a rule above it, and never as a clause
mid-way through a long paragraph. The 34 plain bans with nothing behind them
were rewritten so, each where it sat and in its rule's own words; the volume ban
has a paragraph of its own (`deployment.md`), and `flutter/ui.md`'s width rule,
which held four of them in 2,531 characters, became a lead with sub-bullets. The
root `CLAUDE.md` states the convention under "Where the rules are", which every
session loads.

**Consequences.** Each ban has one copy, so nothing drifts and a session pays
for it once. A "Do NOT" bullet stays only where no rule states its ban (66 of
them). The folded bans in rules of 500 to 800 characters were not reviewed by
hand: in a rule of three to five lines, a ban past the first sentence is still
near its top. No test holds the convention — whether a sentence is a ban is a
matter of reading.

**Alternatives rejected.**
- **Restoring the "Do NOT" bullets**: two copies of each rule drift apart, and
  every session that loads the file pays for both.
- **Leaving the folded clauses as they were**: each ban was still in its file,
  but a ban mid-way through a paragraph of more than 800 characters is the
  sentence a reader is likeliest to miss — the question that started this review
  was about one.

### 2026-12-19 — The phones' NSFW model runs on `flutter_litert`

**Context.** The client pre-check
([image-moderation.md](features/image-moderation.md#the-client-pre-check)) ran
its model on the phones through `tflite_flutter` 0.12.1. On 2026-12-19 pub.dev
listed that package as discontinued and "replaced by" `flutter_litert`, and its
repository's README (2026-12-08) says it is no longer maintained. Its last
release (2025-10-28) had put Android on LiteRT 1.4.0 for Google Play's 16 KB
pages, but iOS stayed on TensorFlowLiteSwift 2.12.0 — the last pods in the
app's `Podfile.lock`, every other plugin being a Swift package, while CocoaPods'
trunk went read-only on 2026-12-02 — and it has no Swift Package Manager support
(its issue #303). Its `IsolateInterpreter` also returned at once from a run
asked for while another was under way, leaving the zero-filled output the
pre-check reads as a clean picture.

**Decision.** `flutter_litert` ^4.5.0 replaces it: published by Google's
verified publisher `google.dev` from `google-ai-edge/flutter_litert`, with the
`Interpreter` API source-compatible, so `nsfw_precheck_io.dart` changed one
import. It runs TF Lite 2.22.0 on iOS through Swift Package Manager
(checksummed binaries) and LiteRT 2.4.1 on Android, and overlapping runs queue.
`flutterLitert.bundleGpuAccelerator=false` (`android/gradle.properties`) leaves
out the GPU accelerator, which only its `CompiledModel` API uses. A device test,
`integration_test/nsfw_precheck_device_test.dart`, proves the model answers on a
phone and that overlapping scans keep their scores — the pre-check fails open,
so nothing else can tell a model that never runs from a clean picture. The
owner chose to switch at once and to check iOS on an iPhone.

**Consequences.**
- **The iOS Simulator cannot build the app on an Intel Mac**: the TensorFlow
  Lite simulator frameworks are arm64-only under Swift Package Manager. Until
  the build machine is Apple silicon (Xcode 27 requires it from April 2027), iOS
  is tried on an iPhone.
- Measured on freshly packaged profile APKs (`flutter build apk --profile
  --target-platform android-arm64`, before and after): 78.91 → 77.12 MB. The
  TensorFlow Lite libraries, which ship for all three ABIs whatever the target
  platform, went from 19.93 to 18.07 MB uncompressed (arm64-v8a 6.82 → 5.95 MB),
  every one 16 KB-aligned (`LOAD` at `0x4000`, `zipalign -c -P 16` passes). On iOS, `Podfile.lock` now lists only `Flutter`,
  and a Release archive exports the TF Lite C API from `flutter-litert.framework`,
  which the plugin finds with `DynamicLibrary.process()`.
- The native libraries are fetched at build time: Android's from Google's Maven
  (`dl.google.com`), iOS's from the package's GitHub releases. The first iOS
  resolution can wait on a Keychain prompt for a github.com credential;
  `xcodebuild -resolvePackageDependencies … -packageAuthorizationProvider netrc`
  resolves without it. The plugin compiles CMake libraries but sets no
  `ndkVersion`, so Gradle installs the Android Gradle Plugin's default, NDK
  27.0.12077973 (2.4 GB), beside the app's 28.2.
- The package releases often (98 versions between 2026-02-11 and 2026-12-16,
  4.0.0 to 4.5.0 in the last five weeks): `pubspec.lock` pins it, and an
  upgrade is made on purpose and followed by the device test on both platforms
  (`.claude/rules/moderation.md`).
- The root `android/build.gradle.kts` Java 17 pin stays, for the plugins still on
  Java 11 or 1.8 (`vibration`, `jni`, `jni_flutter`, `geolocator_android`).
- Nothing changed on the web: the plugin's web registrant does nothing, and none
  of its web code or CDN addresses is in the release build — the web keeps
  NSFWJS. Nothing a user sees changed either, so the help centre did not.

**Alternatives rejected.**
- **Staying on `tflite_flutter` 0.12.1**: it works today and meets the 16 KB
  rule, but nothing will fix it — no Swift Package Manager, iOS on a 2023 runtime
  through a read-only CocoaPods, and the dropped runs.
- **`mediapipe_vision`** (Google): a higher-level image classifier, but it needs
  metadata written into the model and build hooks, for an API the pre-check does
  not need.
- **ONNX Runtime, or an ML Kit custom model**: the model converted or annotated,
  and bigger or closed binaries, for one MobileNetV2.
- **Turning Swift Package Manager off to keep the Intel simulator**: Firebase and
  Google Sign-In would go back to CocoaPods, the other way from Flutter and from
  CocoaPods' own end.

### 2026-12-21 — The NSFW pre-check runs Marqo's ViT-tiny on both platforms, the web on ONNX Runtime Web

**Context.** The client pre-check
([image-moderation.md](features/image-moderation.md#the-client-pre-check)) ran
GantMan's MobileNetV2 (224×224, five classes) from 2026-07-28: on the phones a
TFLite file whose making nothing recorded — `assets/models/README.md` offered "a
prebuilt/community TFLite export" or a conversion snippet — and on the web the
same network as NSFWJS's TensorFlow.js graph model. The owner asked for that
README to link Marqo/nsfw-image-detection-384 instead. The link alone would have
named the wrong source for the committed file, so the owner chose to replace the
model, and set the terms: a conversion script pinned to one Hugging Face
revision; the input kept as NHWC float32 RGB in 0..1, with the normalisation,
read from the model's own config, inside the file and a softmax out; TFLite in
float16 through litert-torch, and ONNX for the web; the converted files checked
against PyTorch within 0.01; file names without "mobilenet"; the NSFW index read
from the model's labels; one NSFW score against one threshold constant; the
README and the app's licence page to say where the model comes from.

**Decision.**
- `social_flutter/tool/nsfw_model/convert_nsfw_model.py`, with every package
  pinned in `requirements.txt`, builds the files from revision
  `0c26ec22111b83f106d72a55f611ec35962bcb65`: timm loads it with plain
  (unfused) attention, a wrapper adds the permute, `(x − mean) / std` from the
  model's `pretrained_cfg` and the softmax, litert-torch 0.11.1 writes
  `assets/models/nsfw_vit_tiny_384.tflite` with float16 weights, and
  `torch.onnx` writes `web/nsfw/model/nsfw_vit_tiny_384.onnx`, whose weights the
  script stores as float16 behind `Cast` nodes. It writes a manifest beside them
  (`assets/models/nsfw_vit_tiny_384.json`: labels, shapes, each file's bytes,
  SHA-256 and largest difference from PyTorch), and refuses to write when either
  file differs from PyTorch by more than 0.01 on any sample. torch and LiteRT
  publish no macOS x86_64 wheels, so it runs on Linux — in Docker on the Intel
  Mac.
- The app reads the manifest (`nsfw_model_spec.dart`): the NSFW probability is
  found by its label, the input size comes from it, and the phones check the
  interpreter's shapes against it; anything else turns the pre-check off.
  `nsfwVerdict` refuses above `kNsfwThreshold`, 0.6, its one constant.
- The web runs the ONNX file on ONNX Runtime Web 1.31.1, vendored unchanged from
  the npm package in `web/nsfw/ort/`, on one thread and in the runtime's worker
  (`proxy`). NSFWJS, its model and its five weight shards are deleted.
- About → Licences shows the model's Apache-2.0 licence with what Ntripi changed
  (its §4(b)) and, on the web, ONNX Runtime Web's MIT licence
  (`registerBundledLicenses`, `lib/core/licenses/`).
- `nsfw_model_assets_test.dart` holds pubspec, the manifest, the files and the
  README's sizes and SHA-256s together; `nsfw_web_assets_test.dart` holds the
  glue to the vendored runtime and the `.onnx` file to the manifest.

**Consequences.**
- **Sizes.** The phones' model went from 17.2 MB (GantMan's float32 TFLite) to
  11.7 MB, and the profile arm64 APK from 77.12 to 71.67 MB (freshly packaged,
  as on 2026-12-19). A browser downloads 26.9 MB the first time an upload field
  mounts — the runtime's 14.8 MB `.wasm`, the 12.0 MB model and 0.1 MB of
  script — where NSFWJS and its weights were 20.0 MB.
- **Agreement.** On the six pictures the script draws, the TFLite file differs
  from PyTorch by at most 0.000077 and the ONNX file by at most 0.000131. 50 of
  the TFLite file's 839 tensors are float16, and 151 of the ONNX file's weights;
  together they hold most of the weights, since each file is about half the
  float32 size. Two runs on 2026-12-21, in `python:3.12-slim` (Python 3.12.16),
  wrote byte-identical files, in under three minutes each.
- **The web, measured** in headless Edge 159 on the Intel Mac, on a release
  build served as `/app` is: a 2,400 × 1,800 PNG scored through `nsfwScore` took
  1.7 s the first time (runtime and model loaded from a local server, cache
  off), then a median of 567 ms over ten scans (561–585). The longest frame gap during five
  scans was 67 ms — the picture is decoded and drawn on the page, the model runs
  in the worker. An NSFW answer injected at the JS boundary showed the refusal
  under the cover field; a plain picture reached the crop editor.
- **The phones.** On the Medium_Tablet emulator (x86_64, two vCPUs) LiteRT
  loads the file and answers as PyTorch does (a flat grey square: 0.2095), and
  the device test's first two checks pass; the third fails, with a median scan
  of 9.4 s for a 2,400 × 1,800 picture against the 5 s budget. The app runs
  LiteRT's plain CPU kernels on one thread, and the new network does about 3.5 G
  multiply-adds a picture (the converter's count), twelve times MobileNetV2's.
  The XNNPACK delegate ran the same file in about 1 s; creating it in the
  pre-check's own isolate is in the backlog, after the Pixel 9a and iPhone runs,
  which are owed.
- **The threshold is carried over, not tuned** (backlog). The script's drawn
  pictures score 0.09 to 0.21, except a flat skin-coloured square: 0.54.
- Supersedes two rules of
  [2026-11-07](#2026-11-07--the-nsfw-pre-check-decides-once-for-every-platform-within-5-s-the-web-loads-its-model-as-a-graph-model-a-picture-the-crop-editor-cannot-decode-is-reported):
  the five-class decision (porn or hentai above 0.6, or sexy above 0.999) and
  the graph-model load with no `tf.min.js` beside NSFWJS. Its 5 s budget and its
  fail-open rule stand. It also ends
  [2026-12-19](#2026-12-19--the-phones-nsfw-model-runs-on-flutter_litert)'s
  "the web keeps NSFWJS": the phones' runtime stays flutter_litert, as that
  entry decided.
- Cloudflare's default cache list has `.js` but not `.onnx`, `.wasm` or `.mjs`,
  so a browser's first download comes from Railway, where NSFWJS's `.bin` shards
  came from the edge (backlog).
- Browsers without WebAssembly SIMD — Chrome and Edge before 91, Firefox before
  89, Safari before 16.4 — have no web pre-check; the backend scan still runs.
- What a user sees and does is unchanged, so the help centre is too.

**Alternatives rejected.**
- **Changing only the link**: the README would have credited a model that is not
  the one in the repo.
- **TensorFlow.js on the web** (the ONNX file converted, NSFWJS's runtime kept):
  a second conversion (ONNX → TensorFlow → TF.js) for a transformer, and a
  third file to check, where ONNX Runtime Web runs the very file the script
  compared with PyTorch.
- **Float32 ONNX**: twice the download, when float16 weights already answer
  within the tolerance.
- **Int8 weights**: a quarter of the file, but each weight rounded to one of 256
  levels, against the 0.01 bar; float16 already halves both files, so int8 was
  not tried.
- **Keeping GantMan's model**: the owner chose Marqo's.

### 2026-12-21 — The phones' NSFW model runs on XNNPACK, in the pre-check's own isolate

**Context.** Since the model change the same day
([above](#2026-12-21--the-nsfw-pre-check-runs-marqos-vit-tiny-on-both-platforms-the-web-on-onnx-runtime-web)),
the phones ran Marqo's ViT-tiny on LiteRT's plain CPU kernels:
`Interpreter.fromAsset` with no options, one thread, through flutter_litert's
`IsolateInterpreter`. The network does about 3.5 G multiply-adds a picture. On
the owner's Pixel 9a a decision took 1 to 3 s, in a debug build; on the
Medium_Tablet emulator a 2,400 × 1,800 scan took a median of 9.4 s, over the
5 s budget. There the XNNPACK delegate — Google's tuned CPU kernels, already in
the LiteRT runtime flutter_litert bundles — took all 710 of the model's
operations and ran it in 0.95 to 1.13 s on two threads (1.8 to 1.9 s on one),
against 7.8 to 8.2 s, with the same answer: an NSFW probability of 0.2094682
against 0.2094685. The owner asked for it on the phones. `IsolateInterpreter`
could not carry it. It builds the interpreter on the UI isolate and runs it from
a second one; flutter_litert's 0.1.0 fixed "intermittent native crashes when
hardware delegates are active" there, and since then its factory
(`InterpreterFactory.createIsolateIfNeeded`) never makes one for an interpreter
with a delegate. And a run that throws inside it never answers: its isolate
dies without the "idle" message the caller waits for, and runs are chained, so
every later scan waited out the budget behind it for the rest of the session.

**Decision.**
- `lib/core/moderation/nsfw_worker_io.dart` gives the model an isolate of its
  own, on flutter_litert's own request/answer protocol: `NsfwWorker` is its
  `IsolateWorkerBase` (with `IsolateRpcClient`), and the isolate serves
  `serveIsolateRpc`. The isolate builds the interpreter itself, with
  `InterpreterFactory.create(PerformanceConfig.xnnpack())` on flutter_litert's
  default thread count (the phone's cores, at most 4), from the model bytes
  sent as `TransferableTypedData`; checks its shapes against the manifest; and
  keeps it and its delegate until it ends. Nothing else touches them.
- Every request gets an answer, a failure included, and requests are served
  one at a time in the order sent. The isolate's exit, posted to the same port,
  fails the scans waiting and turns the pre-check off for the session.
- The picture is still decoded and resized on the UI isolate, which `dart:ui`
  needs; the model's load no longer is — `Interpreter.fromAsset` there held it
  about 0.4 s on the emulator.
- `nsfw_worker_test.dart` runs the protocol on a real isolate with fake
  engines. The device test also checks that XNNPACK is applied and that it
  answers what LiteRT's plain kernels answer, within 0.01.

**Consequences.**
- **Measured on the Medium_Tablet emulator**, as a profile build with the
  device test's five checks passing: a 2,400 × 1,800 scan (decode, resize and
  model) took a median of 551 ms (463 to 1,123), against 9.4 s on the plain
  kernels, and the first scan, the model's load included, 1.5 s, against 13.2 s.
  XNNPACK and the plain kernels answered one input alike to 6 × 10⁻⁸. Two runs
  while the emulator's Play Store updated apps took medians of 2.8 and 9.6 s: on
  two virtual CPUs the emulator measures whatever else runs as much as the code.
- **One picture can decode to slightly different inputs.** On the emulator,
  `dart:ui`'s decode with a target size gave the test's gradient more than one
  input: the first decode, and now and then one of several at once, differed
  from the rest in 97 of its 147,456 pixels (by up to 24/255), and its NSFW
  score moved between 0.158 and 0.169. The device test therefore builds each
  input once before comparing runs; a picture right at the line can be refused
  on one pick and let through on the next.
- `IsolateInterpreter` is no longer used anywhere in the app.
- On the Pixel 9a, as a profile build, the device test passed the same day:
  XNNPACK took all 710 operations, a 2,400 × 1,800 scan took a median of
  138 ms (118 to 180), the first scan 1.6 s with the model's load, and XNNPACK
  and the plain kernels agreed to 2 × 10⁻⁷. The iPhone run is owed (backlog).
- Nothing a user sees changes but the wait, so the help centre does not.

**Alternatives rejected.**
- **`IsolateInterpreter` with the delegate**: the pairing that crashed until
  flutter_litert's 0.1.0 fixed it and that its factory still refuses, and its
  run that never answers stays.
- **XNNPACK on the UI isolate**, as flutter_litert's `InterpreterPool` runs a
  model with a delegate: the screen would freeze for the load and every scan.
- **`CompiledModel.runAsync`**, LiteRT's newer API, which runs the model on a
  helper isolate of its own: it compiles the model on the calling isolate, and
  flutter_litert documents LiteRT releases whose CompiledModel returned wrong
  output, or none, with an OK status.
- **The GPU**: flutter_litert has no GPU delegate for Android's interpreter since
  its 4.0.0 (LiteRT 2.x has none); the GPU is only behind `CompiledModel`.
- **Two threads without XNNPACK**: no faster on the emulator (7.6 to 9.9 s).

### 2026-12-21 — The NSFW pre-check's line moves from 0.6 to 0.75

**Context.** The model change the same day carried the old model's porn and
hentai line, 0.6, over as `kNsfwThreshold`, untuned: the repo holds no photos.
Testing on the Pixel 9a, the owner found it refused a beach photo of a woman in
a two-piece swimsuit at the pick: the model scored it about 0.73.

**Decision.** `kNsfwThreshold` is 0.75 (`nsfw_precheck.dart`, in `828ba76`),
above that photo — a picture under the line still meets the backend scan, which
decides.

**Consequences.**
- A picture scoring above 0.6 and up to 0.75 is no longer refused at the pick;
  the backend scan refuses or flags it at save.
- It supersedes the 0.6 of the day's model entry; the 5 s budget and the
  fail-open rule stand. The line is set from one photo: tuning it on a set of
  everyday travel photos stays in the backlog.
- The help centre names no threshold, so it does not change.

**Alternatives rejected.**
- **Keeping 0.6**: it refused an ordinary beach photo, in an app for travel.
- **A line near 1**: label smoothing 0.1 keeps the model's confident answers
  near 0.95, so it would almost never refuse.
