// test/widgets/expandable_text_test.dart — the one "view more".
//
// A folded text must always offer the rest of itself. The two copies this
// widget replaced measured the overflow without the inherited text style, the
// text scaler or bold text, so under large accessibility text a note rendered
// ellipsised with no link to the rest of it — the last group pins that.
//
// Folded to one line there is no room for a link: the line opens on a tap and
// folds on a tap on it or anywhere else on its page (2026-12-04, when a long
// trip-wide note could not be read at all) — the "one-line fold" group.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/expandable_text.dart';

const _viewMore = '... view more';
const _viewLess = 'view less';

const _long = 'Take the second car from the front: the exit stairs come up '
    'right at Pyramides, and the walk back along the platform at rush hour '
    'takes longer than the ride. Buy a carnet at the machine, not the desk.';

// 31 characters: two lines at 13 px in a 300 px box (the test font is one em
// per glyph, so about 23 to a line), four or more at twice the size.
const _fitsAtOneX = 'Board at the front of the train';

Widget _host(
  Widget child, {
  TextScaler textScaler = TextScaler.noScaling,
  TextStyle? inherited,
}) =>
    MaterialApp(
      theme: buildNtripiTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: Scaffold(
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: 300,
                child: inherited == null
                    ? child
                    : DefaultTextStyle.merge(style: inherited, child: child),
              ),
            ),
          ),
        ),
      ),
    );

/// The folded or unfolded body — the one Text carrying the whole string.
Text _body(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text));

void main() {
  testWidgets('Given a text that fits, Then there is no link', (tester) async {
    await tester.pumpWidget(_host(const ExpandableText('Short note')));
    await tester.pumpAndSettle();

    expect(find.text('Short note'), findsOneWidget);
    expect(find.text(_viewMore), findsNothing);
    expect(find.text(_viewLess), findsNothing);
  });

  testWidgets(
      'Given a text that does not fit, Then it folds to two lines with a link '
      'that unfolds it and folds it back', (tester) async {
    await tester.pumpWidget(_host(const ExpandableText(_long)));
    await tester.pumpAndSettle();

    expect(_body(tester, _long).maxLines, 2);
    expect(find.text(_viewMore), findsOneWidget);

    await tester.tap(find.text(_viewMore));
    await tester.pumpAndSettle();
    expect(_body(tester, _long).maxLines, isNull);
    expect(find.text(_viewLess), findsOneWidget);

    await tester.tap(find.text(_viewLess));
    await tester.pumpAndSettle();
    expect(_body(tester, _long).maxLines, 2);
    expect(find.text(_viewMore), findsOneWidget);
  });

  group('a one-line fold', () {
    Widget oneLine({
      ValueChanged<bool>? onChanged,
      Widget Function(BuildContext, String)? expandedBuilder,
    }) =>
        ExpandableText(
          _fitsAtOneX,
          maxLines: 1,
          expandOnTextTap: true,
          onExpandedChanged: onChanged,
          expandedBuilder: expandedBuilder,
        );

    // On the page, well clear of the 300 px box the text sits in.
    const elsewhere = Offset(600, 400);

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text(_fitsAtOneX));
      await tester.pumpAndSettle();
    }

    bool isOpen(WidgetTester tester) =>
        _body(tester, _fitsAtOneX).maxLines == null;

    testWidgets(
        'Given a text longer than its one line, Then the line ends in "…" '
        'with no link', (tester) async {
      await tester.pumpWidget(_host(oneLine()));
      await tester.pumpAndSettle();

      expect(_body(tester, _fitsAtOneX).maxLines, 1);
      expect(_body(tester, _fitsAtOneX).overflow, TextOverflow.ellipsis);
      expect(find.text(_viewMore), findsNothing);
      expect(find.text(_viewLess), findsNothing);
    });

    testWidgets(
        'Given it is folded, When the line is tapped, Then it opens in place '
        'with no link, and a tap on it folds it', (tester) async {
      await tester.pumpWidget(_host(oneLine()));
      await tester.pumpAndSettle();

      await open(tester);
      expect(isOpen(tester), isTrue);
      expect(find.text(_viewLess), findsNothing);

      await tester.tap(find.text(_fitsAtOneX));
      await tester.pumpAndSettle();
      expect(isOpen(tester), isFalse);
    });

    testWidgets(
        'Given it is open, When the reader taps anywhere else on its page, '
        'Then it folds', (tester) async {
      await tester.pumpWidget(_host(oneLine()));
      await tester.pumpAndSettle();
      await open(tester);

      await tester.tapAt(elsewhere);
      await tester.pumpAndSettle();
      expect(isOpen(tester), isFalse);
    });

    testWidgets(
        'Given it is open, When a drag starts elsewhere — a scroll — Then it '
        'stays open', (tester) async {
      await tester.pumpWidget(_host(oneLine()));
      await tester.pumpAndSettle();
      await open(tester);

      await tester.dragFrom(elsewhere, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(isOpen(tester), isTrue);
    });

    testWidgets(
        'Given it is open, When a tap lands on a dialog above its page or on '
        'the dialog\'s barrier, Then it stays open', (tester) async {
      await tester.pumpWidget(_host(oneLine()));
      await tester.pumpAndSettle();
      await open(tester);

      showDialog<void>(
        context: tester.element(find.byType(Scaffold)),
        builder: (_) => const AlertDialog(content: Text('Report this note')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report this note'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 590));
      await tester.pumpAndSettle();

      expect(find.text('Report this note'), findsNothing);
      expect(isOpen(tester), isTrue);
    });

    testWidgets(
        'Given it is open, When a long-press elsewhere opens a sheet before '
        'the finger lifts, Then it stays open', (tester) async {
      await tester.pumpWidget(_host(Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          oneLine(),
          Builder(
            builder: (context) => GestureDetector(
              onLongPress: () => showDialog<void>(
                context: context,
                builder: (_) => const AlertDialog(content: Text('Report')),
              ),
              child: const SizedBox(
                  width: 300, height: 60, child: Text('Another note')),
            ),
          ),
        ],
      )));
      await tester.pumpAndSettle();
      await open(tester);

      await tester.longPress(find.text('Another note'));
      await tester.pumpAndSettle();
      expect(find.text('Report'), findsOneWidget);
      expect(isOpen(tester), isTrue);
    });

    testWidgets(
        'Given it is open, When "See translation" (a KeepFoldsOpen) is tapped, '
        'Then it stays open', (tester) async {
      var translateTaps = 0;
      await tester.pumpWidget(_host(Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          oneLine(),
          KeepFoldsOpen(
            child: TextButton(
              onPressed: () => translateTaps++,
              child: const Text('See translation'),
            ),
          ),
        ],
      )));
      await tester.pumpAndSettle();
      await open(tester);

      await tester.tap(find.text('See translation'));
      await tester.pumpAndSettle();
      expect(translateTaps, 1);
      expect(isOpen(tester), isTrue);
    });

    testWidgets(
        'Given its open body has taps of its own (selectable markdown), Then '
        'a tap on the body keeps it open, and a tap elsewhere folds it',
        (tester) async {
      var bodyTaps = 0;
      await tester.pumpWidget(_host(oneLine(
        expandedBuilder: (context, text) => GestureDetector(
          onTap: () => bodyTaps++,
          child: Text('formatted: $text'),
        ),
      )));
      await tester.pumpAndSettle();
      await open(tester);

      await tester.tap(find.text('formatted: $_fitsAtOneX'));
      await tester.pumpAndSettle();
      expect(bodyTaps, 1);
      expect(find.text('formatted: $_fitsAtOneX'), findsOneWidget);

      await tester.tapAt(elsewhere);
      await tester.pumpAndSettle();
      expect(find.text('formatted: $_fitsAtOneX'), findsNothing);
      expect(_body(tester, _fitsAtOneX).maxLines, 1);
    });

    testWidgets(
        'Given a selectable open body, When the reader selects a word and '
        'taps Copy on the toolbar, Then it is copied and stays open',
        (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        if (call.method == 'Clipboard.hasStrings') {
          return <String, bool>{'value': false};
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));
      await tester.pumpWidget(_host(oneLine(
        expandedBuilder: (context, text) => SelectableText(text),
      )));
      await tester.pumpAndSettle();
      await open(tester);

      await tester.longPress(find.byType(SelectableText));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();

      expect(copied, hasLength(1));
      expect(find.byType(SelectableText), findsOneWidget);
    });

    testWidgets(
        'Given onExpandedChanged, Then it hears each open and fold, never '
        'the first build', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(_host(oneLine(onChanged: changes.add)));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);

      await open(tester);
      await tester.tapAt(elsewhere);
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
    });

    testWidgets(
        'Given a screen reader, Then the line says whether it is open and '
        'can be tapped; a line that fits says neither', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          oneLine(),
          const ExpandableText('Short', maxLines: 1, expandOnTextTap: true),
        ],
      )));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.text(_fitsAtOneX)),
        isSemantics(
            hasExpandedState: true, isExpanded: false, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Short')),
        isSemantics(hasExpandedState: false, hasTapAction: false),
      );

      await open(tester);
      expect(
        tester.getSemantics(find.text(_fitsAtOneX)),
        isSemantics(
            hasExpandedState: true, isExpanded: true, hasTapAction: true),
      );
      semantics.dispose();
    });
  });

  // "view less" at the end of a long description left the reader deep in the
  // stops; a fold now scrolls back up to the text's top — never down.
  group('folding brings the text back into view', () {
    Widget scrolling(ScrollController controller, {double statusBar = 0}) =>
        MaterialApp(
          theme: buildNtripiTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: EdgeInsets.only(top: statusBar)),
              // Drawn under the status bar, like the trip page.
              child: Scaffold(
                body: CustomScrollView(
                  controller: controller,
                  slivers: const [
                    SliverToBoxAdapter(child: SizedBox(height: 400)),
                    SliverToBoxAdapter(
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: SizedBox(
                          width: 300,
                          child: ExpandableText(_long),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 2000)),
                  ],
                ),
              ),
            ),
          ),
        );

    Future<void> openThenScrollTo(
        WidgetTester tester, ScrollController controller, double offset) async {
      await tester.tap(find.text(_viewMore));
      await tester.pumpAndSettle();
      controller.jumpTo(offset);
      await tester.pumpAndSettle();
    }

    double textTop(WidgetTester tester) =>
        tester.getTopLeft(find.byType(ExpandableText)).dy;

    testWidgets(
        'Given its top has scrolled off, When "view less" folds it, Then the '
        'page scrolls back up to its top', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(scrolling(controller));
      await tester.pumpAndSettle();
      await openThenScrollTo(tester, controller, 450);
      expect(textTop(tester), lessThan(0));

      await tester.tap(find.text(_viewLess));
      await tester.pumpAndSettle();
      expect(textTop(tester), moreOrLessEquals(0));
      expect(find.text(_viewMore), findsOneWidget);
    });

    testWidgets(
        'Given a page drawn under the status bar, Then the fold brings the '
        'top below the status bar', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(scrolling(controller, statusBar: 40));
      await tester.pumpAndSettle();
      await openThenScrollTo(tester, controller, 450);

      await tester.tap(find.text(_viewLess));
      await tester.pumpAndSettle();
      expect(textTop(tester), moreOrLessEquals(40));
    });

    testWidgets('Given its top is in view, When it folds, Then nothing scrolls',
        (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(scrolling(controller));
      await tester.pumpAndSettle();
      await openThenScrollTo(tester, controller, 300);

      await tester.tap(find.text(_viewLess));
      await tester.pumpAndSettle();
      expect(controller.offset, 300);
    });
  });

  group('tapping the folded text', () {
    testWidgets('unfolds it when expandOnTextTap is set', (tester) async {
      await tester.pumpWidget(
          _host(const ExpandableText(_long, expandOnTextTap: true)));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();
      expect(find.text(_viewLess), findsOneWidget);
    });

    testWidgets('leaves it to the parent otherwise — a stop card opens its stop',
        (tester) async {
      var parentTaps = 0;
      await tester.pumpWidget(_host(InkWell(
        onTap: () => parentTaps++,
        child: const ExpandableText(_long),
      )));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_long));
      await tester.pumpAndSettle();
      expect(parentTaps, 1);
      expect(find.text(_viewMore), findsOneWidget);
    });
  });

  testWidgets('Given an expandedBuilder, Then it renders only the unfolded text',
      (tester) async {
    await tester.pumpWidget(_host(ExpandableText(
      _long,
      expandedBuilder: (context, text) => Text('unfolded: ${text.length}'),
    )));
    await tester.pumpAndSettle();
    expect(find.text('unfolded: ${_long.length}'), findsNothing);

    await tester.tap(find.text(_viewMore));
    await tester.pumpAndSettle();
    expect(find.text('unfolded: ${_long.length}'), findsOneWidget);
    expect(find.text(_long), findsNothing);
  });

  group('a markdown text (foldedText + expandedBuilder)', () {
    Widget formatted(BuildContext context, String text) =>
        Text('formatted: $text');

    testWidgets(
        'Given a text that fits, Then it shows formatted at once, with no '
        'link — its markup is never shown as typed', (tester) async {
      await tester.pumpWidget(_host(ExpandableText(
        '**Short** note',
        foldedText: 'Short note',
        expandedBuilder: formatted,
      )));
      await tester.pumpAndSettle();

      expect(find.text('formatted: **Short** note'), findsOneWidget);
      expect(find.text('**Short** note'), findsNothing);
      expect(find.text(_viewMore), findsNothing);
    });

    testWidgets(
        'Given a text that overflows, Then the fold shows the plain words and '
        'the link opens the formatted text', (tester) async {
      await tester.pumpWidget(_host(ExpandableText(
        '# $_long',
        foldedText: _long,
        expandedBuilder: formatted,
      )));
      await tester.pumpAndSettle();

      expect(_body(tester, _long).maxLines, 2);
      expect(find.text('# $_long'), findsNothing);

      await tester.tap(find.text(_viewMore));
      await tester.pumpAndSettle();
      expect(find.text('formatted: # $_long'), findsOneWidget);
    });

    testWidgets(
        'Given the plain words fit though the source would not, Then the fold '
        'measures the plain words — markup is not length', (tester) async {
      // 31 visible characters fit two lines; the link's address would not.
      const source = '[$_fitsAtOneX](https://example.com/a/very/long/path/'
          'that/would/wrap/onto/more/lines)';
      await tester.pumpWidget(_host(ExpandableText(
        source,
        foldedText: _fitsAtOneX,
        expandedBuilder: formatted,
      )));
      await tester.pumpAndSettle();

      expect(find.text(_viewMore), findsNothing);
      expect(find.text('formatted: $source'), findsOneWidget);
    });

    testWidgets(
        'Given a short formatted text inside something with a tap of its own, '
        'Then the tap still reaches it', (tester) async {
      var parentTaps = 0;
      await tester.pumpWidget(_host(InkWell(
        onTap: () => parentTaps++,
        child: ExpandableText(
          'Short',
          foldedText: 'Short',
          // A builder that would take every tap — as selectable markdown does.
          expandedBuilder: (context, text) =>
              GestureDetector(onTap: () {}, child: Text('formatted: $text')),
        ),
      )));
      await tester.pumpAndSettle();

      // The text itself is not hit: that is the point.
      await tester.tap(find.text('formatted: Short'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(parentTaps, 1);
    });
  });

  testWidgets('Given the link, Then a screen reader hears a button',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(const ExpandableText(_long)));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text(_viewMore)),
      matchesSemantics(
        label: _viewMore,
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  // Regression: measured with less than Text renders with, the check said
  // "fits" while the Text ellipsised — and the rest of the note was unreachable.
  group('the overflow is measured as the text is rendered', () {
    testWidgets('Given it fits at 1x, Then it shows whole with no link',
        (tester) async {
      await tester.pumpWidget(_host(const ExpandableText(_fitsAtOneX)));
      await tester.pumpAndSettle();

      expect(find.text(_viewMore), findsNothing);
    });

    testWidgets(
        'Given large accessibility text, When the same text no longer fits, '
        'Then the link is offered', (tester) async {
      await tester.pumpWidget(_host(
        const ExpandableText(_fitsAtOneX),
        textScaler: const TextScaler.linear(2),
      ));
      await tester.pumpAndSettle();

      expect(find.text(_viewMore), findsOneWidget);
    });

    testWidgets(
        'Given an inherited style that widens the text, When it no longer '
        'fits, Then the link is offered', (tester) async {
      await tester.pumpWidget(_host(
        const ExpandableText(_fitsAtOneX),
        inherited: const TextStyle(letterSpacing: 12),
      ));
      await tester.pumpAndSettle();

      expect(find.text(_viewMore), findsOneWidget);
    });
  });
}
