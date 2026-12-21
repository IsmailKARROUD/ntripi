# NSFW pre-check assets (web)

The client-side NSFW pre-check on **Flutter web** runs the phones' model, as an
ONNX file, on ONNX Runtime Web — bridged by `nsfw_glue.js`. Everything it loads
is committed here and served same-origin. The decision over the score
(threshold, time budget) is the Dart side's, shared with the phones:
`lib/core/moderation/nsfw_precheck.dart`.

## Files

```
web/nsfw/nsfw_glue.js                    # the bridge: window.ntripiNsfw = { load, classify }
web/nsfw/ort/                            # ONNX Runtime Web 1.31.1, WebAssembly only (npm onnxruntime-web)
web/nsfw/model/nsfw_vit_tiny_384.onnx    # the model — see assets/models/README.md
```

The model is the one the phones run (`assets/models/nsfw_vit_tiny_384.tflite`),
converted in the same run of `tool/nsfw_model/convert_nsfw_model.py`, and the
manifest beside the phones' file (`assets/models/nsfw_vit_tiny_384.json`) holds
its SHA-256 — so both platforms score a picture alike.
`test/core/moderation/nsfw_web_assets_test.dart` fails if the two drift apart.

The runtime, copied unchanged from the npm package `onnxruntime-web@1.31.1`
(its tarball's sha512 checked against the registry's):

| File | Bytes | SHA-256 |
|---|---|---|
| `ort/ort.wasm.min.js` | 53,796 | `b8a78c408c40da65fdc8ba0846f7b2948e92a4c6d6b23cc8e4165e428ad95443` |
| `ort/ort-wasm-simd-threaded.mjs` | 24,738 | `30ed0b5cd1182ede931fea448afb567d4dc705ec957af09f108a2be5f770dac3` |
| `ort/ort-wasm-simd-threaded.wasm` | 14,848,852 | `4b884c203b0fa48d057be3332c65513ff85aa3c5bddd6946acc0fab7ecda001d` |

The three are one release: `ort.wasm.min.js` imports the `.mjs`, which
instantiates the `.wasm`. Upgrade them together, never one alone. ONNX Runtime is
MIT-licensed; the npm package carries no licence file, so its text, from the
`v1.31.1` tag of microsoft/onnxruntime, is `assets/licenses/onnxruntime-web.txt`,
listed on the app's licence page on the web.

## How the glue runs it

- **Lazily.** `index.html` loads only `nsfw_glue.js`; the runtime and the model
  are fetched when an upload field opens (`warmUpNsfwPrecheck`).
- **`ort.env.wasm.wasmPaths` points at `nsfw/ort/`**, as an absolute URL from
  `document.baseURI`. The runtime then imports its `.mjs` and instantiates its
  `.wasm` from the vendored folder, whatever path the page is on.
- **One thread.** Threads need the page to be cross-origin isolated
  (COOP/COEP headers), which would break Google sign-in's popup and the images
  served from R2.
- **In a worker** (`ort.env.wasm.proxy = true`): the runtime starts its own
  worker from `ort.wasm.min.js`, so the model never holds up the page. Only the
  picture's decode and its drawing into the canvas run on the page: during scans
  in Edge, frames came at most 67 ms apart.
- **The picture is squashed, not cropped**, to the model's input side (from the
  manifest, passed by the Dart side), as on the phones: nothing at the edges
  goes unseen. The glue returns every class's probability; the Dart side finds
  the NSFW entry by its label in the manifest.

A load failure is caught and logged as `[ntripiNsfw] model load failed;
pre-check disabled` in the browser console: the pre-check then lets every
picture through to the backend scan, which is the authority.

## Serving

`/app` is a static path (`social_api/app/middleware/__init__.py`), so it gets no
Content-Security-Policy, and WebAssembly runs. Python's own MIME table serves the
`.mjs` as `text/javascript` (a module import needs a JavaScript type) and the
`.wasm` as `application/wasm`; the `.onnx` goes out as Starlette's default
`text/plain`, which a `fetch()` of its bytes ignores.

## Content-Security-Policy note

Everything is served same-origin from `web/nsfw/` — no CDN at runtime — so no CSP
changes are needed. Do **not** switch `nsfw_glue.js` to a CDN URL.
