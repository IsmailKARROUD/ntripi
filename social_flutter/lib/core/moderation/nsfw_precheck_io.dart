// Mobile/desktop NSFW pre-check — runs Marqo's NSFW model (ViT-tiny/16 at
// 384, 2 classes) on LiteRT through flutter_litert, off the UI thread via
// IsolateInterpreter. It only scores a picture; nsfw_precheck.dart decides, for
// both platforms.
//
// Never-block contract: if the model or its manifest is absent, the two
// disagree, or anything throws, this silently disables itself and nsfwScore()
// returns null — the backend image scan remains the authority.
//
// The model file (assets/models/nsfw_vit_tiny_384.tflite, fp16 weights) and
// its manifest are committed; see assets/models/README.md for their contract.

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_litert/flutter_litert.dart';

import 'package:ntripi/core/moderation/nsfw_model_spec.dart';

const String _kModelAsset = 'assets/models/nsfw_vit_tiny_384.tflite';

// The loaded model and its manifest (null until _load succeeds, or forever if it fails).
IsolateInterpreter? _interpreter;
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
    // Read the bundled .tflite file into a plain (main-isolate) interpreter…
    final interpreter = await Interpreter.fromAsset(_kModelAsset);
    final input = interpreter.getInputTensor(0);
    final output = interpreter.getOutputTensor(0);
    final side = spec.inputSize;
    // A file and manifest from different conversions would be fed or read wrongly: off instead.
    if (!listEquals(input.shape, [1, side, side, 3]) ||
        input.type != TensorType.float32 ||
        !listEquals(output.shape, [1, spec.classCount]) ||
        output.type != TensorType.float32) {
      interpreter.close();
      throw StateError('the model (${input.shape} → ${output.shape}) does not '
          'match its manifest');
    }
    // …then wrap its native pointer (`address`) in an isolate-backed interpreter
    // so inference runs on a background isolate and never janks the UI thread.
    _interpreter = await IsolateInterpreter.create(address: interpreter.address);
    _spec = spec;
  } catch (e) {
    // Missing/incompatible model → pre-check stays disabled (never-block).
    _interpreter = null;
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
    final interpreter = _interpreter;
    final spec = _spec;
    if (interpreter == null || spec == null) return null; // model unavailable

    final input = await _preprocess(imageBytes, spec.inputSize);
    if (input == null) return null;

    // One softmax probability per label, filled by run().
    final output = Float32List(spec.classCount);
    // Runs on the background isolate; a run asked for while another is under
    // way waits its turn (tflite_flutter returned at once, output still zeros).
    await interpreter.run(input, output);
    return output;
  } catch (e) {
    // Any failure → no answer, which allows the upload; the backend decides.
    if (kDebugMode) debugPrint('NSFW pre-check errored (allowing): $e');
    return null;
  }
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
