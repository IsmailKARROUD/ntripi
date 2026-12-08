// test/support/fake_google_sign_in.dart
//
// The Google plugin cannot run under test, so a screen gets this through
// `googleSignInServiceProvider` (login, the verify-email banner, the delete
// screen). It answers the way `GoogleSignInService.obtainIdToken` does: an ID
// token, null when the person closes the picker, or the exception the real
// service throws for a failure.

import 'package:ntripi/core/auth/google_signin_service.dart';

class FakeGoogleSignIn implements GoogleSignInService {
  FakeGoogleSignIn({this.idToken = 'id-token', this.error});

  /// What the picker hands back; null is the person closing it.
  final String? idToken;

  /// Thrown instead of an answer: `GoogleSignInUnavailableException`,
  /// `GoogleSignInInterruptedException`, or anything else for a failure the
  /// service does not recognise.
  final Object? error;

  int idTokenRequests = 0;
  int birthdayPrompts = 0;

  @override
  Future<String?> obtainIdToken() async {
    idTokenRequests++;
    final failure = error;
    if (failure != null) throw failure;
    return idToken;
  }

  /// Null is the ordinary outcome of a declined scope, and it keeps a test off
  /// the People API; the prompt having been shown is what gets counted.
  @override
  Future<String?> obtainBirthdayAccessToken() async {
    birthdayPrompts++;
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
