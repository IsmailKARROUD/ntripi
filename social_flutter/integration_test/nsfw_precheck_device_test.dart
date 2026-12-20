// integration_test/nsfw_precheck_device_test.dart — the NSFW pre-check on a
// phone: the bundled model must load and answer through flutter_litert, and
// pictures scored at the same time must each get real scores. The pre-check
// fails open, so a model that never runs looks exactly like a clean picture;
// only this test tells them apart. Run it after every flutter_litert upgrade, on
// Android and on an iPhone, as a profile build (linked and stripped like a
// release):
//
//   flutter drive --profile --driver=test_driver/integration_test.dart \
//     --target=integration_test/nsfw_precheck_device_test.dart -d <phone>
//
// (`flutter test integration_test/nsfw_precheck_device_test.dart -d <phone>`
// runs it in a debug build.)

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ntripi/core/moderation/nsfw_precheck.dart';
import 'package:ntripi/core/moderation/nsfw_precheck_io.dart' as phone;

/// A 256×256 blue-to-green gradient as a PNG, drawn here so the test carries
/// no picture file.
Future<Uint8List> _gradientPng() async {
  const side = 256;
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
    ui.Paint()
      ..shader = ui.Gradient.linear(
          ui.Offset.zero,
          ui.Offset(side.toDouble(), side.toDouble()),
          const [ui.Color(0xFF1565C0), ui.Color(0xFF2E7D32)]),
  );
  final image = await recorder.endRecording().toImage(side, side);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

/// Equal to [expected] up to float noise between two runs of the same input.
Matcher _sameScore(double expected) =>
    closeTo(expected, expected.abs() * 1e-3 + 1e-12);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Given a plain picture, When scored on this phone, Then the model answers '
      'and lets it through', (tester) async {
    final png = await _gradientPng();
    final scores = await phone.nsfwScores(png);
    expect(scores, isNotNull,
        reason: 'the model did not answer: the pre-check is off on this phone');
    // ignore: avoid_print
    print('porn ${scores!.porn}, hentai ${scores.hentai}, sexy ${scores.sexy}');
    expect(await isLikelyNsfw(png), isFalse);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets(
      'Given the same picture scored three times at once, When every run '
      'finishes, Then each answer is the one a single run gives',
      (tester) async {
    final png = await _gradientPng();
    final single = (await phone.nsfwScores(png))!;
    final overlapping = await Future.wait(
        [for (var i = 0; i < 3; i++) phone.nsfwScores(png)]);
    for (final scores in overlapping) {
      expect(scores, isNotNull);
      // A run dropped while another was under way leaves the zero-filled output.
      expect(scores!.porn + scores.hentai + scores.sexy, greaterThan(0));
      expect(scores.porn, _sameScore(single.porn));
      expect(scores.hentai, _sameScore(single.hentai));
      expect(scores.sexy, _sameScore(single.sexy));
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
