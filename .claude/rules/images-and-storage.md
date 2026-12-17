---
paths:
  - "social_api/app/services/image_service.py"
  - "social_api/app/services/google_avatar.py"
  - "social_api/app/storage/**"
  - "social_api/scripts/copy_google_avatars.py"
  - "social_flutter/lib/core/media/**"
  - "social_flutter/lib/core/cache/**"
  - "social_flutter/lib/features/itineraries/presentation/widgets/cover_image_field.dart"
---

# Images and storage — uploads, processing, storage keys, picking and caching

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`app/storage/keys.py`** — `itinerary_cover_key` / `avatar_key` / `profile_cover_key`, the one builder of each image's storage key (deterministic: an upload overwrites it, a delete names it again). Every upload, delete, takedown, erasure and purge builds its key here — there were thirteen inline copies until 2026-12-15; `admin_service.parse_storage_key` reads the same shapes back.
- **`app/storage/factory.py` `delete_from_sync(key)`** — the one best-effort storage delete from sync code on a worker thread (`asyncio.run`). `anyio.from_thread.run` works only on anyio's own threads and raises on `asyncio.to_thread`'s — the in-process sweep's — so never use it for code the sweep reaches.
- **`app/services/image_service.py`** — `process_and_store(raw, key, processor, *, cache_bust)` for all image uploads. `cache_bust=True` for user avatar/cover (stable keys need `?v=`), `False` for itinerary covers (never carried `?v=`).
- **`app/services/google_avatar.py` `copy_photo(db, user, url)`** — the one way a sign-in provider's photo becomes an avatar, never by storing its URL: `photo_source` accepts only https on Google's photo host (`lh<N>.googleusercontent.com`, no userinfo, port, query or fragment) and asks for 800 px; `_fetch` reads it without following a redirect, in 5 s, under the upload limit; `process_and_store` with `process_imported_avatar_image` (the avatar square, minus the 600 px floor) scans it and stores it under the account's own avatar key. Anything wrong answers None, never an exception — the account starts without a photo. A refused photo commits the session for its audit row, so the Google sign-up calls it after the account's commit, through `copy_photo_from_worker` (anyio; never from the sweep). `scripts/copy_google_avatars.py` (dry run first) copies the accounts made before 2026-11-09 — run on production on 2026-12-13 (four copied, none removed).
- **`lib/core/media/image_pick.dart` `pickImageToCrop({maxBytes})`** — the one way the app picks a picture (the cover field, the profile photo): the gallery (phones resize to 2400 px and re-encode; the web hands over the file as it is), then `vetPickedImage`, cheapest first — the format from the file's first bytes (`core/media/image_format.dart` `sniffImageFormat`; JPEG, PNG, WebP, GIF, BMP and AVIF everywhere), the size, in a browser an AVIF's re-encode to PNG (`browser_reencode_web.dart`, `createImageBitmap` — Flutter's web engine sends AVIF to WebCodecs, which Edge refuses), and last `isLikelyNsfw`. It answers `PickedImage` or `PickRefused`, whose `message(l10n)` names the refused format (`imageFormatUnsupported`). `test/image_pick_guard_test.dart` fails on an `image_picker` import anywhere else.
- **`lib/core/cache/image_cache.dart` `ImageCacheEviction`** (`imageCacheEvictionProvider`) — the one way an itinerary cover is cleared from the image cache, disk and memory: before the trip page's and the Itineraries tab's pull, and after a form save that changed the cover. A cover keeps its storage key when replaced, so this is how a new one shows. Best-effort: a cache that cannot be cleared costs a stale cover, never the reload or the save, and its error never escapes into a RefreshIndicator. Never call `CachedNetworkImage.evictFromCache` for a cover directly.
- **`lib/core/cache/image_cache.dart` `absoluteImageUrl(url)`** — the one way a stored image URL becomes one an image can load: filesystem storage answers a relative `/uploads/…`, R2 an absolute URL, which passes through. Never re-inline the `startsWith('/')` ternary — it had seven copies. Beside it, `cachedImageProvider` turns a stored URL into an `ImageProvider` through `NtripiImageCacheManager`, a provider so a test can draw without the real cache — how the shell draws the Profile tab's photo (`shared/widgets/profile_tab_icon.dart` `ProfileTabIcon`: the icon's own 24 px box, the person icon as every fallback, a ring in the bar's selected color when open).

## Hosting / Deployment

CSAM hash matching has **no app config** — Cloudflare's CSAM Scanning Tool does it at the edge (dashboard toggle: Caching → CSAM Scanning Tool, notification address = `OPERATOR_EMAIL`). It requires `STORAGE_BACKEND=r2` served from a **proxied custom domain**; a `pub-*.r2.dev` `R2_PUBLIC_URL` bypasses the zone and silently disables the whole layer (the storage factory logs a warning). It scans **serve-time, not upload-time**, blocks matched URLs at the edge, and emails a **daily digest** — it does **NOT** file with NCMEC on our behalf. Removal, the CyberTipline filing (24h from the notice), and preservation are ours: `social_api/docs/media_pipeline_spec.md` + `csam_response_runbook.md`.

`STORAGE_BACKEND=r2` with any `R2_*` var missing now **raises at startup** — silently writing to a filesystem path production no longer serves (the `/uploads` mount is filesystem-only) would strand every upload and take images out from behind Cloudflare. The filesystem backend is for local development only: on Railway it would need a volume at `/app/uploads`, which the API service must not have (above).

## What NOT To Do

- Do NOT store a sign-in provider's photo URL as an avatar — copy it through `google_avatar.copy_photo`; a URL outside our storage skips the image scan, the EXIF strip and the CDN's CSAM scan, and can change on the provider's side after any check
- Do NOT fetch a photo URL from anywhere but Google's photo host, or follow its redirect — `photo_source` and `_fetch`; a server fetching whatever URL it is handed is a request forgery
- Do NOT point `R2_PUBLIC_URL` at a `pub-*.r2.dev` domain in production — it bypasses the Cloudflare zone and silently disables CSAM scanning entirely
- Do NOT swallow `openImageCropOverlay`'s throw — it throws when the picked picture cannot be decoded (a damaged file whose first bytes pass the format check); say `couldNotLoadImage`, or the pick looks ignored
- Do NOT pick a picture with `ImagePicker` directly — `pickImageToCrop` is what names an unsupported format before the NSFW model or the crop editor loads (`image_pick_guard_test.dart`)
- Do NOT judge a picked file by its name or MIME type — Android's picker re-encodes a HEIC photo to JPEG and keeps the `.heic` name; `sniffImageFormat` reads the first bytes
- Do NOT hand a picked AVIF to Flutter's decoder on the web — its engine sends AVIF to WebCodecs' `ImageDecoder`, which Edge refuses for every AVIF; `vetPickedImage` has the browser re-encode it to PNG first
- Do NOT bypass the storage abstraction
- Do NOT skip EXIF stripping on uploaded images
