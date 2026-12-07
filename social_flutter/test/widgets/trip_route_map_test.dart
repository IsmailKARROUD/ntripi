// The trip page's Map view is Google's route: there only while the server can
// draw Google maps, honest about the stops it cannot place, and a tap on it
// opens the trip in Google Maps — the route, as the arrow above the stops does,
// or the one place a map of one place shows.
//
// The route itself (one point per track, the alternative on screen) is pinned
// in google_places_domain_test.dart. The map is drawn on a fake WebView
// platform (test/support/fake_webview_platform.dart): no real one registers
// under test. Until 2026-12-07 the tap never reached its handler.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/features/itineraries/data/itinerary_repository.dart';
import 'package:ntripi/features/itineraries/data/maps_launcher_service.dart';
import 'package:ntripi/features/itineraries/data/places_repository.dart';
import 'package:ntripi/features/itineraries/domain/itinerary.dart';
import 'package:ntripi/features/itineraries/domain/map_point.dart';
import 'package:ntripi/features/itineraries/presentation/itinerary_detail_screen.dart';
import 'package:ntripi/features/itineraries/providers/itinerary_providers.dart';
import 'package:ntripi/features/itineraries/providers/places_providers.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';

import '../support/fake_webview_platform.dart';
import '../support/trip_json.dart';
import '../support/url_launches.dart';

class _Repo extends ItineraryRepository {
  _Repo(this.trip) : super(Dio());

  final Itinerary trip;

  @override
  Future<Itinerary> getItinerary(String id, {bool forceRefresh = false}) async =>
      trip;
}

class _Viewer extends MyProfileNotifier {
  @override
  Future<User> build() async => User(
        id: 'user-2',
        username: 'me',
        isPrivate: false,
        followersCount: 0,
        followingCount: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      );
}

/// Two stops nothing places: a short link, and a place Google lost.
Itinerary _unplaceable() {
  final json = tripJson(canEdit: false, tracks: [
    trackJson('t1', [stopJson('s1', trackId: 't1', placeName: 'Gem')], rank: 'a'),
    trackJson('t2', [stopJson('s2', trackId: 't2', placeName: 'Lost')], rank: 'b'),
  ]);
  final tracks = json['tracks'] as List<dynamic>;
  ((tracks[0] as Map)['stops'] as List)[0]['map_url'] =
      'https://maps.app.goo.gl/abc';
  ((tracks[1] as Map)['stops'] as List)[0]
    ..['google_place_id'] = 'ChIJLU7jZClu5kcR4PcOOO6p3I0'
    ..['google_place_missing'] = true;
  return Itinerary.fromJson(json);
}

/// Harbour, then Museum or Market, then Beach — every stop on the map.
Itinerary _placed() => Itinerary.fromJson(tripJson(
      canEdit: false,
      tracks: [
        trackJson('t1', [
          stopJson('s1', trackId: 't1', placeName: 'Harbour', lat: 10, lng: 20),
        ], rank: 'a'),
        trackJson('t2', [
          stopJson('s2', trackId: 't2', placeName: 'Museum', lat: 11, lng: 21),
          stopJson('s3', trackId: 't2', placeName: 'Market', lat: 12, lng: 22),
        ], rank: 'b'),
        trackJson('t3', [
          stopJson('s4', trackId: 't3', placeName: 'Beach', lat: 13, lng: 23),
        ], rank: 'c'),
      ],
    ));

const _towerId = 'ChIJLU7jZClu5kcR4PcOOO6p3I0';

/// One stop, a Google place: a map of one place, and no route arrow.
Itinerary _onePlace() {
  final json = tripJson(canEdit: false, tracks: [
    trackJson('t1', [stopJson('s1', trackId: 't1', placeName: 'Tower')],
        rank: 'a'),
  ]);
  ((json['tracks'] as List)[0]['stops'] as List)[0]
    ..['place_source'] = 'google'
    ..['google_place_id'] = _towerId
    ..['google_place_query'] = 'eiffel tower';
  return Itinerary.fromJson(json);
}

/// Records the routes a tap asks Google Maps for, and opens nothing.
class _RecordingLauncher extends MapsLauncherService {
  final opened = <(List<MapPoint>, RouteStart)>[];

  @override
  Future<bool> openRoute(
    List<MapPoint> orderedPoints, {
    required RouteStart start,
  }) async {
    opened.add((orderedPoints, start));
    return false;
  }
}

Future<AppLocalizations> _pump(
  WidgetTester tester, {
  required bool maps,
  Itinerary? trip,
  MapsLauncherService? launcher,
}) async {
  tester.view.physicalSize = const Size(1080, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      itineraryRepositoryProvider
          .overrideWithValue(_Repo(trip ?? _unplaceable())),
      if (launcher != null)
        mapsLauncherServiceProvider.overrideWithValue(launcher),
      myProfileProvider.overrideWith(_Viewer.new),
      placesConfigProvider.overrideWith((ref) async =>
          PlacesConfig(googleSearch: false, googleMaps: maps)),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ItineraryDetailScreen(itineraryId: kTripId),
    ),
  ));
  await tester.pumpAndSettle();
  return AppLocalizations.of(
      tester.element(find.byType(ItineraryDetailScreen)))!;
}

Future<void> _showMap(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.map_rounded));
  await tester.pumpAndSettle();
}

void main() {
  late FakeWebViewPlatform webViews;
  setUpAll(() => webViews = useFakeWebViewPlatform());
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(
        {'ntripi_longpress_hint_seen': 'true'});
    webViews.loaded.clear();
    webViews.pointers.clear();
  });

  testWidgets('without Google maps there is no Map view to switch to',
      (tester) async {
    await _pump(tester, maps: false);

    expect(find.byIcon(Icons.map_rounded), findsNothing);
    expect(find.byIcon(Icons.list_rounded), findsNothing);
  });

  testWidgets('stops nothing places stay off the map, and the map says so',
      (tester) async {
    final l10n = await _pump(tester, maps: true);

    await tester.tap(find.byIcon(Icons.map_rounded));
    await tester.pumpAndSettle();

    expect(
        find.descendant(
            of: find.byKey(ItineraryDetailScreen.tripMapEmptyKey),
            matching: find.text(l10n.tripMapEmpty)),
        findsOneWidget);
    expect(find.text(l10n.tripMapStopsNotShown(2)), findsOneWidget);
    // Two unplaced stops are no route: nothing to open.
    expect(find.byTooltip(l10n.openRouteInMaps), findsNothing);
  });
  testWidgets('a tap on the map asks where the route starts, as the arrow does',
      (tester) async {
    final launcher = _RecordingLauncher();
    final l10n =
        await _pump(tester, maps: true, trip: _placed(), launcher: launcher);
    await _showMap(tester);
    expect(webViews.loaded, hasLength(1));

    await tester.tap(find.byKey(ItineraryDetailScreen.tripMapKey));
    await tester.pumpAndSettle();

    expect(find.text(l10n.routeFromMyLocation), findsOneWidget);
    expect(find.text(l10n.routeFromFirstStop), findsOneWidget);
    await tester.tap(find.text(l10n.routeFromFirstStop));
    await tester.pumpAndSettle();

    // The arrow's own route: one stop per track, the alternative on screen.
    final (points, start) = launcher.opened.single;
    expect(points,
        const [CoordPoint(10, 20), CoordPoint(11, 21), CoordPoint(13, 23)]);
    expect(start, RouteStart.firstStop);
    // The tap was the page's: Google's map underneath got none of it.
    expect(webViews.pointers, isEmpty);
  });

  testWidgets('a map of one place opens that place in Google Maps',
      (tester) async {
    final launches = recordUrlLaunches();
    final l10n = await _pump(tester, maps: true, trip: _onePlace());
    await _showMap(tester);
    // One place is no route: there is no arrow to do it instead.
    expect(find.byTooltip(l10n.openRouteInMaps), findsNothing);

    await tester.tap(find.byKey(ItineraryDetailScreen.tripMapKey));
    await tester.pumpAndSettle();

    // Straight to Google Maps, by the place's ID: no question to answer.
    expect(find.text(l10n.routeFromFirstStop), findsNothing);
    expect(launches.single.url,
        MapsLauncherService().googlePlaceUri(_towerId, 'eiffel tower'));
  });

  testWidgets('a screen reader hears one button that opens the route',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final launcher = _RecordingLauncher();
    final l10n =
        await _pump(tester, maps: true, trip: _placed(), launcher: launcher);
    await _showMap(tester);

    expect(
      tester.getSemantics(find.byKey(ItineraryDetailScreen.tripMapKey)),
      isSemantics(
          label: l10n.openRouteInMaps, isButton: true, hasTapAction: true),
    );

    tester.semantics.tap(find.semantics.byLabel(l10n.openRouteInMaps));
    await tester.pumpAndSettle();

    expect(find.text(l10n.routeFromFirstStop), findsOneWidget);
    semantics.dispose();
  });
}
