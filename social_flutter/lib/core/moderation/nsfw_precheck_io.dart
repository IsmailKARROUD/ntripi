// Mobile/desktop NSFW pre-check — runs Marqo's NSFW model (ViT-tiny/16 at
// 384, 2 classes) on LiteRT's XNNPACK delegate, in an isolate of its own
// (nsfw_worker_io.dart). It only scores a picture; nsfw_precheck.dart decides,
// for both platforms.
//
// Never-block contract: if the model or its manifest is absent, the two
// disagree, the model's isolate ends, or anything throws, this silently
// disables itself and nsfwScore() returns null — the backend image scan
// remains the authority.
//
// The model file (assets/models/nsfw_vit_tiny_384.tflite, fp16 weights) and
// its manifest are committed; see assets/models/README.md for their contract.

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:ntripi/core/moderation/nsfw_model_spec.dart';
import 'package:ntripi/core/moderation/nsfw_worker_io.dart';

/// The phones' model file; the device test also runs it on the plain kernels.
@visibleForTesting
const String kNsfwModelAsset = 'assets/models/nsfw_vit_tiny_384.tflite';

// The model's isolate and its manifest (null until _load succeeds, or forever if it fails).
NsfwWorker? _worker;
NsfwModelSpec? _spec;
// Holds the in-flight/finished load so we only ever load once — see _ensureLoaded.
Future<void>? _loadFuture;

void warmUpNsfwModel() {
  // Fire-and-forget: kick off the (idempotent) model load without awaiting it,
  // so mounting the upload UI never blocks on the model.
  _ensureLoaded();
}

// `??=` assigns _loadFuture only the first time; every later call reuses that
// same Future, so concurrent callers share one load instead of racing to reload.
Future<void> _ensureLoaded() => _loadFuture ??= _load();

Future<void> _load() async {
  try {
    final spec = await loadNsfwModelSpec();
    final model = await rootBundle.load(kNsfwModelAsset);
    // The interpreter is built in the model's isolate: built here, it held the UI isolate ~0.4 s.
    _worker = await NsfwWorker.start(
        model.buffer.asUint8List(model.offsetInBytes, model.lengthInBytes),
        spec);
    _spec = spec;
  } catch (e) {
    // Missing/incompatible model → pre-check stays disabled (never-block).
    _worker = null;
    _spec = null;
    if (kDebugMode) debugPrint('NSFW pre-check disabled (model load failed): $e');
  }
}

/// The model's NSFW probability for [imageBytes], or null when it cannot answer.
Future<double?> nsfwScore(Uint8List imageBytes) async {
  final probabilities = await nsfwProbabilities(imageBytes);
  final spec = _spec;
  if (probabilities == null || spec == null) return null;
  return nsfwScoreFrom(probabilities, spec);
}

/// Every class's probability for [imageBytes], in the manifest's label order,
/// or null when the model cannot answer — the device test's view of a run.
@visibleForTesting
Future<List<double>?> nsfwProbabilities(Uint8List imageBytes) async {
  try {
    await _ensureLoaded(); // wait for the (one-time) model load to finish
    final worker = _worker;
    final spec = _spec;
    // No model, or its isolate has ended: off for the session.
    if (worker == null || spec == null || worker.isGone) return null;

    final input = await _preprocess(imageBytes, spec.inputSize);
    if (input == null) return null;

    // One softmax probability per label. Scans asked for at once are answered
    // in turn, each with its own (tflite_flutter returned at once, zeros).
    return await worker.run(input);
  } catch (e) {
    // Any failure → no answer, which allows the upload; the backend decides.
    if (kDebugMode) debugPrint('NSFW pre-check errored (allowing): $e');
    return null;
  }
}

/// Whether the loaded model runs on XNNPACK, or null when none loaded — the
/// device test's check that the phone is not on the plain kernels.
@visibleForTesting
Future<bool?> nsfwModelAccelerated() async {
  await _ensureLoaded();
  return _worker?.accelerated;
}

/// The input [nsfwProbabilities] builds for [imageBytes], or null when no
/// model loaded — the device test also runs it on the plain kernels.
@visibleForTesting
Future<Float32List?> nsfwInputFor(Uint8List imageBytes) async {
  await _ensureLoaded();
  final spec = _spec;
  return spec == null ? null : _preprocess(imageBytes, spec.inputSize);
}

/// [nsfwProbabilities] for an [input] that [nsfwInputFor] built, or null when
/// no model loaded; throws when the model fails. The device test scores the
/// same inputs at once with it: two decodes of one picture can differ.
@visibleForTesting
Future<List<double>?> nsfwProbabilitiesOf(Float32List input) async {
  await _ensureLoaded();
  final worker = _worker;
  if (worker == null || worker.isGone) return null;
  return worker.run(input);
}

/// Decode + resize the whole picture to [side]×[side] — no crop, so nothing at
/// the edges goes unseen — and build the [1, side, side, 3] input: RGB in
/// 0..1, alpha dropped; the model normalises it itself. dart:ui, so the heavy
/// `image` package stays out.
Future<Float32List?> _preprocess(Uint8List bytes, int side) async {
  // Passing target dims lets the codec scale while decoding, so the
  // full-resolution bitmap is never held in memory.
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: side,
    targetHeight: side,
  );
  final frame = await codec.getNextFrame();
  codec.dispose();
  final image = frame.image;
  final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose(); // free the native image handle now that we have the bytes
  if (byteData == null) return null;

  final rgba = byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes);
  // One flat buffer, built on the UI isolate: nested Lists would box ~440k doubles.
  final input = Float32List(side * side * 3);
  for (var pixel = 0, i = 0; pixel < side * side; pixel++, i += 4) {
    input[pixel * 3] = rgba[i] / 255.0;
    input[pixel * 3 + 1] = rgba[i + 1] / 255.0;
    input[pixel * 3 + 2] = rgba[i + 2] / 255.0;
  }
  return input;
}
