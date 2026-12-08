// test/widgets/google_sign_in_failures_test.dart
//
// A failed Google sign-in says what happened and what to do next, on each screen
// that offers Google (docs/features/google-sign-in.md):
//
//   - the device cannot run Google sign-in → the other way in on that screen
//     (on login email and password, or Google in a browser at the web app's
//     address; the verification email on the banner);
//   - the sign-in was interrupted → check the connection and try again;
//   - Google has not verified an address an Ntripi account already uses
//     (409 `google_email_unverified`) → verify it with Google, or the other way
//     in — in the reader's language, never the server's English `detail`;
//   - any other failure → the generic "try again", as before.
//
// The delete-account screen's cases are in delete_account_screen_test.dart.

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/auth/google_signin_service.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/auth/data/auth_repository.dart';
import 'package:ntripi/features/auth/presentation/login_screen.dart';
import 'package:ntripi/features/auth/providers/auth_provider.dart';
import 'package:ntripi/features/profile/presentation/widgets/verify_email_banner.dart';
import 'package:ntripi/l10n/app_localizations.dart';

import '../support/fake_google_sign_in.dart';

/// What the server sends with the refusal — installed builds show it, this one
/// must not.
const _serverDetail =
    'This email is already registered. Sign in with your password.';

/// Answers every Google post the way the server answers an address an account
/// already uses when Google has not verified it. Nothing here signs anyone in:
/// these tests are about the person who never gets that far.
class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(Dio(), Dio());

  int googlePosts = 0;

  @override
  Future<AuthResult> loginWithGoogle({
    required String idToken,
    bool tosAccepted = false,
    DateTime? dateOfBirth,
    String? googleAccessToken,
  }) async {
    googlePosts++;
    final options = RequestOptions(path: kGoogleAuthEndpoint);
    throw DioException(
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 409,
        data: {'detail': _serverDetail, 'code': 'google_email_unverified'},
      ),
      type: DioExceptionType.badResponse,
    );
  }
}

Future<AppLocalizations> _pump(
  WidgetTester tester,
  Widget home, {
  required FakeGoogleSignIn google,
  required _FakeAuthRepository repo,
  String lang = 'en',
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        googleSignInServiceProvider.overrideWithValue(google),
      ],
      child: MaterialApp(
        theme: buildNtripiTheme(),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return lookupAppLocalizations(Locale(lang));
}

/// The banner as the profile shows it: inside a Scaffold, whose messenger
/// carries its snackbars.
const _banner = Scaffold(
  body: Padding(padding: EdgeInsets.all(16), child: VerifyEmailBanner()),
);

void main() {
  group('LoginScreen, Continue with Google fails', () {
    Future<void> continueWithGoogle(WidgetTester tester, AppLocalizations l10n) async {
      await tester.tap(find.text(l10n.loginContinueWithProvider('Google')));
      await tester.pumpAndSettle();
    }

    testWidgets(
        'Given a device that cannot run Google sign-in, '
        'When the person continues with Google, '
        'Then the screen sends them to email and password, or to Google in a '
        'browser at the web app, and nothing is posted', (tester) async {
      final repo = _FakeAuthRepository();
      final l10n = await _pump(
        tester,
        const LoginScreen(),
        google: FakeGoogleSignIn(error: const GoogleSignInUnavailableException()),
        repo: repo,
      );

      await continueWithGoogle(tester, l10n);

      // An account created with Google has no password: the browser is its
      // way in, named as a reader types it.
      final app = Uri.parse(kWebAppUrl);
      final address = '${app.authority}${app.path}';
      expect(address, endsWith('/app'));
      expect(find.text(l10n.googleSignInUnavailableLogin(address)), findsOneWidget);
      expect(find.textContaining('://'), findsNothing);
      expect(find.text(l10n.errorGenericRetry), findsNothing);
      expect(repo.googlePosts, 0);
    });

    testWidgets(
        'Given a sign-in cut off part-way, '
        'When the person continues with Google, '
        'Then the screen says it was interrupted and to check the connection',
        (tester) async {
      final repo = _FakeAuthRepository();
      final l10n = await _pump(
        tester,
        const LoginScreen(),
        google: FakeGoogleSignIn(error: const GoogleSignInInterruptedException()),
        repo: repo,
      );

      await continueWithGoogle(tester, l10n);

      expect(find.text(l10n.googleSignInInterrupted), findsOneWidget);
      expect(find.text(l10n.errorGenericRetry), findsNothing);
      expect(repo.googlePosts, 0);
    });

    testWidgets(
        'Given a failure the app has no words for, '
        'When the person continues with Google, '
        'Then the generic retry message shows, as before', (tester) async {
      final repo = _FakeAuthRepository();
      final l10n = await _pump(
        tester,
        const LoginScreen(),
        google: FakeGoogleSignIn(
          error: const GoogleSignInException(
            code: GoogleSignInExceptionCode.unknownError,
          ),
        ),
        repo: repo,
      );

      await continueWithGoogle(tester, l10n);

      expect(find.text(l10n.errorGenericRetry), findsOneWidget);
      expect(repo.googlePosts, 0);
    });

    for (final lang in ['en', 'fr']) {
      testWidgets(
          'Given an unverified Google address an account already uses, '
          'and a reader in "$lang", '
          'When the server refuses with google_email_unverified, '
          'Then they are told to verify it with Google or use their password, '
          'in their language', (tester) async {
        final repo = _FakeAuthRepository();
        final l10n = await _pump(
          tester,
          const LoginScreen(),
          google: FakeGoogleSignIn(),
          repo: repo,
          lang: lang,
        );

        await continueWithGoogle(tester, l10n);

        expect(find.text(l10n.apiErrorGoogleEmailUnverified), findsOneWidget);
        expect(find.text(_serverDetail), findsNothing);
        expect(repo.googlePosts, 1);
      });
    }
  });

  group('VerifyEmailBanner, Verify with Google fails', () {
    Future<void> verifyWithGoogle(WidgetTester tester, AppLocalizations l10n) async {
      await tester.tap(find.text(l10n.verifyEmailButton));
      await tester.pumpAndSettle();
    }

    testWidgets(
        'Given a device that cannot run Google sign-in, '
        'When the person taps Verify with Google, '
        'Then the banner sends them to the verification email', (tester) async {
      final repo = _FakeAuthRepository();
      final l10n = await _pump(
        tester,
        _banner,
        google: FakeGoogleSignIn(error: const GoogleSignInUnavailableException()),
        repo: repo,
      );

      await verifyWithGoogle(tester, l10n);

      expect(find.text(l10n.googleSignInUnavailableVerify), findsOneWidget);
      expect(repo.googlePosts, 0);
      // The way it names is right there, ready again.
      final resend = tester.widget<TextButton>(
        find.widgetWithText(TextButton, l10n.resendVerificationButton),
      );
      expect(resend.onPressed, isNotNull);
    });

    testWidgets(
        'Given a sign-in cut off part-way, '
        'When the person taps Verify with Google, '
        'Then the banner says it was interrupted', (tester) async {
      final repo = _FakeAuthRepository();
      final l10n = await _pump(
        tester,
        _banner,
        google: FakeGoogleSignIn(error: const GoogleSignInInterruptedException()),
        repo: repo,
      );

      await verifyWithGoogle(tester, l10n);

      expect(find.text(l10n.googleSignInInterrupted), findsOneWidget);
      expect(repo.googlePosts, 0);
    });

    testWidgets(
        'Given Google has not verified the address, '
        'When the server refuses with google_email_unverified, '
        'Then the banner says so in words for someone already signed in, '
        'not the sign-in screen\'s', (tester) async {
      final repo = _FakeAuthRepository();
      final l10n = await _pump(
        tester,
        _banner,
        google: FakeGoogleSignIn(),
        repo: repo,
        lang: 'de',
      );

      await verifyWithGoogle(tester, l10n);

      expect(find.text(l10n.verifyEmailGoogleUnverified), findsOneWidget);
      expect(find.text(l10n.apiErrorGoogleEmailUnverified), findsNothing);
      expect(find.text(_serverDetail), findsNothing);
      expect(repo.googlePosts, 1);
    });
  });
}
