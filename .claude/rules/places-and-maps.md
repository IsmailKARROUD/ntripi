---
paths:
  - "social_api/app/services/google_places.py"
  - "social_api/app/services/stop_location.py"
  - "social_api/app/validators/map_link.py"
  - "social_api/app/routers/embed.py"
  - "social_api/app/routers/places.py"
  - "social_api/app/templates/embed.html"
  - "social_flutter/lib/features/itineraries/**/*place*"
  - "social_flutter/lib/features/itineraries/**/*google*"
  - "social_flutter/lib/features/itineraries/**/*map*"
  - "social_flutter/lib/features/itineraries/domain/search_bias.dart"
  - "social_flutter/lib/features/itineraries/domain/trip_route.dart"
  - "social_flutter/lib/features/itineraries/presentation/stop_form_screen.dart"
  - "social_flutter/lib/features/itineraries/presentation/widgets/link_preview_card.dart"
  - "social_flutter/lib/features/itineraries/presentation/widgets/route_start_sheet.dart"
  - "social_flutter/lib/features/itineraries/data/link_preview_service.dart"
  - "social_flutter/test/support/map_link_samples.json"
---

# Places and maps — place search, Google places, map links and embeds

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`app/services/stop_location.py` `normalize(fields, existing, now)`** — the one place a stop write becomes a location the rules allow (`docs/features/places-and-maps.md`): from Google only a place ID and the user's own search text; never coordinates beside a link or a Google place (`extract_place_id` reads a `ChIJ…` out of a link's text, no fetch); a body without `place_source` (installed builds) read from what it sends; the refresh stamps move only when the ID changes. `add_stop` and `update_stop` run it before their moderation scan; a new stop write path must too.
- **`app/validators/map_link.py` `is_google_maps_link(url)`** — the one check of a stop's `map_url` (behind `validate_google_maps_url`), mirrored rule for rule by the app's `isGoogleMapsUrl` (`google_maps_links.dart`): only the link shapes Google Maps produces — never Google's own redirect pages (`maps.google.com/url?q=…`, `/amp/s/…`), a dot segment raw or escaped, a userinfo or port, a backslash, an invisible character or a web address in the query or fragment. Both suites read one list, `social_flutter/test/support/map_link_samples.json` — add a case there, never to one side. The stop page opens, and the trip's route reads, only a link it accepts. Links stored before 2026-11-08 are cleared once by `scripts/clear_unsafe_map_links.py` (dry run first). `map_link_words(url)` beside it reads the words a link carries — a place's or a search's name in the path, the `q` / `query` / `destination` / `origin` / `waypoints` / `daddr` / `saddr` text — which `add_stop` / `update_stop` scan with the stop's text in one request (`_scan_itinerary_text(also_scan=)`, outside the link rule) and the sweep's re-check reads.
- **`app/services/google_places.py`** — the only caller of Google Places (Autocomplete for the form's fallback, the free IDs-only Details call for the yearly refresh). Fails quiet, logs status codes and exception classes only — never a body, a search text or a suggestion. No Place Details on the search path, ever (a suggestion carries its place ID; a session would only add cost).
- **`lib/features/itineraries/data/google_embed_urls.dart` `GoogleEmbed`** — the only builder of a Google map's address: a page on our server (`/embed/place|point|search|directions`, `routers/embed.py`) that frames Google's Maps Embed API with the backend's key. Shown through `widgets/google_map_embed.dart` (`GoogleMapEmbed`: WebView on phones, iframe on web, display-only — no zoom, no pan, the owner's choice; it **absorbs** pointers, never ignores them, so the card or `GestureDetector` around a map hears the tap — the trip's Map view opens the route sheet, or its one place, through `MapsLauncherService.openPoint`). A test builds one on `test/support/fake_webview_platform.dart`. `test/google_embed_source_guard_test.dart` fails on a `maps/embed/v1` URL or an Embed key anywhere in `lib/`, the Dockerfile or the scripts.
- **`lib/features/itineraries/presentation/widgets/place_search_box.dart` `PlaceSearchBox`** — the stop form's one search box: OSM on submit (never as the user types), and in the Google Maps segment the Google fallback (a "Search on Google Maps" row, the switch on an empty submitted OSM search, suggestions that follow the typing) with each source's attribution. A pick folds its list away — the words stay in the field, the answer in its `autoDispose` provider — and the list comes back on focus or a tap. `domain/search_bias.dart` is where it looks first; `domain/trip_route.dart` `tripRoute` is the one "trip as a route" (route link and Map view).
- **`lib/features/itineraries/presentation/widgets/place_type_icon.dart` `PlaceTypeIcon(type, {size, color})`** — the one way a place type's glyph is drawn (stop card corner, stop page chip, arrange chips, the stop form's row and type sheet). Ten are Material icons; **Pray is raised palms** (🤲, Font Awesome's `handsHolding`), never a church — the type covers church, mosque, temple, synagogue and shrine. Font Awesome's glyph is 1.25 em wide and fills its em box, so it is fitted into the middle 20 of 24 px Material draws in; a plain `Icon` would draw it off-centre. `PlaceType` carries no `IconData`, and a size or color left out comes from the ambient `IconTheme`, as with `Icon` (`place_type_icon_test.dart`).

## Hosting / Deployment

Optional (Google Maps Platform — place search and every Google map): `GOOGLE_PLACES_API_KEY` (server only; restrict it to Places API (New)) · `GOOGLE_MAPS_EMBED_API_KEY` (a **new** key restricted to the Maps Embed API and the website referrers `https://ntripi.app/*` plus the dev API host — it is written into `/embed/*` pages browsers load; never the old build-time key) · `GOOGLE_PLACES_USER_HOURLY_LIMIT=60` · `GOOGLE_PLACES_TIMEOUT_SECONDS=5` · `GOOGLE_PLACE_REFRESH_DAYS=365` · `GOOGLE_PLACE_REFRESH_BATCH=100` · `PLACE_SEARCH_RATE_LIMIT=60/minute` · `EMBED_RATE_LIMIT=240/minute` · `EMBED_FRAME_ANCESTORS=self` (add a local web build's origin, e.g. `self http://localhost:5555`; a bare `self` is quoted for CSP). Each key unset ⇒ that half is invisible (no Google row, no Google map, the List/Map toggle hidden). Autocomplete is billed per request — 10,000 free a month, then about $2.83 per 1,000, **with no hard stop by the user's choice** — so set a Google Cloud budget alert on the project. The Embed API and the yearly IDs-only refresh are free. Deploy the backend (with Terms 3.2, which re-prompts every user once) before shipping app builds; keep the old build-time Embed key alive until builds older than 2026-10-31 have aged out.

## What NOT To Do

- Do NOT use the Google Maps SDK — maps we draw are flutter_map + OSM; a Google map appears only through the `/embed/*` page (`GoogleEmbed` + `GoogleMapEmbed`)
- Do NOT store any Google content but a place ID — not a suggestion's name or address, not coordinates read from a Google link (`stop_location.normalize`, `ck_stops_link_no_coords`, `ck_stops_place_id_no_coords`); and do NOT put a Google place on an OSM map
- Do NOT prefill a stop's name from a Google suggestion or a pasted link — the user types it; an OSM pick fills it only when the field is empty
- Do NOT fetch a pasted link from the stop form, or import `link_preview_service.dart` there — read links with `google_maps_links.dart` (`stop_form_link_fetch_guard_test.dart`)
- Do NOT leave a map link's words out of a stop write's scan, or hold them to the link rule — `map_link_words` through `_scan_itinerary_text(also_scan=)`; Google shows them in the map's search box, and a search for `Hotel atlas.ma` is legal
- Do NOT accept a map link on its host alone, or decide with `Uri.parse` / `urlparse` — Google's redirect pages share the Maps hosts, `Uri.parse` resolves the `../` the check must see, and `urlparse` reads `https://evil.example\@maps.google.com/` as Google's; use `is_google_maps_link` / `isGoogleMapsUrl`, held to one sample list, and open a stored link only when it passes
- Do NOT search Nominatim as the user types — every OSM search box searches on submit; the policy forbids autocomplete and caps the whole app at one request a second
- Do NOT empty `PlaceSearchBox`'s field or clear its results from the form when a place is picked — the box folds its list and keeps the answer, so a second choice costs no request; a field changed from outside is a change the box never hears, which is how Google's list stayed on screen under an empty field
- Do NOT call Google Places from the app, or call Place Details on the search path — the server proxies Autocomplete with its own key and budget, and a suggestion already carries its place ID
- Do NOT log, cache or store Google's autocomplete answer — `google_places.py` logs status codes only, the route answers `no-store`, and it is a POST so the app's HTTP cache never keeps it
- Do NOT send a user, stop or trip identifier to Google, or an unrounded device position — the text, the language and a bias rounded to 0.1° on the server
- Do NOT build a `google.com/maps/embed` URL in the app or pass `GOOGLE_MAPS_EMBED_API_KEY` to a build — the server's `/embed/*` page holds the key (`google_embed_source_guard_test.dart`)
- Do NOT name the embed page's language parameter `lang` — `LanguageCookieMiddleware` writes the site cookie from `?lang=`
- Do NOT send `place_source` or the Google fields from the stop form unless the location changed this session — an untouched Google stop must not write back an ID the yearly refresh replaced
- Do NOT re-find a lost Google place automatically — a dead ID is marked and an editor searches again; the first Text Search match can be a different place
