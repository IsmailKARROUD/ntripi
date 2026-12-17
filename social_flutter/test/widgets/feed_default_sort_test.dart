// The feed opens on Top (2026-12-14): the best-rated trips first, Recent one
// tap away. It used to open on Recent. An empty Top says so and stays on Top —
// no quiet fallback to Recent (the owner's choice) — and the next account on
// the device opens on Top again, whatever the last one picked.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/features/auth/providers/auth_provider.dart';
import 'package:ntripi/features/feed/data/feed_repository.dart';
import 'package:ntripi/features/feed/presentation/feed_screen.dart';
import 'package:ntripi/features/feed/providers/feed_providers.dart';
import 'package:ntripi/l10n/app_localizations.dart';

import '../support/recording_dio.dart';
import '../support/trip_json.dart';

final _feed = RegExp(r'^/itineraries/feed\?');

Future<void> _pump(WidgetTester tester, RecordingDio api) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [
      isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      feedRepositoryProvider.overrideWithValue(FeedRepository(api.dio)),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const FeedScreen(),
    ),
  ));
  await tester.pumpAndSettle();
}

/// The feed's requests, in the order they were sent.
List<String> _feedGets(RecordingDio api) => [
      for (final line in api.lines)
        if (line.startsWith('GET /itineraries/feed?')) line,
    ];

FeedSort _selected(WidgetTester tester) => tester
    .widget<SegmentedButton<FeedSort>>(find.byType(SegmentedButton<FeedSort>))
    .selected
    .single;

void main() {
  testWidgets('When the feed opens, Then it asks for Top, with Top selected',
      (tester) async {
    final api = RecordingDio();
    api.adapter.onGet(_feed,
        (server) => server.reply(200, [sharedRowJson(summaryJson(title: 'Lisbon'))]));

    await _pump(tester, api);

    expect(_feedGets(api), hasLength(1));
    expect(_feedGets(api).single, contains('sort=top'));
    expect(_selected(tester), FeedSort.top);
    expect(find.text('Lisbon'), findsWidgets);
  });

  testWidgets('When Recent is tapped, Then the feed asks for Recent',
      (tester) async {
    final api = RecordingDio();
    api.adapter.onGet(_feed,
        (server) => server.reply(200, [sharedRowJson(summaryJson(title: 'Lisbon'))]));
    await _pump(tester, api);

    await tester.tap(find.text('Recent'));
    await tester.pumpAndSettle();

    expect(_feedGets(api), hasLength(2));
    expect(_feedGets(api).last, contains('sort=recent'));
    expect(_selected(tester), FeedSort.recent);
  });

  testWidgets(
      'Given no trip rated enough for Top, Then the feed says so and stays on '
      'Top', (tester) async {
    final api = RecordingDio();
    api.adapter.onGet(_feed, (server) => server.reply(200, <Object>[]));

    await _pump(tester, api);

    expect(find.text('Not enough rated trips yet — check Recent.'),
        findsOneWidget);
    expect(_selected(tester), FeedSort.top);
    expect(_feedGets(api).where((line) => line.contains('sort=recent')),
        isEmpty);
  });

  test(
      'Given Recent was picked, When another account signs in, Then the feed '
      'opens on Top again', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(feedSortProvider.notifier).set(FeedSort.recent);
    expect(container.read(feedSortProvider), FeedSort.recent);

    container.read(authNotifierProvider.notifier).setAuthenticated('user-2');

    expect(container.read(feedSortProvider), FeedSort.top);
  });
}
