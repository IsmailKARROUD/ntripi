---
paths:
  - "social_api/app/main.py"
  - "social_api/app/config.py"
  - "social_api/app/dependencies.py"
  - "social_api/app/database.py"
  - "social_api/app/limiter.py"
  - "social_api/app/errors.py"
  - "social_api/app/middleware/**"
---

# Backend — HTTP stack, configuration and database settings

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`app/middleware/__init__.py`** — `STATIC_PREFIXES` shared by the ETag, security-headers and request-timing middleware; add new static mounts there, not in each middleware, and test a path with `is_static_path()` (segment boundary) — a bare `startswith("/app")` also matched `/appeal` and `/appeals` and stripped their security headers.

### Security Middleware Stack

`add_middleware` is **LIFO** — the last `add_middleware` call is the outermost layer (receives requests first, responses last). The correct code order to achieve the desired runtime order is:

```
Code order (first added → innermost):     Runtime request order (outermost first):
  RequestTimingMiddleware           →        ProxyHeadersMiddleware
  OpenHostMiddleware                →        ClientIPHeaderMiddleware
  LanguageCookieMiddleware          →        TrustedHostMiddleware
  ETagMiddleware                    →        ContentSizeLimitMiddleware
  CORSMiddleware                    →        SecurityHeadersMiddleware
  SecurityHeadersMiddleware         →        CORSMiddleware
  ContentSizeLimitMiddleware        →        ETagMiddleware
  TrustedHostMiddleware             →        LanguageCookieMiddleware
  ClientIPHeaderMiddleware          →        OpenHostMiddleware
  ProxyHeadersMiddleware            →        RequestTimingMiddleware
```

Key rules:
- **`ProxyHeadersMiddleware`** (`uvicorn.middleware.proxy_headers`) is outermost — it rewrites `X-Forwarded-Proto` into the scheme (HSTS needs it) and `X-Forwarded-For` into `request.client.host`. With `trusted_hosts="*"` uvicorn 0.41 takes the **leftmost** X-Forwarded-For entry, and Cloudflare *appends* to a client-supplied header, so on its own that IP is caller-chosen.
- **`ClientIPHeaderMiddleware`** (`app/middleware/client_ip.py`), just inside ProxyHeaders, has the last word on `request.client`: it takes `CLIENT_IP_HEADER` (default `cf-connecting-ip`, which Cloudflare overwrites) and falls back to the X-Forwarded-For answer when the header is absent (local dev). Every `slowapi` limit keys on this — before 2026-09-28 any caller could forge its IP past login/register/report/appeal limits. A request that reaches Railway directly can still forge either header; closing that is edge config.
- **`RequestTimingMiddleware`** is added first, so it is innermost; it rewrites nothing. **`OpenHostMiddleware`** (`app/middleware/open_host.py`) comes next: on `APP_OPEN_HOST` it serves `/.well-known/*` as the main host does and redirects everything else to `SHARE_BASE_URL` (a share path with `?app=missing`); inside `SecurityHeadersMiddleware`, so its redirects carry HSTS; unset, it does nothing. **`LanguageCookieMiddleware`** touches only `text/html` responses. None of the three affects the security ordering.
- **Request timing is a log line, never a response header** (`app/middleware/request_timing.py`). A request slower than `SLOW_REQUEST_LOG_MS` (default 1000, `0` = every request) logs one WARNING line — the only level Railway shows: `slow request: POST /itineraries/{itinerary_id}/stops status=201 total=812ms db=45ms/14q ext=api.openai.com:610ms/1 other=157ms`. It logs the **route template, never the path** (no id or username), and a `Server-Timing` header is forbidden: a query count or a duration tells any caller whether an account or a trip exists, undoing the timing-safe login and the identical 404s. Database time comes from class-level `Engine` cursor listeners; outbound time from wrapping the two seams every integration passes through, `requests.Session.send` and botocore's `URLLib3Session.send` (`install_outbound_hooks`) — a new HTTP client library needs a hook there. The record rides a `ContextVar` that anyio copies into the endpoint's worker thread; the clock stops at the last body chunk, so background tasks are not counted.
- **`TrustedHostMiddleware`** reads `ALLOWED_HOSTS` from settings (comma-separated). The apex domain and wildcard must both be listed separately (`ntripi.app,*.ntripi.app`) — Starlette's wildcard does not match the bare apex.
- **`SecurityHeadersMiddleware`** (`app/middleware/security_headers.py`) applies `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `Content-Security-Policy: frame-ancestors 'none'`, and (HTTPS only) `Strict-Transport-Security: max-age=31536000`. CSP uses only `frame-ancestors` — `default-src 'self'` is meaningless for a JSON API. `SEARCH_INDEXING=False` (staging only, default `True`) adds `X-Robots-Tag: noindex, nofollow` to every answer, static mounts included.
- **`CORSMiddleware`** must use explicit method and header lists — never `["*"]`. Current whitelist: methods `GET POST PATCH DELETE OPTIONS`; headers `Content-Type Authorization If-Match If-None-Match`.
- **Rate limiting** (`slowapi`) — the limiter singleton lives in `app/limiter.py` to avoid circular imports (main.py imports routers; routers cannot import from main.py). Import `limiter` in router files; call `app.state.limiter = limiter` in `main.py`. Current limits: register 5/hour, login 10/minute, search 30/minute, `POST /translations` 60/minute. In-memory store — sufficient for single-instance Railway; needs Redis if horizontally scaled. **Emailed links are limited per account, not here**: `email_token_service.within_limits` counts the account's `email_tokens` rows (password reset 2/hour and 5/24 h, the deletion link 2/24 h) — a deploy never resets it, and over a limit nothing is sent and the answer does not change.
- **Generic exception handler** must re-raise `asyncio.CancelledError`, `KeyboardInterrupt`, and `SystemExit` — intercepting these breaks Starlette's lifespan and async request lifecycle.

### Config Invariants
- `SECRET_KEY` is validated at startup with `Field(min_length=32)` — anything shorter raises a `ValidationError` before the server accepts traffic. Generate with `openssl rand -hex 32`.
- `ALLOWED_HOSTS` (comma-separated) drives `TrustedHostMiddleware`. Default: `ntripi.app,*.ntripi.app`. On Railway add `healthcheck.railway.app`, the host its health check sends: without it every check answers 400 and no deploy goes live.
- `DEBUG=False` disables `/docs`, `/redoc` and `/openapi.json` (`docs_url` / `redoc_url` / `openapi_url=None`). Never set `True` on Railway.

### Database Invariants
- Pool: `pool_size=10`, `max_overflow=20`, `pool_pre_ping=True`.
- Statement timeout: 30 s via `connect_args={"options": "-c statement_timeout=30000"}`. Alembic uses its own `NullPool` engine and is not affected by this timeout.

### ETag / If-None-Match (cache validation, bandwidth-saving)
- `ETagMiddleware` in `app/middleware/etag.py` hashes every GET JSON response body to a 16-char opaque ETag and sets `Cache-Control: private, no-cache`. When the client returns the value via `If-None-Match`, the middleware replies `304 Not Modified` with an empty body.
- The middleware skips non-GET, non-JSON, non-2xx responses, and the `/uploads`, `/static`, `/app` static mounts.
- If an endpoint sets its own `ETag` header (e.g. `GET /itineraries/{id}` reusing the concurrency token), the middleware emits **`"<that token>;<body hash>"`** and 304s against the composite. The token alone could not validate a cache: the rating aggregate and moderator hides change the body without moving `updated_at`, so viewers kept stale averages and a stale `hidden` flag indefinitely. `require_etag` reads only the part before `;`, so the header still works as an `If-Match`; tests compare it with `conftest.concurrency_part()`.
- The middleware uses `_normalize_etag` on both sides of the comparison, so Cloudflare's `W/` weak downgrade still matches.

## Hosting / Deployment

Optional (request timing): `SLOW_REQUEST_LOG_MS=1000` — a request slower than this is logged at WARNING with its database, outbound-HTTP and remaining time. `0` logs every request: set it for an investigation, then put it back, because Railway keeps every WARNING line. The default needs no deploy change.

## What NOT To Do

- Do NOT let any path but `/embed/*` be framed — `is_embed_path` is the only exception to `X-Frame-Options: DENY`
- Do NOT drop `X-Edit-Lock` from CORS `allow_headers` — the browser preflight fails before the request is sent
- Do NOT use `allow_origin_regex=".*"` in CORS — explicit list only
- Do NOT use `allow_methods=["*"]` or `allow_headers=["*"]` in CORS — explicit lists only
- Do NOT omit `ProxyHeadersMiddleware` when deploying behind Railway/Cloudflare — rate limiting will throttle all users from the same proxy IP without it
- Do NOT remove `ALLOWED_HOSTS` or set it to `*` in production — always whitelist `ntripi.app,*.ntripi.app` (and `healthcheck.railway.app`, or Railway's health check is refused)
- Do NOT set `SECRET_KEY` shorter than 32 characters — startup will refuse to start
- Do NOT expose `/docs`, `/redoc` or `/openapi.json` in production — `DEBUG=False` disables all three; do not override `docs_url`/`redoc_url`/`openapi_url` unconditionally
- Do NOT catch `asyncio.CancelledError` in exception handlers — re-raise it; intercepting it breaks Starlette's lifespan
- Do NOT add new rate-limited endpoints without importing `limiter` from `app/limiter.py` (not from `app/main.py` — circular import)
- Do NOT put request timing in a response header (`Server-Timing` or any other) — a query count or a duration tells any caller whether an account or a trip exists; `RequestTimingMiddleware` logs the route template instead
- Do NOT key a rate limit on X-Forwarded-For alone behind Cloudflare — its leftmost entry is caller-chosen; `ClientIPHeaderMiddleware` sets the client from `CLIENT_IP_HEADER`
