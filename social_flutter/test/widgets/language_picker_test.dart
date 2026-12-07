// test/widgets/language_picker_test.dart — the app's two language lists:
// Settings ▸ Language and the pill on the sign-in and register screens.
//
// Neither draws a flag: a language is no one country's (English, Arabic,
// Spanish and French are each spoken in many). Every list names each language
// in its own words, and the pill shows the Settings ▸ Language row's globe,
// then the code.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/providers/locale_provider.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/profile/presentation/widgets/profile_settings_sheet.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/locale_picker_button.dart';

const _names = ['English', 'Français', 'العربية', 'Español', 'Deutsch', '简体中文'];

/// A regional-indicator pair (every country flag) or the 🌐 Arabic once wore.
bool _hasFlag(String text) => text.runes
    .any((r) => (r >= 0x1F1E6 && r <= 0x1F1FF) || r == 0x1F310);

Finder get _anyFlag => find.byWidgetPredicate(
    (w) => w is RichText && _hasFlag(w.text.toPlainText()));

Widget _host(ProviderContainer container, Widget home) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildNtripiTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: home)),
      ),
    );

Future<ProviderContainer> _pump(WidgetTester tester, Widget home) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(_host(container, home));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('Settings ▸ Language', () {
    // The language sheet opens over the settings sheet, whose Language row
    // also says "English" — so look inside the sheet that has the title.
    Finder inPicker(Finder f) => find.descendant(
        of: find
            .ancestor(of: find.text('LANGUAGE'), matching: find.byType(SafeArea))
            .first,
        matching: f);

    Future<ProviderContainer> openPicker(
      WidgetTester tester, {
      Size? window,
      double textScale = 1,
    }) async {
      if (window != null) {
        tester.view.physicalSize = window;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
      }
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await _pump(
        tester,
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showProfileSettingsSheet(context, onLogout: () {}),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets(
        'Given the picker is open, Then it names the six languages in their own '
        'words, with no flag, and a check on the current one', (tester) async {
      await openPicker(tester);

      for (final name in _names) {
        expect(inPicker(find.text(name)), findsOneWidget, reason: name);
      }
      expect(_anyFlag, findsNothing);
      final check = inPicker(find.byIcon(Icons.check_rounded));
      expect(check, findsOneWidget);
      expect(
          find.descendant(
              of: find.ancestor(of: check, matching: find.byType(Row)).first,
              matching: find.text('English')),
          findsOneWidget);
    });

    testWidgets(
        'Given the picker is open, Then each row is still a full touch target',
        (tester) async {
      await openPicker(tester);

      for (final name in _names) {
        final row = find
            .ancestor(of: inPicker(find.text(name)), matching: find.byType(InkWell))
            .first;
        expect(tester.getSize(row).height,
            greaterThanOrEqualTo(kMinInteractiveDimension),
            reason: name);
      }
    });

    testWidgets('Given the picker is open, When Français is tapped, '
        'Then the app switches to French', (tester) async {
      final container = await openPicker(tester);

      await tester.tap(inPicker(find.text('Français')));
      await tester.pumpAndSettle();

      expect(container.read(localeProvider).languageCode, 'fr');
    });

    testWidgets(
        'Given a 667 px phone and large text, When the picker is open, Then '
        'nothing overflows and the last language scrolls into reach',
        (tester) async {
      // The sheet is capped at 9/16 of the screen; the old rows overflowed it
      // here even at the usual text size, and cut off the last languages.
      final container = await openPicker(tester,
          window: const Size(375, 667), textScale: 2);

      expect(tester.takeException(), isNull);
      final last = inPicker(find.text('简体中文'));
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      await tester.tap(last);
      await tester.pumpAndSettle();

      expect(container.read(localeProvider).languageCode, 'zh');
    });
  });

  group('The sign-in pill (LocalePickerButton)', () {
    testWidgets(
        'Given the pill, Then it shows the globe and the code, with no flag',
        (tester) async {
      await _pump(tester, const LocalePickerButton());

      final pill = find.byType(LocalePickerButton);
      expect(find.descendant(of: pill, matching: find.byIcon(Icons.language_rounded)),
          findsOneWidget);
      expect(find.descendant(of: pill, matching: find.text('EN')), findsOneWidget);
      expect(_anyFlag, findsNothing);
    });

    testWidgets(
        'Given the pill is tapped, Then its menu names the six languages in '
        'their own words, with no flag, and Deutsch switches to German',
        (tester) async {
      final container = await _pump(tester, const LocalePickerButton());

      await tester.tap(find.byType(LocalePickerButton));
      await tester.pumpAndSettle();

      for (final name in _names) {
        expect(
            find.descendant(
                of: find.byType(PopupMenuItem<String>), matching: find.text(name)),
            findsOneWidget,
            reason: name);
      }
      expect(_anyFlag, findsNothing);
      // The current language is the bold one.
      expect(tester.widget<Text>(find.text('English')).style!.fontWeight,
          FontWeight.w700);

      await tester.tap(find.text('Deutsch'));
      await tester.pumpAndSettle();

      expect(container.read(localeProvider).languageCode, 'de');
    });
  });
}
