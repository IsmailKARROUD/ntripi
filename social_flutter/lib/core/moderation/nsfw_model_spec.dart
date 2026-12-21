// What both platforms' NSFW pre-check must know about the model and cannot read
// from the model file itself: its input size and the order of its labels. The
// manifest is written beside the model by tool/nsfw_model/convert_nsfw_model.py,
// from the pinned Hugging Face revision (assets/models/README.md), so the NSFW
// entry is found by name — never assumed to be at a fixed index.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The manifest beside the model files, read by the phones and the web alike.
const String kNsfwModelManifestAsset = 'assets/models/nsfw_vit_tiny_384.json';

/// The label whose probability the pre-check decides on.
const String kNsfwLabel = 'NSFW';

/// The model's input side and output labels, as its manifest states them.
@immutable
class NsfwModelSpec {
  const NsfwModelSpec._(this.inputSize, this.labels);

  /// Parses a manifest; a [FormatException] when it cannot drive the pre-check
  /// (no single NSFW label, an input that is not one square RGB picture, an
  /// output that does not give one probability per label).
  factory NsfwModelSpec.fromJson(Map<String, dynamic> json) {
    final labels = (json['labels'] as List).cast<String>();
    if (labels.where((l) => l == kNsfwLabel).length != 1) {
      throw FormatException('the model has no single $kNsfwLabel label', labels);
    }
    final input = ((json['input'] as Map)['shape'] as List).cast<int>();
    if (input.length != 4 ||
        input[0] != 1 ||
        input[1] != input[2] ||
        input[1] <= 0 ||
        input[3] != 3) {
      throw FormatException('the model input is not [1, n, n, 3]', input);
    }
    final output = ((json['output'] as Map)['shape'] as List).cast<int>();
    if (!listEquals(output, [1, labels.length])) {
      throw FormatException('the model output is not one score per label', output);
    }
    return NsfwModelSpec._(input[1], List.unmodifiable(labels));
  }

  /// The side of the square picture the model takes, in pixels.
  final int inputSize;

  /// The model's classes, in its output order.
  final List<String> labels;

  int get classCount => labels.length;

  /// Where the NSFW probability sits in the model's output.
  int get nsfwIndex => labels.indexOf(kNsfwLabel);
}

/// The committed manifest; throws when it is missing or cannot drive the
/// pre-check, which leaves the pre-check off (it never blocks a picture).
Future<NsfwModelSpec> loadNsfwModelSpec() async => NsfwModelSpec.fromJson(
    jsonDecode(await rootBundle.loadString(kNsfwModelManifestAsset))
        as Map<String, dynamic>);

/// The NSFW probability in a run's [probabilities], or null when they are not
/// one finite probability per label — a model that does not match its
/// manifest has no answer worth deciding on.
double? nsfwScoreFrom(List<double> probabilities, NsfwModelSpec spec) {
  if (probabilities.length != spec.classCount) return null;
  final score = probabilities[spec.nsfwIndex];
  return score.isFinite ? score : null;
}
