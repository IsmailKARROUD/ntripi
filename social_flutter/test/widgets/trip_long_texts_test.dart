// test/widgets/trip_long_texts_test.dart — a trip's long texts on its page.
//
// The description holds up to 10,000 characters and the best-time note
// ("Why this time?") up to 4,000, both written in the markdown editor. On the
// trip page the description folds to three lines and the note to two, each
// with "view more" opening it in place, formatted. The folded lines are the
// words without the markup — a `**` or a `#` is never shown as typed — and a
// text short enough to need no fold shows formatted at once.
//
// A trip-wide note is a chip one line tall: a long one opens in place on a
// tap and folds on a tap on it or anywhere else (until 2026-12-04 the rest of
// it could not be read outside edit mode). A title too long for the cover's
// foot grows the cover instead of climbing into its buttons.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/features/itineraries/data/itinerary_repository.dart';
import 'package:ntripi/features/itineraries/domain/annotation.dart';
import 'package:ntripi/features/itineraries/domain/itinerary.dart';
import 'package:ntripi/features/itineraries/domain/itinerary_annotation.dart';
import 'package:ntripi/features/itineraries/domain/recommended_period.dart';
import 'package:ntripi/features/itineraries/presentation/itinerary_detail_screen.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';

class _FakeRepo extends ItineraryRepository {
  final String title;
  final String? description;
  final String? note;
  final List<ItineraryAnnotation> annotations;
  _FakeRepo({
    required this.title,
    this.description,
    this.note,
    required this.annotations,
  }) : super(Dio());

  @override
  Future<Itinerary> getItinerary(String id, {bool forceRefresh = false}) async {
    final ts = DateTime.utc(2026, 11, 9);
    return Itinerary(
      id: 'itin-1',
      userId: 'user-1',
      title: title,
      description: description,
      recommendedPeriod:
          note == null ? null : RecommendedPeriod(weekdays: const [6], note: note),
      totalDurationMin: 0,
      totalCost: 0.0,
      currency: 'EUR',
      visibility: ItineraryVisibility.public,
      createdAt: ts,
      updatedAt: ts,
      annotations: annotations,
    );
  }
}

/// A reader: someone other than the owner, so the page is in read mode.
class _Reader extends MyProfileNotifier {
  @override
  Future<User> build() async => User(
        id: 'user-2',
        username: 'reader',
        isPrivate: false,
        followersCount: 0,
        followingCount: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      );
}

Future<AppLocalizations> _pumpTrip(
  WidgetTester tester, {
  String title = 'Trip',
  String? description,
  String? note,
  List<ItineraryAnnotation> annotations = const [],
}) async {
  tester.view.physicalSize = const Size(400, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(_FakeRepo(
        title: title,
        description: description,
        note: note,
        annotations: annotations,
      )),
      myProfileProvider.overrideWith(_Reader.new),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ItineraryDetailScreen(itineraryId: 'itin-1'),
    ),
  ));
  await tester.pumpAndSettle();
  return AppLocalizations.of(
      tester.element(find.byType(ItineraryDetailScreen)))!;
}

/// A trip-wide note.
ItineraryAnnotation _tripNote(String id, String content) => ItineraryAnnotation(
      id: id,
      itineraryId: 'itin-1',
      type: AnnotationType.info,
      content: content,
      createdAt: DateTime.utc(2026, 12, 4),
      updatedAt: DateTime.utc(2026, 12, 4),
    );

/// Several lines' worth at 14 px in the 400 px window (one em per glyph).
const _longNote = 'Carry cash: the ferry kiosk takes no cards, and the machine '
    'by the harbour is often empty by noon.';
const _otherLongNote = 'The last boat back leaves at six, and it does not wait '
    'for anyone still on the beach.';

bool _isOpen(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).maxLines == null;

final _cover =
    find.byWidgetPredicate((w) => w.runtimeType.toString() == '_CoverHero');

/// A long markdown text: a heading, bold words, then many sentences.
String _markdown(String heading, int sentences) =>
    '# $heading\n\nThe **old town** is best on foot. '
    '${List.filled(sentences, 'Walk the ramparts at dawn before the heat.').join(' ')}';

void main() {
  group('the description', () {
    testWidgets(
        'Given a long one, Then three lines of its plain words show, with '
        '"view more" opening the formatted text', (tester) async {
      final description = _markdown('Why go', 200);
      final l10n = await _pumpTrip(tester, description: description);

      final folded = tester.widget<Text>(find.byWidgetPredicate((w) =>
          w is Text && (w.data ?? '').startsWith('Why go\nThe old town')));
      expect(folded.maxLines, 3);
      expect(folded.data, isNot(contains('**')));
      expect(find.byType(MarkdownBody), findsNothing);

      await tester.tap(find.text(l10n.viewMore).first);
      await tester.pumpAndSettle();
      expect(find.byType(MarkdownBody), findsOneWidget);
      expect(find.text(l10n.viewLess), findsOneWidget);
    });

    testWidgets('Given a short one, Then it shows formatted at once',
        (tester) async {
      final l10n =
          await _pumpTrip(tester, description: 'The **old town** on foot.');

      expect(find.byType(MarkdownBody), findsOneWidget);
      expect(find.text('The **old town** on foot.'), findsNothing);
      expect(find.text(l10n.viewMore), findsNothing);
    });
  });

  group('the best-time note', () {
    testWidgets(
        'Given a long one, Then two lines of its plain words show, with '
        '"view more" opening the formatted text', (tester) async {
      final note = _markdown('Spring', 80);
      final l10n = await _pumpTrip(tester, note: note);

      final folded = tester.widget<Text>(find.byWidgetPredicate((w) =>
          w is Text && (w.data ?? '').startsWith('Spring\nThe old town')));
      expect(folded.maxLines, 2);

      await tester.tap(find.text(l10n.viewMore));
      await tester.pumpAndSettle();
      expect(find.byType(MarkdownBody), findsOneWidget);
    });

    testWidgets('Given a short one, Then it shows formatted at once',
        (tester) async {
      final l10n = await _pumpTrip(tester, note: 'Go for the **blossom**.');

      expect(find.byType(MarkdownBody), findsOneWidget);
      expect(find.text('Go for the **blossom**.'), findsNothing);
      expect(find.text(l10n.viewMore), findsNothing);
    });
  });

  group('trip-wide notes', () {
    testWidgets(
        'Given a long note, Then one line ending in "…" shows; a tap opens it '
        'in place and a tap on it folds it', (tester) async {
      final l10n = await _pumpTrip(tester,
          annotations: [_tripNote('note-1', _longNote)]);

      expect(tester.widget<Text>(find.text(_longNote)).maxLines, 1);
      expect(find.text(l10n.viewMore), findsNothing);

      await tester.tap(find.text(_longNote));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _longNote), isTrue);

      await tester.tap(find.text(_longNote));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _longNote), isFalse);
    });

    testWidgets(
        'Given one note open, When another is tapped, Then only that one is '
        'open; a tap elsewhere on the page folds it', (tester) async {
      final l10n = await _pumpTrip(tester, annotations: [
        _tripNote('note-1', _longNote),
        _tripNote('note-2', _otherLongNote),
      ]);
      await tester.tap(find.text(_longNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_otherLongNote));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _otherLongNote), isTrue);
      expect(_isOpen(tester, _longNote), isFalse);

      await tester.tap(find.text(l10n.annotationsSection));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _otherLongNote), isFalse);
    });

    testWidgets('Given an open note, When the page is dragged, Then it stays open',
        (tester) async {
      await _pumpTrip(tester, annotations: [_tripNote('note-1', _longNote)]);
      await tester.tap(find.text(_longNote));
      await tester.pumpAndSettle();

      await tester.drag(
          find.byType(CustomScrollView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(_isOpen(tester, _longNote), isTrue);
    });
  });

  group('the title on the cover', () {
    testWidgets(
        'Given a title that fits, Then the cover is 240 tall with the title '
        'at its foot', (tester) async {
      await _pumpTrip(tester, title: 'Coast walk');

      final cover = tester.getRect(_cover);
      expect(cover.height, 240);
      final title = tester.getRect(
          find.descendant(of: _cover, matching: find.text('Coast walk')));
      expect(title.bottom, moreOrLessEquals(cover.bottom - 16));
    });

    testWidgets(
        'Given a title of many lines at twice the text size, Then the cover '
        'grows to hold it below its buttons, with nothing overflowing',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const long = 'A slow week on the Atlantic coast, from the old harbour '
          'to the lighthouse';
      await _pumpTrip(tester, title: long);
      expect(tester.takeException(), isNull);

      final cover = tester.getRect(_cover);
      final back = tester.getRect(find.byIcon(Icons.arrow_back_rounded));
      final title =
          tester.getRect(find.descendant(of: _cover, matching: find.text(long)));
      expect(title.height, greaterThan(6 * 44 * 1.1 - 1),
          reason: 'six lines or more of 44 px text');
      expect(title.top, greaterThan(back.bottom));
      expect(title.bottom, moreOrLessEquals(cover.bottom - 16));
      expect(cover.height, greaterThan(240));
    });
  });
}
