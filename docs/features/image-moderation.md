# Image moderation

**Status:** shipped (**off by default**)
**Tables:** `image_moderation_logs`, writes `itineraries.moderation_status`
**Config:** `MODERATION_ENABLED`, `MODERATION_PROVIDER`, `MODERATION_AWS_*`, `MODERATION_REJECT_THRESHOLD`, `MODERATION_FLAG_THRESHOLD`, `MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON`, `MODERATION_GOOGLE_REJECT_LIKELIHOOD`, `MODERATION_GOOGLE_FLAG_LIKELIHOOD`, `OPERATOR_EMAIL`

## Purpose

Scans uploaded images for sexual content, violence and gore before they are
stored. Two providers can do it, and `MODERATION_PROVIDER` picks one: AWS
Rekognition `DetectModerationLabels` (`rekognition`, the default) or Google
Cloud Vision SafeSearch (`google_vision`), called in the EU. Switching is a
variable change, never a code change. Four layers exist in the overall design;
this document covers layer 2. Layer 3 (known-CSAM hash matching) happens at the
Cloudflare edge and has **no app config** — see
[content-reports.md](content-reports.md) and
`../../social_api/docs/media_pipeline_spec.md`.

## Rules

- **Disabled by default.** `MODERATION_ENABLED=False`, or **any** setting the
  selected provider needs being unset, means uploads are stored unscanned
  exactly as before (`is_enabled`, `moderation_service.py:135`). Rekognition
  needs the three `MODERATION_AWS_*`; Cloud Vision needs
  `MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON`. The two differ only in what the
  operator hears: switched off is a choice and stays silent; switched on with a
  setting missing is a misconfiguration and emails the operator, naming only the
  selected provider's missing settings, at most once an hour
  ([Outage alerts](#outage-alerts)).
- **`MODERATION_PROVIDER` is `rekognition` (default) or `google_vision`**; any
  other value refuses startup (`_validate_image_moderation`, `config.py:403`).
  `MODERATION_ENABLED` is the master switch for both. There is **no fallback**
  from one provider to the other.
- **One seam per provider.** `_PROVIDERS` (`moderation_service.py:336`) holds,
  for each provider, the settings it needs and its scan, which returns a verdict
  (reject / flag / approve, with its labels) or raises. Everything after the call
  — the audit row, the 422, the flag email, the `moderation_status` write, the
  fail-open branch — is shared, so the two providers differ only in how they
  reach a verdict.
- **The scan runs after Pillow processing and before storage**, so rejected bytes
  are never written. It is passed to `process_and_store` as a
  `ModerationContext`; omitting it skips the scan.
- **Three outcomes**, the same for both providers:
  | Outcome | Effect |
  |---|---|
  | **hard reject** | `ModerationRejectedError` → **422 `image_moderation_rejected`**; nothing stored |
  | **soft flag** | stored, logged, operator emailed |
  | **fail-open** | a failed scan: **stored**, logged as `error_allowed`, status set `pending`, operator emailed at most once an hour |

### Rekognition (`rekognition`)

- **By confidence threshold (0–100).** Reject when a label in
  `REJECT_CATEGORIES` (`moderation_service.py:75`) — `Explicit Nudity`,
  `Explicit`, `Violence`, `Graphic Violence`, `Visually Disturbing` — or a child
  of one reaches `MODERATION_REJECT_THRESHOLD` (default 80); flag when any label
  reaches `MODERATION_FLAG_THRESHOLD` (default 50). Both the pre-v7 and v7
  Rekognition top-level names are listed so a model upgrade does not silently
  stop rejecting.
- A failed scan is any exception from the call or from reading its answer.
- The boto3 client allows 3 s to connect, 3 s to read and one attempt. **IAM
  needs only `rekognition:DetectModerationLabels`.** Set an AWS Budgets $50/mo
  alert.

### Google Cloud Vision (`google_vision`)

- **One `requests.post`** to `https://eu-vision.googleapis.com/v1/images:annotate`
  with `parent: projects/{project_id}/locations/eu`, the project id read from
  the key's own `project_id`, so Google stores and processes the image only in
  the EU. The body is the image (`image.content`, the base64 of the processed
  JPEG), `features: [{"type": "SAFE_SEARCH_DETECTION"}]` and `parent` —
  **nothing else**: no user id, email, storage key or URL, the text providers'
  rule.
- **No SDK.** `google-cloud-vision` is gRPC and a large dependency, and it would
  bypass the outbound timing hook on `requests.Session.send`. A slow scan shows
  in the slow-request log as `ext=eu-vision.googleapis.com`.
- **Its own key.** The bearer is minted by google-auth from
  `MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON` — never FCM's key, so revoking one
  never stops the other — with the `cloud-vision` scope, and reused until it
  expires (`google_service_account.access_token`, shared with push). The call
  has Rekognition's budget, 3 s to connect, 3 s to read, one attempt, and the
  token request it makes about once an hour gets the same timeouts.
- **The verdict is read on Google's own levels** (`VERY_UNLIKELY` …
  `VERY_LIKELY`), **never mapped onto percentages**: the audit row would claim a
  confidence Google never gave (`_google_vision_verdict`,
  `moderation_service.py:293`).

  | Outcome | Google answer |
  |---|---|
  | reject | `adult` or `violence` at or above `MODERATION_GOOGLE_REJECT_LIKELIHOOD` (default `VERY_LIKELY`) |
  | flag | `adult`, `violence`, `racy` or `medical` at or above `MODERATION_GOOGLE_FLAG_LIKELIHOOD` (default `LIKELY`) |
  | approve | everything below |

  `spoof` is ignored: it detects edited images and memes, not harm. Each level
  must be `POSSIBLE`, `LIKELY` or `VERY_LIKELY`, and the reject level may not be
  below the flag level; startup refuses either mistake
  (`_validate_image_moderation`).
- **A failed scan, never an approval**, is any of: an exception (a timeout, a
  connection error, a token that cannot be minted, a key with no
  `project_id`); a non-2xx status; a body that is not JSON; a
  `responses[0].error`; no `responses[0]` or no `safeSearchAnnotation`;
  `UNKNOWN` for `adult` or `violence` (`_vision_safe_search`,
  `moderation_service.py:248`).
  - **An absent category counts as `UNKNOWN`.** proto3 JSON omits an enum left
    at zero, and Google's zero is `UNKNOWN`, so a missing `adult` was never
    classified and must not read as unlikely. An `UNKNOWN` `racy` or `medical`
    is simply no signal.
  - A `responses[0].error` fails the scan even though Google documents that
    annotations filled in beside it are still correct.
- **Project setup:** the Cloud Vision API enabled and billing on in the key's
  project. Google documents no IAM role for images sent inline; a refusal shows
  in the alert as `PERMISSION_DENIED` and its reason.
- **Startup checks the key** (`moderation_service.validate_credentials`)
  whenever `google_vision` is selected and the key is set, whether or not
  `MODERATION_ENABLED` is on yet: bad JSON, a missing field (`project_id`
  included) or a single-line PEM logs an ERROR naming
  `MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON`, and never raises — the same stance
  as push's check.

### Both providers

- **Fail-open is deliberate**: a provider outage must not block every upload. The
  upload joins `/admin/flagged` as "Not scanned" (`QUEUE_IMAGE_ACTIONS`), and the
  itinerary stays `pending` — the sweep's text re-check will not approve it while
  that review is outstanding. Until 2026-09-28 nothing reviewed these at all.
  **It is not silent**: the operator is emailed, at most once an hour. Until
  2026-10-25 a failed scan only logged, and a closed AWS account failed every
  scan for days with nobody told.
- **The cover endpoints never lower `itineraries.moderation_status`.** The column
  also carries text-tier flags and a moderator's `rejected`, and the owner's
  request cannot tell which tier raised it. So `upload_itinerary_image` writes the
  scan result through `apply_moderation_status` (escalate-only), and
  `delete_itinerary_image` leaves the status alone — removing a flagged cover
  keeps the itinerary in the moderator queue until someone reviews it. Before
  2026-09-26 an upload assigned the verdict and a delete reset it to `approved`,
  which cleared text flags and let an owner undo `remove_flagged_image`'s
  `rejected`.
- **The form routes write the scan result the same way** (`_apply_cover_status`,
  escalate-only), and scan only once the text check has passed and before the
  itinerary is touched: the reject path commits the session to keep its audit
  row, so nothing of the itinerary may be pending in it by then.
- **A create's scan is linked to its trip afterwards.** `POST /itineraries/form`
  scans the cover before the trip's row exists, and `target_itinerary_id` is a
  real foreign key — an audit row naming the new id would fail the reject's own
  commit. So that scan's context carries `itinerary_pending=True`, the row is
  written unlinked, and `moderation_service.attach_itinerary(ctx)` — the image
  twin of text's `attach_target` — links it after the caller's flush.
  `/admin/flagged` finds a cover's trip only through that column. A rejected
  create keeps its row unlinked: there is no trip. The flag email names the id
  either way.
- The provider call is offloaded with `asyncio.to_thread`, like the Pillow work
  and the storage I/O.
- **A bug-report screenshot is never scanned** — it is never served to another
  user, so a hard reject could only drop a real bug report because our own UI
  tripped a classifier.

### Outage alerts

When uploads are being stored unscanned, the operator is told — at most one
email an hour per situation:

| Situation | When | Subject |
|---|---|---|
| `scan_failed` | the scan failed — an exception from the provider call, or an answer that is not a verdict; the fail-open branch | `[Ntripi] Image moderation unavailable — uploads stored unscanned` |
| `not_configured` | `MODERATION_ENABLED=True` with a setting of the selected provider missing | `[Ntripi] Image moderation not configured — uploads stored unscanned` |

- **Hooked where `moderate_or_raise` decides the outcome, not in a provider
  client** (`_notify_unscanned`, `moderation_service.py:546`), so both providers
  share it. `MODERATION_ENABLED=False` sends nothing — a choice, not a failure.
- **The throttle is `operator_alerts.notify_operator`**, shared with text
  moderation's degradation notices: one email per key per hour, in memory (one
  uvicorn process), so a restart or deploy re-arms it and the first failure
  after each deploy emails again. With `OPERATOR_EMAIL` unset it logs a WARNING
  instead, once an hour. A mail failure is logged and never fails the upload.
- **What the email carries**: what is happening — a failed scan's uploads wait
  in `/admin/flagged` as "Not scanned", an unconfigured tier's uploads leave no
  row at all — that nothing is rejected automatically, the UTC time, and either
  the exception's class name plus the provider's error code when it gives one,
  or the names of the selected provider's missing settings. The error code
  (`_provider_error_code`, `moderation_service.py:612`) is botocore's
  `response["Error"]["Code"]` for Rekognition (e.g.
  `UnrecognizedClientException`), and for Cloud Vision Google's `error.status`
  plus the first `details[].reason` (e.g. `PERMISSION_DENIED/SERVICE_DISABLED`,
  `PERMISSION_DENIED/BILLING_DISABLED`).
- **What it never carries**: the exception message or traceback — a provider's
  HTTP client can put the request URL, key included, in its message, and
  Google's names the project and links to its console — nor the image, its URL
  or storage key, the uploader, or any content.
- **Every operator email leaves the event loop.** `moderate_or_raise` runs on
  the loop and `send_email` is a blocking `requests.post` with a 10 s timeout,
  so the flag email and the alert are built on the loop (the flag email reads
  the uploader's row) and only the send goes to `asyncio.to_thread`. The upload
  that triggers one still waits for its own send; no other request does.

### The client pre-check

`lib/core/moderation/nsfw_precheck*.dart` is a **UX and cost optimisation only —
the backend is the authority.** It runs on every platform, on the picked file,
before the crop editor opens — last among `pickImageToCrop`'s checks
(`core/media/image_pick.dart`), so a picture in a format the app cannot open is
named without waiting on the model, and an AVIF picked in a browser is checked as
the PNG the browser re-encoded it to ([image-pipeline.md](image-pipeline.md)). A
picture it refuses never reaches the editor or the network: a cover field (a
trip's, or a profile's) says *"This image appears to contain content that isn't
allowed."* (`imageBlockedNsfw`) under the picture; the profile photo says it in a
snackbar.

- **One model on both platforms**, since 2026-12-21: Marqo's
  [`nsfw-image-detection-384`](https://huggingface.co/Marqo/nsfw-image-detection-384)
  (Apache-2.0), a ViT-tiny/16 at 384×384 with two classes, `NSFW` and `SFW`.
  `tool/nsfw_model/convert_nsfw_model.py` builds both files from one pinned
  revision: `assets/models/nsfw_vit_tiny_384.tflite` (11.7 MB, float16 weights),
  which the phones run on LiteRT's XNNPACK delegate through `flutter_litert`
  (`nsfw_precheck_io.dart`), and `web/nsfw/model/nsfw_vit_tiny_384.onnx` (12.0 MB,
  its weights stored as float16, computed in float32), which the web runs on ONNX
  Runtime Web (`nsfw_precheck_web.dart` → `web/nsfw/nsfw_glue.js`). Both take
  `[1,384,384,3]` float32 RGB in 0..1 — the whole picture squashed to the square,
  never cropped — and answer the two probabilities: the model's normalisation and
  its softmax are inside the files, and the script refuses to write a file that
  differs from PyTorch by more than 0.01 (the committed files differ by at most
  0.00013). GantMan's MobileNetV2 (224×224, five classes, 17.2 MB) ran from
  2026-07-28 (`f9a8ceb`) until then.
- **The labels come from the manifest** the script writes beside the files,
  `assets/models/nsfw_vit_tiny_384.json` (`nsfw_model_spec.dart`). The pre-check
  finds the NSFW probability by its label, never at an index assumed in code, and
  checks the model's input and output shapes against the manifest's: a manifest
  without exactly one `NSFW` label, or a model of another shape, turns the
  pre-check off. `nsfw_model_assets_test.dart` holds the manifest, the files and
  the sizes and SHA-256s in `assets/models/README.md` to one another.
- **The phones' model has an isolate of its own** (`nsfw_worker_io.dart`, since
  2026-12-21). The interpreter and its XNNPACK delegate are created, run and
  closed there and nowhere else, and the model loads there too, so the UI
  isolate only decodes the picture. A 2,400 × 1,800 scan takes a median of
  124 ms on an iPhone 12 mini, 138 ms on the Pixel 9a and about half a second
  on the Medium_Tablet emulator, where the plain kernels took 9.4 s
  ([decisions](../decisions.md)). Until then flutter_litert's
  `IsolateInterpreter` ran it: it runs an interpreter made on another isolate,
  a pairing that crashed with delegates until flutter_litert's 0.1.0 fixed it
  and that its factory still never makes, and it never answered a run that
  threw, so every later scan waited out the budget behind it.
- **Overlapping scans wait their turn**, each answered with its own scores —
  `tflite_flutter` returned at once instead, leaving the zero-filled output that
  reads as a clean picture. Every request to the model's isolate gets an answer:
  a run that throws answers at once with its error, and an isolate that ends
  fails the scans waiting and turns the pre-check off for the session
  (`nsfw_worker_test.dart`).
- **Only a phone can show the model runs.** A model that never loads answers
  like a clean picture, so no screen and no VM test tells the two apart.
  `integration_test/nsfw_precheck_device_test.dart` scores pictures drawn in the
  test on the device and fails when the model does not answer (its
  probabilities must sum to 1), when XNNPACK is not applied, when it answers
  other than LiteRT's plain kernels by more than 0.01, when overlapping scans
  get anything but a single scan's answer, or when the median of ten scans of a
  photo-sized picture does not fit the time budget; it prints the scan times.
  Run it on Android and on an iPhone, as a profile build, after every
  `flutter_litert` upgrade and every new model — the package releases often (98
  versions in its first ten months).
- **One decision** (`nsfw_precheck.dart`). The platform files only return the
  NSFW probability; the facade refuses when it is above `kNsfwThreshold`
  (0.75). It was 0.6 until 2026-12-21, when a beach photo of a woman in a
  two-piece swimsuit scored about 0.73 and was refused at the pick; a picture
  under the line still meets the backend scan, which decides. The model was
  trained with label smoothing 0.1, so its confident answers sit near 0.95: a
  line close to 1 would almost never refuse. The five classes' rule
  — porn or hentai above 0.6, or sexy above 0.999 (`9d57ebf`) — went with them.
  Until 2026-11-07 each platform decided for itself, and the web left sexy out.
- **A time budget**, `kNsfwPrecheckBudget` (5 s). The model loads in the
  background when an upload field mounts (`warmUpNsfwPrecheck`). A pick that
  finds it still loading, or a model that does not answer, goes on unchecked to
  the backend scan rather than hold the picker on a spinner.
- **Fails open**: a missing model, a load or inference error, or a picture the
  model cannot read all answer "allow".
- **The web runs ONNX Runtime Web, vendored.** `web/nsfw/ort/` holds three files
  of one release: `ort.wasm.min.js`, the `.mjs` it imports and the `.wasm` that
  imports. `nsfw_glue.js` loads the runtime on first use, points
  `ort.env.wasm.wasmPaths` at that folder (a wrong folder throws inside a catch
  and leaves the web pre-check silently off, as a misloaded model did until
  2026-11-07), runs one thread — threads
  need a cross-origin isolated page, and the COOP/COEP headers that make one
  would break Google's sign-in popup and the pictures on R2 — and runs the model
  in a worker (`proxy`), so the page keeps drawing during a scan. A browser
  downloads about 27 MB the first time an upload field mounts — the 14.8 MB
  runtime and the 12.0 MB model; NSFWJS and its model were 20.0 MB.
  `test/core/moderation/nsfw_web_assets_test.dart` holds the glue to the vendored
  files, to their sizes and SHA-256s in `web/nsfw/README.md`, and to the phones'
  model (the `.onnx` file's SHA-256 is the manifest's).
- Everything is served same-origin from `web/nsfw/` — **never from a CDN**: a
  CDN copy can change or disappear under a deployed build, and the vendored files
  are pinned and checked by that test.

### Audit retention

- **`LOG_RETENTION = 90 days`, for reviewed rows only.** An unreviewed
  `flagged` / `error_allowed` row is the moderator queue; purging it (as happened
  until 2026-09-28) left the image live and quietly out of review — the text purge
  already kept unreviewed decisions for the same reason.
- **`moderation_service.purge_expired_logs`** runs on every scan and, since
  2026-12-15, from the sweep: before, a quiet week kept rows past the 90 days
  Privacy §10 states.
- **`PRESERVED_ACTION = "rejected_csam"` rows** are **never purged, downgraded, or
  touched**. On a CSAM takedown the object is
  deleted in the same action, so the row and its SHA-256 are the only surviving
  evidence and their retention is a legal duty.
- Automated rows carry no raw text, email or display name.

## Data model

`image_moderation_logs` — `image_hash` VARCHAR(64) (SHA-256), `target_kind`
(`itinerary_cover` / `avatar` / `user_cover`), `target_itinerary_id` FK SET NULL,
`uploader_user_id` FK SET NULL, `action`, `provider`, `labels` JSON,
`reviewed_at`.

- **`provider`** — the `MODERATION_PROVIDER` that scanned (`rekognition` /
  `google_vision`), on every row a scan writes; NULL on a takedown's
  `rejected_csam` row, which no scan wrote. Rows from before `a989b5ce5994`
  were backfilled `rekognition`, the only scanner until then.
- **`labels`** — only what reached the flag level, in the provider's own terms:
  Rekognition `{"name", "confidence"}`, Cloud Vision `{"name", "likelihood"}`.
  `moderation_service.label_text` (`moderation_service.py:471`) renders both — a
  level for Google, a percentage for Rekognition, the bare name for a takedown's
  evidence label — in the flag email and, as the `scan_label` filter, on
  `/admin/flagged` and the admin itinerary page.
- CHECK `ck_moderation_action`: `approved, flagged, rejected, error_allowed,
  rejected_csam`
- CHECK `ck_moderation_target_kind`
- CHECK `ck_moderation_provider`: `rekognition, google_vision` (NULL passes)

Full columns:
[reference/data-model.md](../reference/data-model.md#image_moderation_logs).
Migrations: `b858424a1092` created it; `7f6e757d452c` added the CSAM hash-match
tier; `a989b5ce5994` added `provider`.

## API surface

No endpoints of its own. It is a step inside the upload paths listed in
[image-pipeline.md](image-pipeline.md#api-surface), and it surfaces on two admin
lanes: `GET /admin/flagged` and `POST /admin/flagged/{log_id}/action`.

`remove_flagged_image` **deletes the actual file** — unlike content soft-delete —
and leaves the scan record as evidence.

## Config

| Var | Default | Effect |
|---|---|---|
| `MODERATION_ENABLED` | `False` | master switch, for both providers |
| `MODERATION_PROVIDER` | `rekognition` | `rekognition` or `google_vision`; any other value refuses startup |
| `MODERATION_AWS_ACCESS_KEY_ID` / `_SECRET_ACCESS_KEY` / `_REGION` | unset | Rekognition only; any missing ⇒ not configured |
| `MODERATION_REJECT_THRESHOLD` | `80.0` | Rekognition only: the confidence % for a hard reject → 422 |
| `MODERATION_FLAG_THRESHOLD` | `50.0` | Rekognition only: the confidence % for a soft flag → stored + emailed |
| `MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON` | unset | Cloud Vision only: the whole service-account JSON, **not a path**, and its own key, never FCM's. A real secret. Unset ⇒ not configured |
| `MODERATION_GOOGLE_REJECT_LIKELIHOOD` | `VERY_LIKELY` | Cloud Vision only: the `adult` / `violence` level for a hard reject |
| `MODERATION_GOOGLE_FLAG_LIKELIHOOD` | `LIKELY` | Cloud Vision only: the `adult` / `violence` / `racy` / `medical` level for a soft flag. Both levels: `POSSIBLE`, `LIKELY` or `VERY_LIKELY`, reject never below flag |
| `OPERATOR_EMAIL` | unset | flag emails, and the [outage alerts](#outage-alerts) — at most one per situation per hour. **Unset ⇒ both are only logged, and nobody is told** |

The provider, the thresholds and the levels change with a variable, never with
code.

## Known gaps / TODOs

- **A pick the client model cannot answer within 5 s goes on unchecked** —
  typically the first pick on a slow connection, while the web's model is still
  downloading. The backend scan still refuses the picture at save; only the
  instant message is missed.
- **`kNsfwThreshold` (0.75) is set from one real photo, not tuned on a set.**
  It moved from 0.6, the old model's porn and hentai line, when a beach photo of
  a woman in a two-piece swimsuit scored about 0.73; the repo holds no photos to
  tune it on. Of the pictures the script draws, a flat skin-coloured square
  scores 0.54, the rest 0.09 to 0.21. To tune it, run `convert_nsfw_model.py
  --samples <folder> --dry-run` over everyday travel photos (beaches, pools,
  statues, museums) and over pictures that must be refused: it prints each
  photo's NSFW probability on PyTorch, the phones' file and the web's, and
  writes nothing (`assets/models/README.md`).
- **One picture can score a little differently from one pick to the next.**
  `dart:ui`'s decode with a target size does not always give the same input: on
  the emulator the first decode of a gradient, and now and then one of several
  at once, differed from the rest in 97 of 147,456 pixels, which moved its NSFW
  score between 0.158 and 0.169. A picture right at the line can be refused on
  one pick and let through on the next; the backend scan decides either way.
- **A browser without WebAssembly SIMD has no web pre-check** — ONNX Runtime Web
  throws on load (Chrome and Edge before 91, Firefox before 89, Safari before
  16.4), and the pick goes on to the backend scan.
- **The web pre-check's files are not in Cloudflare's cache.** Its default list
  of extensions has `.js` but not `.onnx`, `.wasm` or `.mjs`, so each browser's
  first download of the model and the runtime comes from Railway
  ([backlog](../backlog.md)).
- **The iOS Simulator cannot build the app on an Intel Mac** (since
  2026-12-19). `flutter_litert`'s TensorFlow Lite simulator frameworks are
  arm64-only under Swift Package Manager, which the app uses; its README offers
  a real device or CocoaPods. iOS is checked on an iPhone until the build
  machine is Apple silicon — which Xcode 27 requires anyway.
- **The post-outage re-check does not re-scan images.** An `error_allowed` image
  scan sets `itinerary.moderation_status = 'pending'`, and the sweep's re-check
  then re-scans only the **text** fields of that itinerary. A fail-open image is
  never looked at again.
- **An upload stored while scanning is switched on but not configured leaves no
  audit row**, so it never reaches `/admin/flagged` and nothing can review it
  later. The hourly `not_configured` alert is the only trace.
- **SafeSearch has five categories** — `adult`, `spoof`, `medical`, `violence`
  (which Google describes as death, serious harm or injury) and `racy` — and no
  self-harm or gore class of its own. Rekognition's `Visually Disturbing` has no
  direct counterpart.
- **No admin page shows `provider`.** It is recorded for the audit trail; the
  pages tell the two apart only by the shape of the labels.
- `test_image_moderation.py` asserts the disabled-by-default behaviour first,
  then both providers through the same upload endpoints.

## Related

- [image-pipeline.md](image-pipeline.md) — where the scan sits
- [content-reports.md](content-reports.md) — CSAM takedown, and `rejected_csam`
- [text-moderation.md](text-moderation.md) — the other tier, sharing `moderation_status` and the operator-alert throttle
- [admin-and-appeals.md](admin-and-appeals.md) — the `/admin/flagged` lane
- [moderation-sweep is documented in admin-and-appeals.md](admin-and-appeals.md#the-sweep)
- [notifications.md](notifications.md) — FCM push, which shares `google_service_account` (a different key)
- [legal-and-age-gate.md](legal-and-age-gate.md) — Privacy §4 and §5 name both providers
- `../../social_api/docs/media_pipeline_spec.md` — the four-layer strategy
- `../../social_api/docs/csam_response_runbook.md` — the operator procedure
