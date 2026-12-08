// core/auth/google_signin_service.dart — thin wrapper over google_sign_in v7.
//
// Isolating the plugin here keeps the repository and most of the login screen
// free of plugin types (and unit-testable). The v7 API differs sharply from v6:
// a singleton (GoogleSignIn.instance), a one-time initialize(), synchronous
// supportsAuthenticate()/authentication, and authenticate() replacing signIn().

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:ntripi/core/api/api_endpoints.dart';

/// Google's sensitive scope for reading the profile birthday. Sensitive means
/// the OAuth client must pass Google's verification review before non-test
/// users can grant it; until then this call fails and the consent sheet is
/// what collects the date.
const String kGoogleBirthdayScope =
    'https://www.googleapis.com/auth/user.birthday.read';

/// The app's way to the service — the login screen, the verify-email banner
/// and the delete-account screen. A provider because the Google plugin cannot
/// run under test: this is how a widget test drives the Google flow.
final googleSignInServiceProvider = Provider<GoogleSignInService>(
  (ref) => GoogleSignInService.instance,
);

/// Google sign-in cannot run on this device — the plugin's
/// `providerConfigurationError`, "the underlying auth SDK is unavailable or
/// misconfigured". On Android, Credential Manager found no provider: Google
/// Play services is missing, turned off or older than 23.08 (the floor of
/// androidx.credentials 1.6.0), or the device does not support Credential
/// Manager. On iOS, a keychain or device-management (EMM) error. Trying again
/// cannot help, so a screen names another way in instead of "try again".
class GoogleSignInUnavailableException implements Exception {
  const GoogleSignInUnavailableException();
}

/// Google sign-in stopped part-way — the plugin's `interrupted`. On Android,
/// Play services reports a network error (status 7) or a dropped connection to
/// itself (status 20) this way. Trying again usually works.
class GoogleSignInInterruptedException implements Exception {
  const GoogleSignInInterruptedException();
}

/// Writes a failed Google sign-in to the device log: the plugin's code and
/// Google's own words. Most failures reach the screen as a generic "try again",
/// so without this a misconfiguration (a wrong client ID, an unregistered
/// signing key) left no trace anywhere. A cancel is the person's choice, not a
/// failure, and is not logged. `details` is left out — only the code and the
/// description, neither of which names the account.
void logGoogleSignInFailure(Object error) {
  if (error is GoogleSignInException) {
    if (error.code == GoogleSignInExceptionCode.canceled) return;
    debugPrint('Google sign-in failed: ${error.code.name}: '
        '${error.description ?? 'no description'}');
    return;
  }
  debugPrint('Google sign-in failed: $error');
}

class GoogleSignInService {
  GoogleSignInService._();
  static final GoogleSignInService instance = GoogleSignInService._();

  Future<void>? _initFuture;

  /// initialize() must run exactly once before any auth call — cache the future
  /// so concurrent callers share a single initialization.
  Future<void> ensureInitialized() {
    return _initFuture ??= GoogleSignIn.instance.initialize(
      // serverClientId = the web/server OAuth client id; makes the issued ID
      // token's `aud` equal the backend audience. Null when not configured.
      // Must be null on web — the plugin asserts serverClientId == null there
      // (web reads its client id from index.html's google-signin-client_id
      // meta tag, and the issued credential is already aud=web-client-id).
      serverClientId: kIsWeb || kGoogleServerClientId.isEmpty
          ? null
          : kGoogleServerClientId,
    );
  }

  /// Interactive authenticate() is supported on mobile/desktop but NOT on web —
  /// there the rendered button + [authenticationEvents] stream is used instead.
  bool get supportsInteractiveAuth =>
      GoogleSignIn.instance.supportsAuthenticate();

  /// Auth event stream — the web rendered-button flow reads the ID token from
  /// the emitted sign-in event.
  Stream<GoogleSignInAuthenticationEvent> get authenticationEvents =>
      GoogleSignIn.instance.authenticationEvents;

  /// Run the interactive Google sign-in (mobile/desktop) and return the ID
  /// token to POST to the backend. Returns null when the user cancels.
  ///
  /// Throws [GoogleSignInUnavailableException] when this device cannot run
  /// Google sign-in and [GoogleSignInInterruptedException] when it stopped
  /// part-way; anything else is rethrown as it came. Every failure but a
  /// cancel is logged first ([logGoogleSignInFailure]).
  Future<String?> obtainIdToken() async {
    try {
      await ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      _lastAccount = account;
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      // Cancellation isn't an error worth surfacing to the user.
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      logGoogleSignInFailure(e);
      switch (e.code) {
        case GoogleSignInExceptionCode.providerConfigurationError:
          throw const GoogleSignInUnavailableException();
        case GoogleSignInExceptionCode.interrupted:
          throw const GoogleSignInInterruptedException();
        default:
          rethrow;
      }
    } catch (e) {
      logGoogleSignInFailure(e);
      rethrow;
    }
  }

  /// The account from the most recent authenticate(), kept so the birthday
  /// scope can be requested against the SAME account. GoogleSignIn.instance
  /// .authorizationClient is built with a null user, so on a device with
  /// several Google accounts it can mint a token for the wrong one; the
  /// account-scoped client cannot.
  GoogleSignInAccount? _lastAccount;

  /// An OAuth access token for the birthday scope, or null if we cannot get
  /// one — the user declined the consent screen, the platform has no scoped
  /// client (web), or the plugin threw.
  ///
  /// Null is an ORDINARY outcome, not an error: the caller then asks for the
  /// date of birth directly. Call this only once the server has said the token
  /// means a signup — prompting for a sensitive scope on every sign-in would
  /// nag every returning Google user forever.
  Future<String?> obtainBirthdayAccessToken() async {
    await ensureInitialized();
    final client =
        _lastAccount?.authorizationClient ?? GoogleSignIn.instance.authorizationClient;
    try {
      final authz = await client.authorizeScopes([kGoogleBirthdayScope]);
      return authz.accessToken;
    } on GoogleSignInException {
      return null;
    } catch (_) {
      // Web in particular can reject the scoped-token flow outright; the
      // consent sheet covers it.
      return null;
    }
  }
}
