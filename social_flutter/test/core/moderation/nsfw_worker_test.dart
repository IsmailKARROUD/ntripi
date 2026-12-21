// The phones' NSFW model isolate (NsfwWorker), its protocol on a real isolate
// with fake engines: LiteRT itself cannot load in a VM test, so
// integration_test/nsfw_precheck_device_test.dart covers the model on a phone.
//
// Regression (2026-12-21): flutter_litert's IsolateInterpreter, which ran the
// model until then, never answered a run that threw in its isolate, and every
// later scan queued behind that run — each pick waited the 5 s budget and went
// on unchecked for the rest of the session.
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/moderation/nsfw_model_spec.dart';
import 'package:ntripi/core/moderation/nsfw_worker_io.dart';

final _spec = NsfwModelSpec.fromJson({
  'labels': ['NSFW', 'SFW'],
  'input': {
    'shape': [1, 4, 4, 3]
  },
  'output': {
    'shape': [1, 2]
  },
});

/// Far longer than an answer takes, far shorter than the pre-check's budget:
/// a request that outlives it was never going to be answered.
const _atOnce = Duration(seconds: 2);

Float32List _input(double x) => Float32List.fromList([x]);

/// Answers [x, 1 - x] for an input that starts with x, so every answer names
/// its request. A negative x throws, as a failed run does; x of -2 or less
/// ends the isolate, as a crashed worker does.
final class _FakeEngine implements NsfwEngine {
  _FakeEngine({required this.accelerated});

  @override
  final bool accelerated;

  @override
  Float32List run(Float32List input) {
    final x = input.first;
    if (x <= -2) Isolate.exit();
    if (x < 0) throw StateError('the run failed');
    return Float32List.fromList([x, 1 - x]);
  }

  @override
  void close() {}
}

NsfwEngine _onXnnpack(Uint8List model, int size, int classes) =>
    _FakeEngine(accelerated: true);

NsfwEngine _onPlainKernels(Uint8List model, int size, int classes) =>
    _FakeEngine(accelerated: false);

NsfwEngine _notMatchingItsManifest(Uint8List model, int size, int classes) =>
    throw StateError('the model does not match its manifest');

Future<NsfwWorker> _started(NsfwEngineLoader loadEngine) async {
  final worker =
      await NsfwWorker.start(Uint8List(8), _spec, loadEngine: loadEngine);
  addTearDown(worker.dispose);
  return worker;
}

void main() {
  test(
      'Given three scans asked for at once, When the model answers, Then each '
      'gets its own answer, in the order asked', () async {
    final worker = await _started(_onXnnpack);
    final answeredInTurn = <double>[];
    final answers = await Future.wait([
      for (final x in [0.1, 0.2, 0.3])
        worker.run(_input(x)).timeout(_atOnce).then((probabilities) {
          answeredInTurn.add(probabilities.first);
          return probabilities.first;
        }),
    ]);
    expect(answers, [closeTo(0.1, 1e-6), closeTo(0.2, 1e-6), closeTo(0.3, 1e-6)]);
    expect(answeredInTurn, answers);
  });

  test(
      'Given a run that throws, When it is asked for, Then it fails at once and '
      'the next scan still gets its answer', () async {
    final worker = await _started(_onXnnpack);
    await expectLater(worker.run(_input(-1)).timeout(_atOnce), throwsStateError);
    final next = await worker.run(_input(0.4)).timeout(_atOnce);
    expect(next.first, closeTo(0.4, 1e-6));
    expect(worker.isGone, isFalse);
  });

  test(
      'Given a model that cannot run, When the worker starts, Then the start '
      'fails and the pre-check stays off', () async {
    await expectLater(
        NsfwWorker.start(Uint8List(8), _spec,
                loadEngine: _notMatchingItsManifest)
            .timeout(_atOnce),
        throwsStateError);
  });

  test(
      'Given the isolate ends during a scan, When that scan and a later one are '
      'asked for, Then both fail at once', () async {
    final worker = await _started(_onXnnpack);
    await expectLater(worker.run(_input(-2)).timeout(_atOnce), throwsStateError);
    expect(worker.isGone, isTrue);
    await expectLater(worker.run(_input(0.5)).timeout(_atOnce), throwsStateError);
  });

  test(
      'Given the engine the isolate loaded, When asked how it runs, Then the '
      'worker says whether XNNPACK runs the model', () async {
    expect((await _started(_onXnnpack)).accelerated, isTrue);
    expect((await _started(_onPlainKernels)).accelerated, isFalse);
  });
}
