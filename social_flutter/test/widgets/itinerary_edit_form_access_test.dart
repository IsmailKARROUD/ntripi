// test/widgets/itinerary_edit_form_access_test.dart — The "Edit Itinerary" form
// is not one permission. The server accepts title, currency and the recommended
// period from a granted editor, but cover, visibility, the editor list and
// delete are owner-only — so the form opens for both and hides the owner-only
// controls, rather than refusing the whole screen and taking the three fields
// an editor may already change away with it.
//
// The payload test is the load-bearing one: `visibility` must be ABSENT for an
// editor (the server rejects the key, not the value), and `currency` must carry
// the trip's real currency rather than the EUR fallback.
import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/features/itineraries/data/itinerary_repository.dart';
import 'package:ntripi/features/itineraries/domain/itinerary.dart';
import 'package:ntripi/features/itineraries/domain/edit_lock.dart';
import 'package:ntripi/features/itineraries/domain/recommended_period.dart';
import 'package:ntripi/features/itineraries/domain/trip_edit_answer.dart';
import 'package:ntripi/features/itineraries/presentation/itinerary_detail_screen.dart';
import 'package:ntripi/features/itineraries/presentation/itinerary_form_screen.dart';
import 'package:ntripi/features/itineraries/presentation/recommended_period_screen.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/cover_image_field.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/edit_pencil_button.dart';
import 'package:ntripi/features/itineraries/providers/edit_lock_provider.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/shared/widgets/loaders.dart';

// MAD, not EUR: seeding the picker from the server value used to be a no-op
// (a List<Currency>.contains(String)), so every save rewrote the currency to
// the EUR fallback. A EUR fixture could not tell the two apart.
const _kCurrency = 'MAD';

class _FakeRepo extends ItineraryRepository {
  _FakeRepo({
    required this.canEdit,
    this.gate,
    this.updateGate,
    this.period,
    this.duration,
  }) : super(Dio());

  final bool canEdit;

  /// When set, getItinerary parks on it — the window in which the form holds
  /// nothing but its defaults and must not claim the trip has no best time.
  final Completer<void>? gate;

  /// When set, updateItinerary parks on it — the window the detail screen has
  /// to account for after the picker pops and before the PATCH answers.
  final Completer<void>? updateGate;

  final RecommendedPeriod? period;

  /// The trip's recommended time to spend, in minutes.
  final int? duration;

  /// The body of the last PATCH, or null if none went out.
  Map<String, dynamic>? lastUpdate;

  /// GETs of the trip — a save answers with the trip, so none follows one.
  int gets = 0;

  Itinerary _itinerary() {
    final ts = DateTime.utc(2026, 8, 15);
    return Itinerary(
      id: 'itin-1',
      userId: 'user-1',
      title: 'Trip',
      totalDurationMin: 0,
      totalCost: 0.0,
      currency: _kCurrency,
      visibility: ItineraryVisibility.onlyMe,
      createdAt: ts,
      updatedAt: ts,
      canEdit: canEdit,
      recommendedPeriod: period,
      recommendedDurationMin: duration,
    );
  }

  @override
  Future<Itinerary> getItinerary(String id, {bool forceRefresh = false}) async {
    gets++;
    if (gate != null) await gate!.future;
    return _itinerary();
  }

  @override
  Future<TripEditAnswer> updateItinerary(
    String id,
    Map<String, dynamic> data, {
    required String etag,
    required String? lockToken,
  }) async {
    lastUpdate = data;
    if (updateGate != null) await updateGate!.future;
    return TripEditAnswer(_itinerary());
  }

  // The form's own Save; updateItinerary is what the detail screen's pickers use.
  @override
  Future<TripEditAnswer> saveItineraryForm(
    String id,
    Map<String, dynamic> data, {
    Uint8List? coverBytes,
    String? coverFilename,
    bool removeCover = false,
    required String etag,
    required String? lockToken,
  }) =>
      updateItinerary(id, data, etag: etag, lockToken: lockToken);
}

/// Grants the claim without a round trip and, more importantly, without the
/// heartbeat Timer the real one starts — a pending timer fails the test at
/// teardown, and none of this is what the assertions are about.
class _FakeEditLock extends EditLockNotifier {
  _FakeEditLock(super.arg);

  @override
  EditSession build() {
    // super.build registers the real teardown, which cancels the detach
    // grace timer when the container goes.
    super.build();
    return const EditSession();
  }

  @override
  Future<bool> acquire({bool takeover = false}) async {
    state = const EditSession(token: 'lock-token');
    return true;
  }

  @override
  Future<EditLockStatus?> peek() async => null;

  @override
  Future<void> release() async => state = const EditSession();
}

class _FakeMyProfile extends MyProfileNotifier {
  _FakeMyProfile({required this.userId});

  final String userId;

  @override
  Future<User> build() async => User(
        id: userId,
        username: 'me',
        isPrivate: false,
        followersCount: 0,
        followingCount: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      );
}

/// Pumps [home] as a PUSHED route, not as `home:`. The form pops itself after a
/// successful save (and after self-removal), which is a go_router call needing
/// both a GoRouter in context and something underneath to pop back to.
Future<_FakeRepo> _pump(
  WidgetTester tester,
  Widget home, {
  required String viewerId,
  required bool canEdit,
  Completer<void>? gate,
  Completer<void>? updateGate,
  RecommendedPeriod? period,
  int? duration,
}) async {
  // Tall enough that the whole form is laid out at once. Without this a
  // ListView simply never builds its off-screen children, so every findsNothing
  // below would pass for the wrong reason — including on a form that still
  // offered the editor a delete button.
  tester.view.physicalSize = const Size(1200, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repo = _FakeRepo(
      canEdit: canEdit,
      gate: gate,
      updateGate: updateGate,
      period: period,
      duration: duration);
  final router = GoRouter(
    routes: [
      GoRoute(
          path: '/', builder: (_, _) => const Scaffold(body: Text('beneath'))),
      GoRoute(path: '/target', builder: (_, _) => home),
    ],
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(repo),
      myProfileProvider.overrideWith(() => _FakeMyProfile(userId: viewerId)),
      isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      editLockProvider.overrideWith2((id) => _FakeEditLock(id)),
    ],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ));
  await tester.pumpAndSettle();
  router.push('/target');
  if (gate == null) {
    await tester.pumpAndSettle();
  } else {
    // pumpAndSettle would never return: the loading row mounts a repeating
    // NTripiRingLoader, which schedules a frame forever. Two fixed pumps are
    // enough to start and finish the push transition.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
  return repo;
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('detail hero chrome', () {
    testWidgets('owner gets the settings (tune) button', (tester) async {
      await _pump(tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true);

      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
      expect(find.byType(EditPencilButton), findsOneWidget);
    });

    testWidgets('granted editor gets the tune button too', (tester) async {
      await _pump(tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-2', canEdit: true);

      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
      expect(find.byType(EditPencilButton), findsOneWidget);
    });

    testWidgets('a plain viewer gets neither', (tester) async {
      await _pump(tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-2', canEdit: false);

      expect(find.byIcon(Icons.tune_rounded), findsNothing);
      expect(find.byType(EditPencilButton), findsNothing);
    });
  });

  group('edit form route', () {
    testWidgets('owner gets the whole form', (tester) async {
      await _pump(tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true);

      expect(find.text('Edit Itinerary'), findsOneWidget);
      expect(find.byType(Form), findsOneWidget);
      expect(find.byType(CoverImageField), findsOneWidget);
      expect(find.text('WHO CAN SEE THIS?'), findsOneWidget);
      expect(find.text('Who can edit'), findsOneWidget);
      expect(find.text('DELETE ITINERARY'), findsOneWidget);
      // The owner's way out is deleting the trip, not resigning from it.
      expect(find.text('REMOVE ME AS EDITOR'), findsNothing);
    });

    testWidgets('granted editor gets the reduced form', (tester) async {
      await _pump(tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-2', canEdit: true);

      expect(find.byType(Form), findsOneWidget);
      // What the server already accepts from an editor.
      expect(find.text('CURRENCY'), findsOneWidget);
      expect(find.text('BEST TIME TO VISIT'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget); // the title
      // What it does not — hidden rather than offered and left to 403.
      expect(find.byType(CoverImageField), findsNothing);
      expect(find.text('WHO CAN SEE THIS?'), findsNothing);
      expect(find.text('Who can edit'), findsNothing);
      expect(find.text('DELETE ITINERARY'), findsNothing);
      // …and the way out that IS theirs, in the same danger-zone chrome the
      // owner's delete row wears.
      expect(find.text('DANGER ZONE'), findsOneWidget);
      expect(find.text('REMOVE ME AS EDITOR'), findsOneWidget);
    });

    testWidgets('someone who can neither own nor edit is refused',
        (tester) async {
      await _pump(tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-2', canEdit: false);

      expect(find.text("You don't have permission to modify this itinerary."),
          findsOneWidget);
      // The refusal replaces the whole form.
      expect(find.byType(Form), findsNothing);
    });
  });

  group('PATCH payload', () {
    testWidgets('editor sends no visibility key and keeps the currency',
        (tester) async {
      final repo = await _pump(
          tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-2', canEdit: true);

      await tester.enterText(find.byType(TextFormField), 'Trip renamed');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final body = repo.lastUpdate;
      expect(body, isNotNull);
      expect(body!['title'], 'Trip renamed');
      // The server refuses the KEY for a non-owner, so an explicit null 403s
      // exactly as a real value would.
      expect(body.containsKey('visibility'), isFalse);
      // Not the EUR fallback: a title-only edit must not rewrite the currency.
      expect(body['currency'], _kCurrency);
    });

    testWidgets('owner still sends visibility', (tester) async {
      final repo = await _pump(
          tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true);

      await tester.enterText(find.byType(TextFormField), 'Trip renamed');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final body = repo.lastUpdate;
      expect(body, isNotNull);
      expect(body!['visibility'], 'only_me');
      expect(body['currency'], _kCurrency);
    });
  });

  group('after a save', () {
    testWidgets('the form closes once the PATCH answers', (tester) async {
      final updateGate = Completer<void>();
      final repo = await _pump(
          tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, updateGate: updateGate);

      await tester.enterText(find.byType(TextFormField), 'Trip renamed');
      await tester.tap(find.text('Save'));
      await tester.pump();

      // Still open while the request is in flight.
      expect(repo.lastUpdate, isNotNull);
      expect(find.byType(ItineraryFormScreen), findsOneWidget);

      updateGate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(ItineraryFormScreen), findsNothing);
      expect(find.text('beneath'), findsOneWidget);
    });

    testWidgets('opened from the detail screen, it returns there',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _FakeRepo(canEdit: true);
      final router = GoRouter(
        initialLocation: '/itineraries/itin-1',
        routes: [
          GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(body: Text('beneath'))),
          GoRoute(
              path: '/itineraries/:id',
              builder: (_, s) =>
                  ItineraryDetailScreen(itineraryId: s.pathParameters['id']!)),
          GoRoute(
              path: '/itineraries/:id/edit',
              builder: (_, s) =>
                  ItineraryFormScreen(itineraryId: s.pathParameters['id']!)),
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          itineraryRepositoryProvider.overrideWithValue(repo),
          myProfileProvider.overrideWith(() => _FakeMyProfile(userId: 'user-1')),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
          editLockProvider.overrideWith2((id) => _FakeEditLock(id)),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ItineraryFormScreen), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Trip renamed');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repo.lastUpdate, isNotNull);
      expect(find.byType(ItineraryFormScreen), findsNothing);
      expect(find.byType(ItineraryDetailScreen), findsOneWidget);
    });

    testWidgets('a cold entry straight to /edit still closes onto the trip',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _FakeRepo(canEdit: true);
      final router = GoRouter(
        initialLocation: '/itineraries/itin-1/edit',
        routes: [
          GoRoute(
              path: '/itineraries/:id',
              builder: (_, s) =>
                  ItineraryDetailScreen(itineraryId: s.pathParameters['id']!)),
          GoRoute(
              path: '/itineraries/:id/edit',
              builder: (_, s) =>
                  ItineraryFormScreen(itineraryId: s.pathParameters['id']!)),
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          itineraryRepositoryProvider.overrideWithValue(repo),
          myProfileProvider.overrideWith(() => _FakeMyProfile(userId: 'user-1')),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
          editLockProvider.overrideWith2((id) => _FakeEditLock(id)),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'Trip renamed');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repo.lastUpdate, isNotNull);
      expect(find.byType(ItineraryFormScreen), findsNothing);
      expect(find.byType(ItineraryDetailScreen), findsOneWidget);
    });
  });

  // A note-only period: shortLabel falls through to the note, so the expected
  // string is the same in all six locales — no date formatting to pin down.
  const period = RecommendedPeriod(note: 'Shoulder season');

  group('best time to visit, before the detail arrives', () {
    testWidgets('shows a loader instead of claiming "Not set"', (tester) async {
      final gate = Completer<void>();
      addTearDown(() {
        if (!gate.isCompleted) gate.complete();
      });
      await _pump(tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, gate: gate, period: period);

      final row = find
          .ancestor(
              of: find.text('BEST TIME TO VISIT'), matching: find.byType(InkWell))
          .first;
      expect(find.descendant(of: row, matching: find.byType(NTripiRingLoader)),
          findsOneWidget);
      // The whole point: the form must not report a period the trip has.
      expect(find.text('Not set'), findsNothing);
    });

    testWidgets('refuses the tap so an empty picker cannot clear it',
        (tester) async {
      final gate = Completer<void>();
      addTearDown(() {
        if (!gate.isCompleted) gate.complete();
      });
      await _pump(tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, gate: gate, period: period);

      await tester.tap(find.text('BEST TIME TO VISIT'));
      // First pump inserts the pushed route, second runs its transition out —
      // one combined pump finds nothing whether or not the tap was refused.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // toPayload() always emits all three keys, so a Done on an empty picker
      // would reach the server as three explicit nulls.
      expect(find.byType(RecommendedPeriodScreen), findsNothing);
    });

    testWidgets('swaps in the real value once it lands', (tester) async {
      final gate = Completer<void>();
      await _pump(tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, gate: gate, period: period);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(NTripiRingLoader), findsNothing);
      expect(find.text('Shoulder season'), findsOneWidget);
    });
  });
  group('best time to visit, while the save is in flight', () {
    // The picker pops on Done and the PATCH runs back on the detail screen, so
    // this window is the one the user actually sees: without a cue the screen
    // looks idle and the value changes on its own some time later.
    Future<void> openPickerAndTapDone(WidgetTester tester) async {
      await tester.tap(find.byType(EditPencilButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Best time to visit'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RecommendedPeriodScreen), findsOneWidget);
      await tester.tap(find.text('Done'));
      // No settle: the row that comes back is spinning, and a repeating
      // animation never settles.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('the row spins until the PATCH answers', (tester) async {
      final updateGate = Completer<void>();
      addTearDown(() {
        if (!updateGate.isCompleted) updateGate.complete();
      });
      final repo = await _pump(
          tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, updateGate: updateGate);

      await openPickerAndTapDone(tester);

      expect(repo.lastUpdate, isNotNull, reason: 'the PATCH should be in flight');
      final row = find.ancestor(
          of: find.text('Best time to visit'), matching: find.byType(InkWell));
      expect(find.descendant(of: row, matching: find.byType(NTripiRingLoader)),
          findsOneWidget);
      // Scoped to the row: the description row carries its own pencil, and the
      // loader only ever stands in for this one.
      expect(find.descendant(of: row, matching: find.byIcon(Icons.edit_outlined)),
          findsNothing);
    });

    testWidgets('the spinner clears once it lands', (tester) async {
      final updateGate = Completer<void>();
      await _pump(tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, updateGate: updateGate);

      await openPickerAndTapDone(tester);
      updateGate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(NTripiRingLoader), findsNothing);
      expect(
          find.descendant(
              of: find.ancestor(
                  of: find.text('Best time to visit'),
                  matching: find.byType(InkWell)),
              matching: find.byIcon(Icons.edit_outlined)),
          findsOneWidget);
    });

    testWidgets('a failed save clears it too, and says why', (tester) async {
      // finally, not the success path: a spinner left running behind the
      // snackbar would strand the row forever.
      final updateGate = Completer<void>();
      await _pump(tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, updateGate: updateGate);

      await openPickerAndTapDone(tester);
      updateGate.completeError(ItineraryStaleException());
      await tester.pumpAndSettle();

      expect(find.byType(NTripiRingLoader), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  // ── The recommended time to spend ──────────────────────────────────────────
  // One minimum on the duration wheels, its own row under Best time: in the
  // form, and on the trip page in edit mode. A reader sees it as the length
  // chip, "3d+".
  const threeDays = 3 * 24 * 60;

  /// Centres [label] on its wheel — the wheels scroll a tapped row to the
  /// centre — then taps Done.
  Future<void> pickOnWheel(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  }

  Finder formRow() => find
      .ancestor(
          of: find.text('RECOMMENDED TIME TO SPEND'),
          matching: find.byType(InkWell))
      .first;

  /// [matching] inside the open duration sheet only, never the screen under it.
  Finder inSheet(Finder matching) =>
      find.descendant(of: find.byType(BottomSheet), matching: matching);

  group('recommended time to spend, in the form', () {
    testWidgets('shows the trip\'s minimum, and Save sends it back',
        (tester) async {
      final repo = await _pump(
          tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, duration: threeDays);

      expect(find.descendant(of: formRow(), matching: find.text('At least 3 days')),
          findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Trip renamed');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.lastUpdate!['recommended_duration_min'], threeDays);
    });

    testWidgets('a value picked on the wheels is what Save sends',
        (tester) async {
      final repo = await _pump(
          tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-2', canEdit: true, duration: threeDays);

      await tester.tap(formRow());
      await tester.pumpAndSettle();
      await pickOnWheel(tester, '2 d');
      expect(find.descendant(of: formRow(), matching: find.text('At least 2 days')),
          findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      // An editor's form: the minimum is content, not an owner's setting.
      expect(repo.lastUpdate!['recommended_duration_min'], 2 * 24 * 60);
    });

    testWidgets('the wheels are days and hours — no minutes wheel',
        (tester) async {
      await _pump(tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, duration: threeDays);

      await tester.tap(formRow());
      await tester.pumpAndSettle();

      expect(inSheet(find.text('3 d')), findsOneWidget);
      expect(inSheet(find.text('0 h')), findsOneWidget);
      // A minutes wheel's every row ends in " min" ("00 min").
      expect(inSheet(find.textContaining(' min')), findsNothing);
    });

    testWidgets('unset reads "Not set", and Save sends null', (tester) async {
      final repo = await _pump(
          tester, const ItineraryFormScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true);

      expect(find.descendant(of: formRow(), matching: find.text('Not set')),
          findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Trip renamed');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.lastUpdate!.containsKey('recommended_duration_min'), isTrue);
      expect(repo.lastUpdate!['recommended_duration_min'], isNull);
    });
  });

  group('recommended time to spend, on the trip page', () {
    Finder editRow() => find
        .ancestor(
            of: find.text('Recommended time to spend'),
            matching: find.byType(InkWell))
        .first;

    testWidgets('a reader sees the minimum as the length chip, "3d+"',
        (tester) async {
      await _pump(tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-2', canEdit: false, duration: threeDays);

      expect(find.text('3d+'), findsOneWidget);
      // The row is edit mode's alone.
      expect(find.text('Recommended time to spend'), findsNothing);
    });

    testWidgets(
        'in edit mode the row says "At least 3 days"; a pick saves it in one '
        'PATCH and nothing is downloaded after it', (tester) async {
      final repo = await _pump(
          tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, duration: threeDays);
      await tester.tap(find.byType(EditPencilButton));
      await tester.pumpAndSettle();
      expect(find.descendant(of: editRow(), matching: find.text('At least 3 days')),
          findsOneWidget);
      final getsBefore = repo.gets;

      await tester.tap(editRow());
      await tester.pumpAndSettle();
      await pickOnWheel(tester, '2 d');

      expect(repo.lastUpdate, {'recommended_duration_min': 2 * 24 * 60});
      expect(repo.gets, getsBefore);
    });

    testWidgets('Done on the value already saved writes nothing',
        (tester) async {
      final repo = await _pump(
          tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, duration: threeDays);
      await tester.tap(find.byType(EditPencilButton));
      await tester.pumpAndSettle();

      await tester.tap(editRow());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(repo.lastUpdate, isNull);
    });

    testWidgets(
        'a minimum saved with minutes shows as saved, opens on its whole days '
        'and hours, and Done saves what the wheels show', (tester) async {
      // Builds from 2026-11-09 to 2026-12-07 had a minutes wheel here.
      const withMinutes = 2 * 24 * 60 + 3 * 60 + 30;
      final repo = await _pump(
          tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, duration: withMinutes);
      await tester.tap(find.byType(EditPencilButton));
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: editRow(),
              matching: find.text('At least 2 days, 3 hours, 30 minutes')),
          findsOneWidget);
      final getsBefore = repo.gets;

      await tester.tap(editRow());
      await tester.pumpAndSettle();
      expect(inSheet(find.textContaining(' min')), findsNothing);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(repo.lastUpdate, {'recommended_duration_min': 2 * 24 * 60 + 3 * 60});
      expect(repo.gets, getsBefore);
    });

    testWidgets('every wheel at zero clears it', (tester) async {
      final repo = await _pump(
          tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true, duration: 24 * 60);
      await tester.tap(find.byType(EditPencilButton));
      await tester.pumpAndSettle();

      await tester.tap(editRow());
      await tester.pumpAndSettle();
      await pickOnWheel(tester, '0 d');

      expect(repo.lastUpdate, {'recommended_duration_min': null});
    });

    testWidgets('unset, the row offers to add one', (tester) async {
      await _pump(tester, const ItineraryDetailScreen(itineraryId: 'itin-1'),
          viewerId: 'user-1', canEdit: true);
      await tester.tap(find.byType(EditPencilButton));
      await tester.pumpAndSettle();

      expect(find.text('Add the recommended time to spend'), findsOneWidget);
    });
  });
}
