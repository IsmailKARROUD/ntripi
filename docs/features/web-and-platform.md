# Web surfaces and platform

**Status:** shipped
**Tables:** none (the `waitlist` table was dropped on 2026-12-13)
**Config:** `ALLOWED_HOSTS`, `ALLOWED_ORIGINS`, `SHARE_BASE_URL`, `SEARCH_INDEXING`, `DEBUG`, `STORAGE_*`; the app-link ids and the store URLs, which every download button on the web follows (see [app-links.md](app-links.md#config))

## Purpose

Everything the FastAPI app serves that is not the JSON API or the help centre: the
marketing homepage and its store buttons, the server-rendered auth pages, the
Flutter web app mount, `robots.txt`, the language cookie, and the middleware stack
the whole application sits inside.

## Rules

### The middleware stack

**`add_middleware` is LIFO — the last call is the outermost layer.** Code order in
`main.py` is the reverse of runtime order:

| Code order (first added = innermost) | Runtime request order (outermost first) |
|---|---|
| `RequestTimingMiddleware` | `ProxyHeadersMiddleware` |
| `OpenHostMiddleware` | `ClientIPHeaderMiddleware` |
| `LanguageCookieMiddleware` | `TrustedHostMiddleware` |
| `ETagMiddleware` | `ContentSizeLimitMiddleware` |
| `CORSMiddleware` | `SecurityHeadersMiddleware` |
| `SecurityHeadersMiddleware` | `CORSMiddleware` |
| `ContentSizeLimitMiddleware` | `ETagMiddleware` |
| `TrustedHostMiddleware` | `LanguageCookieMiddleware` |
| `ClientIPHeaderMiddleware` | `OpenHostMiddleware` |
| `ProxyHeadersMiddleware` | `RequestTimingMiddleware` → handlers |

`RequestTimingMiddleware` is added **first** and is therefore the innermost
layer; it rewrites nothing. `OpenHostMiddleware` comes next: on `APP_OPEN_HOST`
it answers everything but `/.well-known/*` with a redirect to `SHARE_BASE_URL`
(see [app-links.md](app-links.md#opening-the-app-from-the-page)), from inside
`SecurityHeadersMiddleware` so its redirects carry HSTS, and unset it does
nothing. `LanguageCookieMiddleware` touches only `text/html` responses. None of
the three affects the security ordering.

- **`ProxyHeadersMiddleware` is outermost** — it rewrites `X-Forwarded-Proto`
  into the scheme (HSTS needs it) and `X-Forwarded-For` into
  `request.client.host`. With `trusted_hosts="*"` uvicorn 0.41 takes the
  **leftmost** X-Forwarded-For entry, and Cloudflare appends to a client-supplied
  header rather than replacing it — so on its own that value is caller-chosen.
- **`ClientIPHeaderMiddleware` (`app/middleware/client_ip.py`) has the last word
  on the client IP**, which every `slowapi` limit keys on. It sets
  `request.client` from `CLIENT_IP_HEADER` (default `cf-connecting-ip`), a header
  Cloudflare overwrites; absent or unparseable, the X-Forwarded-For answer stands
  (local dev). Until 2026-09-28 any caller could forge its IP and walk past the
  login, register, forgot-password, report and appeal limits. A request that
  reaches Railway directly, bypassing Cloudflare, can still forge either header —
  closing that is edge configuration. See [decisions.md](../decisions.md).
- **`TrustedHostMiddleware`** reads `ALLOWED_HOSTS` (comma-separated). **The apex
  domain and the wildcard must both be listed separately**
  (`ntripi.app,*.ntripi.app`) — Starlette's wildcard does not match the bare
  apex.
- **`ContentSizeLimitMiddleware`** (`main.py:121`) — POST/PUT/PATCH/DELETE only,
  `Content-Length > 10 MB` → **413**. A secondary backstop: chunked encoding can
  omit `Content-Length`.
- **`SecurityHeadersMiddleware`** applies `X-Content-Type-Options: nosniff`,
  `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`,
  `Content-Security-Policy: frame-ancestors 'none'`, and — **HTTPS only** —
  `Strict-Transport-Security: max-age=31536000`.
  - **CSP uses only `frame-ancestors`** — `default-src 'self'` is meaningless for
    a JSON API.
  - **HSTS carries no `includeSubDomains`** — Cloudflare and `*.r2.dev` are not
    fully ours.
  - It skips `STATIC_PREFIXES`, matched on a segment boundary
    (`is_static_path`) — a bare `startswith("/app")` also skipped `/appeal/…`
    and `/appeals/…`, leaving the public appeal form frameable until 2026-09-28.
  - **`/embed/*` is the one framable path family** (`is_embed_path`, segment
    boundary): the Google map pages answer `X-Frame-Options: SAMEORIGIN` and
    `Content-Security-Policy: default-src 'none'; frame-src
    https://www.google.com; style-src 'unsafe-inline'; base-uri 'none';
    frame-ancestors <EMBED_FRAME_ANCESTORS>` (default `'self'`) plus
    `X-Robots-Tag: noindex`, so the web app and a listed local web build may
    frame them. See [places-and-maps.md](places-and-maps.md).
  - **`SEARCH_INDEXING=False` adds `X-Robots-Tag: noindex, nofollow` to every
    answer**, the static mounts included. Only staging sets it, so search
    engines never list the copy beside the real site. It hides nothing from
    anyone who has the address. `robots.txt` stays the same on both: a crawler
    that may not open a page never reads its noindex, and can still list its
    address.
- **`CORSMiddleware` uses explicit method and header lists, never `["*"]`.**
  Methods `GET POST PATCH DELETE OPTIONS`; headers `Content-Type`,
  `Authorization`, `If-Match`, `If-None-Match`, **`X-Edit-Lock`** — dropping the
  last would fail the browser preflight before an itinerary mutation is even sent.
- **`RequestTimingMiddleware` (`app/middleware/request_timing.py`) logs a slow
  request at WARNING** — the only level Railway shows. A request slower than
  `SLOW_REQUEST_LOG_MS` (default 1000; `0` logs every request) gets one line:
  method, **route template** (never the path, so no id or username is logged),
  status, total time, database time and query count, outbound HTTP time per host,
  and the remainder:
  `slow request: POST /itineraries/{itinerary_id}/stops status=201 total=812ms db=45ms/14q ext=api.openai.com:610ms/1 other=157ms`.
  - **Log only, never a `Server-Timing` header** — a query count or a duration
    would tell any caller whether an account or a trip exists.
  - **Database time** comes from class-level `Engine` cursor-execute listeners;
    **outbound time** from wrapping the two seams every integration passes
    through, `requests.Session.send` and botocore's `URLLib3Session.send`
    (`install_outbound_hooks`, called in `main.py`). A new HTTP client library
    outside those two needs a hook there. A redirect is timed once.
  - The record rides a `ContextVar`, which anyio copies into the worker thread
    running a sync endpoint. The clock stops at the last body chunk, so a
    background task is not counted. It skips `/health` and `STATIC_PREFIXES`.
  - **FCM is never in a request's line.** Pushes are sent by the push worker
    after the request, in a context with no record (since 2026-10-22,
    [notifications.md](notifications.md)); until then a write that notified
    someone carried `ext=fcm.googleapis.com`.
  - Added 2026-10-20, after a Postgres service in another region slowed every
    save for weeks with nothing in the logs. See [decisions.md](../decisions.md).
- **`STATIC_PREFIXES` lives in `app/middleware/__init__.py`**, shared by the
  ETag, security-headers and request-timing middleware. **Add a new static mount
  there, not in each middleware.**

### Rate limiting

- `slowapi`, `Limiter(key_func=get_remote_address)`. **The singleton lives in
  `app/limiter.py`** to avoid a circular import — `main.py` imports routers, so
  routers cannot import from `main.py`. Import `limiter` in a router; set
  `app.state.limiter = limiter` in `main.py`.
- **In-memory store.** Sufficient for a single Railway instance; **needs Redis if
  horizontally scaled**. The same single-instance assumption appears in four
  places.

| Limit | Endpoints |
|---|---|
| 5/hour | `POST /auth/register`, `/auth/change-password`, `/web/appeal-request`, `/bug-reports`, `/web/delete-account-request` (`ACCOUNT_DELETION_RATE_LIMIT`) |
| 10/minute | `/auth/login`, `/auth/google`, `/users/me/avatar`, `/users/me/cover-image`, `/admin/login`, `/internal/moderation-sweep` |
| 60/minute | `/auth/refresh`, `POST /translations` |
| 3/hour | `/auth/forgot-password`, `/auth/resend-verification` |
| 10/hour | `/auth/accept-tos`, `/appeals`, `/web/appeal`, `POST /reports`, `/web/delete-account` |
| 30/minute | `GET /users/search`, `GET /itineraries/feed` |
| 120/minute (`SHARE_RATE_LIMIT`) | `GET /share/i/{id}`, `GET /share/u/{username}` |

The `/share` limit and the two `/delete-account` form posts answer with an **HTML**
page (`share_rate_limited.html`, `delete_account_message.html`; `Retry-After` set
through `limiter.retry_after`) rather than slowapi's JSON, because those pages
are read in browsers — `main.py`'s `_rate_limit_response` picks by path; every
other limited route keeps the JSON body, `/web/appeal-request` included.

**`GET /help/search` is the one unlimited public surface**, deliberately.
`POST /waitlist/join` was the other until the waitlist was removed (2026-12-13).

### The public surface

**A reader without an account — a person, a chat crawler, a search engine —
reaches the share-page teaser and nothing else**, and
`test_public_surface.py` proves it two ways:

- **Structurally**: it introspects `app.main.app.routes`, and every route whose
  dependency tree holds no `get_current_user` / `require_verified_email` must
  sit in `PUBLIC_ROUTES` with a category (teaser · help · legal · site ·
  auth-flow · token-form · machine-file · health · anonymous-write · internal).
  A new open route fails the suite until classified; a classified one that
  disappears fails it too. Every `/admin` route must carry the admin guard,
  mounts must be `/static`, `/uploads` or `/app`, and FastAPI's own pages exist
  only with `DEBUG`.
- **By sentinel**: a public trip, a private trip, a hidden trip and two profiles
  are seeded with a marker in every non-teaser field; every open GET (and every
  `/admin` page) is fetched signed out, plus the anonymous report POST, and a
  marker in any body or header fails it.

The four `/delete-account` routes are `token-form`: the request page and its
POST hand out nothing (the same answer for every address, with no database
session in the route — [account-deletion.md](account-deletion.md)), and the
confirm page and its POST need the emailed token.

The Flutter half is `kPublicRoutes`, pinned by
`test/core/router/public_routes_test.dart`. See
[sharing.md](sharing.md#what-a-reader-without-an-account-sees).

### Exception handling

- `ApiError` → `{detail, code, **extra}` (`main.py:345`).
- A bare `Exception` → 500 `{"detail": "Internal server error"}`, **re-raised in
  `DEBUG`**.
- **The generic handler must re-raise `asyncio.CancelledError`,
  `KeyboardInterrupt` and `SystemExit`** — intercepting these breaks Starlette's
  lifespan and the async request lifecycle.

### Config invariants

- **`SECRET_KEY` is validated at startup with `Field(min_length=32)`** — anything
  shorter raises a `ValidationError` before the server accepts traffic. Generate
  with `openssl rand -hex 32`.
- **`DEBUG=False` disables `/docs`, `/redoc` and `/openapi.json`** via
  `docs_url` / `redoc_url` / `openapi_url=None`. Never set `True` on Railway.
  Until 2026-10-19 the raw schema stayed public in production — a map of every
  endpoint for a scraper. (All three appear in a local route dump only because
  the dev `.env` sets `DEBUG=True`.)
- **Four startup validators raise** — see [constraints.md](../constraints.md#config-via-env).

### Database engine

- Pool: `pool_size=10`, `max_overflow=20`, `pool_pre_ping=True`.
- **Statement timeout 30 s** via `connect_args={"options": "-c
  statement_timeout=30000"}`. **Alembic uses its own `NullPool` engine and is not
  affected.**

### Static mounts

| Mount | Condition |
|---|---|
| `/static` | always — `app/static/`, holds the default OG image |
| `{STORAGE_PUBLIC_URL_PREFIX}` (`/uploads`) | **only when `STORAGE_BACKEND == "filesystem"`** |
| `/app` | only if `/app/web_build` exists |

**`_SPAStaticFiles` writes deployed values into the SPA's `<meta>` tags at serve
time** (`_set_meta` in `main.py`, the value attribute-escaped) and caches the
result in memory: `GOOGLE_WEB_CLIENT_ID` into `google-signin-client_id`, only
when set — the web Google plugin reads its client id from that tag, and the
value cannot be baked in at build time — and `PLAY_STORE_URL` / `APP_STORE_URL`
into `ntripi-play-store-url` / `ntripi-app-store-url`
(`app_links.web_app_store_meta`), always, so an unset store reads as not live.
The web app's Download banner reads those two.

**A page load under `/app/` that names no file is sent to its hash form**:
`/app/share/u/name` → 302 `/app/#/share/u/name`, query kept. The web app reads
only the part after `#` (it is on the hash URL strategy), so the path form
silently opened its home screen. Only a browser navigation is redirected — an
`Accept` asking for `text/html` — and the target is always `/app/#…`, so it
cannot leave the site; the app's own asset requests keep the `index.html`
fallback.

### i18n on the web

- **`SUPPORTED = ("en", "fr", "ar", "de", "es", "zh")`**; `RTL_LANGS = ("ar",)`;
  `LANG_NAMES` are deliberately untranslated.
- `resolve_lang`: **`?lang=` → `ntripi_lang` cookie → first supported
  `Accept-Language` primary subtag → `"en"`**. Share links carry no `?lang=`, so
  each reader gets their own device's language, not the sender's.
- **The app's first-launch language follows the same rule**:
  `firstSupportedLocale` (`lib/shared/data/app_locales.dart`) walks the device's
  whole language list for the first one the app ships, so a shared link's page
  and the web app's sign-in screen behind it agree. A language picked in the app
  wins, as the cookie does here.
- **No flag stands for a language, in the app or here** (since 2026-12-07): a
  language is no one country's — English, Arabic, Spanish and French are each
  spoken in many. The app's two lists, Settings ▸ Language and the pill on the
  sign-in and register screens (`LocalePickerButton`), name each language in its
  own words (`localeLabel`, untranslated in every locale, as `LANG_NAMES` is
  here); the pill shows the globe of the Settings ▸ Language row, then the code. The
  Settings list scrolls when the sheet, capped at 9/16 of the screen, is
  shorter than its rows. Regression test:
  `social_flutter/test/widgets/language_picker_test.dart`.
- `translator(lang)` falls back **per key**; a missing key returns the key itself,
  surfacing loudly in dev.
- **`LanguageCookieMiddleware`** touches HTML responses only, adds
  `Vary: Accept-Language`, and writes the `ntripi_lang` cookie (1 year,
  `samesite=lax`, `path=/`) **only on a valid `?lang=` override**.
- **Adding a language to the app's locales requires adding it to `i18n.py`
  `SUPPORTED`** or the app's `?lang=` silently falls back to English.
- Three independent translation corpora: `i18n.TRANSLATIONS` (web chrome),
  `constants/legal/<lang>` (plain text), `constants/help/<lang>` (articles), plus
  `constants/push_i18n` (tray text).

### The store buttons

- **Both stores always have a button; a store not yet live says it is coming
  soon.** The homepage's buttons follow `PLAY_STORE_URL` / `APP_STORE_URL`
  (since 2026-12-09) through `app_links.store_links(settings)`, the share pages'
  source ([app-links.md](app-links.md#the-share-pages-a-teaser-and-one-way-in)):
  a store whose URL is set is a link to its listing. A store not yet live keeps
  its button, marked `data-coming-soon`, and a tap opens a message where it was
  tapped — "Coming soon", one sentence naming that store, and **OK** (since
  2026-12-13). A phone sees only its own store's button (`platform_head`, the
  share pages' rule).
- **The message asks for nothing.** One native `<dialog>`, `_app_links.html`
  `coming_soon` (its style, `coming_soon_style`, in `<head>`), rendered once by
  the homepage and once by `_share_layout.html`, and only while a store is not
  live. It carries only the sentences true today — `soon_ios`, `soon_android`,
  and `soon_both` while neither is live — so no page says a live store is
  coming soon, not even hidden. **OK**, Escape and a tap on the backdrop close
  it. Without JS, or in a browser with no `<dialog>`, the button is a link to
  `/#get-the-app`.
- **There is no waitlist** (removed 2026-12-13, [decisions.md](../decisions.md)).
  It took an email address or a WhatsApp number with no notice at collection,
  and nothing ever deleted a row; the table was empty when it went. The
  coming-soon message opens on the same taps its form did.
- **The hero badge says which stores are live**: "Coming soon on iOS & Android"
  (`home_coming_soon`) with neither set, "Now on Android · coming soon on iOS"
  (`home_now_on_android`), its iOS mirror (`home_now_on_ios`), or "Now on iOS &
  Android" (`home_now_on_both`).
- **`#get-the-app` is the store buttons** (`<div class="hero-downloads"
  id="get-the-app">`) — the help centre's Download, the share pages' **Get the
  app** on a computer, the web app's banner and **Download the App** all go
  through it. A phone whose own store is live leaves for it from `<head>`
  (`location.replace`, the body hidden meanwhile); a computer, when a store is
  live, is scrolled to the two buttons; anyone else is told the app is coming
  soon — to the phone's own store, or to both on a computer with neither live.
  `scroll-padding-top` (the sticky nav's 64 px, plus air) keeps the buttons
  out from under the nav on arrival. The platform is `platform_head`'s answer,
  never the User-Agent again.
- **A share page's Get the app says it in place**: on a phone whose store is
  not live, `app_links_script` marks it `data-coming-soon` with that store, so
  the reader is told where they are instead of being sent to the homepage.
- **The web app's banner follows the same settings** (`DownloadAppBanner`,
  [Flutter surface](#flutter-surface)): its Download is the visitor's own live
  store, else `/#get-the-app` — on an iPhone before `APP_STORE_URL` is set, the
  homepage's message that the app is coming soon to the App Store.

## Data model

None. The `waitlist` table (migration `a95274c6b972`) was dropped on 2026-12-13
by `5fb6421fc58a`, which refuses while the table holds a row — the form stayed
live until that release, so a late sign-up stops the deploy instead of being
dropped unseen.

## API surface

| Method | Path | Auth | Notes |
|---|---|---|---|
| GET | `/` | none | the marketing homepage |
| GET | `/health` | none | `{"status": "ok"}` |
| GET | `/login`, `/register` | none | **302 → `/app/`** — server-side auth was removed |
| GET | `/terms`, `/privacy`, `/guidelines` | none | see [legal-and-age-gate.md](legal-and-age-gate.md) |
| GET | `/reset-password`, `/verify-email` | none | see [passwords-and-email.md](passwords-and-email.md) |
| GET | `/appeal`, `/appeal/{token}` · POST `/web/appeal`, `/web/appeal-request` | none | see [admin-and-appeals.md](admin-and-appeals.md) |
| GET | `/delete-account`, `/delete-account/confirm` · POST `/web/delete-account-request`, `/web/delete-account` | none (the confirm page and its POST need the emailed token) | deleting an account without the app — Google Play's deletion URL; see [account-deletion.md](account-deletion.md) |
| GET | `/robots.txt`, `/sitemap.xml`, `/llms.txt`, `/llms-full.txt` | none | see [help-centre.md](help-centre.md) |
| GET | `/.well-known/apple-app-site-association`, `/.well-known/assetlinks.json` | none | the app-link association files; **404 until configured** — see [app-links.md](app-links.md) |
| GET | `/manifest.webmanifest` | none | names the Android app (`related_applications`) so Chrome can tell a share page it is installed; **404 until `ANDROID_APP_PACKAGE` is set** — see [app-links.md](app-links.md) |

The `web` router is registered **last** (`main.py:292`), after every literal
path, because it owns `/`.

## Hosting

**Railway** (single Dockerfile at the repo root, Root Directory empty) +
**Cloudflare** DNS/proxy + **Let's Encrypt** SSL. HTTPS is enforced at the TLD
level — `.app` is on the HSTS preload list.

### How a change reaches production

Nothing is tried on production. Two Railway environments run the same
Dockerfile, each with its own API, Postgres and variables (since 2026-12-11,
[decisions.md](../decisions.md)):

| Environment | Branch | Address | Data |
|---|---|---|---|
| `staging` | `Dev` | `https://staging.ntripi.app` | its own Postgres and photo bucket, test accounts only |
| `production` | `main` | `https://ntripi.app` | real users |

1. **Push `Dev`**: staging deploys. Try the change there, on the web and on a
   phone (`scripts/android.sh`, `scripts/ios.sh`: staging unless given `prod`).
2. **Open a pull request from `Dev` to `main`.** The GitHub Action "Backend
   tests" runs on the two branches merged and shows on the pull request page.
3. **Once it is green, choose "Create a merge commit".** Never squash or rebase:
   the two branches would stop sharing history, and the next pull requests would
   conflict. Keep `Dev` if GitHub offers to delete it: staging deploys from it.
4. **The merge deploys production.** Railway's *Wait for CI* (on the API service,
   in `production`) holds the deploy, shown as *Waiting*, until the same tests
   pass on `main`. If they fail, the deploy is skipped and the live version stays
   up.
5. **The health check** (`/health`) then holds the new version back until it
   answers, so one that cannot start never replaces the live one. This holds
   only because **the API service has no volume**: with one attached, Railway
   stops the live version before it starts the new one, so every deploy went
   dark for about 25 s, and a version that could not start left the site down.
   Both environments' volumes were detached on 2026-12-12; never attach one
   (see [decisions.md](../decisions.md)).
6. Store builds come last, from the release scripts, which only ever build
   against production.

**The Action** is `.github/workflows/tests.yml`: a pull request to `main`, a push
to `main`, and a **Run workflow** button for any branch. It needs no secret: the
tests run on SQLite in memory, with no `.env`. It checks out the whole
repository, because some tests compare the server's rules with the app's copies
in `social_flutter/`. The suite is split between as many workers as the machine
has processors (`pytest -n auto`), and every worker must list the same tests: a
random value in a test's name stops the run before the first test. The Flutter
tests do not run there yet ([backlog.md](../backlog.md)).

**A direct push to `main` is refused on the developer's machine**, by
`.githooks/pre-push`. GitHub can refuse it too, but not on a private repository
with the free plan, which also leaves the merge button open while the tests run:
waiting for the green tick is a habit there, not a lock. The script's header says
how to switch it on in a new clone; `git push --no-verify` passes it in an
emergency.

**Going back** — Railway → the API service → Deployments → the previous one →
Rollback — works only when the release had **no database migration**. The older
image starts with `alembic upgrade head` too, does not know the newer revision
the database is at, and exits before the server starts. With a migration, fix it
on `Dev` and release again.

### What differs on staging

Staging shares nothing with production that holds people's data or signs
anything. The variables that differ; every other one is the same on both:

| Variable | On staging | Why |
|---|---|---|
| `DATABASE_URL` | `${{Postgres.DATABASE_URL}}`, staging's own Postgres, with its own password | Railway copies a service into a new environment without its data |
| `R2_BUCKET`, `R2_PUBLIC_URL` and the R2 token | `ntripi-staging`, `https://staging-images.ntripi.app`, a token limited to that bucket | replacing or deleting a photo on staging can never reach a real one |
| `SECRET_KEY`, `ADMIN_BASIC_PASSWORD` | their own | what leaks from staging signs nothing, and opens no `/admin`, on production |
| `SHARE_BASE_URL` | `https://staging.ntripi.app` | links, emails, and the address built into the web app |
| `ALLOWED_ORIGINS` | staging and `http://localhost:5555` | a web build on a developer's machine can use staging |
| `SEARCH_INDEXING` | `False` | search engines must not list the copy |
| `EMAIL_FROM`, `OPERATOR_EMAIL` | named "Ntripi Staging"; the owner's own mailbox | staging sends real email, and its alerts must not reach `ops@` |
| the app-link ids, `APP_OPEN_HOST`, `JIRA_*`, `SWEEP_TOKEN` | unset | the store apps claim production's links only, and a test files no real ticket |

Staging's address is also set in three places outside Railway:
- the photo bucket's CORS policy, or the web app shows no photo;
- a Cloudflare rule that bypasses the cache for `staging.ntripi.app`, or a tester
  can be handed the previous web build for up to four hours;
- Google Cloud: the Web client's JavaScript origins, or Google sign-in is refused
  on the web, and the Maps Embed key's websites, or no Google map is drawn.

`FCM_*` stays, so a phone build can test push.

**To create staging again**, duplicate `production` in Railway, and do not deploy
the copy yet: it still holds production's photo token and builds `main`. Point it
at `Dev` and set the variables above first. Railway copies every variable but the
sealed ones, which have to be typed again; check them on the Variables page,
because a list copied out of Railway has left some out. Once it runs, give its
database a password of its own with **Regenerate** (Postgres → Config →
Connection). That changes it in the database and in every variable that refers to
it; editing the variable alone locks the API out.

### The image

- The Dockerfile is multi-stage: a Flutter web build, then a Python runtime that
  copies `build/web` to `/app/web_build`. One image serves the API **and** the
  Flutter web app at `/app/`.
- **The web app's server address is the build argument `SHARE_BASE_URL`**, which
  Railway fills from the environment's own variable. It has no default: without
  it the build stops, so a staging image can never hold a web app that talks to
  production. Held by `test_docker_build_address.py`. Building by hand needs
  `--build-arg SHARE_BASE_URL=…`.
- **The container must not run as root** — the Dockerfile creates `appuser` and
  must keep `USER appuser`.
- `CMD` runs `alembic upgrade head` before uvicorn, so **migrations run at
  deploy**.
- The runtime stage is `python:3.14-slim`, the same interpreter as the
  development venv (see [decisions.md](../decisions.md)). `HEALTHCHECK` uses
  Python's stdlib, because `curl` is not guaranteed in a slim image.
- **The filesystem backend is for local development only.** On Railway it would
  need a volume at `/app/uploads`, and the API service must have none (release
  step 5 in [How a change reaches production](#how-a-change-reaches-production)).
- **`docs/` is in `.dockerignore`**, so this folder never enters the image.
- **Postgres runs in the same Railway region as the API (EU West, Amsterdam).**
  A region is set per service, so moving the API never moves the database. Until
  2026-10-20 Postgres sat in a US region: every database round trip crossed the
  Atlantic (~120 ms), each save makes 8–20 of them one after another, and saves
  took 4–6 s. To check without signing in, time
  `https://ntripi.app/share/i/not-a-uuid` (refused before any query) against
  `https://ntripi.app/share/i/<a random UUID>` (one query); in the same region
  they answer in the same time. See [decisions.md](../decisions.md).

Railway env vars, and the full optional-integration matrix, are listed in
[constraints.md](../constraints.md#config-via-env).

## Flutter surface

`main.dart`'s widget wiring, outermost first:

```
ProviderScope
└── BetterFeedback              ← ABOVE MaterialApp (see bug-reports.md)
    └── MaterialApp.router
        └── builder: Theme           ← columnSnackBars (snackbars as wide as the column)
            └── AnnotatedRegion
                └── TosGate
                    └── NotificationPoller
                        └── PushGateway
                            └── ShakeToReport
                                └── child (the routed screen)
```

- `initFirebase()` runs **before** `runApp` so the background message handler is
  registered first; it swallows a missing config so the app still launches.
- **The router** (`core/router/app_router.dart`, 672 lines) has a
  `StatefulShellRoute.indexedStack` with **five branches** — `/feed`,
  `/search`, `/itineraries`, `/saved`, `/profile/me`, in the tabs' bar's order
  (a branch's index is its tab's position) — which keeps each tab's widget
  tree alive. Root-level routes (`/splash`, `/login`, `/register`,
  `/forgot-password`, `/suspended`, and every `/itineraries/:id/...` detail route)
  sit outside it. `/profile/:userId` is declared **after** the shell so
  `/profile/me` wins. `core/router/navigation_ext.dart` holds the two halves of
  safe navigation: `popOr` to leave a screen that may be the only route, and
  `pushOverHome` / `openFromOutside` to enter one from outside the app — see
  [notifications.md](notifications.md#flutter-surface).
- **The web build shows a Download banner above the tabs**
  (`shared/widgets/download_app_banner.dart`, `DownloadAppBanner`; the shell
  shows it on the web only, dismissed for the session). Its Download always
  shows (since 2026-12-09): `downloadUrlFor` (`core/api/store_links.dart`) sends
  Android to Google Play and an iPhone or iPad to the App Store once the server
  says that store is live — the two `<meta>` tags `_SPAStaticFiles` fills, read
  once through `storeLinksProvider` — and anyone else to the homepage's
  `/#get-the-app`, which decides there. The platform is the browser's: Flutter
  web counts an iPad's Safari, which reports a Mac, as iOS by its touch points.
  Until then the button appeared only for a build given `ANDROID_DOWNLOAD_URL`,
  which the Dockerfile never passed.
- **Width decides the layout, never the platform** (`core/ui/app_layout.dart`,
  since 2026-11-07). Every screen keeps its content in one centred column of at
  most `kContentMaxWidth` (600 px): a phone fills it; a tablet, a browser window
  or a tablet in Split View centres it with plain space on both sides. Screens
  take it through `ContentColumn` — or `ContentPage`, which puts the whole
  Scaffold in the column and paints the sides, when an `AppBar` or a floating
  button sits in the Scaffold's own slots, or `SliverContentColumn`, one sliver
  at a time, when something in a scroll view may be wider
  (`shared/widgets/content_column.dart`). The column is centred on the
  *window*, not on the screen: beside the tabs' side bar a screen reaches the
  window's far edge, and `SideBarInset` (the bar's width, set by the shell)
  makes the column leave as much free at its own end.
  Full-window screens — splash, the map picker, the full-screen locations map,
  the photo viewer, the cover crop editor — and the suspended screen's own
  420 px box are the listed exceptions, each with its reason, in
  `test/content_column_guard_test.dart`, which also fails on the old
  desktop-only cap (`isDesktopWeb()` / `kDesktopMaxWidth = 480`, removed).
  Two things leave the column on purpose (since 2026-11-07, the owner's call):
  **New itinerary** stands in the screen's far corner whenever it clears the
  column there — the list keeps its own 16 px inside the column, so no second
  margin is asked for (`ColumnFabLocation`; at the column's corner, over the
  list, otherwise) — and the profile's **Passport / Lives in / Speaks** row may
  run wider than the column, out toward the side bar and the screen's far edge,
  centred on the window once it is the wider (start-aligned in the column, as
  on a phone, otherwise).
  Modal sheets are capped at the same width (`bottomSheetTheme.constraints`)
  and **every sheet opens on the root navigator** (`useRootNavigator: true`,
  held by the guard test): on a tab's own navigator a sheet was laid out in the
  tab, which beside the side bar is not centred on the window, and the bar
  stayed tappable under it. On a phone a sheet opened from a tab now covers
  the bottom bar, as a trip page's sheets always did. On a window wider than
  the column a snackbar is as wide as its content (`columnSnackBars` in
  `app_theme.dart`, applied in `main.dart`'s builder).
- **What a phone stacks sits side by side once it fits**
  (`shared/widgets/side_by_side_when_fits.dart`, since 2026-11-07):
  `SideBySideWhenFits` lays two pieces in one row when both fit at their
  natural widths — the start piece at the start edge, the end piece at the end
  edge — and otherwise stacks them, each as wide as the box: the phone layout,
  unchanged. It decides at every layout from the children's own intrinsic
  widths, so their style, the text scaler and bold text are all counted — no
  breakpoint, no `TextPainter` guess — and a child may not hold a
  `LayoutBuilder`, which cannot answer that question. `expandEnd` gives the end
  piece all the room the start piece leaves, to spread its own pieces out;
  `stackedEnd` gives the end piece a different form for the stacked layout.
  Both forms stay built and only the one shown is painted, hit and read out,
  so neither may hold a control that takes keyboard focus. The Itineraries tab
  puts its title and All / Mine / Shared side by side through it, and a profile
  its name and the Followers / Following counts — inline and spread beside the
  name, each count above its label below it. `runSpacing` (default 0, since
  2026-12-04) is the gap between the two pieces once stacked, counted in the
  stacked height and the intrinsics; `AuthHeader` (Register and the terms
  gate, [authentication.md](authentication.md)) stacks its pickers under the
  logo with it. `RenderSideBySideWhenFits.sideBySide` says which form the last
  layout chose.
- **The tabs' bar moves down the side once it fits beside the column**:
  `sideBarFits` — a window at least the column plus a `kSideBarWidth` (80 px)
  bar on each side, 760 px — puts the shell's `SideTabBar`
  (`core/router/side_tab_bar.dart`) against the window's leading edge (the
  right in Arabic). The tabs take the rest of the window, to its far edge, and
  pass the bar's width down as `SideBarInset`, so the column in them stays
  centred on the window, exactly where a root-level page (which has no bar)
  puts it. Below 760 px the `_BottomBar` stays. Both bars are drawn from one
  list of the five tabs (`ShellTab`): same order, icons, `ProfileTabIcon` and
  reset-on-tap. The side bar is the bottom bar turned on its side, styled by
  `navigationRailTheme` (labels under icons, no pill, the open tab green, a
  hairline on the edge that faces the content): each tab takes an equal share
  of the bar's whole height, as each takes an equal share of the bottom bar's
  width, with its icon and label in the middle of the share; a window too short
  for that scrolls the tabs. It is drawn by hand because `NavigationRail`
  cannot share out its height — its tabs sit in a column only as tall as they
  are — and it announces each tab the rail's way ("Tab 2 of 5", selected). It
  is 80 px wide however long a label. It decides live: resizing a window,
  turning or splitting a tablet moves the bar without remounting the open tab
  — the shell's Row keeps its two slots in both layouts, and go_router's branch
  keys would carry the state across anyway. The tabs are a semantics container
  of their own: every page in a tab sits on a route barrier that hides from
  screen readers whatever was painted before it in the same container, and
  until 2026-11-07 that was the whole side bar. Beside the side bar nothing
  reserves the home-indicator inset, so the tabs keep it; under a banner the
  side bar, like the tabs, drops the status-bar inset the banner took. The bar
  is still on the shell's screens only: trip, stop, form and other-profile
  pages stay full-screen with their back arrow.
- **Shared links are the router's other way in.** Its `onEnter`
  (`appLinkOnEnter`) and the first step of its redirect (`appLinkLaunchRedirect`),
  both in `core/router/app_links.dart`, intercept a `/share/i/…` or `/share/u/…`
  link so it never lands as it arrives: a cold start goes through splash, a link
  while running opens over the current screen, a link while signed out waits for
  the sign-in. Its landings are the root-level `/u/:username` and
  `/unavailable/:kind` — see [app-links.md](app-links.md).
- **On the web the address bar shows the screen on top** —
  `GoRouter.optionURLReflectsImperativeAPIs = true`, set in `main.dart` (it has
  no effect off the web). go_router's default showed the screen the pushes sit
  on: a trip opened from the feed left `#/feed` in the bar, a shared profile
  `#/profile/me`, and a reload landed there. Browser Back and Forward are
  unchanged — go_router already added a history entry per push. So every route
  is a URL the app can be started on, which brings two rules, both in the
  redirect and both in `app_links.dart`: **an editing form is never where the app
  starts** (`editingRouteLaunchRedirect`: the trip's or a stop's edit form and
  the add-stop form land on what they edit, the map picker on home — they save
  only under the edit claim the trip page takes before pushing them), and **a
  trip or profile URL opened signed out waits through the sign-in**
  (`signInRedirect` parks it, as a shared link is). Every route is classified
  one way or the other in `test/core/router/landing_routes_test.dart`, which
  fails on a new one.
- **Android's `MainActivity` is `launchMode="singleTask"`**, so a link tapped in
  another app reaches the running instance instead of starting a second copy in
  the caller's task. Flutter's own deep linking is on, stated explicitly in the
  manifest and `Info.plist`.
- **The shell owns the keyboard for its tabs.** Its Scaffold lifts the tabs above
  the keyboard and the MediaQuery it hands them carries **no** keyboard inset
  (`.removeViewInsets`), so a tab's own Scaffold has nothing left to lift and
  keeps the default. A root-level route has no shell above it and lifts itself.
  The full contract is in [constraints.md](../constraints.md#keyboard).
- **Every request to the API shares one connection pool**
  (`core/api/api_connection_pool_io.dart`). `createDioClient` and
  `createBareDio` both install `apiConnectionPool`, which keeps an unused
  connection open for 120 s (`kApiConnectionIdleTimeout`). Dio's own adapter
  closed it after 3 s, so most requests paid a TCP and TLS handshake. The
  timeout stays below Cloudflare's 400 s keep-alive, so the app always closes
  first. `main.dart` retires the pool when the app is hidden and when the device
  moves to another network (`networkChanges()`, in
  `core/connectivity/connectivity_service.dart`): later requests open a new
  connection, and requests under way finish on theirs. dart:io never checks a
  pooled connection before reusing it, and one kept through a sleep or a
  network switch may be dead. The web build hands requests to the browser, which
  keeps its own connections. See
  [decisions.md](../decisions.md#2026-10-25--the-app-keeps-its-connection-to-the-api-open-for-two-minutes).
- **Phones are portrait-only; a tablet turns and resizes** (since 2026-11-07).
  `OrientationPolicy` (`core/ui/orientation_policy.dart`) locks portrait when
  the screen's shortest side (`FlutterView.display`, never the app's window) is
  under 600 logical px — Android's sw600dp — and
  frees every orientation from there, re-deciding when the size changes (a
  foldable opened up) but asking the OS only when its answer moves; before the
  first size arrives it asks nothing, so a tablet held sideways never flips.
  `MainActivity.kt` requests portrait in `onCreate` on the same line, so a
  phone's launch screen is never sideways; the manifest no longer locks
  anything. The web is never locked. Tablets could not be held to portrait in
  any case: Android 16 ignores the lock on large screens for apps targeting SDK
  36, and iPad ignores it while the app can multitask (`UIRequiresFullScreen`
  is not set).
- **The launch screen is the splash's green and nothing else** (since
  2026-12-08). Before Flutter's first frame the phone shows plain
  `NtripiBrand.forest`, the background `SplashScreen` then draws its logo and
  words on, so a cold start does not flash. iOS: `LaunchScreen.storyboard` is a
  single sRGB view in that green, with no image. Flutter's 1×1 placeholder
  `LaunchImage` is gone, so `flutter build ipa` no longer warns "Launch image is
  set to the default placeholder icon". Until then an iPhone opened on the
  template's white screen. Android: `launch_background` paints
  `@color/ntripi_forest`. An installed web app's splash takes the manifest's
  `background_color`. There is no logo: it could not sit exactly where the
  splash draws its own on every screen size and language, so it would jump at
  the first frame. Held by `test/brand_green_copies_test.dart`; the brand
  green's rule is in [constraints.md](../constraints.md).
- **Build-time config is `--dart-define`**: `API_BASE_URL`, `SHARE_BASE_URL`. In
  the Docker image both are the build argument `SHARE_BASE_URL`
  ([The image](#the-image)). `scripts/android.sh` and `scripts/ios.sh` run a
  phone against staging unless given `prod`.
  The Maps Embed key left the build on 2026-10-31: it is the backend's
  `GOOGLE_MAPS_EMBED_API_KEY`, used inside `/embed/*`.

## Known gaps / TODOs

- **The homepage and `_base.html` type `https://ntripi.app` into their preview
  image's address**, so a link to staging shows production's picture. The share
  pages build theirs from `SHARE_BASE_URL`.
- **A pooled connection the network drops silently while the app is open**,
  with no network change reported, still fails the request sent down it:
  dart:io never retries, and the pool is retired only when the app is hidden or
  the network changes.
- **Android 12 and later draws its own splash first**, the launcher icon on a
  background it derives from the launch theme. Whether that background comes
  out as the brand green has not been checked on a device; if it does not,
  `android:windowSplashScreenBackground` in a `values-v31` launch theme sets it.
- **`ALLOWED_HOSTS` is absent from `.env.example`**, with the other settings
  listed in [constraints.md](../constraints.md#envexample-does-not-list-every-setting).
- An abandoned `.CLAUDE.md.swp` (16 KB, untracked) sits in the repo root.
- Tests: `test_web.py`, `test_web_i18n.py`, `test_security_middleware.py`,
  `test_storage_factory.py`, `test_error_codes.py`, `test_request_timing.py`,
  `test_docker_build_address.py` all run.

## Related

- [help-centre.md](help-centre.md) — SEO, `robots.txt`, the language cookie's other half
- [legal-and-age-gate.md](legal-and-age-gate.md) · [passwords-and-email.md](passwords-and-email.md) · [admin-and-appeals.md](admin-and-appeals.md) — the server-rendered pages
- [sharing.md](sharing.md) — the other public HTML surface
- [image-pipeline.md](image-pipeline.md) — the `/uploads` mount and storage
- [etag-concurrency.md](etag-concurrency.md) — `ETagMiddleware`'s place in the stack
- [google-sign-in.md](google-sign-in.md) — the SPA meta-tag injection
- [collaborative-editing.md](collaborative-editing.md) — why `X-Edit-Lock` is in CORS
- [app-links.md](app-links.md) — the `/.well-known` files, the link routing, `singleTask`
- [constraints.md](../constraints.md)
- [places-and-maps.md](places-and-maps.md) — the `/embed/*` map pages and their framing exception
- [account-deletion.md](account-deletion.md) — the public `/delete-account` pages and their rate limit
