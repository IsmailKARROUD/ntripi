// test/widgets/follow_requests_screen_test.dart
//
// Two defects of the same shape, both about a user trying to ask again:
//
//   The RefreshIndicator used to live inside the data branch, *after* the
//   isEmpty early return — so "no requests" and a failed load, the two states
//   where the user most wants to re-check, were the two with no way to.
//
//   followRequestsProvider is keep-alive, so the second visit rendered whatever
//   the first one fetched. A request that arrived in between stayed invisible.
//
// And a long name wraps: a request row opens no profile where the rest of a
// name cut to "…" could be read (until 2026-12-04 it was cut).

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/features/follows/data/follow_repository.dart';
import 'package:ntripi/features/follows/presentation/follow_requests_screen.dart';
import 'package:ntripi/features/follows/providers/follow_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/follow.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────

class _FakeFollowRepo extends FollowRepository {
  _FakeFollowRepo({this.rows = const []}) : super(Dio());

  /// Swapped mid-test to stand in for a request arriving server-side.
  List<FollowRequestItem> rows;
  bool fail = false;
  int calls = 0;

  /// Held open by a test that needs to observe the in-flight state.
  Completer<void>? gate;

  @override
  Future<List<FollowRequestItem>> getFollowRequests({
    bool forceRefresh = false,
  }) async {
    calls++;
    if (gate != null) await gate!.future;
    if (fail) throw DioException(requestOptions: RequestOptions());
    return rows;
  }
}

// ── Fixtures ──────────────────────────────────────────────────────────────

FollowRequestItem _request(String username) => FollowRequestItem(
      followId: 'follow-$username',
      followerId: 'user-$username',
      username: username,
      displayName: 'Display $username',
      avatarUrl: null,
      requestedAt: DateTime.utc(2026, 8, 3),
    );

ProviderContainer _container(_FakeFollowRepo repo) => ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        followRepositoryProvider.overrideWithValue(repo),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
    );

/// The container is passed in rather than created per-pump, because the bug
/// under test only exists while provider state OUTLIVES the screen — a fresh
/// ProviderScope would rebuild followRequestsProvider and fetch cleanly, hiding
/// exactly the staleness these tests exist to catch.
Widget _screen(ProviderContainer container, {bool showScreen = true}) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: showScreen ? const FollowRequestsScreen() : const SizedBox.shrink(),
      ),
    );

/// Leave the screen and come back, with the provider container left standing.
Future<void> _reopen(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(_screen(container, showScreen: false));
  await tester.pump();
  await tester.pumpWidget(_screen(container));
  await tester.pumpAndSettle();
}

/// Drag far enough to trip the RefreshIndicator, then let it settle.
Future<void> _pullToRefresh(WidgetTester tester) async {
  await tester.fling(
    find.byType(RefreshIndicator),
    const Offset(0, 320),
    1000,
  );
  await tester.pumpAndSettle();
}

// ── Tests ─────────────────────────────────────────────────────────────────

void main() {
  testWidgets(
      'Given there are no pending requests, '
      'When the empty state is pulled down, '
      'Then it refreshes', (tester) async {
    final repo = _FakeFollowRepo();
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.noRequests), findsOneWidget);

    final before = repo.calls;
    await _pullToRefresh(tester);

    // Nothing to scroll here, which is why the physics have to be forced —
    // without that the drag never reaches the indicator at all.
    expect(repo.calls, greaterThan(before));
  });

  testWidgets(
      'Given the list failed to load, '
      'When the error state is pulled down, '
      'Then it refreshes', (tester) async {
    final repo = _FakeFollowRepo()..fail = true;
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    final before = repo.calls;
    repo.fail = false;
    repo.rows = [_request('ada')];
    await _pullToRefresh(tester);

    expect(repo.calls, greaterThan(before));
    expect(find.textContaining('Display ada'), findsOneWidget);
  });

  testWidgets(
      'Given a request arrived since the list was last loaded, '
      'When the screen is reopened, '
      'Then it is refetched rather than served from the keep-alive provider',
      (tester) async {
    final repo = _FakeFollowRepo(rows: [_request('ada')]);
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    repo.rows = [_request('ada'), _request('grace')];
    await _reopen(tester, container);

    expect(find.textContaining('Display grace'), findsOneWidget);
  });

  testWidgets(
      'Given the screen is reopened over a cached list, '
      'When the refetch is in flight, '
      'Then a progress line shows and the cached rows stay visible',
      (tester) async {
    final repo = _FakeFollowRepo(rows: [_request('ada')]);
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    // Idle: the divider is a plain hairline, nothing spinning.
    expect(find.byType(LinearProgressIndicator), findsNothing);

    final gate = Completer<void>();
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
    });
    repo.gate = gate;

    await tester.pumpWidget(_screen(container, showScreen: false));
    await tester.pump();
    await tester.pumpWidget(_screen(container));
    // Fixed pumps, not pumpAndSettle: the request is parked and the indicator
    // animates forever, so settling would time out.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    // The whole point of the silent reload — the list stays readable meanwhile.
    expect(find.textContaining('Display ada'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets(
      'Given a loaded list, '
      'When the on-open refetch fails, '
      'Then the rows stay put and no error page replaces them', (tester) async {
    final repo = _FakeFollowRepo(rows: [_request('ada')]);
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    repo.fail = true;
    await _reopen(tester, container);

    // Nobody asked for that read, so its failure is not news worth showing.
    expect(find.textContaining('Display ada'), findsOneWidget);
  });

  testWidgets(
      'Given a loaded list, '
      'When a pull fails, '
      'Then the rows stay and the reason shows in a SnackBar', (tester) async {
    final repo = _FakeFollowRepo(rows: [_request('ada')]);
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    repo.fail = true;
    await _pullToRefresh(tester);

    // The user asked for this read: its failure is theirs to hear about.
    expect(find.textContaining('Display ada'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('An error occurred. Please try again.'), findsOneWidget);
  });

  testWidgets(
      'Given the list failed to load, '
      'When Retry is tapped, '
      'Then the requests load in its place', (tester) async {
    final repo = _FakeFollowRepo()..fail = true;
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    repo.fail = false;
    repo.rows = [_request('ada')];
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Display ada'), findsOneWidget);
    // The error view said it; a recovered Retry has nothing to report.
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets(
      'Given a requester whose name is longer than its line, '
      'Then all of it shows, wrapped', (tester) async {
    const long = 'Ada, who walked the whole Atlantic coast from the old '
        'harbour to the lighthouse and back';
    final repo = _FakeFollowRepo(rows: [
      FollowRequestItem(
        followId: 'follow-ada',
        followerId: 'user-ada',
        username: 'ada',
        displayName: long,
        avatarUrl: null,
        requestedAt: DateTime.utc(2026, 8, 3),
      ),
    ]);
    final container = _container(repo);
    addTearDown(container.dispose);
    await tester.pumpWidget(_screen(container));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // The test font's 14 px line is 14 px tall: two lines or more.
    expect(tester.getSize(find.text(long)).height, greaterThan(14 * 1.5));
  });
}
