---
paths:
  - "social_api/app/services/translation_*"
  - "social_api/app/services/language_detection.py"
  - "social_api/app/routers/translations.py"
  - "social_api/app/constants/translation_languages.py"
  - "social_flutter/lib/features/translation/**"
  - "social_flutter/lib/features/itineraries/presentation/widgets/leg_thoughts.dart"
---

# Translation — "See translation"

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Translation ("See translation")

Readers translate trips, stop notes and annotations, and reviews into their app language — server-side, cached per source hash, one tap per content group. **OFF unless `TRANSLATION_PROVIDERS` is set**: unset, `POST /translations` 404s, `GET /translations/config` answers `enabled: false`, the feed carries no title translations, and the app draws no button. Reference: `docs/features/translations.md`.

- **The client names content and never sends text.** The body is `{target_lang, items: [{content_type, content_id, fields}]}`; the server loads the text itself, so the access check is on exactly what gets translated.
- **Access is the viewer ladder, plus takedown.** `translate_items` checks `can_view_itinerary` once per trip and `can_view_rating` per review. Hidden, rejected or soft-deleted content answers `not_found` **even to its author** — taken-down text is never handed to a third party. Missing, forbidden and taken-down are indistinguishable.
- **Engines run in `TRANSLATION_PROVIDERS` order** (`openai,azure`): OpenAI's Responses API with a strict schema, opaque keys (`t0`…) and `store: false`; Azure v3 with a bare array (`zh` is sent as `zh-Hans`). No engine is sent a content id, a field name or a user reference, and no text is logged, in or out. Every output passes `translation_validation` and, with moderation on, output moderation, which fails closed — only what passes is cached, since a cached translation is machine output served to every later reader. A failed field falls to the next engine; a field every engine fails is `unavailable` and never cached.
- **The request's transaction ends before any engine call** (`db.commit()` in `translate_items`, before `run_chain`) — no pooled connection waits on a provider.
- **Cost is capped in Postgres**, never in Python or slowapi (`translation_usage.py`): fields per user per clock hour (cache misses only) and characters per engine per UTC day, each an atomic conditional upsert committed on its own. They are the only counters, and a refused reservation counts nothing.
- **Public titles are translated ahead of time** by a `BackgroundTasks` job (`pretranslate_title`, its own session via `_session_factory`) on a public create, a publish, or a public title change — nothing else schedules it: drafts are `only_me`, and collaborative saves are frequent.
- **The feed's language rides in the query** (`?lang=`), never in `Accept-Language`: the client's HTTP cache keys on the URL.
- **Client** (`lib/features/translation/`): one `TranslationToggle` per group — a trip's header with its trip-wide notes and every leg's thoughts, a stop with its notes, annotations and the thoughts on its inbound and outbound legs, one review — and every `TranslatableText` in the group watches the same `contentTranslationProvider((type, id, lang))`. Read mode only (`TranslatableText(enabled: !_editMode)`): whoever edits reads the original. The notifier keeps only final answers, each with the text it was made from — never an `unavailable` or `rate_limited` one: the next tap must ask again, or one dropped request hides the button until sign-out. A 404/400 re-reads `translationConfigProvider`. Both providers are in `_userScopedProviders`.
- **A leg's thoughts never bring a toggle of their own**: no transit card has its own "See translation". `legThoughtsMembers` (`widgets/leg_thoughts.dart`) adds them to the group already on screen — the trip's on the trip page, the stop's on a stop page. `TranslatableText` returns one tree shape (a `Directionality` around the builder) for the original and the translation, so a swap keeps the builder's state — an unfolded "view more" stays unfolded. `TranslationToggle` draws inside `KeepFoldsOpen`, so its tap is not the "tap elsewhere" that folds an open one-line note or review: the swap changes the very text being read.
- **Feed titles** (`FeedTitle`): a title in one of the reader's profile `languages` shows as written with a toggle; any other shows translated with a lit marker. Neither is a request.
- **Every engine is named in Privacy §4 and §5, in all six languages, in the commit that adds it** — an undisclosed processor is a GDPR breach (`test_privacy_names_every_translation_engine`).
