---
paths:
  - "social_api/app/validators/links.py"
  - "social_api/app/constants/tlds.py"
  - "social_api/app/services/markdown_render.py"
  - "social_api/app/schemas/**"
  - "social_api/scripts/update_tlds.py"
  - "social_flutter/lib/core/text/**"
  - "social_flutter/lib/shared/widgets/text_rules.dart"
  - "social_flutter/lib/shared/utils/markdown_plain_text.dart"
  - "social_flutter/lib/**/presentation/**"
  - "social_flutter/test/support/link_rule_samples.json"
---

# Text rules — links, length caps and Markdown in user text

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Shared Helpers (DRY — reuse these, never re-inline the logic)

- **`app/validators/links.py` `refuse_new_links(fields, stored)`** — the one link rule for user text (the owner's, 2026-11-08): no scheme, `www.`, markdown link/image/reference, e-mail address or bare site name (`find_link`: labels ending in a real TLD from `app/constants/tlds.py`, generated with the app's `lib/core/text/tlds.dart` by `scripts/update_tlds.py`). 422 `text_contains_link` `{field, match}`, quoting the exact text. Refused only in a field whose value changed (`stored` is the row or a mapping), so an old link stays until its text is edited. Every itinerary text write gets it through `_scan_itinerary_text(..., stored=)`; ratings, `PATCH /users/me` and `/auth/register` call it before their scan. The app's twin is `lib/core/text/link_rule.dart` `findLink`; both read `social_flutter/test/support/link_rule_samples.json` — add a case there, never to one side. Operator-only texts (report notes, appeal reasons, bug reports) are exempt.
- **`lib/shared/widgets/text_rules.dart`** — the one way a field is held to the server's text rules before Save: no new link, and the field's cap. Name it once as a `RuledField(controller, rules: const TextRules(TextLimits.x), initial: stored)` (`refuseLinks: false` only for a stop's map link and the operator-only texts), show `TextRulesNote` under it (inside its `ModerationHint`'s column, or wrap the field in `TextRulesField`, which reveals both above the keyboard), and wrap Save in `TextRulesGate` (`onPressed: ok ? save : null`). The note names a link, and shows the count from 90% of the cap, red past it with "Too long". Form-validator screens call `textRuleBreak` in the validator. `initial` is what makes an untouched old link pass; the cap holds whatever changed. `extractErrorMessage` words a server 422 the same way (`validationErrorMessage` for FastAPI's list). `test/text_rules_guard_test.dart` fails on a file that draws a text field without naming its rules, and on any `maxLength`.
- **`lib/core/text/text_limits.dart` `TextLimits`** — the server's cap on each text a user writes, one number per field, and `textLength` (code points of the trimmed text — what Pydantic counts). `social_api/test/test_text_limits.py` reads it against the API's OpenAPI document and fails when a cap changed on one side only; change both in one commit.
- **`app/services/markdown_render.py`** — the one place Markdown becomes HTML: `HELP_MD` (the help centre's own articles) and `USER_MD` (user text on a public page: links, images and autolinks off, headings demoted two levels, `html=False` like the other) behind `render_user_markdown`; `plain_text(md, source)` for search indexes, meta descriptions and preview cards. The share page renders a public trip's description through it.

## What NOT To Do

- Do NOT store user text holding a link, or check one field by hand — `refuse_new_links` on the server and `text_rules.dart` in the app; only a stop's map link, in its own field, may be a link
- Do NOT refuse a link in a field the request did not change — pass `stored`; the trip form re-sends the note on every save, and an old link must not block an unrelated edit
- Do NOT render user Markdown that can load an image or make a link — `InertMarkdownBody` (its `imageBuilder` draws the alt text) in the app, `markdown_render.USER_MD` on the web; an image there skips every image check
- Do NOT give a text field a `maxLength` or a `LengthLimitingTextInputFormatter` — it cuts a paste at the cap without a word; hold the field to its `TextLimits` cap through `text_rules.dart`, which counts and holds Save back (`text_rules_guard_test.dart`)
- Do NOT change a text cap on one side only — `TextLimits` and the schema's `max_length` move together, or `test_text_limits.py` fails
- Do NOT print a 422's `detail` list — it carries the refused text as `input`; `extractErrorMessage` words it (`validationErrorMessage`)
- Do NOT show a markdown text's source in a fold or a summary — `FoldedMarkdown` / `markdownPlainText`; a `**` on screen is a bug
