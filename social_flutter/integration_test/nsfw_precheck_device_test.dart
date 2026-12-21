// integration_test/nsfw_precheck_device_test.dart — the NSFW pre-check on a
// phone: the bundled model must load in its own isolate and answer through
// flutter_litert, on the XNNPACK delegate and with the probabilities LiteRT's
// plain kernels give, and pictures scored at the same time must each get real
// scores. The pre-check fails open, so a model that never runs looks exactly
// like a clean picture, and one on the plain kernels just looks slow; only this
// test tells them apart. It also prints how long a scan takes. Run it after
// every flutter_litert upgrade or model change, on Android and on an iPhone, as
// a profile build (linked and stripped like a release):
//
//   flutter drive --profile --driver=test_driver/integration_test.dart \
//     --target=integration_test/nsfw_precheck_device_test.dart -d <phone>
//
// (`flutter test integration_test/nsfw_precheck_device_test.dart -d <phone>`
// runs it in a debug build.)

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_litert/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ntripi/core/moderation/nsfw_precheck.dart';
import 'package:ntripi/core/moderation/nsfw_precheck_io.dart' as phone;

/// A gradient as a PNG, blue to green unless [colors] says otherwise, drawn
/// here so the test carries no picture file.
Future<Uint8List> _gradientPng({
  int width = 256,
  int height = 256,
  List<ui.Color> colors = const [ui.Color(0xFF1565C0), ui.Color(0xFF2E7D32)],
}) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()
      ..shader = ui.Gradient.linear(ui.Offset.zero,
          ui.Offset(width.toDouble(), height.toDouble()), colors),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

/// A softmax sums to 1; a run that never wrote its output reads all zeros.
Matcher get _aProbabilityPerLabel => predicate<List<double>>(
    (p) => (p.fold<double>(0, (sum, x) => sum + x) - 1).abs() < 1e-3,
    'probabilities summing to 1');

/// Equal to [expected] up to float noise between two runs of the same input.
Matcher _sameScore(double expected) =>
    closeTo(expected, expected.abs() * 1e-3 + 1e-12);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Given a plain picture, When scored on this phone, Then the model answers '
      'and lets it through', (tester) async {
    final png = await _gradientPng();
    final clock = Stopwatch()..start();
    final probabilities = await phone.nsfwProbabilities(png);
    final firstMs = clock.elapsedMilliseconds;
    expect(probabilities, isNotNull,
        reason: 'the model did not answer: the pre-check is off on this phone');
    expect(probabilities, _aProbabilityPerLabel);
    // ignore: avoid_print
    print('first scan, model load included: $firstMs ms; '
        'probabilities $probabilities');
    expect(await isLikelyNsfw(png), isFalse);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets(
      'Given the model loaded on this phone, When asked how it runs, Then '
      'XNNPACK runs it', (tester) async {
    expect(await phone.nsfwModelAccelerated(), isTrue,
        reason: "XNNPACK was not applied: every scan runs on LiteRT's plain "
            'kernels, several times slower');
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets(
      'Given one picture, When scored on XNNPACK and on the plain kernels, '
      'Then both give the same probabilities', (tester) async {
    // One input for both: two decodes of one picture can differ.
    final input = (await phone.nsfwInputFor(await _gradientPng()))!;
    final onXnnpack = (await phone.nsfwProbabilitiesOf(input))!;
    // No options: LiteRT's plain kernels, the reference XNNPACK must match.
    final plain = await Interpreter.fromAsset(phone.kNsfwModelAsset);
    final onPlainKernels = Float32List(onXnnpack.length);
    try {
      plain.run(input, onPlainKernels);
    } finally {
      plain.close();
    }
    // ignore: avoid_print
    print('XNNPACK $onXnnpack; plain kernels $onPlainKernels');
    for (var i = 0; i < onPlainKernels.length; i++) {
      // The same 0.01 the conversion script holds each file to against PyTorch.
      expect(onXnnpack[i], closeTo(onPlainKernels[i], 0.01));
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets(
      'Given three pictures scored at once, When every run finishes, Then '
      'each gets the answer it gets alone', (tester) async {
    // Each input is built once: two decodes of one picture can differ (on the
    // emulator, 97 of its pixels, the first decode against the rest), and
    // pictures that score apart let an answer given to the wrong scan show.
    final inputs = <Float32List>[
      for (final colors in const [
        [ui.Color(0xFF1565C0), ui.Color(0xFF2E7D32)],
        [ui.Color(0xFFC62828), ui.Color(0xFFF9A825)],
        [ui.Color(0xFF212121), ui.Color(0xFFFAFAFA)],
      ])
        (await phone.nsfwInputFor(await _gradientPng(colors: colors)))!,
    ];
    final alone = [
      for (final input in inputs) (await phone.nsfwProbabilitiesOf(input))!,
    ];
    final atOnce = await Future.wait(
        [for (final input in inputs) phone.nsfwProbabilitiesOf(input)]);
    // ignore: avoid_print
    print('alone ${[for (final p in alone) p[0]]}; '
        'at once ${[for (final p in atOnce) p?[0]]}');
    for (var i = 0; i < inputs.length; i++) {
      expect(atOnce[i], isNotNull);
      expect(atOnce[i], _aProbabilityPerLabel);
      for (var j = 0; j < alone[i].length; j++) {
        expect(atOnce[i]![j], _sameScore(alone[i][j]));
      }
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets(
      'Given a picture as large as the picker hands over, When scored ten '
      'times, Then a typical scan fits the time budget', (tester) async {
    // 2400 px wide is the picker's cap on a phone (image_pick.dart); a PNG
    // decodes a little slower than the JPEG it hands over.
    final png = await _gradientPng(width: 2400, height: 1800);
    expect(await phone.nsfwScore(png), isNotNull);
    final times = <int>[];
    for (var i = 0; i < 10; i++) {
      final clock = Stopwatch()..start();
      await phone.nsfwScore(png);
      times.add(clock.elapsedMilliseconds);
    }
    times.sort();
    // ignore: avoid_print
    print('scan of a 2400×1800 picture (decode, resize, model): median '
        '${times[times.length ~/ 2]} ms, fastest ${times.first} ms, slowest '
        '${times.last} ms');
    expect(times[times.length ~/ 2], lessThan(kNsfwPrecheckBudget.inMilliseconds),
        reason: 'a scan over the budget never decides: the pick goes on '
            'unchecked');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
