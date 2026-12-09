// test/widgets/login_sign_in_options_test.dart
//
// The login screen offers only the sign-ins that work: Google, and email with a
// password. Until 2026-12-09 an Apple device also got "Continue with Apple",
// which only showed a "Coming soon" snackbar — the placeholder App Review
// rejects (Guideline 2.1). Sign in with Apple comes back as a working flow or
// not at all: docs/backlog.md, "Sign in with Apple".

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/auth/google_signin_service.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/auth/data/auth_repository.dart';
import 'package:ntripi/features/auth/presentation/login_screen.dart';
import 'package:ntripi/features/auth/providers/auth_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';

import '../support/fake_google_sign_in.dart';

Future<AppLocalizations> _pumpLogin(WidgetTester tester) async {
  FlutterSecureStorage.setMockInitialValues({});
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(AuthRepository(Dio(), Dio())),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        googleSignInServiceProvider.overrideWithValue(FakeGoogleSignIn()),
      ],
      child: MaterialApp(
        theme: buildNtripiTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LoginScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return lookupAppLocalizations(const Locale('en'));
}

void main() {
  // null is the host: the old button keyed on dart:io's Platform, which under
  // `flutter test` is the machine running it — on a Mac, it was drawn. The two
  // overrides catch a button keyed on defaultTargetPlatform instead.
  for (final platform in [null, TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets(
        'offers Google and email sign-in, and nothing for Apple '
        '(${platform?.name ?? 'host platform'})', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        final l10n = await _pumpLogin(tester);

        expect(find.text(l10n.loginContinueWithProvider('Google')),
            findsOneWidget);
        expect(find.text(l10n.loginOrWithEmail), findsOneWidget);
        expect(find.textContaining('Apple'), findsNothing);
        expect(find.byIcon(Icons.apple), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }
}
