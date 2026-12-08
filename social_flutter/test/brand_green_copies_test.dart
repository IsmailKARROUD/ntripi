// The brand green has one source, NtripiBrand.forest in app_theme.dart. A few
// places cannot read Dart and keep a copy: the launch screens the OS draws
// before Flutter's first frame (the iOS storyboard, Android's ntripi_forest)
// and the web app's manifest and favicon. Each copy is held to the source here,
// so changing the source fails this test until every copy follows. On
// 2026-07-20 a refactor moved the app's green by one digit, and Android's launch
// screen, the manifest and the favicon kept the old green for five months; iOS
// still launched on Flutter's white template.
//
// The server's copy, for the website and the emails, is held by social_api's
// test/test_brand_green.py.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/ui/app_theme.dart';

String _read(String path) => File(path).readAsStringSync();

/// `#RRGGBB` in capitals: how every copy outside Dart writes a color.
String _hex(int rgb) =>
    '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';

final String _forest = _hex(NtripiBrand.forest.toARGB32() & 0xFFFFFF);

void main() {
  test('the brand green is opaque, as every copy writes it', () {
    expect(NtripiBrand.forest.toARGB32() >> 24, 0xFF);
  });

  group('iOS launch screen', () {
    final storyboard = _read('ios/Runner/Base.lproj/LaunchScreen.storyboard');

    test('is the storyboard iOS shows', () {
      expect(
        _read('ios/Runner/Info.plist'),
        matches(RegExp(
            r'<key>UILaunchStoryboardName</key>\s*<string>LaunchScreen</string>')),
      );
    });

    test('is the brand green and nothing else', () {
      // A logo here could not sit exactly where the splash draws its own on
      // every screen size and language, so it would jump at the first frame.
      expect(storyboard, isNot(contains('<subviews>')),
          reason: 'the launch screen is the splash green alone '
              '(docs/decisions.md, 2026-12-08)');
      final colors = RegExp(r'<color [^>]*/>')
          .allMatches(storyboard)
          .map((m) => m[0]!)
          .toList();
      expect(colors, hasLength(1));
      String attr(String name) =>
          RegExp(' $name="([^"]*)"').firstMatch(colors.single)![1]!;
      expect(attr('key'), 'backgroundColor');
      // The same three numbers in Display P3 are a different green.
      expect(attr('customColorSpace'), 'sRGB');
      expect(attr('alpha'), '1');
      int channel(String name) => (double.parse(attr(name)) * 255).round();
      expect(
        _hex(channel('red') << 16 | channel('green') << 8 | channel('blue')),
        _forest,
      );
    });
  });

  group('Android', () {
    test('ntripi_forest is the brand green', () {
      final match =
          RegExp(r'<color name="ntripi_forest">#([0-9A-Fa-f]{6})</color>')
              .firstMatch(_read('android/app/src/main/res/values/colors.xml'));
      expect(match, isNotNull,
          reason: 'colors.xml must define ntripi_forest as an opaque #RRGGBB');
      expect('#${match![1]!.toUpperCase()}', _forest);
    });

    test('the launch screen and the Copy link icon paint ntripi_forest, '
        'never a copy of their own', () {
      expect(
        _read('android/app/src/main/res/drawable-v21/launch_background.xml'),
        contains('android:drawable="@color/ntripi_forest"'),
      );
      expect(
        _read('android/app/src/main/res/drawable/ic_copy_link.xml'),
        contains('android:fillColor="@color/ntripi_forest"'),
      );
    });
  });

  group('web app', () {
    test("the manifest gives an installed app's splash and title bar "
        'the brand green', () {
      final manifest =
          jsonDecode(_read('web/manifest.json')) as Map<String, dynamic>;
      expect((manifest['background_color'] as String).toUpperCase(), _forest);
      expect((manifest['theme_color'] as String).toUpperCase(), _forest);
    });

    test("the favicon's tile is the brand green", () {
      final match = RegExp(r"<rect [^>]*fill='%23([0-9A-Fa-f]{6})'")
          .firstMatch(_read('web/index.html'));
      expect(match, isNotNull, reason: 'the SVG favicon has a filled tile');
      expect('#${match![1]!.toUpperCase()}', _forest);
    });
  });
}
