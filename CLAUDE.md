# Ntripi — Architectural Rules for Claude

Read this fully before writing any code. These rules override default behavior.

This file holds the rules for every change and is loaded in every session. The rules of each area of the code are in `.claude/rules/`; Claude Code loads each of those files by itself when it reads, writes or edits a file of its area — see **Where the rules are** below.

---

## Project Overview

Ntripi is a full-stack social media app for sharing travel itineraries.
Live at **https://ntripi.app** (branch `main`); tried first on **https://staging.ntripi.app** (branch `Dev`).

Monorepo at `/Users/ismac/project/Ntripi/`:
- `social_api/` — FastAPI + PostgreSQL backend
- `social_flutter/` — Flutter frontend (iOS, Android, Web)

---

## Documentation (`docs/`) — READ FIRST

`docs/` is the single source of truth for **what this project does**. This file is
the rules; `docs/` is the reference. Read it before writing code, update it after.

**Before any feature work:**
1. Read `docs/README.md` — the index, and how the folder is meant to be used.
2. Read `docs/constraints.md` — the project-wide rules a new feature must not
   violate. They are cross-cutting, so a feature that breaks one is wrong before
   it is written.
3. Read the relevant `docs/features/<feature>.md` **and the "Related" links at its
   foot** — that is where you find what your change would conflict with.
4. Read `docs/decisions.md` before reversing anything: the reasoning is usually
   recorded, including the alternatives already rejected.
5. Before a change that collects, shows, shares, keeps, transfers or deletes
   personal data, load the **`moroccan-law-09-08`** skill
   (`.claude/skills/moroccan-law-09-08/`): Law 09-08 in full, the CNDP's forms,
   and the checklist. Ntripi is about to be run from Morocco, where that law
   applies beside the GDPR.

**Finishing a change is not just the code.** A change is done when:
- The relevant `docs/features/<feature>.md` reflects the new behaviour — Rules,
  Data model, API surface, Flutter surface, Known gaps.
- A new capability has its own `docs/features/<name>.md`, linked from
  `docs/README.md` and from the "Related" section of every doc it touches.
- Any architectural decision is appended to `docs/decisions.md` as a new dated
  entry (Context / Decision / Consequences / Alternatives rejected). **Append
  only.**
- Anything deferred is in `docs/backlog.md`, marked idea / planned / in-progress.
- A new table or column is in `docs/reference/data-model.md`; a new error code is
  in `docs/reference/error-codes.md`.
- A new processor, purpose, data category or retention period is in
  `docs/reference/processing-register.md` (the GDPR record of processing and the
  CNDP declaration's content); `test_processing_register.py` fails on a table or
  a Privacy §5 processor it does not name.
- A cross-cutting rule is in `docs/constraints.md`.

Only what the code actually does gets documented. Anything ambiguous goes under an
**OPEN QUESTIONS** heading at the foot of the file it belongs to, never guessed at.

A refactor, an index or a migration with no user-visible surface needs none of
this — the test is whether a reader could notice. This is the same standard the
help centre is held to below: **docs describing last month's behaviour are worse
than no docs, because the reader follows them.**

---

## Where the rules are

Each file in `.claude/rules/` names, in its `paths:` header, the files it governs. Claude Code loads it the moment Claude reads, writes or edits one of them, as project instructions like this file. The two core files cover every file of their side, so any backend or Flutter file brings at least its side's core.

- **Before planning a change, read the rule file of each area it touches** (table below): they load by themselves once the code is opened, but a plan is made before that.
- **A new rule goes in the rule file whose `paths` cover the code it governs** — in this file only if it holds for every change. A new area gets its own file, `paths` that match its code, and a row in this table. Shared helpers sit in each file's **Shared Helpers** section.
- **A rule file states each ban once, where a reader sees it** — in the rule's bold opening or in a bold sentence of its own, beside its reason; never again as a "Do NOT" bullet that repeats a rule above it, and never as a clause mid-way through a long paragraph.
- **`social_api/test/test_claude_rules.py` holds this layout**: this file stays within 200 lines and 25,000 characters and is the only `CLAUDE.md`; a rule file stays within 40,000 characters and opens with a `paths:` list of double-quoted globs, each matching a file; no file is imported with `@`; and this table lists exactly the files in `.claude/rules/`.

| Rule file (in `.claude/rules/`) | Covers | Loaded when Claude opens |
|---|---|---|
| `backend/core.md` | Backend patterns; helpers used across routers (users and follows, `?return=`, tokens, email, upserts, operator alerts); user identity; how an endpoint moderates text; backend tests | any file in `social_api/` |
| `backend/http-and-config.md` | Middleware stack, CORS, rate limits, config and pool settings, `If-None-Match` cache validation | `main.py`, `config.py`, `dependencies.py`, `database.py`, `limiter.py`, `errors.py`, `middleware/` |
| `backend/migrations.md` | Alembic rules, FK indexes, table retention | `social_api/alembic/`, `app/models/` |
| `flutter/core.md` | Feature-first layout, Riverpod, reloads that keep content, writes that answer, `ref` in `dispose`, the connection pool and HTTP cache, Flutter tests | any file in `social_flutter/` |
| `flutter/ui.md` | Surfaces and chrome, radius and colors, width and the side bar, keyboard, "view more", destructive actions, navigation and routes | `presentation/` folders, `lib/shared/`, `core/ui/`, `core/router/`, `main.dart` |
| `itineraries.md` | Tracks and stops, `If-Match`, trip-edit answers, the itinerary router's helpers, arrange mode, order by distance, ratings, annotations, currency | itinerary router, schemas and services; `features/itineraries/` |
| `collaborative-editing.md` | Editors, the edit lock and its guard, shared-with-me | edit-lock service, `dependencies.py`, itinerary router; the trip screens and edit-lock files |
| `places-and-maps.md` | Place search, what may be kept from Google, map links, `/embed` maps | Places, stop-location, map-link and embed code; place and map widgets |
| `text-rules.md` | The link rule, text caps, Markdown in user text | `validators/links.py`, schemas, `core/text/`, `text_rules.dart`, every `presentation/` folder |
| `moderation.md` | Text and image moderation, reports, CSAM takedown, the sweep, appeals, blocking, the client pre-checks and their model | moderation, report, admin, sweep, block and appeal code; admin templates; `core/moderation/`; the NSFW model's conversion script |
| `images-and-storage.md` | Uploads and processing, storage keys, picking and caching pictures, R2 and the CSAM edge | `image_service.py`, `google_avatar.py`, `storage/`, `core/media/`, `core/cache/` |
| `notifications-and-push.md` | The notification feed, polling, FCM push | notification and push code on both sides |
| `translation.md` | "See translation" | translation services and router; `features/translation/` |
| `accounts-and-legal.md` | Account lifecycle (email change, date-of-birth correction, deletion), legal documents, ToS acceptance, the age gate | auth, users and web routers; account services; legal constants; `features/auth/`, `features/profile/` |
| `sharing-and-app-links.md` | Share pages, store links, links that open the app | app-links and share code, share and home templates, `app_links.dart`, the Android manifest and iOS entitlements |
| `help-centre.md` | `/help`, its six languages, SEO | `constants/help/`, help router and templates, `seo.py`, `features/help/` |
| `bug-reports.md` | Shake to report, screenshots, the Jira hand-off | bug-report and Jira code; `features/bug_report/` |
| `deployment.md` | Railway, staging and production, Docker, CI, backups, the variables | `Dockerfile`, `.github/`, `.githooks/`, `social_api/scripts/`, `config.py` |

---

## Tech Stack

**Backend:** FastAPI · PostgreSQL via SQLAlchemy 2 · Alembic · JWT HS256 (python-jose + bcrypt direct) · Pydantic v2 + pydantic-settings · Jinja2 · Pillow · Uvicorn · pytest + SQLite in-memory

**Frontend:** Flutter (Dart ≥ 3.3) · Riverpod 2 (AsyncNotifier, no codegen) · Dio 5 · go_router 13 · flutter_secure_storage · flutter_map + OpenStreetMap · share_plus · image_picker

---

## Portability Rules (CRITICAL)

1. Everything configurable is an env var (`app/config.py` / `--dart-define`)
2. Single Dockerfile at repo root — Railway Root Directory is empty
3. No platform-specific features — standard PostgreSQL + HTTP only
4. Storage via abstraction (`app/storage/base.py`) — calling code uses `storage().save()` / `.delete()` only
5. Backend ↔ Frontend separated — HTTP/JSON only, no shared code

---

## Code Comments

Add a short inline comment whenever the **why** behind a line or block is non-obvious to a future reader — hidden constraints, project-specific invariants, workarounds, or architectural decisions that would otherwise require cross-referencing another file to understand.

Rules:
- One line max. If you need more, it's documentation — put it in the PR description.
- Explain the *reason*, not the action (`# always hash even for missing users — timing-safe` not `# hash password`).
- Target: complex or project-specific logic (ETag normalization, fractional-indexing rank generation, bcrypt direct, `COLLATE "C"` on rank columns, access-control single source of truth, etc.).
- Do NOT comment self-evident code, standard library calls, or anything a reader can understand from the identifiers alone.

---

## Every user-facing change updates the help centre (CRITICAL)

The help centre is the record of how the app works **today**, so keeping it true
is part of the change, not follow-up work. **A commit that alters what a user
sees or does — a new feature, a moved control, reworded copy, a changed limit, a
removed screen — is not finished until `app/constants/help/` says so.** An
article describing last month's UI is worse than no article: the reader follows
it, the step is not where it says, and they conclude the app is broken. A
refactor, an index or a migration with no visible surface needs none of this —
the test is whether a reader could notice.

- **Fix the in-app FAQ when the change contradicts one of its eight answers.**
  It is built from `AppLocalizations` (`faq*Q` / `faq*A` in the `.arb` files),
  ships with the binary and cannot be corrected by a deploy — which is exactly
  why a wrong answer there outlives the release that broke it.
- **Renamed routes and screens count too.** `/help/app-map`'s labels are
  `help_diag_*` i18n keys, and every deep link is `/app/#/…`; a route renamed
  without them lands the reader on the app's home screen with nothing to explain
  it.

The rest of this rule — the six languages, `updated`, `summary`, keywords, new articles and What's New — is in `.claude/rules/help-centre.md`, which loads when a file in `app/constants/help/` is opened.

---

## What NOT To Do

- Do NOT start feature work without reading `docs/README.md` and
  `docs/constraints.md` — the constraints are cross-cutting, and a feature that
  violates one is wrong before it is written
- Do NOT ship a change without updating the matching `docs/features/<feature>.md`
  and appending to `docs/decisions.md` — a doc describing last month's behaviour
  is worse than none, because the reader follows it
- Do NOT edit or delete an existing `docs/decisions.md` entry — the log is
  append-only; a reversed decision gets a NEW entry that supersedes the old one
  and links to it
- Do NOT introduce build_runner / json_serializable / freezed
- Do NOT add a state management library — Riverpod only
- Do NOT ship a user-facing change without updating `app/constants/help/` in the same commit — an article describing last month's UI is worse than none, because the reader follows it, finds the step missing, and concludes the app is broken
- Do NOT leave a contradicted in-app FAQ answer to the next release — it ships with the binary, so unlike the web centre a deploy cannot correct it
- Do NOT hardcode URLs, secrets, or environment values
- Do NOT duplicate a helper that already exists in the Shared Helpers section — extract on second occurrence instead of copying
- Do NOT push to `main`, or try a change on production — push `Dev`, test it on `https://staging.ntripi.app`, then open a pull request and merge it with a merge commit; every push to `main` deploys to real users
