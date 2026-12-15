// AvatarInitials draws a person's initials when they have no photo. A display
// name may hold two spaces in a row — the server trims only its ends — and
// the old split on ' ' indexed the empty word between them: a RangeError, so
// a feed card, and since 2026-12-14 a trip's owner row, failed to build.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';

Future<void> _pump(WidgetTester tester, String name) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: AvatarInitials(name: name, userId: null)),
        ),
      ),
    );

void main() {
  const cases = {
    'Anna  Smith': 'AS', // two spaces between the words
    'Anna\tSmith': 'AS',
    'anna smith jones': 'AS',
    'Anna': 'A',
    '😀 Smile': '😀S', // a whole emoji, not half of it
    '   ': '?',
    '': '?',
  };

  for (final MapEntry(key: name, value: initials) in cases.entries) {
    testWidgets('"$name" draws "$initials"', (tester) async {
      await _pump(tester, name);

      expect(tester.takeException(), isNull);
      expect(find.text(initials), findsOneWidget);
    });
  }
}
