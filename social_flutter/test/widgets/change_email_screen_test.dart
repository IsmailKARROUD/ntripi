// test/widgets/change_email_screen_test.dart
//
// ChangeEmailScreen (/settings/change-email): the form for a password account
// and for a Google-only one, what it says about Google sign-in ending with the
// change, the request it sends, the change in progress it then shows — both
// addresses waiting, or the 7-day wait — and Cancel. The repository is a fake
// that records every call; nothing reaches a network.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/auth/google_signin_service.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/features/profile/data/profile_repository.dart';
import 'package:ntripi/features/profile/domain/email_change.dart';
import 'package:ntripi/features/profile/presentation/change_email_screen.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';

import '../support/fake_google_sign_in.dart';

User _user({bool hasPassword = true, bool hasGoogle = false}) => User(
      id: 'user-1',
      username: 'amina',
      displayName: 'Amina',
      email: 'amina@example.com',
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

class _FakeRepo extends ProfileRepository {
  _FakeRepo(this.user, {this.change, this.answer, this.refusal}) : super(Dio());
  final User user;
  EmailChange? change;
  final EmailChange? answer;
  final DioException? refusal;
  final requests = <Map<String, Object?>>[];
  int cancels = 0;

  @override
  Future<User> getMyProfile({bool forceRefresh = false}) async => user;

  @override
  Future<EmailChange?> getEmailChange() async => change;

  @override
  Future<EmailChange> requestEmailChange({
    required String newEmail,
    required bool lostOldAddress,
    required String lang,
    String? password,
    String? googleIdToken,
  }) async {
    requests.add({
      'new_email': newEmail,
      'lost_old_address': lostOldAddress,
      'lang': lang,
      'password': password,
      'google_id_token': googleIdToken,
    });
    final failure = refusal;
    if (failure != null) throw failure;
    return change = answer!;
  }

  @override
  Future<void> cancelEmailChange() async {
    cancels++;
    change = null;
  }
}

EmailChange _both() => EmailChange(
      newEmail: 'new@example.com',
      waitMode: false,
      createdAt: DateTime.utc(2026, 12, 13, 10),
      expiresAt: DateTime.utc(2026, 12, 14, 10),
    );

EmailChange _wait() => EmailChange(
      newEmail: 'new@example.com',
      waitMode: true,
      createdAt: DateTime.utc(2026, 12, 13, 10),
      // Noon UTC: the 20th on any test machine from UTC-11 to UTC+11.
      availableAt: DateTime.utc(2026, 12, 20, 12),
    );

DioException _refused(String code, int status) {
  final options = RequestOptions(path: '/users/me/email-change');
  return DioException(
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {'code': code, 'detail': 'refused'},
    ),
  );
}

Widget _screen(User user, _FakeRepo repo,
    {GoogleSignInService? google, Locale? locale, double? textScale}) {
  FlutterSecureStorage.setMockInitialValues({});
  return ProviderScope(
    overrides: [
      myProfileProvider.overrideWith(() => _FakeMyProfile(user)),
      profileRepositoryProvider.overrideWithValue(repo),
      isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      if (google != null) googleSignInServiceProvider.overrideWithValue(google),
    ],
    child: MaterialApp(
      locale: locale,
      // Large text, when a test asks for it: the screen must still lay out.
      builder: textScale == null
          ? null
          : (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ChangeEmailScreen(),
    ),
  );
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(ChangeEmailScreen)))!;

Future<void> _type(WidgetTester tester, String label, String text) =>
    tester.enterText(find.widgetWithText(TextFormField, label), text);

/// Scrolls [finder] into view first: below the fold a tap lands on nothing.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  testWidgets(
      'Given a password account, When the screen opens, '
      'Then it shows the current address, the new address, the switch and the password',
      (tester) async {
    final user = _user();
    await tester.pumpWidget(_screen(user, _FakeRepo(user)));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    expect(find.text('amina@example.com'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, l10n.changeEmailNewLabel), findsOneWidget);
    expect(find.text(l10n.changeEmailLostOld), findsOneWidget);
    expect(find.widgetWithText(TextFormField, l10n.changeEmailPasswordLabel), findsOneWidget);
    expect(find.text(l10n.changeEmailGoogleButton), findsNothing);
  });

  testWidgets(
      'When a new address and the password are sent, '
      'Then the request carries them and both addresses are shown waiting',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, answer: _both());
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _type(tester, l10n.changeEmailNewLabel, ' new@example.com ');
    await _type(tester, l10n.changeEmailPasswordLabel, 'test1234');
    await _tapVisible(tester, find.text(l10n.changeEmailSubmit));
    await tester.pumpAndSettle();

    expect(repo.requests, [
      {
        'new_email': 'new@example.com',
        'lost_old_address': false,
        'lang': 'en',
        'password': 'test1234',
        'google_id_token': null,
      }
    ]);
    expect(find.text(l10n.changeEmailPendingBothTitle), findsOneWidget);
    expect(find.text(l10n.changeEmailOldWaiting), findsOneWidget);
    expect(find.text(l10n.changeEmailNewWaiting), findsOneWidget);
    expect(find.text(l10n.changeEmailCancel), findsOneWidget);
  });

  testWidgets(
      'Given the switch, When sent, '
      'Then the request says the old inbox is lost and the day of the change is shown',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, answer: _wait());
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _type(tester, l10n.changeEmailNewLabel, 'new@example.com');
    await _tapVisible(tester, find.text(l10n.changeEmailLostOld));
    await _type(tester, l10n.changeEmailPasswordLabel, 'test1234');
    await _tapVisible(tester, find.text(l10n.changeEmailSubmit));
    await tester.pumpAndSettle();

    expect(repo.requests.single['lost_old_address'], isTrue);
    expect(find.text(l10n.changeEmailPendingWaitTitle('December 20, 2026')), findsOneWidget);
    expect(find.text(l10n.changeEmailPendingWaitBody('new@example.com')), findsOneWidget);
  });

  testWidgets(
      'Given a change in progress, When Cancel is confirmed, '
      'Then it is cancelled and the form is back',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, change: _both());
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);
    expect(find.text(l10n.changeEmailPendingBothTitle), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, l10n.changeEmailCancel));
    await tester.pumpAndSettle();
    // The dialog: its title and its confirm button share the words.
    await tester.tap(find.text(l10n.changeEmailCancel).last);
    await tester.pumpAndSettle();

    expect(repo.cancels, 1);
    expect(find.text(l10n.changeEmailCancelled), findsOneWidget);
    expect(find.widgetWithText(TextFormField, l10n.changeEmailNewLabel), findsOneWidget);
  });

  testWidgets(
      'Given a Google-only account, Then there is no password field; '
      'When Confirm with Google is tapped, Then the request carries the Google token',
      (tester) async {
    final user = _user(hasPassword: false, hasGoogle: true);
    final repo = _FakeRepo(user, answer: _both());
    final google = FakeGoogleSignIn(idToken: 'fresh-token');
    await tester.pumpWidget(_screen(user, repo, google: google));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);
    expect(find.widgetWithText(TextFormField, l10n.changeEmailPasswordLabel), findsNothing);

    await _type(tester, l10n.changeEmailNewLabel, 'new@example.com');
    await _tapVisible(tester, find.text(l10n.changeEmailGoogleButton));
    await tester.pumpAndSettle();

    expect(google.idTokenRequests, 1);
    expect(repo.requests.single['google_id_token'], 'fresh-token');
    expect(repo.requests.single['password'], isNull);
    expect(find.text(l10n.changeEmailPendingBothTitle), findsOneWidget);
  });

  testWidgets(
      'Given an account with a password and Google, When Confirm with Google is '
      'tapped with the password empty, Then Google is asked, not the password',
      (tester) async {
    final user = _user(hasPassword: true, hasGoogle: true);
    final repo = _FakeRepo(user, answer: _both());
    final google = FakeGoogleSignIn(idToken: 'fresh-token');
    await tester.pumpWidget(_screen(user, repo, google: google));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);
    expect(find.widgetWithText(TextFormField, l10n.changeEmailPasswordLabel), findsOneWidget);

    await _type(tester, l10n.changeEmailNewLabel, 'new@example.com');
    await _tapVisible(tester, find.text(l10n.changeEmailGoogleButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.registerPasswordRequired), findsNothing);
    expect(google.idTokenRequests, 1);
    expect(repo.requests.single['google_id_token'], 'fresh-token');
    expect(repo.requests.single['password'], isNull);
    expect(find.text(l10n.changeEmailPendingBothTitle), findsOneWidget);
  });

  testWidgets(
      'Given a Google-only account on a device without Google sign-in, '
      'Then the screen sends them to the web app and asks nothing',
      (tester) async {
    final user = _user(hasPassword: false, hasGoogle: true);
    final repo = _FakeRepo(user, answer: _both());
    final google = FakeGoogleSignIn(error: const GoogleSignInUnavailableException());
    await tester.pumpWidget(_screen(user, repo, google: google));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _type(tester, l10n.changeEmailNewLabel, 'new@example.com');
    await _tapVisible(tester, find.text(l10n.changeEmailGoogleButton));
    await tester.pumpAndSettle();

    expect(repo.requests, isEmpty);
    expect(find.textContaining('/app'), findsOneWidget);
  });

  // The server ends the Google sign-in with the change: the form says so before
  // the request, with the way back in this account will have.
  for (final (label, hasPassword, hasGoogle) in [
    ('a password account', true, false),
    ('an account with a password and Google', true, true),
    ('a Google-only account', false, true),
  ]) {
    testWidgets(
        'Given $label, Then the form says how Google sign-in ends with the change',
        (tester) async {
      final user = _user(hasPassword: hasPassword, hasGoogle: hasGoogle);
      await tester.pumpWidget(
          _screen(user, _FakeRepo(user), google: FakeGoogleSignIn()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester);

      expect(find.text(l10n.changeEmailGoogleEndsWithPassword),
          hasGoogle && hasPassword ? findsOneWidget : findsNothing);
      expect(find.text(l10n.changeEmailGoogleEndsNoPassword),
          hasGoogle && !hasPassword ? findsOneWidget : findsNothing);
    });
  }

  testWidgets(
      'When the server says the daily limit is reached, '
      'Then the screen says so in its own words and stays on the form',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, refusal: _refused('email_change_limited', 429));
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _type(tester, l10n.changeEmailNewLabel, 'new@example.com');
    await _type(tester, l10n.changeEmailPasswordLabel, 'test1234');
    await _tapVisible(tester, find.text(l10n.changeEmailSubmit));
    await tester.pumpAndSettle();

    expect(find.text(l10n.apiErrorEmailChangeLimited), findsOneWidget);
    expect(find.widgetWithText(TextFormField, l10n.changeEmailNewLabel), findsOneWidget);
  });

  testWidgets(
      'When the server answers email_unavailable, '
      'Then the screen does not speak of creating an account',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, refusal: _refused('email_unavailable', 400));
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _type(tester, l10n.changeEmailNewLabel, 'new@example.com');
    await _type(tester, l10n.changeEmailPasswordLabel, 'test1234');
    await _tapVisible(tester, find.text(l10n.changeEmailSubmit));
    await tester.pumpAndSettle();

    expect(find.text(l10n.changeEmailUnavailable), findsOneWidget);
    expect(find.text(l10n.apiErrorEmailUnavailable), findsNothing);
  });

  testWidgets(
      'When the new address is the current one, '
      'Then the field says so and nothing is sent',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, answer: _both());
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _type(tester, l10n.changeEmailNewLabel, 'Amina@Example.com');
    await _type(tester, l10n.changeEmailPasswordLabel, 'test1234');
    await _tapVisible(tester, find.text(l10n.changeEmailSubmit));
    await tester.pumpAndSettle();

    expect(find.text(l10n.apiErrorEmailSameAsCurrent), findsOneWidget);
    expect(repo.requests, isEmpty);
  });

  testWidgets(
      'Given the 7-day wait in French, Then the day is written the French way',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, change: _wait());
    await tester.pumpWidget(_screen(user, repo, locale: const Locale('fr')));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    expect(find.text(l10n.changeEmailPendingWaitTitle('20 décembre 2026')), findsOneWidget);
  });

  for (final change in [null, _wait()]) {
    testWidgets(
        'On a phone with large text, the screen lays out without overflow '
        '(${change == null ? 'the form, password and Google' : 'the 7-day wait'})',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final user = _user(hasGoogle: true);

      await tester.pumpWidget(_screen(
        user,
        _FakeRepo(user, change: change),
        google: FakeGoogleSignIn(),
        textScale: 1.5,
      ));
      await tester.pumpAndSettle();

      // An overflow is reported as an exception, which fails the test.
      expect(tester.takeException(), isNull);
      expect(find.byType(ChangeEmailScreen), findsOneWidget);
    });
  }
}
