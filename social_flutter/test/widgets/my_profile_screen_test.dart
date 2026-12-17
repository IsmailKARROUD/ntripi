// test/widgets/my_profile_screen_test.dart
//
// Widget tests for the Editorial profile redesign (MyProfileScreen).
// Each test overrides Riverpod provider dependencies — never mocks providers
// directly. Fake notifiers extend the real notifier classes and override
// `build()` to return deterministic data immediately.
//
// Sections:
//   · Profile view — hero, identity, bio, itineraries, empty state
//   · Loading / error states
//   · Follow-requests banner
//   · Settings sheet — opens, Log out dialog
//   · Edit mode — cancel, save

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/ui/confirm_dialog.dart';
import 'package:ntripi/features/follows/providers/follow_provider.dart';
import 'package:ntripi/features/itineraries/domain/itinerary.dart';
import 'package:ntripi/features/itineraries/providers/itinerary_providers.dart';
import 'package:ntripi/features/profile/data/profile_repository.dart';
import 'package:ntripi/features/profile/domain/visited_location.dart';
import 'package:ntripi/features/profile/presentation/profile_screen.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/features/reports/presentation/ugc_actions.dart';
import 'package:ntripi/shared/models/follow.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/features/profile/domain/dob_correction.dart';
import 'package:ntripi/features/profile/domain/email_change.dart';

// ── Test fixtures ─────────────────────────────────────────────────────────

final _testUser = User(
  id: 'user-1',
  username: 'ismauo',
  displayName: 'Ismail duo',
  bio: 'Travel lover',
  avatarUrl: null,
  isPrivate: false,
  followersCount: 2,
  followingCount: 1,
  createdAt: DateTime(2024),
);

final _testPrivateUser = _testUser.copyWith(isPrivate: true);

final _testItinerary = Itinerary(
  id: 'it-1',
  userId: 'user-1',
  title: 'Marrakech loop',
  totalDurationMin: 180,
  totalCost: 420,
  currency: 'EUR',
  visibility: ItineraryVisibility.public,
  createdAt: DateTime(2025),
  updatedAt: DateTime(2025),
  stopsCount: 5,
);

final _testRequest = FollowRequestItem(
  followId: 'req-1',
  followerId: 'follower-1',
  username: 'kma',
  displayName: 'Karim',
  requestedAt: DateTime(2025),
);

// ── Fake notifiers ────────────────────────────────────────────────────────

class _FakeMyProfile extends MyProfileNotifier {
  _FakeMyProfile(this._user);
  final User _user;
  @override
  Future<User> build() async => _user;
  @override
  Future<void> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    String? coverImageUrl,
    bool clearCoverImageUrl = false,
    bool? isPrivate,
    List<String>? passportCountries,
    bool passportCountriesChanged = false,
    String? residentCountry,
    bool clearResidentCountry = false,
    List<String>? languages,
    bool languagesChanged = false,
    bool? notifyRatings,
    bool? notifySaves,
    bool? notifyFollowAccepted,
  }) async {
    state = AsyncData(_user.copyWith(
      displayName: displayName,
      bio: bio,
      isPrivate: isPrivate,
      notifyRatings: notifyRatings,
      notifySaves: notifySaves,
      notifyFollowAccepted: notifyFollowAccepted,
    ));
  }
}

/// A profile save the server refuses — the real notifier now throws, leaving
/// the profile as it was.
class _FakeMyProfileRefusingSave extends _FakeMyProfile {
  _FakeMyProfileRefusingSave() : super(_testUser);

  @override
  Future<void> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    String? coverImageUrl,
    bool clearCoverImageUrl = false,
    bool? isPrivate,
    List<String>? passportCountries,
    bool passportCountriesChanged = false,
    String? residentCountry,
    bool clearResidentCountry = false,
    List<String>? languages,
    bool languagesChanged = false,
    bool? notifyRatings,
    bool? notifySaves,
    bool? notifyFollowAccepted,
  }) async {
    final sent = RequestOptions(path: '/users/me');
    throw DioException(
      requestOptions: sent,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: sent,
        statusCode: 422,
        data: {'code': 'text_moderation_rejected', 'detail': 'Rejected.'},
      ),
    );
  }
}

/// The profile's own reads — what a reload of it sends — answered with the
/// test user, or failed with [failWith].
class _FakeProfileRepo extends ProfileRepository {
  _FakeProfileRepo({this.failWith, this.change, this.dobCorrection}) : super(Dio());

  final Object? failWith;
  // The email change in progress the editor's Security row reads.
  final EmailChange? change;
  // The date-of-birth correction the editor's Date of birth row reads.
  final DobCorrection? dobCorrection;

  @override
  Future<EmailChange?> getEmailChange() async => change;

  @override
  Future<DobCorrection?> getDobCorrection() async => dobCorrection;

  @override
  Future<User> getMyProfile({bool forceRefresh = false}) async {
    if (failWith != null) throw failWith!;
    return _testUser;
  }

  @override
  Future<List<VisitedLocation>> getUserLocations(
    String userId, {
    bool forceRefresh = false,
  }) async =>
      const [];
}

class _FakeMyProfileLoading extends MyProfileNotifier {
  @override
  Future<User> build() => Completer<User>().future; // never completes
}

class _FakeMyProfileError extends MyProfileNotifier {
  @override
  Future<User> build() async => throw Exception('Server error');
}

class _FakeFollowRequests extends FollowRequestsNotifier {
  _FakeFollowRequests(this._items);
  final List<FollowRequestItem> _items;
  @override
  Future<List<FollowRequestItem>> build() async => _items;
  @override
  Future<void> acceptRequest(String followId) async {
    state.whenData((r) => state =
        AsyncData(r.where((x) => x.followId != followId).toList()));
  }
  @override
  Future<void> rejectRequest(String followId) async {
    state.whenData((r) => state =
        AsyncData(r.where((x) => x.followId != followId).toList()));
  }
}

class _FakeMyItineraries extends MyItinerariesNotifier {
  _FakeMyItineraries(this._items);
  final List<Itinerary> _items;
  @override
  Future<List<Itinerary>> build() async => _items;
}

// ── Widget builder ────────────────────────────────────────────────────────

Widget _buildScreen({
  User? user,
  List<Itinerary>? itineraries,
  List<FollowRequestItem>? requests,
  MyProfileNotifier Function()? profileNotifier,
  ProfileRepository? profileRepo,
}) {
  FlutterSecureStorage.setMockInitialValues({});
  return ProviderScope(
    // Riverpod 3 auto-retries thrown Exceptions; disable so error-state
    // tests surface AsyncError immediately (matches app root ProviderScope).
    retry: (_, _) => null,
    overrides: [
      myProfileProvider.overrideWith(
          profileNotifier ?? () => _FakeMyProfile(user ?? _testUser)),
      followRequestsProvider.overrideWith(
          () => _FakeFollowRequests(requests ?? [])),
      myItinerariesProvider.overrideWith(
          () => _FakeMyItineraries(itineraries ?? [])),
      if (profileRepo != null)
        profileRepositoryProvider.overrideWithValue(profileRepo),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ProfileScreen(),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════

void main() {
  // FlutterMap's TileLayer makes HTTP requests for OSM tiles. In test mode
  // the binding returns HTTP 400, which the image resource service rethrows
  // as an uncaught exception and fails the test. Suppress those errors here
  // so we can assert on the profile UI without tile rendering mattering.
  setUp(() {
    final orig = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.library == 'image resource service') return;
      orig?.call(details);
    };
    addTearDown(() => FlutterError.onError = orig);
  });

  group('MyProfileScreen', () {
    // ── Profile view ────────────────────────────────────────────────────

    group('profile view', () {
      testWidgets(
          'Given profile data loaded, When screen builds, '
          'Then shows user display name', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump(); // settle providers

        expect(find.text('Ismail duo'), findsOneWidget);
      });

      testWidgets(
          'Given profile data loaded, When screen builds, '
          'Then shows @username handle', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        expect(find.text('@ismauo'), findsOneWidget);
      });

      testWidgets(
          'Given profile with bio, When screen builds, '
          'Then shows bio text', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        expect(find.textContaining('Travel'), findsWidgets);
      });

      testWidgets(
          'Given profile data loaded, When screen builds, '
          'Then shows followers and following tallies', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        expect(find.text('Followers'), findsOneWidget);
        expect(find.text('Following'), findsOneWidget);
        expect(find.text('2'), findsOneWidget); // followersCount
        expect(find.text('1'), findsOneWidget); // followingCount
      });

      testWidgets(
          'Given itineraries loaded, When screen builds, '
          'Then shows LATEST TRIP header and itinerary title', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
            _buildScreen(itineraries: [_testItinerary]));
        await tester.pump();
        await tester.pump();

        expect(find.text('LATEST TRIP'), findsOneWidget);
        expect(find.text('Marrakech loop'), findsOneWidget);
      });

      testWidgets(
          'Given no itineraries, When screen builds, '
          'Then shows empty state invitation card', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen(itineraries: []));
        await tester.pump();
        await tester.pump();

        expect(find.text('Plan your first journey'), findsOneWidget);
        expect(find.text('Create itinerary'), findsOneWidget);
      });

      testWidgets(
          'Given private account with pending follow requests, '
          'When screen builds, Then shows follow requests banner', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen(
          user: _testPrivateUser,
          requests: [_testRequest],
        ));
        await tester.pump();
        await tester.pump();

        expect(find.textContaining('Follow Requests'), findsOneWidget);
      });

      testWidgets(
          'Given public account or no pending requests, '
          'When screen builds, Then no follow requests banner', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen(requests: []));
        await tester.pump();

        expect(find.textContaining('Follow Requests'), findsNothing);
      });
    });

    // ── Loading / error ──────────────────────────────────────────────────

    group('loading and error states', () {
      testWidgets(
          'Given profile is loading, When screen builds, '
          'Then shows NTripiCompassLoader', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
            _buildScreen(profileNotifier: _FakeMyProfileLoading.new));
        await tester.pump();

        expect(find.byType(NTripiCompassLoader), findsOneWidget);
      });

      testWidgets(
          'Given profile fetch fails, When screen builds, '
          'Then shows Retry button', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
            _buildScreen(profileNotifier: _FakeMyProfileError.new));
        await tester.pump();

        expect(find.text('Retry'), findsOneWidget);
      });

      testWidgets(
          'Given profile fetch fails, When Retry is tapped, '
          'Then the profile loads in place of the error', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen(
          profileNotifier: _FakeMyProfileError.new,
          profileRepo: _FakeProfileRepo(),
        ));
        await tester.pump();

        await tester.tap(find.text('Retry'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Ismail duo'), findsOneWidget);
        expect(find.text('Retry'), findsNothing);
      });

      testWidgets(
          'Given the profile on screen, When a pull fails, '
          'Then it stays and the reason shows in a SnackBar', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen(
          profileRepo: _FakeProfileRepo(
            failWith: DioException(
              requestOptions: RequestOptions(path: '/users/me'),
              type: DioExceptionType.receiveTimeout,
            ),
          ),
        ));
        await tester.pump();
        await tester.pump();

        // Past the indicator's arming distance: a quarter of the page.
        await tester.fling(find.byType(RefreshIndicator).first,
            const Offset(0, 1000), 1000);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Ismail duo'), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.text(
              'No internet connection. Please check your network and try again.'),
          findsOneWidget,
        );
      });
    });

    // ── Settings sheet ───────────────────────────────────────────────────

    group('settings sheet', () {
      testWidgets(
          'Given profile loaded, When settings button tapped, '
          'Then settings sheet appears', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();

        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Log out'), findsOneWidget);
        // Delete account lives in the profile edit form, not this sheet.
      });

      testWidgets(
          'Given settings sheet open, When Log out tapped, '
          'Then confirmation dialog appears', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();

        // Logout confirms through confirmDestructiveAction → ConfirmDialog.
        expect(find.byType(ConfirmDialog), findsOneWidget);
        expect(find.text('Are you sure you want to log out?'),
            findsOneWidget);
      });

      testWidgets(
          'Given logout dialog, When Cancel tapped, '
          'Then dialog dismissed', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Cancel').last);
        await tester.pumpAndSettle();

        expect(find.byType(ConfirmDialog), findsNothing);
      });
    });

    // ── Edit mode ────────────────────────────────────────────────────────

    group('edit mode', () {
      testWidgets(
          'Given profile loaded, When edit button tapped, '
          'Then edit form with Cancel and Save appears', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        await tester.tap(find.byTooltip('Edit profile'));
        await tester.pump();

        expect(find.text('Edit profile'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Save'), findsOneWidget);
      });

      testWidgets(
          'Given edit mode, When Cancel tapped, '
          'Then returns to profile view showing user name', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        await tester.tap(find.byTooltip('Edit profile'));
        await tester.pump();

        await tester.tap(find.text('Cancel'));
        await tester.pump();

        expect(find.text('Ismail duo'), findsOneWidget);
        expect(find.text('Cancel'), findsNothing);
      });

      testWidgets(
          'Given edit mode, When display name changed and Save tapped, '
          'Then updateProfile is called', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        await tester.tap(find.byTooltip('Edit profile'));
        await tester.pump();

        // Clear and re-enter display name field
        await tester.enterText(
            find.byType(TextField).first, 'New Name');
        await tester.tap(find.text('Save'));
        await tester.pump();

        // After save, edit mode exits (Cancel disappears)
        expect(find.text('Cancel'), findsNothing);
      });

      testWidgets(
          'Given edit mode, When the save is refused, '
          'Then the form stays with what was typed, and says why',
          (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen(
            profileNotifier: _FakeMyProfileRefusingSave.new));
        await tester.pump();
        await tester.pump();

        await tester.tap(find.byTooltip('Edit profile'));
        await tester.pump();

        await tester.enterText(find.byType(TextField).first, 'Typed name');
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump();

        // The refusal used to replace the whole screen, form and text included,
        // with the error view.
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Typed name'), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
      });
    });

    // ── Layout coverage introduced by the unified ProfileScreen ──────────

    group('edit mode: Security', () {
      Future<void> openEditor(WidgetTester tester, User user,
          {EmailChange? change, DobCorrection? dobCorrection}) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(_buildScreen(
            user: user,
            profileRepo:
                _FakeProfileRepo(change: change, dobCorrection: dobCorrection)));
        await tester.pump();
        await tester.pump();
        await tester.tap(find.byTooltip('Edit profile'));
        await tester.pumpAndSettle();
      }

      testWidgets(
          'Given a Google-only account, When the editor opens, '
          'Then Security shows the email address and no password row',
          (tester) async {
        await openEditor(
            tester,
            _testUser.copyWith(
                email: 'ismauo@example.com', hasPassword: false, hasGoogle: true));

        expect(find.text('Email address'), findsOneWidget);
        expect(find.text('ismauo@example.com'), findsOneWidget);
        expect(find.text('Change password'), findsNothing);
        // No date yet (an account from before the age gate): nothing to correct.
        expect(find.text('Date of birth'), findsNothing);
      });

      final withDate = _testUser.copyWith(
          email: 'ismauo@example.com',
          hasPassword: true,
          dateOfBirth: DateTime(2000, 1, 1),
          dobSource: 'self');

      testWidgets(
          'Given an account with a date of birth, When the editor opens, '
          'Then Security shows it', (tester) async {
        await openEditor(tester, withDate);
        expect(find.text('Date of birth'), findsOneWidget);
        expect(find.text('January 1, 2000'), findsOneWidget);
      });

      testWidgets(
          'Given a correction waiting, When the editor opens, '
          'Then the date of birth row says which date was asked for',
          (tester) async {
        await openEditor(tester, withDate,
            dobCorrection: DobCorrection(
                requestedDate: DateTime(2001, 3, 12),
                underMinimumAge: false,
                status: DobCorrectionStatus.pending,
                createdAt: DateTime(2026, 12, 14)));
        expect(find.text('Correction asked for: March 12, 2001'), findsOneWidget);
      });

      testWidgets(
          'Given a change in progress, When the editor opens, '
          'Then the email row says what the address is changing to',
          (tester) async {
        await openEditor(
            tester,
            _testUser.copyWith(email: 'ismauo@example.com', hasPassword: true),
            change: EmailChange(
                newEmail: 'new@example.com',
                waitMode: false,
                createdAt: DateTime(2026, 12, 13)));

        expect(find.text('Changing to new@example.com'), findsOneWidget);
        expect(find.text('Change password'), findsOneWidget);
      });
    });

    group('self-only layout (merged screen)', () {
      // The other half of the profile ugc-actions invariant: the menu offers
      // Report and Block, and neither may ever be aimed at yourself.
      testWidgets(
          'Given your own profile, When screen builds, '
          'Then no report/block menu is offered', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();

        expect(find.byType(UgcActionsMenu), findsNothing);
      });

      testWidgets(
          'Given itineraries loaded, When screen builds, '
          'Then See all link is visible (self-only conditional)',
          (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
            _buildScreen(itineraries: [_testItinerary]));
        await tester.pump();
        await tester.pump();

        expect(find.text('See all'), findsOneWidget);
      });

      testWidgets(
          'Given user has no bio, When screen builds, '
          'Then bio text is not rendered', (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final noBioUser = User(
          id: 'user-1',
          username: 'ismauo',
          displayName: 'Ismail duo',
          bio: null,
          avatarUrl: null,
          isPrivate: false,
          followersCount: 2,
          followingCount: 1,
          createdAt: DateTime(2024),
        );
        await tester.pumpWidget(_buildScreen(user: noBioUser));
        await tester.pump();
        await tester.pump();

        expect(find.textContaining('Travel'), findsNothing);
      });

      testWidgets(
          'Given self profile loaded, When hero chrome renders, '
          'Then Edit and Settings tooltips are present (not Back/Share)',
          (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildScreen());
        await tester.pump();
        await tester.pump();

        expect(find.byTooltip('Edit profile'), findsOneWidget);
        expect(find.byTooltip('Settings'), findsOneWidget);
        expect(find.byTooltip('Back'), findsNothing);
      });
    });
  });
}
