// test/widgets/auth_header_test.dart — the row atop Register and the terms
// gate: Register's back button and the logo at the start, the theme and
// language pickers at the end.
//
// They shared one Row, which ran off the screen at large text (Register from
// about 1.58× text on a 360 px phone — the backlog's entry). Since 2026-12-04
// the pickers stand below the logo when the row cannot hold them, and the
// header is one row whenever it can.
//
// The test font draws every glyph 1 em wide, about twice DM Sans: the usual
// text size here is roughly twice the size on a phone.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/ntripi_logo.dart';
import 'package:ntripi/features/auth/presentation/register_screen.dart';
import 'package:ntripi/features/auth/presentation/widgets/auth_header.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/locale_picker_button.dart';
import 'package:ntripi/shared/widgets/side_by_side_when_fits.dart';
import 'package:ntripi/shared/widgets/theme_picker_button.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required double width,
  double textScale = 1,
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(ProviderScope(
    overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(true))],
    child: MaterialApp(
      theme: buildNtripiTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  ));
  await tester.pumpAndSettle();
}

bool _oneRow(WidgetTester tester) => tester
    .renderObject<RenderSideBySideWhenFits>(find.descendant(
        of: find.byType(AuthHeader), matching: find.byType(SideBySideWhenFits)))
    .sideBySide;

/// The pickers stand below the logo, at the end edge, inside the screen.
void _expectStacked(WidgetTester tester, double width) {
  expect(tester.takeException(), isNull);
  expect(_oneRow(tester), isFalse);
  final logo = tester.getRect(find.byType(NtripiLogo));
  final theme = tester.getRect(find.byType(ThemePickerButton));
  final locale = tester.getRect(find.byType(LocalePickerButton));
  expect(theme.top, greaterThanOrEqualTo(logo.bottom));
  expect(locale.center.dy, moreOrLessEquals(theme.center.dy));
  expect(locale.right, lessThanOrEqualTo(width));
  expect(locale.right, greaterThan(theme.right));
}

void main() {
  group('Register', () {
    testWidgets(
        'Given room, Then the header is one row: the back button and the logo '
        'at the start, the pickers level with them at the end', (tester) async {
      await _pump(tester, const RegisterScreen(), width: 1080);

      expect(_oneRow(tester), isTrue);
      final logo = tester.getRect(find.byType(NtripiLogo));
      final theme = tester.getRect(find.byType(ThemePickerButton));
      expect(theme.left, greaterThan(logo.right));
      expect(theme.center.dy, moreOrLessEquals(logo.center.dy, epsilon: 1));
    });

    testWidgets(
        'Given a 360 px phone and large text, Then the pickers stand below '
        'the logo, and nothing runs off the screen', (tester) async {
      await _pump(tester, const RegisterScreen(), width: 360, textScale: 1.5);

      _expectStacked(tester, 360);
    });

    testWidgets(
        'Given a 320 px phone at the usual size, Then it stacks too',
        (tester) async {
      await _pump(tester, const RegisterScreen(), width: 320);

      _expectStacked(tester, 320);
    });
  });

  testWidgets(
      'Given the terms gate\'s header (no back button) on a 320 px phone and '
      'large text, Then it stacks the same way', (tester) async {
    await _pump(
      tester,
      const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: AuthHeader(),
          ),
        ),
      ),
      width: 320,
      textScale: 2,
    );

    _expectStacked(tester, 320);
  });
}
