// The NSFW model's manifest: the pre-check finds the NSFW probability by the
// label's name, in the order the model's own config gives — never at an index
// assumed in code — and a manifest that cannot drive the check turns it off
// (the pre-check never blocks a picture on a guess).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/moderation/nsfw_model_spec.dart';

Map<String, dynamic> _manifest({
  List<String> labels = const ['NSFW', 'SFW'],
  List<int> input = const [1, 384, 384, 3],
  List<int>? output,
}) =>
    {
      'labels': labels,
      'input': {'shape': input},
      'output': {'shape': output ?? [1, labels.length]},
    };

void main() {
  group('a manifest', () {
    test('gives the input side and where NSFW sits', () {
      final spec = NsfwModelSpec.fromJson(_manifest());
      expect(spec.inputSize, 384);
      expect(spec.classCount, 2);
      expect(spec.nsfwIndex, 0);
    });

    test('NSFW is found by name, whatever the label order', () {
      final spec = NsfwModelSpec.fromJson(_manifest(labels: ['SFW', 'NSFW']));
      expect(spec.nsfwIndex, 1);
      expect(nsfwScoreFrom([0.1, 0.9], spec), 0.9);
    });

    test('without one NSFW label it cannot drive the pre-check', () {
      expect(() => NsfwModelSpec.fromJson(_manifest(labels: ['nsfw', 'SFW'])),
          throwsFormatException);
      expect(
          () => NsfwModelSpec.fromJson(_manifest(labels: ['NSFW', 'NSFW'])),
          throwsFormatException);
    });

    test('an input that is not one square RGB picture is refused', () {
      for (final shape in [
        [1, 384, 224, 3],
        [1, 384, 384, 4],
        [2, 384, 384, 3],
        [1, 3, 384, 384],
      ]) {
        expect(() => NsfwModelSpec.fromJson(_manifest(input: shape)),
            throwsFormatException,
            reason: '$shape');
      }
    });

    test('an output that is not one score per label is refused', () {
      expect(() => NsfwModelSpec.fromJson(_manifest(output: [1, 5])),
          throwsFormatException);
    });
  });

  group('the score', () {
    final spec = NsfwModelSpec.fromJson(_manifest());

    test('is the NSFW entry of the probabilities', () {
      expect(nsfwScoreFrom([0.93, 0.07], spec), 0.93);
    });

    test('is no answer when the run does not match the manifest', () {
      expect(nsfwScoreFrom([0.1, 0.2, 0.3, 0.2, 0.2], spec), isNull,
          reason: 'five scores are the old model, not this one');
      expect(nsfwScoreFrom([double.nan, 0.5], spec), isNull);
    });
  });

  group('the committed manifest', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('is the asset the app loads, and it drives the pre-check', () async {
      final spec = await loadNsfwModelSpec();
      expect(spec.labels, contains(kNsfwLabel));
      expect(spec.inputSize, greaterThan(0));
    });

    test('names the pinned source and the files built from it', () {
      final json = jsonDecode(File(kNsfwModelManifestAsset).readAsStringSync())
          as Map<String, dynamic>;
      expect(json['source'],
          'https://huggingface.co/Marqo/nsfw-image-detection-384');
      expect(json['revision'], matches(RegExp(r'^[0-9a-f]{40}$')),
          reason: 'a commit hash, never a branch: a rebuild must be the same network');
      expect((json['files'] as Map).keys, {
        'assets/models/nsfw_vit_tiny_384.tflite',
        'web/nsfw/model/nsfw_vit_tiny_384.onnx',
      });
    });
  });
}
