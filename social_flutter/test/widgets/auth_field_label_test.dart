// test/widgets/auth_field_label_test.dart — the label over a sign-in or
// sign-up field, and its "?".
//
// In one Row with its "?", a long label ran off a narrow phone at large text
// and took the "?" with it. Since 2026-12-04 it wraps, and the "?" stays
// beside it, on the screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/auth/presentation/widgets/auth_field_label.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/field_help.dart';

const _label = 'Display name, as others will see it';

void main() {
  testWidgets(
      'Given a label too long for its line, Then it wraps whole and its "?" '
      'stays on the screen', (tester) async {
    tester.view.physicalSize = const Size(200, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildNtripiTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: AuthFieldLabel(
            _label,
            helpTitle: 'Display name',
            helpMessage: 'Shown on your profile.',
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // The test font's 12 px line is 12 px tall: two lines or more.
    expect(tester.getSize(find.text(_label)).height, greaterThan(12 * 1.5));
    expect(tester.getRect(find.byType(FieldHelpIcon)).right,
        lessThanOrEqualTo(200));
  });
}
