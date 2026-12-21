// nsfw_glue.js — bridges Flutter web to ONNX Runtime Web without pulling it
// into app boot. Exposes window.ntripiNsfw = { load(), classify(bytes, size) }.
//
// load()                lazily injects the vendored runtime (nsfw/ort/) and
//                       opens the model (nsfw/model/) — only on first call
//                       (when an upload UI mounts), so it never blocks the
//                       initial page load.
// classify(bytes, size) returns every class's probability, in the model's
//                       output order, for the picture squashed to size×size.
//                       Resolves to null if the model isn't available, so the
//                       Dart side never-blocks; lib/core/moderation/ decides,
//                       and reads which entry is NSFW from the model manifest.
//
// Everything is same-origin under nsfw/: never a CDN URL here.
(function () {
  'use strict';

  var ORT_DIR = 'nsfw/ort/';
  var MODEL = 'nsfw/model/nsfw_vit_tiny_384.onnx';

  var _ready = null;
  var _session = null;

  function loadScript(src) {
    return new Promise(function (resolve, reject) {
      var s = document.createElement('script');
      s.src = src;
      s.onload = resolve;
      s.onerror = function () { reject(new Error('failed to load ' + src)); };
      document.head.appendChild(s);
    });
  }

  function load() {
    if (_ready) return _ready;
    _ready = (async function () {
      await loadScript(ORT_DIR + 'ort.wasm.min.js');
      // Absolute, so the runtime's .mjs, .wasm and worker resolve to the vendored folder.
      ort.env.wasm.wasmPaths = new URL(ORT_DIR, document.baseURI).href;
      // Threads need cross-origin isolation, whose headers would break Google sign-in and R2 images.
      ort.env.wasm.numThreads = 1;
      // The model runs in the runtime's own worker, so a scan never freezes the page.
      ort.env.wasm.proxy = true;
      _session = await ort.InferenceSession.create(
        new URL(MODEL, document.baseURI).href,
        { executionProviders: ['wasm'] }
      );
    })().catch(function (e) {
      // Leave _session null so classify() returns null (never-block).
      console.warn('[ntripiNsfw] model load failed; pre-check disabled:', e);
      _session = null;
    });
    return _ready;
  }

  function loadImage(url) {
    return new Promise(function (resolve, reject) {
      var img = new Image();
      img.onload = function () { resolve(img); };
      img.onerror = function () { reject(new Error('image decode failed')); };
      img.src = url;
    });
  }

  // The whole picture squashed to size×size, as on the phones: nothing at the edges goes unseen.
  function toInput(img, size) {
    var canvas = document.createElement('canvas');
    canvas.width = size;
    canvas.height = size;
    var ctx = canvas.getContext('2d', { willReadFrequently: true });
    ctx.drawImage(img, 0, 0, size, size);
    var rgba = ctx.getImageData(0, 0, size, size).data;
    // NHWC RGB in 0..1, alpha dropped: the model normalises it itself.
    var input = new Float32Array(size * size * 3);
    for (var p = 0, i = 0; p < size * size; p++, i += 4) {
      input[p * 3] = rgba[i] / 255;
      input[p * 3 + 1] = rgba[i + 1] / 255;
      input[p * 3 + 2] = rgba[i + 2] / 255;
    }
    return new ort.Tensor('float32', input, [1, size, size, 3]);
  }

  async function classify(bytes, size) {
    await load();
    if (!_session) return null;
    var url = URL.createObjectURL(new Blob([bytes]));
    try {
      var img = await loadImage(url);
      var feeds = {};
      feeds[_session.inputNames[0]] = toInput(img, size);
      var results = await _session.run(feeds);
      return Array.from(results[_session.outputNames[0]].data);
    } catch (e) {
      console.warn('[ntripiNsfw] classify failed; allowing:', e);
      return null;
    } finally {
      // Free the decoded-image blob immediately.
      URL.revokeObjectURL(url);
    }
  }

  window.ntripiNsfw = { load: load, classify: classify };
})();
