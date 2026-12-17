---
paths:
  - "Dockerfile"
  - ".dockerignore"
  - ".github/**"
  - ".githooks/**"
  - "social_api/scripts/**"
  - "social_api/app/config.py"
  - "social_api/.env.example"
---

# Deployment — Railway, staging, Docker, CI and the variables

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Config Invariants

- `SHARE_BASE_URL` is also a Docker **build argument with no default**: the web app in the image calls the address it was built with (both `--dart-define`s come from it), Railway fills it from each environment's own variable, and without it the build stops (`test_docker_build_address.py`). There is no `API_BASE_URL` variable on Railway.

## Hosting / Deployment

Railway (single Dockerfile) + Cloudflare DNS + Let's Encrypt SSL.

**Two Railway environments run that Dockerfile (since 2026-12-11)**: `staging` deploys `Dev`, `production` deploys `main`. A change is tried on staging, then reaches `main` only through a pull request from `Dev`, once the GitHub Action "Backend tests" is green, merged with a **merge commit** — never a squash or a rebase, or the two branches stop sharing history and the next pull requests conflict; and `Dev` is never deleted after a merge, because staging deploys from it. Railway's Wait for CI holds the production deploy on the same tests, and its health check (`/health`) holds back a version that cannot start — only because **the API service has no volume**: with one attached, Railway stops the live version before it starts the new one, and every deploy went dark for about 25 s until both were detached on 2026-12-12. `.githooks/pre-push` refuses a push to `main` on the developer's machine, because GitHub's free plan has no branch rule for a private repository. Staging has its own Postgres, photo bucket, R2 token and `SECRET_KEY`, and `SEARCH_INDEXING=False`. Railway's Rollback works only for a release with no migration: the older image's `alembic upgrade head` does not know the database's newer revision and exits. The variables that differ, and every step: `docs/features/web-and-platform.md` (Hosting).

**Postgres must run in the same Railway region as the API (EU West, Amsterdam).** A region is set per service, so moving the API never moves the database. Until 2026-10-20 Postgres sat in a US region: a save makes 8–20 database round trips one after another, each crossed the Atlantic (~120 ms), and saves took 4–6 s. Check without signing in: `https://ntripi.app/share/i/not-a-uuid` (refused before any query) and `https://ntripi.app/share/i/<random uuid>` (one query) must answer in the same time.

**Railway plan: Pro (since 2026-12-09), for scheduled Postgres backups** — daily, weekly and monthly, kept 6, 27 and 89 days, switched on by hand under Postgres → Backups (a database created on Hobby starts with none; Hobby has no scheduled backups at all). A Railway restore mounts the backup *in place of* the live volume, so never try one on production. **`social_api/scripts/backup_database.sh`** is the owner's monthly copy outside Railway and its proof: production's `DATABASE_PUBLIC_URL` from the macOS Keychain (asked once; `--forget` clears it), `pg_dump` of Railway's major version, a restore into a throwaway socket-only Postgres, checks (same `alembic_version`, same tables, none emptied; a moved count is only noted), the newest 3 dumps kept in `~/ntripi-backups`. Wiping the volume deletes its backups. **The API stays at one replica** whatever the plan allows: the slowapi limits, the alert throttle and the sweep timer live in the process's memory. Its generated `*.up.railway.app` address answers 400 (`ALLOWED_HOSTS`) — never add it there, it would be a way around Cloudflare.

Railway env vars: `DATABASE_URL=${{Postgres.DATABASE_URL}}` · `SECRET_KEY` · `ALGORITHM=HS256` · `ACCESS_TOKEN_EXPIRE_MINUTES=1440` · `DEBUG=False` · `SHARE_BASE_URL=https://ntripi.app` · `ALLOWED_HOSTS=ntripi.app,*.ntripi.app,healthcheck.railway.app` · `ALLOWED_ORIGINS=https://ntripi.app` · `STORAGE_BACKEND=r2` · `R2_ACCESS_KEY_ID` · `R2_SECRET_ACCESS_KEY` · `R2_BUCKET` · `R2_ENDPOINT` · `R2_PUBLIC_URL=https://images.ntripi.app` (proxied custom domain — never `pub-*.r2.dev`) · `STORAGE_PUBLIC_URL_PREFIX=/uploads` (keep set: legacy relative URLs still validate against it) · `CLIENT_IP_HEADER=cf-connecting-ip` (the default; the header every rate limit keys on — keep it while the app sits behind Cloudflare). Filesystem fallback for local dev only: `STORAGE_BACKEND=filesystem` + `STORAGE_FILESYSTEM_PATH=/app/uploads`.

Optional: `FEED_TOP_MIN_RATINGS=3` — minimum rating count for an itinerary to appear in the "Top" discovery feed (defaults to 3; lower it while the catalogue is young).

**Mailboxes** (Google Workspace on the root MX; Resend sends from the `send.ntripi.app` subdomain, so sending and receiving never collide): `OPERATOR_EMAIL=ops@ntripi.app` is the one to actually set — unset, five alert paths (`report_service`, `moderation_service`, `bug_report_service`, `operator_alerts` — text and image moderation outages — and `account_service`, a web deletion held by a legal escalation) guard on it and skip the email, so the queues fill with nobody told. `abuse@` is published in-app and on the store listing, `privacy@` is hardcoded in all six `app/constants/legal/*.py` bodies as the GDPR controller contact, `support@` and `contact@` are the Flutter `kSupportContactEmail` / `kGeneralContactEmail` defaults, and `noreply@` (the `EMAIL_FROM` sender) must stay a real routed address — users reply to password resets.

## What NOT To Do

- Do NOT type an address into the `Dockerfile`, or give `ARG SHARE_BASE_URL` a default — a staging image would hold a web app that reads and writes production, and look healthy
- Do NOT give staging production's database, photo bucket, R2 token or `SECRET_KEY`, or copy real users' data into it — a test there must not be able to reach a real account or photo
- Do NOT reference `DATABASE_PUBLIC_URL` from the backend — use `${{Postgres.DATABASE_URL}}`
- Do NOT run the container as root — the Dockerfile creates `appuser` and must keep `USER appuser`
- Do NOT run Postgres in a different Railway region from the API — a save makes 8–20 database round trips one after another, and across the Atlantic that turned 0.2 s saves into 4–6 s
- Do NOT attach a volume to the API service on Railway — with one, Railway stops the live version before it starts the new one: every deploy goes dark for about 25 s, and a version that cannot start leaves the site down instead of being held back by the health check. Photos are on R2; the API keeps nothing on disk
