---
paths:
  - "social_api/app/constants/help/**"
  - "social_api/app/routers/help.py"
  - "social_api/app/services/help_service.py"
  - "social_api/app/services/help_render.py"
  - "social_api/app/services/seo.py"
  - "social_api/app/templates/help/**"
  - "social_api/app/templates/sitemap.xml"
  - "social_flutter/lib/features/help/**"
---

# Help centre — `/help` and sitewide SEO

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Help Centre (`/help`) and sitewide SEO

Public documentation at `/help`, written once and rendered five ways: HTML for
people, Markdown for AI assistants, JSON-LD for search engines, a search index,
and the sitemap. Nothing is authored twice.

- **`app/constants/help/en.py` is the route table.** The router, `sitemap.xml`,
  `llms.txt` and the search index all read the same tuple, so they cannot
  disagree about which pages exist. A slug that is not there does not exist.
- **Content is Python string constants, never `.md` files on disk.**
  `.dockerignore` strips `**/*.md`, so on-disk Markdown would build an image with
  an empty help centre and nothing would fail until production served a blank
  page. Same one-module-per-language shape as `constants/legal/`.
- **The dataclasses live in `constants/help/models.py`, not `__init__.py`** — the
  language modules import them and `__init__.py` imports the language modules;
  that is an import cycle at boot. `constants/legal/` dodges this only because
  its modules export bare strings.
- **Structure in dataclasses, prose in Markdown.** A `Block` carries its
  `anchor`, `heading` and `kind` as fields, and its `body` **must contain no
  headings**: the anchor, the table of contents and the JSON-LD all key off
  `Block.heading`, so a stray `##` is invisible to every one of them.
  `FAQPage.mainEntity` and `HowTo.step` are built from `kind`, so deriving them
  by scanning rendered HTML for `<h2>` would let a translator writing `###`
  silently empty the structured data while the page still looked perfect.
  Pinned by `test_help_content.py`.
- **`articles(lang)` falls back per *slug*, not per module** — a half-finished
  translation ships what it has beside English for the rest, the same way
  `translator()` falls back per key. This is also what makes hreflang and the
  sitemap honest: every alternate they advertise resolves. `en.ARTICLES` stays
  the spine, so a slug present only in a translated module is dropped.
- **All six languages are translated** (`en` `fr` `es` `de` `ar` `zh`), and a
  module is registered in `_MODULES` only once **every** slug in it is
  translated. Registration is what puts a language into
  `seo.HELP_CONTENT_LANGS`, and therefore into hreflang, the sitemap and
  `llms.txt` — advertising a language whose articles are still English is a
  duplicate-content signal, not a localisation one.
  `test_help_content.py::test_a_registered_module_translates_every_article`
  makes a half-finished registration fail the suite.
- **Structure is identical across languages, by construction.** `slug`,
  `category`, `schema`, `related`, `updated`, `Category.id`/`icon`,
  `Release.version`/`date` and every `Block.anchor`/`kind` are copied from
  `en.py`; only the prose fields are translated. The anchor is both the in-page
  fragment and the `HowToStep.url`, and `kind` is what `FAQPage.mainEntity` and
  `HowTo.step` are built from, so a translator who renumbers one empties the
  structured data and breaks the table of contents while the page still renders
  perfectly. Pinned by `test_structure_is_identical_across_languages`.
- **`keywords` are the one field that is NOT translated — they are re-chosen.**
  They are search synonyms, so they have to be the words someone types in *that*
  language. This matters most for Chinese, where the substring tier is what
  carries a query: short 2-character terms in `keywords` are what make the
  keyword tier fire at all.
- **Every prose invariant runs per language**: `summary` ≤ 160 characters (German
  runs ~20% longer and needs real rewrites here, not translations), no `#`
  heading inside a `Block.body`, `mailto:` limited to the four real mailboxes,
  external links host-allowlisted.
- **`/help/app-map`'s diagram labels are `help_diag_*` i18n keys**, never text
  hardcoded in `_diagrams.html`, and `article.html` imports the macro
  `{% from "help/_diagrams.html" import diagram with context %}`. `_` is a
  context-processor value (`templating.py`), not `env.globals`, so a plain
  `import` leaves it undefined and every `_()` in the macro raises. The SVG
  geometry stays left-to-right in every language including Arabic — the
  diagram is decoration, the legend beneath it is the content.
- **`fold()` normalises Arabic and falls back to bigrams for CJK.** Both are
  recall fixes, not polish. `_score_token` asks whether the token is *in* the
  field, so a search for `المسار` scores zero against a title carrying `مسار`
  — containment runs the wrong way — hence the alef/taa-marbuta/alef-maksura
  table and the stripped `ال`. And CJK has no spaces, so a Chinese question
  folds to one long token that appears verbatim nowhere: `_score_token` scores
  it by its character bigrams, but only when a **majority** of them are present,
  so sharing one character is not a match — "any gram hits" would match a large
  share of the corpus, worse than the empty result the fallback exists to fix.
  The `_search_js.html` mirror carries both rules. **Its punctuation class is
  `\p{L}\p{N}` with the `u` flag, never `\w`**: JavaScript's `\w` is ASCII-only
  and would erase every Arabic and Chinese character.
- **The CTA and the contact strip (`_cta.html`, `_contact_strip.html`) are
  included by `_layout.html`, not by each page**, so they reach the hub, every
  article, the search page and the 404 — the last two being exactly where a
  reader is most likely to leave. A page that also includes one renders it
  twice; `test_furniture_is_not_duplicated` pins it.
- **The CTA's download button points at `/#get-the-app`, never a store URL**,
  like any other link to the homepage's download section. The homepage decides
  there, from `PLAY_STORE_URL` / `APP_STORE_URL` and the visitor's platform: a
  phone's own store once it is live, the store buttons on a computer, otherwise
  a message that the app is coming soon to that store. The help pages need
  neither the settings nor the platform, and a hardcoded store link would send
  an iPhone to Google Play.
- **The contact strip prints each address as text beside its `mailto:`.** A
  `mailto:` with no registered handler does nothing at all — the common case on
  desktop — which silently turned all four support routes into dead ends. The
  copy button falls back to a `<textarea>` + `execCommand`, because
  `navigator.clipboard` is undefined on plain http.
- **Only `a.hc-card` gets the hover lift.** A category card is a `<section>`
  with nowhere to go; the unscoped `.hc-card:hover` rule lifted it anyway, which
  made the blurb read as the card's first link and earned a click that could
  never do anything. The article links inside a card carry a standing underline
  for the same reason: blurb and links sit at the same size in two shades of the
  same green, and an underline is direction-neutral where a chevron is not.
- **`llms.txt` is per-language and its links carry `?lang=`.** The index is the
  first thing an assistant reads; English titles under `?lang=de` would advertise
  a corpus that does not match the pages behind it, and a bare link would index
  German then fetch English.
- **`MarkdownIt` stays `html=False`.** The content is ours, so this is not
  defence against a hostile author — it is defence against the flag being
  flipped for a one-off embed, which would turn every article into an injection
  point. The site's CSP is `frame-ancestors` only and would not catch it.
- **Titles are problem-shaped, not feature-shaped.** Someone who has never heard
  of Ntripi searches for "plan two options for the same day", not for our word
  for it. The feature name lives in a block heading and in `keywords`. `intro`
  is the direct answer in 40–60 words — what a search engine lifts into a
  featured snippet and what an assistant quotes, so it must stand alone.
- **Declaration order in `routers/help.py` is load-bearing.** `/help/{slug}`
  matches any single segment, so every literal path must be declared above it and
  `{slug}.md` above `{slug}`. The failure is silent: `/help/search` simply starts
  rendering "page not found".
- **Cloudflare honours `Vary` only on `Accept-Encoding`.** So help HTML — whose
  language can come from a cookie or `Accept-Language` — must never carry
  `Cache-Control: public`, or one visitor's language is served to everyone. The
  machine surfaces (`.md`, `search-index.json`, `llms-full.txt`) read `?lang=`
  **only**, ignoring the cookie, which is what makes the URL the whole cache key
  and public caching safe there. `ETagMiddleware` now preserves an
  endpoint-set `Cache-Control`, the same way it already preserved a set `ETag`.
- **`.md` is served as `text/plain`, not `text/markdown`** — browsers download
  the latter, and a link an assistant is meant to follow should render.
- **No named crawler groups in `robots.txt`**, such as `GPTBot` or `ClaudeBot`.
  A named user-agent group *replaces* the `*` group rather than adding to it, so
  an `Allow: /` block written to welcome an AI crawler would also hand it
  `/admin`.
- **Diagrams are inline SVG in the template, never `/static/*.svg`.** Their
  text translates; an `<img src="…svg">` does not, is opaque to a screen reader
  and to the crawlers this section exists to serve, and cannot inherit
  `currentColor`. Every diagram is followed by a text legend — the diagram is
  decoration, the legend is content.
- **Deep links into the app use the hash form** (`/app/#/settings/help`). Flutter
  web has no `usePathUrlStrategy()` call, so the path form lands on the app's
  home screen instead.
- **`services/seo.py` owns canonical, hreflang and the sitemap sitewide** — the
  homepage and legal pages need them too. `templating.py`'s context processor
  injects `canonical_url`, `alternates` and `switch_lang` into every render,
  because Starlette applies context processors *after* the caller's context, so
  a route cannot override what the processor sets. `seo.alternates_for()`
  therefore makes the per-path decision: help articles advertise only the
  languages whose prose is translated; everything else advertises all six.
- **The language switcher uses `switch_lang(code)`, not a bare `?lang=`** — the
  bare form replaces the whole query string, which drops `q` on `/help/search`.
- The in-app FAQ in `social_flutter/lib/features/help/` stays as it is and is
  *not* replaced by this. Its eight answers ship with the binary so they cannot
  describe a version the reader is not holding; the web centre is the fuller,
  deploy-updated resource, reached from one row in `HelpCenterScreen`.
- Legal documents are plain text, never HTML (`accounts-and-legal.md`), because
  their strings must also render in a bare Flutter `Text` widget. Help articles
  have no such consumer, which is why Markdown is free here.

### Every user-facing change updates the help centre (CRITICAL)

For each article the change touches:

- **Edit the prose in all six languages, not just `en.py`.** `articles()` falls
  back per *slug*, not per field, so a translated module goes on serving its own
  stale text forever — the page still renders perfectly and nothing fails. Only
  a wholly missing slug is caught
  (`test_a_registered_module_translates_every_article`).
- **Bump `updated`, in all six.** `test_structure_is_identical_across_languages`
  asserts it matches `en.py` exactly, so the date bump is what makes the suite
  refuse a change that touched one language and forgot the other five. It is
  also `dateModified` in the JSON-LD.
- **Re-check `summary` (≤160 chars), `keywords` and `related`.** If the change
  renamed something, the old word is what people still type — keywords are
  re-chosen per language, never translated. A new article also needs `related`
  links *from* its neighbours; a page nothing points at is reachable only by
  search.
- **A new capability needs a new `Article` in `en.py` and in every registered
  language, in the same commit.** `en.ARTICLES` is the route table, and a
  module in `_MODULES` is expected to translate every slug — landing
  English-only either fails the suite or advertises a language whose new page
  is not in it.
- **Add a `Release` to `RELEASES` for `/help/whats-new` — in all six modules.**
  `releases()` falls back *whole*, not per entry, and each translated module
  carries its own list, so an entry added only to `en.py` leaves the other five
  showing an outdated What's New — `test_every_language_lists_every_release`
  fails the suite for it.

## What NOT To Do

- Do NOT add a "was this helpful" form — free text from the public site drags in `moderate_or_422`, rate limits, a retention policy and a new table, for a signal nothing consumes; a `mailto:` with the slug in the subject costs nothing
- Do NOT rate-limit `/help/search` — the limiter is in-memory and single-instance, the endpoint touches no DB, and a 429 on a crawler-facing page is a self-inflicted SEO wound
- Do NOT name internal state (`edit_lock_lost`, a status code) in a troubleshooting article — describe the message the user saw and what to do; the internal name goes stale on the next refactor
