// The client NSFW pre-check's one decision, shared by the phones (LiteRT) and
// the web (ONNX Runtime Web): the same NSFW probability refuses the same
// picture on both, and a model that cannot answer in time never holds the
// picker.
//
// Regression (2026-11-07): the web model never loaded, so the web let every
// picture through to the crop editor while Android refused it on the spot —
// and the two platforms decided with different thresholds besides.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/moderation/nsfw_precheck.dart';

Future<double?> _answer(double nsfw) => Future.value(nsfw);

void main() {
  group('the decision', () {
    test('an NSFW probability above the threshold refuses', () async {
      expect(await nsfwVerdict(_answer(kNsfwThreshold + 0.01)), isTrue);
      expect(await nsfwVerdict(_answer(0.95)), isTrue,
          reason: 'label smoothing keeps confident answers near 0.95');
    });

    test('a probability at the threshold allows', () async {
      expect(await nsfwVerdict(_answer(kNsfwThreshold)), isFalse);
    });

    test('a plain picture allows', () async {
      expect(await nsfwVerdict(_answer(0.04)), isFalse);
    });

    test('the line is reachable by a model trained with label smoothing', () {
      // Above ~0.95 the model would almost never refuse anything.
      expect(kNsfwThreshold, lessThan(0.95));
    });

    test('no answer allows — the model is missing or could not read it',
        () async {
      expect(await nsfwVerdict(Future.value(null)), isFalse);
    });

    test('a scoring that fails allows', () async {
      expect(await nsfwVerdict(Future<double?>.error(StateError('no model'))),
          isFalse);
    });
  });

  group('the time budget', () {
    testWidgets('a model that never answers allows once the budget is spent',
        (tester) async {
      bool? verdict;
      nsfwVerdict(Completer<double?>().future).then((v) => verdict = v);

      await tester.pump(kNsfwPrecheckBudget - const Duration(milliseconds: 1));
      expect(verdict, isNull, reason: 'still waiting inside the budget');

      await tester.pump(const Duration(milliseconds: 1));
      expect(verdict, isFalse,
          reason: 'the picker must not wait on a model still loading');
    });

    testWidgets('an answer inside the budget decides', (tester) async {
      final scoring = Completer<double?>();
      bool? verdict;
      nsfwVerdict(scoring.future).then((v) => verdict = v);

      await tester.pump(kNsfwPrecheckBudget - const Duration(seconds: 1));
      scoring.complete(0.95);
      await tester.pump();

      expect(verdict, isTrue);
    });

    testWidgets('an answer after the budget is too late to refuse',
        (tester) async {
      final scoring = Completer<double?>();
      bool? verdict;
      nsfwVerdict(scoring.future).then((v) => verdict = v);

      await tester.pump(kNsfwPrecheckBudget);
      scoring.complete(0.95);
      await tester.pump();

      expect(verdict, isFalse,
          reason: 'the picture already went on to the crop editor');
    });
  });
}
