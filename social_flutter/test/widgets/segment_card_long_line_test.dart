// test/widgets/segment_card_long_line_test.dart — a transit leg, read on the
// trip page.
//
// A leg's line ("Bus 42 towards …") sat on one row beside its mode, with
// nothing to wrap it, and a long one ran off the card. Since 2026-12-04 the
// mode and its line wrap together, and the leg's duration and cost keep their
// place at the row's end.
//
// The test font draws every glyph 1 em wide, about twice DM Sans: a line at
// the server's 30-character cap here is one at large text on a phone.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/itineraries/domain/transit_segment.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/segment_card.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/utils/duration_format.dart';

import '../support/trip_json.dart';

// At the server's cap (`line`, max_length 30).
const _line = '42 towards the harbour gardens';

/// One bus leg on [_line], ten minutes, free — as the trip's detail nests it.
TransitSegment _segment() {
  final json = segmentJson('seg-1', 'stop-1', 'stop-2');
  final leg = (json['legs'] as List).single as Map<String, dynamic>;
  leg['mode'] = 'bus';
  leg['line'] = _line;
  return TransitSegment.fromJson(json);
}

void main() {
  testWidgets(
      'Given a line at the cap on a 360 px phone, Then it wraps beside its '
      'mode, nothing overflows, and the duration and cost stay whole on the '
      'card',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(true))],
      child: MaterialApp(
        theme: buildNtripiTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(children: [
            SegmentCard(
              segment: _segment(),
              currency: 'EUR',
              itineraryId: kTripId,
              translate: false,
            ),
          ]),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final l10n = AppLocalizations.of(tester.element(find.byType(SegmentCard)))!;
    final line = find.textContaining(_line, findRichText: true);
    expect(line, findsOneWidget);
    // The test font's 12 px line is 12 px tall: two lines or more.
    expect(tester.getSize(line).height, greaterThan(12 * 1.5));

    final card = tester.getRect(find.byType(SegmentCard));
    final duration = tester.getRect(find.text(formatDuration(10, l10n)));
    final cost = tester.getRect(find.text(l10n.freeLegLabel));
    expect(duration.left, greaterThan(tester.getRect(line).right));
    expect(cost.right, lessThanOrEqualTo(card.right));
  });
}
