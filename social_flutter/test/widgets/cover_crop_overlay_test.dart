// The crop editor must go into the app's own navigator overlay.
//
// Regression: it used to insert an `opaque: true` entry into
// Overlay.of(context, rootOverlay: true) — which, since BetterFeedback wraps
// MaterialApp, is the feedback package's Overlay. Its single entry (the whole
// app) has maintainState:false, so an opaque entry above it unmounted the
// entire app; "Done" then threw on a disposed route before it could remove the
// overlay, leaving the crop screen stuck on screen.
//
// The second test guards the rotate control: the crop math runs in a rotated
// "display space", so a bug there ships a cover framed on the wrong region.
//
// The third guards an image the editor cannot decode (a HEIC photo in a web
// browser): its loader used to spin forever with Done disabled.
//
// The last guards the editor's ink in both themes: its backdrop is black in
// light and dark alike, and a theme token drawn on it (dark mode's sand) left
// the "Pinch to zoom" hint and the frame's outline near-black on black.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/cover_image_field.dart';
import 'package:ntripi/l10n/app_localizations.dart';

Future<Uint8List> _pngBytes(WidgetTester tester) async {
  late Uint8List bytes;
  await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
        const Rect.fromLTWH(0, 0, 40, 40), Paint()..color = Colors.red);
    final image = await recorder.endRecording().toImage(40, 40);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = data!.buffer.asUint8List();
  });
  return bytes;
}

/// 40x40, blue except a red top-left quadrant — an asymmetric marker so a
/// rotation is visible in the output pixels.
Future<Uint8List> _quadrantPngBytes(WidgetTester tester) async {
  late Uint8List bytes;
  await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
        const Rect.fromLTWH(0, 0, 40, 40), Paint()..color = Colors.blue);
    canvas.drawRect(
        const Rect.fromLTWH(0, 0, 20, 20), Paint()..color = Colors.red);
    final image = await recorder.endRecording().toImage(40, 40);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = data!.buffer.asUint8List();
  });
  return bytes;
}

/// Decodes [png] and returns the RGBA pixel at (x, y).
Future<Color> _pixelAt(WidgetTester tester, Uint8List png, int x, int y) async {
  late Color color;
  await tester.runAsync(() async {
    final codec = await ui.instantiateImageCodec(png);
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final i = (y * image.width + x) * 4;
    final b = data!.buffer.asUint8List();
    color = Color.fromARGB(b[i + 3], b[i], b[i + 1], b[i + 2]);
    image.dispose();
  });
  return color;
}

/// _done() awaits real async work (decode -> rasterise -> toByteData): each step
/// only advances when the real event loop runs, and its continuation only lands
/// when the fake-async zone is pumped. Alternate the two.
Future<void> _settle(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 20 && !done(); i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

void main() {
  testWidgets('crop overlay leaves the app mounted and Done closes it',
      (tester) async {
    final bytes = await _pngBytes(tester);

    late BuildContext ctx;
    await tester.pumpWidget(
      // Mirrors main.dart: BetterFeedback above MaterialApp.
      BetterFeedback(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(builder: (c) {
              ctx = c;
              return const Text('form');
            }),
          ),
        ),
      ),
    );

    Uint8List? result;
    var settled = false;
    openImageCropOverlay(ctx,
            sourceBytes: bytes, targetWidth: 1200, targetHeight: 630)
        .then((value) {
      result = value;
      settled = true;
    });
    await tester.pump();

    expect(find.text('Adjust cover photo'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget,
        reason: 'the app must stay mounted under the crop overlay');
    expect(find.text('form'), findsOneWidget,
        reason: 'the route below must stay mounted under the crop overlay');

    // Let the source image decode so Done is enabled.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    await tester.tap(find.text('Done'));
    await _settle(tester, () => settled);

    expect(tester.takeException(), isNull);
    expect(find.text('Adjust cover photo'), findsNothing,
        reason: 'Done must close the crop screen');
    expect(result, isNotNull, reason: 'Done must return the cropped bytes');
    expect(find.text('form'), findsOneWidget);
  });

  testWidgets('rotate turns the output pixels a quarter turn clockwise',
      (tester) async {
    final bytes = await _quadrantPngBytes(tester);

    late BuildContext ctx;
    await tester.pumpWidget(
      BetterFeedback(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(builder: (c) {
              ctx = c;
              return const Text('form');
            }),
          ),
        ),
      ),
    );

    Uint8List? result;
    var settled = false;
    // A square target so the whole source stays framed: cover-fill of a square
    // image in a square viewport is an exact fit, before and after the turn.
    openImageCropOverlay(ctx,
            sourceBytes: bytes, targetWidth: 40, targetHeight: 40)
        .then((value) {
      result = value;
      settled = true;
    });
    await tester.pump();

    // Let the source image decode so the controls enable.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.rotate_90_degrees_cw_outlined));
    await tester.pump();

    await tester.tap(find.text('Done'));
    await _settle(tester, () => settled);

    expect(tester.takeException(), isNull);
    expect(result, isNotNull);

    // Red started top-left; one turn clockwise puts it top-right.
    expect(await _pixelAt(tester, result!, 30, 10), isSameColorAs(Colors.red),
        reason: 'the marked quadrant must land top-right after one turn');
    expect(await _pixelAt(tester, result!, 10, 10), isSameColorAs(Colors.blue),
        reason: 'top-left must no longer hold the marker');
    expect(await _pixelAt(tester, result!, 10, 30), isSameColorAs(Colors.blue));
    expect(await _pixelAt(tester, result!, 30, 30), isSameColorAs(Colors.blue));
  });

  testWidgets('an image that cannot be decoded closes the editor and throws',
      (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      BetterFeedback(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(builder: (c) {
              ctx = c;
              return const Text('form');
            }),
          ),
        ),
      ),
    );

    Object? error;
    var settled = false;
    openImageCropOverlay(ctx,
            sourceBytes: Uint8List.fromList(List.filled(64, 7)),
            targetWidth: 1200,
            targetHeight: 630)
        .then<void>((_) => settled = true, onError: (Object e) {
      error = e;
      settled = true;
    });
    await tester.pump();
    expect(find.text('Adjust cover photo'), findsOneWidget);

    await _settle(tester, () => settled);
    await tester.pump();

    expect(error, isNotNull,
        reason: 'the caller must learn the image could not be read');
    expect(find.text('Adjust cover photo'), findsNothing,
        reason: 'the editor must not stay open on its loader');
    expect(find.text('form'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // The theme extension alone, not buildNtripiTheme(): the decode below runs
  // real async, where the full theme's Google Fonts fetch fails the test.
  for (final (mode, colors) in [
    ('light', NtripiColors.light),
    ('dark', NtripiColors.dark),
  ]) {
    testWidgets(
        'in $mode mode the hint and the frame are the brand white on the '
        'black backdrop', (tester) async {
      final bytes = await _pngBytes(tester);

      late BuildContext ctx;
      await tester.pumpWidget(
        BetterFeedback(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          child: MaterialApp(
            theme: ThemeData(
              brightness: colors.brightness,
              extensions: [colors],
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(builder: (c) {
                ctx = c;
                return const Text('form');
              }),
            ),
          ),
        ),
      );

      var settled = false;
      openImageCropOverlay(ctx,
              sourceBytes: bytes, targetWidth: 1200, targetHeight: 630)
          .then((_) => settled = true);
      await tester.pump();
      // Let the source image decode so the frame holds the photo.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();

      final scaffold = tester.widget<Scaffold>(find
          .ancestor(
              of: find.text('Adjust cover photo'),
              matching: find.byType(Scaffold))
          .first);
      expect(scaffold.backgroundColor, NtripiBrand.backdrop);

      final hint =
          tester.widget<Text>(find.text('Pinch to zoom · Drag to reposition'));
      expect(hint.style?.color, NtripiBrand.chrome,
          reason: 'the hint must not take a theme color on a fixed backdrop');

      final frame = tester.widget<Container>(find.byWidgetPredicate((w) =>
          w is Container && w.foregroundDecoration is BoxDecoration));
      final border =
          (frame.foregroundDecoration! as BoxDecoration).border! as Border;
      expect(border.top.color, NtripiBrand.chrome,
          reason: "the crop frame's outline must show on the backdrop too");

      await tester.tap(find.byIcon(Icons.close));
      await _settle(tester, () => settled);
      expect(tester.takeException(), isNull);
    });
  }
}
