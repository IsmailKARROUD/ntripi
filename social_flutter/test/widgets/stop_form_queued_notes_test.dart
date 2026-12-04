// A new stop with notes queued on it saves in one request per write, and none
// after.
//
// The stop form queues notes written before the stop exists, then attaches them
// to the stop its Save created — the id the answer names. Every one of those
// writes answers with the whole trip, which is adopted, so nothing downloads
// the trip again: the stop and two notes are three requests and no GET.
//
// A queued note reads like a trip-wide one: a long one opens in place on a tap,
// and the open state belongs to its note, never to the one after it.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:latlong2/latlong.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/services/geocoding_service.dart';
import 'package:ntripi/core/services/location_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/itineraries/data/itinerary_repository.dart';
import 'package:ntripi/features/itineraries/presentation/annotation_screen.dart';
import 'package:ntripi/features/itineraries/presentation/stop_form_screen.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/annotation_chip.dart';
import 'package:ntripi/features/itineraries/providers/edit_lock_provider.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';

import '../support/held_claim.dart';
import '../support/recording_dio.dart';
import '../support/trip_json.dart';

/// The trip before the save (no stop) or after it, as the GET shows it.
Map<String, dynamic> _trip({bool withStop = false}) => tripJson(
      updatedAt: withStop ? '2026-10-21T10:00:05.000000Z' : kLoadedAt,
      tracks: [
        if (withStop)
          trackJson('t1', [
            stopJson('stop-new',
                placeName: 'Cove',
                isFree: false,
                createdAt: '2026-10-21T10:00:05.000000Z'),
          ]),
      ],
    );

class _FakeMyProfile extends MyProfileNotifier {
  @override
  Future<User> build() async => User(
        id: 'user-1',
        username: 'me',
        isPrivate: false,
        followersCount: 0,
        followingCount: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      );
}

/// No device fix, no permission prompt, no preview map.
class _NoLocation extends LocationService {
  @override
  Future<LocationOutcome> getCurrentLatLng() async => const LocationUnavailable();
}

/// Typing a place name searches Nominatim; nothing here may reach it.
class _NoGeocoding extends GeocodingService {
  @override
  Future<List<PlaceSuggestion>> search(
    String query, {
    String? languageCode,
    LatLng? near,
    LatLng? boxSw,
    LatLng? boxNe,
    bool bounded = false,
  }) async =>
      const [];
}

/// The new-stop form over [api], its optional fields shown.
Future<AppLocalizations> _openNewStopForm(
    WidgetTester tester, RecordingDio api) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SizedBox())),
    GoRoute(
      path: '/itineraries/:id/stops/new',
      builder: (_, state) =>
          StopFormScreen(itineraryId: state.pathParameters['id']!),
    ),
  ]);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        itineraryRepositoryProvider
            .overrideWithValue(ItineraryRepository(api.dio)),
        editLockProvider.overrideWith2(HeldClaim.new),
        myProfileProvider.overrideWith(_FakeMyProfile.new),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        locationServiceProvider.overrideWithValue(_NoLocation()),
        geocodingServiceProvider.overrideWithValue(_NoGeocoding()),
      ],
      child: MaterialApp.router(
        theme: buildNtripiTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  router.push('/itineraries/$kTripId/stops/new');
  await tester.pumpAndSettle();

  final l10n =
      AppLocalizations.of(tester.element(find.byType(StopFormScreen)))!;
  await tester.enterText(find.byType(TextFormField).first, 'Cove');
  await tester.pumpAndSettle();

  // Notes sit among the optional fields, which a new stop starts without.
  final showOptional = find.text(l10n.showOptionalFields);
  await tester.ensureVisible(showOptional);
  await tester.tap(showOptional);
  await tester.pumpAndSettle();
  return l10n;
}

/// Writes [note] through the note screen; the stop it belongs to does not
/// exist yet, so it is queued.
Future<void> _queueNote(
    WidgetTester tester, AppLocalizations l10n, String note) async {
  final addNote = find.descendant(
    of: find.byType(StopFormScreen),
    matching: find.text(l10n.addButton),
  );
  await tester.ensureVisible(addNote);
  await tester.tap(addNote);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(
        of: find.byType(AnnotationScreen), matching: find.byType(TextField)),
    note,
  );
  await tester.pump();
  await tester.tap(find.descendant(
      of: find.byType(AnnotationScreen), matching: find.text(l10n.addButton)));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('a new stop and its two queued notes are three requests, no GET',
      (tester) async {
    final api = RecordingDio();
    final sent = api.sent;
    api.adapter
      ..onGet(itineraryEndpoint(kTripId), (server) => server.reply(200, _trip()))
      ..onPost(
        itineraryStopsEndpoint(kTripId),
        (server) => server.reply(
            201, tripAnswer(_trip(withStop: true), createdId: 'stop-new')),
        data: Matchers.any,
        queryParameters: {'return': 'itinerary'},
      )
      ..onPost(
        stopAnnotationsEndpoint(kTripId, 'stop-new'),
        (server) => server.reply(
            201, tripAnswer(_trip(withStop: true), createdId: 'note-new')),
        data: Matchers.any,
        queryParameters: {'return': 'itinerary'},
      );

    final l10n = await _openNewStopForm(tester, api);

    // Two notes, queued: the stop they belong to does not exist yet.
    for (final note in ['Go early', 'Closed on Mondays']) {
      await _queueNote(tester, l10n, note);
    }
    expect(find.text('Go early'), findsOneWidget);
    expect(find.text('Closed on Mondays'), findsOneWidget);

    sent.clear(); // the form's own first load is not the save
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(sent.map((o) => '${o.method} ${o.path}'), [
      'POST ${itineraryStopsEndpoint(kTripId)}',
      'POST ${stopAnnotationsEndpoint(kTripId, 'stop-new')}',
      'POST ${stopAnnotationsEndpoint(kTripId, 'stop-new')}',
    ]);
    // The form closed onto the page beneath it.
    expect(find.byType(StopFormScreen), findsNothing);
  });

  testWidgets(
      'removing an open queued note without a touch on the page leaves the '
      'next one folded — the open state stays with its note', (tester) async {
    final api = RecordingDio();
    api.adapter
        .onGet(itineraryEndpoint(kTripId), (server) => server.reply(200, _trip()));
    final l10n = await _openNewStopForm(tester, api);
    const first = 'Go early: the queue at the gate is an hour long by nine.';
    const second = 'Closed on Mondays, and on public holidays in the winter.';
    for (final note in [first, second]) {
      await _queueNote(tester, l10n, note);
    }
    int? maxLines(String note) => tester.widget<Text>(find.text(note)).maxLines;

    await tester.ensureVisible(find.text(first));
    await tester.tap(find.text(first));
    await tester.pumpAndSettle();
    expect(maxLines(first), isNull);
    expect(maxLines(second), 1);

    // A screen reader's double-tap reaches the × with no touch on the page,
    // so nothing folds the open note before it goes.
    final remove = find.descendant(
      of: find.ancestor(
          of: find.text(first), matching: find.byType(AnnotationChip)),
      matching: find.byIcon(Icons.close),
    );
    tester
        .widget<GestureDetector>(find
            .ancestor(of: remove, matching: find.byType(GestureDetector))
            .first)
        .onTap!();
    await tester.pumpAndSettle();

    expect(find.text(first), findsNothing);
    expect(maxLines(second), 1);
  });
}
