---
paths:
  - "social_flutter/**"
---

# Flutter — every file under `social_flutter/`

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`lib/core/storage/secure_storage.dart` `hasLiveRefreshToken()`** — the one "is somebody signed in" check (router redirect, splash, `hasSessionProvider`, the link guard); never re-inline the refresh-token-and-expiry read.
- **`lib/core/providers/reload_keeps_content.dart` `ReloadKeepsContent`** — the one way a notifier fetches again what a screen shows: `reloadKeepingContent(fetch, onApply:)`, behind every `refresh()` and `_adopt`'s GET. Its screen half is `shared/widgets/reload_report.dart` `reportReloads(context, [...])`, the one way a pull-to-refresh or Retry reports a failure; `refusesContent(error)` in `core/api/api_client.dart` decides which answers replace the content. Rules under **Frontend**.

### ETag / If-None-Match (cache validation, bandwidth-saving)

- Flutter side: `CachePolicy.request` in `lib/core/api/api_client.dart` honors `Cache-Control` + `ETag` automatically — no per-call changes. A reload (`forceRefreshOptions()`) skips the validator and never takes the stale-on-error copy; a first load still falls back to it.

### Frontend

- Feature-first: `features/<feature>/{data,domain,presentation,providers}`
- Manual `fromJson`/`toJson` — no build_runner/json_serializable
- Three async states always: loading, error, data (and empty)
- **A reload never blanks content already on screen** (since 2026-10-25). Riverpod 3 carries the previous value into every `AsyncLoading` / `AsyncError` a notifier writes, and `when()` still draws them as the loader and the error view — so every `refresh()` goes through `ReloadKeepsContent.reloadKeepingContent`, the only place those two states are written:
  - **Nothing on screen** (first load, Retry from the error view): the loader, then the answer or the error.
  - **Content on screen**: it stays mounted, every opened "view more" with it. An answer replaces it in place — unless a save, a dismissal or a removal wrote the state while the reload was in flight, and then that newer state stands. A refusal (`refusesContent`: 401/403/404/410 — gone, blocked, no longer yours) replaces it with the error view. Any other failure (timeout, offline, 5xx) leaves it and comes back as a `ReloadFailure`.
  - A screen reports a user-started reload with `reportReloads` (a SnackBar — full-screen routes only); a reload the app starts ignores the result. Paging bookkeeping goes in `onApply`, and a `loadMore` page requested before a reload landed is dropped.
  - Reloads are forced and never answered from the HTTP cache's stale copy (`forceRefreshOptions()`); first loads still are.
  - `test/reload_keeps_content_guard_test.dart` fails on a loading/error write, an `AsyncValue.guard` or a `refresh()` outside the mechanism (allowlisted: `PlaceSearchNotifier`, where a new query must not keep showing the last one's results), and on a `.refresh()` in `presentation/` outside `reportReloads(...)` or `unawaited(...)` — a reload is reported or dropped on purpose, never by accident.
  - Whatever a pull does before its reload (clearing covers) is best-effort and cannot stop it: `ImageCacheEviction`.
- **A write answers with what the screen shows next, and the app never re-downloads after its own write** (project-wide since 2026-10-22). Named exceptions only: content an answer cannot carry (someone's trips or followers after an unfollow or removal, the feed after a block or unblock, a new row in a list); pull-to-refresh and Retry; sign-in, sign-out and token exchanges; invalidating data no open screen shows. Its applications:
  - **Trip saves**: every trip edit and both creates in `ItineraryRepository` go through `_tripEdit`, which sends `?return=itinerary`; all 15 saves in `ItineraryDetailNotifier` are one call to `_save` / `_saveTrip`, which runs `_write`, `_adopt` (the answered trip becomes the state — the next `If-Match` comes from its `updated_at`, and `addStop` returns the stop the answer's `createdId` names) and `_syncListRows` (the trip's row in Mine / Shared with me becomes `Itinerary.summary` of the answer). A create's trip waits in `tripSeedsProvider` and `build()` takes it, so the new trip opens with no GET. `refresh()` is for pull-to-refresh and Retry; the first load is `build()`.
  - **Editors**: a grant or revoke downloads nothing; `EditorsNotifier.leave` sets `can_edit` false through `editRightsEnded` and drops the Shared row.
  - **Follows and blocks** adopt the `counts` their answer carries — `adoptMyCounts` / `adoptTheirFollowState`, only onto a profile already loaded (reading one that is not builds it, which is a GET).
  - **Accepting the terms** adopts the answered profile (`MyProfileNotifier.adopt`); **an appeal** the answered violations list (`MyViolationsNotifier.adopt`); **a rating** the aggregate (`adoptRatingAggregate`), and the ratings page when it is loaded (`RatingsPageNotifier.adopt`).
  - An answer that replaces a whole GET body — the trip, the profile, the violations list, the ratings page — is also written into the HTTP cache as that GET's entry (`cacheAsGet`): the copy shown offline, which the old reload kept current.
- **Every request to the API travels on one connection pool** — `apiConnectionPool` (`core/api/api_connection_pool_io.dart`), installed by `createDioClient` and `createBareDio`, the only two Dio clients for `kApiBaseUrl` (`api_connection_pool_test.dart` fails on a third). Its `HttpClient` keeps an unused connection for `kApiConnectionIdleTimeout` (120 s): Dio's own adapter closes it after 3 s, and a new connection costs a TCP and TLS handshake (about 50 ms on Wi-Fi from Belgium, more on mobile data). 120 s is above the 30 s lock heartbeat and the 60 s poll, so either keeps the connection warm, and below Cloudflare's 400 s HTTP/1.1 keep-alive, so the app always closes first. dart:io never checks a pooled connection before reusing it and never retries, so `main.dart` **retires** the pool when the app is hidden and when `networkChanges()` (`core/connectivity/connectivity_service.dart`) reports another network: later requests open a new connection, requests under way finish on theirs. Retiring sets the old client's `idleTimeout` to zero, because `close()` would also cancel a request still connecting. On the web the browser keeps its own connections and the pool only delegates. The third-party clients (geocoding, People API, link previews) keep Dio's default — their servers' idle limits are unknown.
- **Never touch `ref` in `State.dispose()`** — `ref` resolves through `BuildContext`, which is already deactivated by then, so `ref.read(...)` throws `StateError: Using "ref" when a widget is about to or has been unmounted is unsafe`. To call a notifier on the way out, hold it in a field: `NotifierType? _notifier;` assigned in `build` via `ref.watch(someProvider.notifier)` (watched, not read once in `initState` — an invalidation swaps the instance and `dispose` must reach the live one), then call `_notifier?.method()` in `dispose`. Safe only because the provider is not `autoDispose`, so the notifier's own `ref` outlives the screen; an `autoDispose` provider needs `ref.keepAlive()` or the work moved into the notifier's `ref.onDispose`. Live example: `notifications_screen.dart` flushing the deferred-delete queue.

## Data Conventions

### Stop Place Types

Flutter: always use `PlaceType.fromString()` — handles legacy values (`travel` is the pre-rename spelling of `transport`; the backend rejects it), returns null for unknowns. The other server enums follow the same rule: `AnnotationType.fromString` degrades an unknown value to `info` and `TransportMode.fromString` to `car` — never `values.byName` on a server string, which would fail the whole itinerary parse.

## Testing

**Flutter:** `http_mock_adapter` for Dio mocking. `FlutterSecureStorage.setMockInitialValues({})` for auth state. Shared support lives in `test/support/` — `RecordingDio` (a mocked Dio that logs every request, so "no GET after the write" is an exact assertion, and whose `hold(path)` keeps a request off the wire until the test lets it through — how a test looks at the screen while a reply has not landed), `HeldClaim` (an edit claim this device holds), the trip JSON builders (`tripJson`, `stopJson`, `tripAnswer`…) and `kZeroCounts`; reuse them, never copy them into a test.

## What NOT To Do

- Do NOT touch the widget `ref` in `State.dispose()` — it is backed by `BuildContext`; capture the notifier while mounted (`didChangeDependencies` + a watch in `build`) and call that
- Do NOT let a background read write `AsyncLoading` or `AsyncError` — nobody asked for it, and blanking a correct badge or a loaded feed over one dead-tunnel request is worse than a value that is a minute stale
- Do NOT write `AsyncLoading` or `AsyncError` into a notifier's state, or assign it an `AsyncValue.guard` result, outside `ReloadKeepsContent` — `when()` draws both over the content even while they carry its value; reload through `reloadKeepingContent`, and `reload_keeps_content_guard_test.dart` fails until you do
- Do NOT pull-to-refresh with `ref.invalidate` — it returns at once, so the spinner ends before the data comes back, and a failed rebuild replaces the content with the error view; give the notifier a `refresh()` through `ReloadKeepsContent`
- Do NOT put anything that can throw or hang ahead of a pull's reload — clearing covers goes through `ImageCacheEviction`, which swallows a cache failure; `CachedNetworkImage.evictFromCache` called directly let a throw skip the reload and escape into the RefreshIndicator, and turned a saved itinerary form into a reported failure
- Do NOT let a reload be answered from the HTTP cache's stale copy — it comes back as a success, so the failure is never reported, and it can be older than the screen (rows and counts adopted from write answers are never stored); `forceRefreshOptions()` turns the fallback off, first loads keep it
- Do NOT set `state` or call `ref.invalidate` after an `await` in a notifier without checking `ref.mounted` — logout disposes the provider mid-flight and a disposed `Ref` throws
- Do NOT gate on `authNotifierProvider` for "is somebody signed in?" — splash restores sessions without setting it; use `hasSessionProvider`
- Do NOT re-download after the app's own write — a write answers with what the screen shows next and the app adopts it; only the named exceptions (content no answer carries, pull-to-refresh and Retry, sign-in/out and token exchanges, data no open screen shows) may invalidate. A new write that leaves a screen stale gets an answer (`return_requested`), not a refetch
- Do NOT read a provider's `.notifier` to adopt an answer into a profile, a ratings page or a violations list that may not be loaded — reading it builds it, which is the GET; check `exists` first (`adoptMyCounts`, `adoptTheirFollowState`)
- Do NOT subtract one from a follower/following count on the client after a row action, and do NOT refetch the profile for it either — adopt the `counts` the write's answer carries; a local ±1 from a stale row would count twice
- Do NOT use `--web-renderer` flag in Flutter (removed in 3.29)
- Do NOT store tokens or sensitive user data in Riverpod provider state — use `flutter_secure_storage` only
- Do NOT add a keep-alive user-scoped provider without adding it to `_userScopedProviders` in `auth_provider.dart` — that list is reset on sign-in and sign-out, and a provider missing from it shows one account's data to the next person on the device
- Do NOT key the HTTP cache on the URL alone — `ntripiCacheKey` (`core/api/cache_key.dart`) prefixes the JWT `sub`, and every `CacheOptions` (including `forceRefreshOptions()`, whose options replace the interceptor's) and `CacheEvictInterceptor` must use it
- Do NOT build a Dio for the API outside `createDioClient` / `createBareDio` — they install `apiConnectionPool`; any other client opens a new connection after every 3 s pause and keeps a dead one across a sleep or a network change
- Do NOT raise `kApiConnectionIdleTimeout` to 400 s or above — Cloudflare closes an idle HTTP/1.1 connection at 400 s, and a request sent as both ends close fails instead of being slow
- Do NOT retire the API's connections with `HttpClient.close()` — even with `force: false` it cancels a request still opening its connection; set the old client's `idleTimeout` to zero, as `ApiConnectionPool.retire` does
- Do NOT let a background timer (heartbeat, poll) run while the app is not resumed, or outlive every screen that needs it — `EditLockNotifier.attach()`/`detach()`
- Do NOT call `ref.read` / `ref.watch` / `ref.invalidate` inside `State.dispose()` — it throws at runtime; capture the notifier in a field from `build` and call it from there
