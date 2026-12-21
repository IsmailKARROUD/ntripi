// Web NSFW pre-check — runs the ONNX copy of the phones' model on ONNX Runtime
// Web through a small vendored glue script that exposes `window.ntripiNsfw`.
// The glue loads the runtime and the model on first use, so app boot is never
// blocked (see web/nsfw/README.md). It only scores a picture;
// nsfw_precheck.dart decides, for both platforms.
//
// Uses the modern dart:js_interop (not the deprecated dart:html/dart:js_util),
// which resolves on every platform so `flutter analyze` stays clean.
//
// Never-block contract: if the glue script, the model or its manifest is
// absent, or anything throws, nsfwScore() returns null — the backend image
// scan is the authority.

import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import 'package:ntripi/core/moderation/nsfw_model_spec.dart';

Future<void>? _loadFuture;
// The manifest the phones read too: input size and label order (null until loaded).
NsfwModelSpec? _spec;

// Bound to the global `window.ntripiNsfw` exposed by web/nsfw/nsfw_glue.js.
// Nullable: null when the glue script isn't present (pre-check disabled).
@JS('ntripiNsfw')
external _NtripiNsfw? get _glue;

extension type _NtripiNsfw(JSObject _) implements JSObject {
  external JSPromise<JSAny?> load();
  // Every class's probability, in the model's output order, or null.
  external JSPromise<JSArray<JSNumber>?> classify(JSUint8Array bytes, int size);
}

void warmUpNsfwModel() {
  // Fire-and-forget: trigger the glue's lazy model load without awaiting it.
  _ensureLoaded();
}

Future<void> _ensureLoaded() => _loadFuture ??= _load();

Future<void> _load() async {
  try {
    final glue = _glue;
    if (glue == null) return; // glue script not present → pre-check disabled
    _spec = await loadNsfwModelSpec();
    await glue.load().toDart;
  } catch (e) {
    _spec = null;
    if (kDebugMode) debugPrint('NSFW pre-check disabled (web load failed): $e');
  }
}

/// The model's NSFW probability for [imageBytes], or null when it cannot answer.
Future<double?> nsfwScore(Uint8List imageBytes) async {
  try {
    final glue = _glue;
    if (glue == null) return null;
    await _ensureLoaded();
    final spec = _spec;
    if (spec == null) return null;
    final result = await glue.classify(imageBytes.toJS, spec.inputSize).toDart;
    if (result == null) return null;
    return nsfwScoreFrom([for (final p in result.toDart) p.toDartDouble], spec);
  } catch (e) {
    // Any failure → no answer, which allows the upload; the backend decides.
    if (kDebugMode) debugPrint('NSFW pre-check errored (allowing): $e');
    return null;
  }
}
