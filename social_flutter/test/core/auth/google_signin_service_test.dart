// test/core/auth/google_signin_service_test.dart
//
// `GoogleSignInService.obtainIdToken` is where a failed Google sign-in is
// classified, so every screen words it the same way:
//
//   - `providerConfigurationError` (Android: no usable Google Play services;
//     iOS: a keychain or device-management error) → GoogleSignInUnavailable;
//   - `interrupted` (Android: a network error or a dropped connection to Play
//     services) → GoogleSignInInterrupted;
//   - a cancel → null, and nothing logged — it was the person's choice;
//   - anything else → rethrown as it came.
//
// Every failure but a cancel goes to the device log with Google's code and
// words, the only trace a misconfiguration leaves.
//
// The plugin is driven through a fake `GoogleSignInPlatform`: the real one needs
// a device. The service is a singleton that initialises the plugin once, so the
// fake is installed once and told per test how to fail.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:ntripi/core/auth/google_signin_service.dart';

class _FakeGooglePlatform extends GoogleSignInPlatform {
  /// What `authenticate` throws; null answers with an account.
  Object? failure;

  @override
  Future<void> init(InitParameters params) async {}

  @override
  Future<AuthenticationResults?>? attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) =>
      null;

  @override
  bool supportsAuthenticate() => true;

  @override
  Future<AuthenticationResults> authenticate(AuthenticateParameters params) async {
    final thrown = failure;
    if (thrown != null) throw thrown;
    return const AuthenticationResults(
      user: GoogleSignInUserData(email: 'traveller@example.com', id: 'g-1'),
      authenticationTokens: AuthenticationTokenData(idToken: 'id-token-1'),
    );
  }

  @override
  bool authorizationRequiresUserInteraction() => false;

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async =>
      null;

  @override
  Future<ServerAuthorizationTokenData?> serverAuthorizationTokensForScopes(
    ServerAuthorizationTokensForScopesParameters params,
  ) async =>
      null;

  @override
  Future<void> signOut(SignOutParams params) async {}

  @override
  Future<void> disconnect(DisconnectParams params) async {}
}

GoogleSignInException _failure(GoogleSignInExceptionCode code) =>
    GoogleSignInException(code: code, description: 'from the fake platform');

void main() {
  final platform = _FakeGooglePlatform();
  final logged = <String>[];
  late DebugPrintCallback originalDebugPrint;

  setUpAll(() => GoogleSignInPlatform.instance = platform);

  setUp(() {
    platform.failure = null;
    logged.clear();
    originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => logged.add(message ?? '');
  });

  tearDown(() => debugPrint = originalDebugPrint);

  final service = GoogleSignInService.instance;

  test(
      'Given Google signs the person in, '
      'When the ID token is asked for, '
      'Then it is returned and nothing is logged', () async {
    expect(await service.obtainIdToken(), 'id-token-1');
    expect(logged, isEmpty);
  });

  test(
      'Given a device that cannot run Google sign-in (providerConfigurationError), '
      'When the ID token is asked for, '
      'Then GoogleSignInUnavailableException is thrown and the code is logged',
      () async {
    platform.failure =
        _failure(GoogleSignInExceptionCode.providerConfigurationError);

    await expectLater(
      service.obtainIdToken(),
      throwsA(isA<GoogleSignInUnavailableException>()),
    );
    expect(logged, [
      'Google sign-in failed: providerConfigurationError: from the fake platform',
    ]);
  });

  test(
      'Given a sign-in cut off part-way (interrupted), '
      'When the ID token is asked for, '
      'Then GoogleSignInInterruptedException is thrown and the code is logged',
      () async {
    platform.failure = _failure(GoogleSignInExceptionCode.interrupted);

    await expectLater(
      service.obtainIdToken(),
      throwsA(isA<GoogleSignInInterruptedException>()),
    );
    expect(logged, ['Google sign-in failed: interrupted: from the fake platform']);
  });

  test(
      'Given the person closes the picker (canceled), '
      'When the ID token is asked for, '
      'Then null comes back and nothing is logged', () async {
    platform.failure = _failure(GoogleSignInExceptionCode.canceled);

    expect(await service.obtainIdToken(), isNull);
    expect(logged, isEmpty);
  });

  for (final code in [
    GoogleSignInExceptionCode.unknownError,
    GoogleSignInExceptionCode.clientConfigurationError,
    GoogleSignInExceptionCode.uiUnavailable,
  ]) {
    test(
        'Given a failure the app has no words for (${code.name}), '
        'When the ID token is asked for, '
        'Then it is rethrown as it came and logged with its code', () async {
      final failure = _failure(code);
      platform.failure = failure;

      await expectLater(service.obtainIdToken(), throwsA(same(failure)));
      expect(logged, ['Google sign-in failed: ${code.name}: from the fake platform']);
    });
  }

  test(
      'Given the plugin throws something that is not a GoogleSignInException, '
      'When the ID token is asked for, '
      'Then it is rethrown as it came and logged', () async {
    final failure = StateError('the plugin broke');
    platform.failure = failure;

    await expectLater(service.obtainIdToken(), throwsA(same(failure)));
    expect(logged, ['Google sign-in failed: Bad state: the plugin broke']);
  });

  test(
      'Given Google sends no description, '
      'When the failure is logged, '
      'Then the line says so rather than "null"', () {
    logGoogleSignInFailure(
      const GoogleSignInException(code: GoogleSignInExceptionCode.unknownError),
    );
    expect(logged, ['Google sign-in failed: unknownError: no description']);
  });
}
