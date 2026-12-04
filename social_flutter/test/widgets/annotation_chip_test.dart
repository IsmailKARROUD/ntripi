// test/widgets/annotation_chip_test.dart — a note chip, read and edited.
//
// A chip is one line tall. Until 2026-12-04 a trip-wide note longer than that
// line was cut off in read mode with no way to the rest of it. Now a tap opens
// the chip in place to the whole note, and a tap on it or anywhere else folds
// it back; in edit mode a tap still opens the note's editor.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/itineraries/domain/annotation.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/annotation_chip.dart';
import 'package:ntripi/l10n/app_localizations.dart';

// The test font is one em per glyph: at 14 px, far past a 400 px window.
const _long = 'Carry cash: the ferry kiosk takes no cards, and the machine by '
    'the harbour is often empty by noon.';
const _otherLong = 'The last boat back leaves at six, and it does not wait for '
    'anyone still on the beach.';
const _short = 'Bring water';

/// Where nothing is: below the chips, on the page.
const _elsewhere = Offset(200, 700);

Annotation _note(String content) => Annotation(
      id: content,
      stopId: 'stop-1',
      type: AnnotationType.info,
      content: content,
      createdAt: DateTime.utc(2026, 12, 4),
      updatedAt: DateTime.utc(2026, 12, 4),
    );

/// [chips] in a Wrap, as the trip page lays them out.
Future<AppLocalizations> _pump(WidgetTester tester, List<Widget> chips) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(true))],
    child: MaterialApp(
      theme: buildNtripiTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(spacing: 6, runSpacing: 6, children: chips),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(Wrap)))!;
}

Text _text(WidgetTester tester, String content) =>
    tester.widget<Text>(find.text(content));

bool _isOpen(WidgetTester tester, String content) =>
    _text(tester, content).maxLines == null;

/// The corners of the chip holding [content].
BorderRadiusGeometry? _corners(WidgetTester tester, String content) {
  final box = tester.widget<Container>(find
      .ancestor(
        of: find.text(content),
        matching: find.byWidgetPredicate(
            (w) => w is Container && w.decoration is BoxDecoration),
      )
      .first);
  return (box.decoration! as BoxDecoration).borderRadius;
}

final _pill = BorderRadius.circular(NtripiRadius.pill);
final _tile = BorderRadius.circular(NtripiRadius.tile);

void main() {
  group('read', () {
    testWidgets(
        'Given a long note, Then it reads on one line ending in "…", with no '
        '"view more"', (tester) async {
      final l10n = await _pump(tester, [AnnotationChip(annotation: _note(_long))]);

      expect(_text(tester, _long).maxLines, 1);
      expect(_text(tester, _long).overflow, TextOverflow.ellipsis);
      expect(find.text(l10n.viewMore), findsNothing);
      expect(_corners(tester, _long), _pill);
    });

    testWidgets(
        'When it is tapped, Then the chip opens in place to the whole note, a '
        'tile rather than a pill; tapped again, it folds back', (tester) async {
      await _pump(tester, [AnnotationChip(annotation: _note(_long))]);
      final folded = tester.getSize(find.byType(AnnotationChip));

      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _long), isTrue);
      expect(tester.getSize(find.byType(AnnotationChip)).height,
          greaterThan(folded.height));
      expect(_corners(tester, _long), _tile);

      await tester.tap(find.text(_long));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      expect(_corners(tester, _long), _tile,
          reason: "a pill's round ends draw a capsule while it is still tall");

      await tester.pumpAndSettle();
      expect(_isOpen(tester, _long), isFalse);
      expect(tester.getSize(find.byType(AnnotationChip)), folded);
      expect(_corners(tester, _long), _pill);
    });

    testWidgets('Given it is open, When a tap lands elsewhere, Then it folds',
        (tester) async {
      await _pump(tester, [AnnotationChip(annotation: _note(_long))]);
      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();

      await tester.tapAt(_elsewhere);
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _long), isFalse);
      expect(_corners(tester, _long), _pill);
    });

    testWidgets(
        'Given one note is open, When another is tapped, Then that one opens '
        'and the first folds', (tester) async {
      await _pump(tester, [
        AnnotationChip(annotation: _note(_long)),
        AnnotationChip(annotation: _note(_otherLong)),
      ]);
      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_otherLong));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _otherLong), isTrue);
      expect(_isOpen(tester, _long), isFalse);
    });

    testWidgets(
        'Given large text, When the note opens, Then its icon and its × stay '
        'where they were, on its first line', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
          tester, [AnnotationChip(annotation: _note(_long), onDelete: () {})]);
      final icon = tester.getCenter(find.byIcon(Icons.info_outline));
      final close = tester.getCenter(find.byIcon(Icons.close));
      // The note's line is 14 px at twice the size, 1.3 tall.
      final firstLine = tester.getTopLeft(find.text(_long)).dy + 28 * 1.3 / 2;
      expect(icon.dy, moreOrLessEquals(firstLine));
      expect(close.dy, moreOrLessEquals(firstLine));

      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _long), isTrue);
      expect(tester.getCenter(find.byIcon(Icons.info_outline)), icon);
      expect(tester.getCenter(find.byIcon(Icons.close)), close);
    });

    testWidgets('Given a short note, Then it shows whole, with nothing to open',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, [AnnotationChip(annotation: _note(_short))]);

      expect(_text(tester, _short).maxLines, isNull);
      expect(tester.getSemantics(find.text(_short)),
          isSemantics(hasExpandedState: false, hasTapAction: false));
      semantics.dispose();
    });

    testWidgets(
        'Given a reader, When the note is long-pressed, Then it is reported, '
        'not opened', (tester) async {
      var reports = 0;
      await _pump(tester,
          [AnnotationChip(annotation: _note(_long), onReport: () => reports++)]);

      await tester.longPress(find.text(_long));
      await tester.pumpAndSettle();
      expect(reports, 1);
      expect(_isOpen(tester, _long), isFalse);
    });
  });

  group('edit mode', () {
    testWidgets(
        'Given edit mode, Then a tap opens the note\'s editor, the note stays '
        'on one line, and its pencil and × show', (tester) async {
      var edits = 0;
      await _pump(tester, [
        AnnotationChip(
            annotation: _note(_long), onEdit: () => edits++, onDelete: () {}),
      ]);

      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();
      expect(edits, 1);
      expect(_text(tester, _long).maxLines, 1);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets(
        'Given an open note, When edit mode begins, Then it is folded, and '
        'back in read mode it is still folded, a pill', (tester) async {
      final editing = ValueNotifier(false);
      addTearDown(editing.dispose);
      await _pump(tester, [
        ValueListenableBuilder<bool>(
          valueListenable: editing,
          builder: (_, edit, _) => AnnotationChip(
              annotation: _note(_long), onEdit: edit ? () {} : null),
        ),
      ]);
      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _long), isTrue);

      editing.value = true;
      await tester.pumpAndSettle();
      expect(_text(tester, _long).maxLines, 1);
      expect(_corners(tester, _long), _pill);

      editing.value = false;
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _long), isFalse);
      expect(_corners(tester, _long), _pill);
    });
  });
}
