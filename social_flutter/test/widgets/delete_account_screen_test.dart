// test/widgets/delete_account_screen_test.dart
//
// Widget tests for DeleteAccountScreen's account-type branch: password
// accounts re-enter a password; passwordless (SSO/Google) accounts re-auth
// with the provider instead. We override myProfileProvider with a fake
// notifier (never mock providers directly) and assert on the rendered
// re-auth affordance. Deletion itself hits the Google plugin / go_router and
// is covered end-to-end by the backend integration tests.
//
// When Google sign-in fails on the device, the screen names what still works:
// the password, or for an account without one, the web page that deletes by
// emailed link. The plugin is replaced through `googleSignInServiceProvider`.

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/auth/google_signin_service.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/features/profile/data/profile_repository.dart';
import 'package:ntripi/features/profile/presentation/delete_account_screen.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';

import '../support/fake_google_sign_in.dart';

User _user({required bool hasPassword, bool hasGoogle = false}) => User(
      id: 'user-1',
      username: 'ismauo',
      displayName: 'Ismail',
      isPrivate: false,
      followersCount: 0,
      followingCount: 0,
      hasPassword: hasPassword,
      hasGoogle: hasGoogle,
      createdAt: DateTime(2024),
    );

class _FakeMyProfile extends MyProfileNotifier {
  _FakeMyProfile(this._u);
  final User _u;
  @override
  Future<User> build() async => _u;
}

/// Records whether the delete call reached the repository — used to prove the
/// empty-password guard short-circuits before any network call.
class _RecordingRepo extends ProfileRepository {
  _RecordingRepo() : super(Dio());
  bool deleteCalled = false;
  @override
  Future<void> deleteAccount({String? password, String? googleIdToken}) async {
    deleteCalled = true;
  }
}

Widget _buildScreen(
  User user, {
  ProfileRepository? repo,
  GoogleSignInService? google,
}) {
  FlutterSecureStorage.setMockInitialValues({});
  return ProviderScope(
    overrides: [
      myProfileProvider.overrideWith(() => _FakeMyProfile(user)),
      if (repo != null) profileRepositoryProvider.overrideWithValue(repo),
      if (google != null) ...[
        googleSignInServiceProvider.overrideWithValue(google),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const DeleteAccountScreen(),
    ),
  );
}

void main() {
  group('DeleteAccountScreen re-auth branch', () {
    testWidgets(
        'Given a password account, When the screen builds, '
        'Then it shows the password field', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildScreen(_user(hasPassword: true)));
      await tester.pump();
      await tester.pump(); // settle the profile future

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Enter your password to confirm'), findsOneWidget);
      // No Google re-auth copy for password accounts.
      expect(find.textContaining('Google Sign-In'), findsNothing);
    });

    testWidgets(
        'Given a passwordless (Google) account, When the screen builds, '
        'Then it shows the Google re-auth affordance and no password field',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildScreen(_user(hasPassword: false)));
      await tester.pump();
      await tester.pump();

      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('Google Sign-In'), findsOneWidget);
      // The destructive CTA is still present for both account types.
      expect(find.text('Delete My Account'), findsOneWidget);
    });

    testWidgets(
        'Given a dual-method account (password + Google), When the screen '
        'builds, Then it shows the password field AND a Google alternative',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
          _buildScreen(_user(hasPassword: true, hasGoogle: true)));
      await tester.pump();
      await tester.pump();

      // Password path is present…
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Enter your password to confirm'), findsOneWidget);
      // …and Google is offered as an alternative below the OR divider.
      expect(find.text('OR'), findsOneWidget);
      expect(find.textContaining('Prefer Google'), findsOneWidget);
    });
  });

  group('DeleteAccountScreen empty-password guard', () {
    testWidgets(
        'Given a password account with an empty field, When Delete is tapped, '
        'Then it shows the enter-password error and never calls the repository',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _RecordingRepo();
      await tester
          .pumpWidget(_buildScreen(_user(hasPassword: true), repo: repo));
      await tester.pump();
      await tester.pump();

      await tester.tap(
          find.widgetWithText(ElevatedButton, 'Delete My Account'));
      await tester.pump();

      expect(
          find.text('Please enter your password to continue.'), findsOneWidget);
      expect(repo.deleteCalled, isFalse);
    });
  });

  group('DeleteAccountScreen, Google sign-in fails on the device', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    /// Taps the red button that re-authenticates with Google — the only one on a
    /// Google-only account, the one under "OR" beside a password — and passes
    /// the type-to-confirm dialog, which is what starts the Google picker.
    Future<void> deleteWithGoogle(WidgetTester tester) async {
      final button =
          find.widgetWithText(ElevatedButton, l10n.deleteAccountButton).last;
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        l10n.deleteAccountRequiredText,
      );
      await tester.pump();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.deleteAccountConfirmLabel),
      );
      await tester.pumpAndSettle();
    }

    Future<void> pumpScreen(
      WidgetTester tester,
      User user,
      FakeGoogleSignIn google,
      _RecordingRepo repo,
    ) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_buildScreen(user, repo: repo, google: google));
      await tester.pumpAndSettle();
    }

    testWidgets(
        'Given an account with a password and Google, '
        'When Google sign-in cannot run on the device, '
        'Then the screen sends them to their password and deletes nothing',
        (tester) async {
      final google =
          FakeGoogleSignIn(error: const GoogleSignInUnavailableException());
      final repo = _RecordingRepo();
      await pumpScreen(
          tester, _user(hasPassword: true, hasGoogle: true), google, repo);

      await deleteWithGoogle(tester);

      expect(google.idTokenRequests, 1);
      expect(find.text(l10n.googleSignInUnavailableUsePassword), findsOneWidget);
      expect(find.text(l10n.deleteAccountGenericError), findsNothing);
      expect(repo.deleteCalled, isFalse);
    });

    testWidgets(
        'Given an account with no password, '
        'When Google sign-in cannot run on the device, '
        'Then the screen names the web page that deletes it, without a scheme',
        (tester) async {
      final google =
          FakeGoogleSignIn(error: const GoogleSignInUnavailableException());
      final repo = _RecordingRepo();
      await pumpScreen(tester, _user(hasPassword: false), google, repo);

      await deleteWithGoogle(tester);

      final page = Uri.parse(kDeleteAccountPageUrl);
      final address = '${page.authority}${page.path}';
      expect(address, endsWith('/delete-account'));
      expect(
        find.text(l10n.googleSignInUnavailableDeleteInBrowser(address)),
        findsOneWidget,
      );
      expect(find.textContaining('://'), findsNothing);
      expect(repo.deleteCalled, isFalse);
    });

    testWidgets(
        'Given a sign-in cut off part-way, '
        'When the person deletes with Google, '
        'Then the screen says it was interrupted and deletes nothing',
        (tester) async {
      final google =
          FakeGoogleSignIn(error: const GoogleSignInInterruptedException());
      final repo = _RecordingRepo();
      await pumpScreen(tester, _user(hasPassword: false), google, repo);

      await deleteWithGoogle(tester);

      expect(find.text(l10n.googleSignInInterrupted), findsOneWidget);
      expect(repo.deleteCalled, isFalse);
    });
  });
}
