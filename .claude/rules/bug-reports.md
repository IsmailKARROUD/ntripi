---
paths:
  - "social_api/app/services/bug_report_service.py"
  - "social_api/app/services/jira_service.py"
  - "social_api/app/routers/bug_reports.py"
  - "social_flutter/lib/features/bug_report/**"
---

# Bug reports — shake to report and the Jira hand-off

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Bug Reports (shake to report)

Shaking the phone captures the screen, lets the user draw on it, and files a support ticket. Deliberately **not** part of the moderation stack: `content_reports` is evidence about content someone else published, with hide thresholds and escalation paths; `bug_reports` is a ticket about our own app, reviewed at `/admin/bugs` and purged once closed and stale.

- **Two packages, one custom sheet.** `sensors_plus` (the accelerometer, read by our own `ShakeDetector` in `domain/shake_detector.dart` — the `shake` package pinned sensors_plus 6, which always applies the Kotlin Gradle Plugin, and was dropped 2026-12-07) and `feedback` (screenshot + draw layer). The compose UI is ours via `feedbackBuilder` — `lib/features/bug_report/presentation/bug_report_sheet.dart`, mirroring `report_content_sheet.dart`.
- **The compose sheet pins Cancel / Send report in a `SheetActionBar` below its list, and asks for the message before the optional category.** The package opens the sheet at `feedbackSheetHeight` (0.45 of the screen) — shorter than the form — so a Send inside the list started out of sight on every phone; the package's own `StringFeedback` pins its button the same way. Send stays disabled until a message is typed, so the field comes first, where the collapsed sheet shows it beside Send. Regression tests: `test/features/bug_report/bug_report_sheet_test.dart` ("on a phone").
- **`BetterFeedback` must wrap `MaterialApp`, not sit inside `MaterialApp.builder`.** Its bottom sheet builds a bare `Navigator`; inside MaterialApp that Navigator inherits the app's `HeroController` and Flutter asserts ("a HeroController can not be shared by multiple Navigators"). The consequence is that the sheet renders **outside** MaterialApp, so it gets l10n from the delegates passed to `BetterFeedback` (the app's own are listed there) and its `ThemeData` from `ntripiFeedbackAppTheme` in the `feedbackBuilder`. `localeOverride` is required too — that scope otherwise resolves the *platform* locale and ignores the in-app language picker, and it is what drives `Directionality` for Arabic.
- `ShakeToReport` stays *inside* `MaterialApp.builder` so the handler has a `ScaffoldMessenger` for the confirmation snackbar; `BetterFeedback.of()` still finds the controller above.
- **`BetterFeedback` is configured once, in `NtripiFeedback`** (`features/bug_report/presentation/ntripi_feedback.dart`). `main.dart` mounts it, and so do the reporter's tests, so a test opens the reporter users open. `test/feedback_mount_guard_test.dart` fails on any other `BetterFeedback(` in `lib/`.
- **The reporter's pens never change with brightness**: `NtripiBrand.markerPens` (red, gold, green) in both themes.
  - `feedback` 3.2.0 keeps the pen it started with, taken when its layer is first built, before the saved theme mode lands. It asserts that pen is still on offer.
  - Pens that differ per theme failed that assertion after any theme change between launch and a shake. On 2026-11-09, a dark phone with the app set to Light stopped the debugger, which on Android is an ANR.
  - `test/features/bug_report/bug_report_theme_change_test.dart` covers every way the theme changes. Its keystore fake answers over the platform channel once the app is up; an in-memory `setMockInitialValues` answers first and hides the bug.
- **`BetterFeedback` owning the outermost `Overlay` redefines what `rootOverlay: true` means app-wide.** The package hosts the entire app in one `OverlayEntry` with `maintainState: false`, so `Overlay.of(context, rootOverlay: true)` now resolves *outside* MaterialApp: an entry inserted there gets no app `Theme` and no app `Localizations`, and an `opaque: true` one drops the app's own entry from the element tree — unmounting every route, disposing them, and then throwing from `LocalHistoryEntry.remove()` on the dead route so the overlay can never close itself. Anything wanting a full-window layer above the app wants `Navigator.of(context, rootNavigator: true).overlay` instead (`openImageCropOverlay` in `cover_image_field.dart`; regression test `test/widgets/cover_crop_overlay_test.dart`). `field_help.dart` still uses `rootOverlay` — it is safe only because it is non-opaque and captures its colors from the caller's context.
- **The gesture is opt-out-able** (`shakeReportEnabledProvider`, secure storage, default on) and guarded: `minimumShakeCount: 2`, paused whenever the app is not `resumed`, a 3 s cooldown, and skipped on `/splash`. `ShakeToReport` listens to the switch from mount and runs the accelerometer only while the gesture is on and the app is in front — read on the first shake, it answered the default (on) while the saved "off" loaded. `ShakeDetector.start()` is idempotent; the readings come from `accelerometerEventsProvider`, faked in tests by `test/support/fake_accelerometer.dart`. No-op on web (`kIsWeb`) — the Settings ▸ Support row is the entry point there.
- **`POST /bug-reports` is one multipart request** carrying the fields and the screenshot. Two requests would orphan the object in R2 whenever the second failed. Auth-optional — someone stuck on the login screen is exactly who needs to report.
- **Screenshots use `process_screenshot_image`**, not the cover/avatar processors: those cover-crop (destroying a portrait capture) and reject anything under `MIN_DIMENSION=600`. It preserves aspect, downscales to a 1600 px long side, and relaxes the minimum via `_decode_and_validate(min_dimension=…)`.
- **No image scan on the screenshot** — it is never served to another user, so a hard-reject could only drop a real bug report because our own UI tripped a classifier. `process_and_store` still strips EXIF.
- `screenshot_key` stores the **storage key, not a URL**: the retention purge needs it, and it keeps bug screenshots outside `admin_service.parse_storage_key`, whose whole job is refusing to guess.
- **Retention is a privacy duty**, not housekeeping — a screenshot can contain a third party's data. `bug_report_service.purge_expired` runs from `sweep_service`, deletes the object before the row (so a storage failure retries next sweep), and only ever touches **closed** reports.

## Hosting / Deployment

Optional (bug reports): `BUG_REPORT_RATE_LIMIT=5/hour` · `BUG_REPORT_RETENTION_DAYS=180`. Both have working defaults — shipping the feature needs no deploy change. `OPERATOR_EMAIL` is what turns the notification email on.

Optional (Jira hand-off): `JIRA_BASE_URL` · `JIRA_EMAIL` · `JIRA_API_TOKEN` · `JIRA_PROJECT_KEY` · `JIRA_ISSUE_TYPE=Bug` · `JIRA_TIMEOUT_SECONDS=10`. Any of the first four unset ⇒ the "Create Jira issue" button is not rendered (a partially-set config logs which vars are missing). Free — the Jira Cloud REST API carries no per-call charge; the token comes from id.atlassian.com. `JIRA_PROJECT_KEY` is the board key (`NTRIPI`), not a numeric id, and `JIRA_ISSUE_TYPE` must name a type that exists in that project.

The issue's **Reporter is the admin who clicked**, not the service account. Jira Cloud dropped username/email as user identifiers in the 2019 GDPR change, so `jira_service.find_account_id` resolves `admin.email` to an `accountId` first via `GET /rest/api/3/user/assignable/search?project=…` — project-scoped, because "is this person on *this* board" is the actual question. It matches on **exact `emailAddress` only**: `query` also matches displayName, and a loose hit would file the ticket under a colleague's name. Attribution is strictly best-effort — a failed lookup, an unknown admin, or a Jira 400 naming `reporter` all drop the field, file the ticket anyway, and return a `JiraResult.warning` the dashboard shows as a yellow flash beside the green one. Three Jira-side prerequisites, each of which merely degrades to that warning: the service account needs **Browse users and groups** (global) and **Modify Reporter** (project), and **Reporter must be on the create screen** for the issue type.

## What NOT To Do

- Do NOT move `BetterFeedback` inside `MaterialApp` — its bottom sheet's Navigator would inherit the app's HeroController and assert on every shake
- Do NOT give the bug reporter pens that change with brightness — `feedback` keeps the first pen for the whole session and asserts it is still on offer, so a theme change after launch fails it; `NtripiBrand.markerPens` is the one set
- Do NOT build a `BetterFeedback` outside `NtripiFeedback` — the reporter's tests open it through that widget, and a second configuration is one they never see (`feedback_mount_guard_test.dart`)
- Do NOT drop `localeOverride` or the app's own delegates from `BetterFeedback` — the compose sheet renders outside MaterialApp and would fall back to the platform locale, LTR, and Material default styling
- Do NOT run a bug-report screenshot through the cover/avatar processors — they cover-crop a portrait capture and reject anything under 600 px
- Do NOT purge an **open** bug report — nobody has read it yet; retention only applies once it is closed
- Do NOT call Jira before checking `bug_reports.jira_issue_key` — its presence IS the duplicate guard; two operators working the queue would otherwise file the same bug twice
- Do NOT convert `jira_service.create_issue` or its route to `async def` — same threadpool reasoning as the text-moderation providers; the blocking `requests.post` is correct in a sync endpoint
- Do NOT make the Jira hand-off fail open like email or image moderation — the operator is waiting on the key, so a swallowed error is worse than a red flash
- Do NOT put the **bug reporter's** email in the Jira payload, or log `JIRA_API_TOKEN` — the operator inbox is one person, a Jira project is a whole team. The acting **admin's** email is a different matter and does go to Jira, as a `user/assignable/search` query term only — an operator's Jira identity is already visible to that team, and it never reaches the ticket body
- Do NOT let `find_account_id` raise, or let a missing Reporter block the filing — the operator is waiting on a ticket, not on attribution; every lookup failure degrades to a warning. This is the one deliberate exception to the fail-closed rule above, which still governs `create_issue` itself
- Do NOT take the first `user/assignable/search` hit — `query` matches displayName too, so only an exact `emailAddress` match may set the Reporter; anything looser files the bug under the wrong person
- Do NOT send a plain string as a Jira `description` — REST v3 requires ADF (`{"type":"doc","version":1,…}`) and rejects anything else
