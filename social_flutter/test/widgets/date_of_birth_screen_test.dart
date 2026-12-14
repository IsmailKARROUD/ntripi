// test/widgets/date_of_birth_screen_test.dart
//
// DateOfBirthScreen (/settings/date-of-birth): the account's date and where it
// came from, the request it sends, the warning a date under 16 needs first,
// the request waiting for a moderator, withdrawing it, and the last decision.
// The repository is a fake that records every call; nothing reaches a network.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/features/profile/data/profile_repository.dart';
import 'package:ntripi/features/profile/domain/dob_correction.dart';
import 'package:ntripi/features/profile/presentation/date_of_birth_screen.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/shared/widgets/date_of_birth_field.dart';

final _signedUp = DateTime(2000, 1, 1);
final _typo = DateTime(2001, 3, 12);
final _today = DateTime.now();
final _child = DateTime(_today.year - 10, 6, 15);

User _user({String source = 'self'}) => User(
      id: 'user-1',
      username: 'amina',
      displayName: 'Amina',
      email: 'amina@example.com',
      isPrivate: false,
      followersCount: 0,
      followingCount: 0,
      hasPassword: true,
      createdAt: DateTime(2024),
      dateOfBirth: _signedUp,
      dobSource: source,
    );

class _FakeMyProfile extends MyProfileNotifier {
  _FakeMyProfile(this._u);
  final User _u;
  @override
  Future<User> build() async => _u;
}

class _FakeRepo extends ProfileRepository {
  _FakeRepo(this.user, {this.latest, this.refusal}) : super(Dio());
  final User user;
  DobCorrection? latest;
  final DioException? refusal;
  final requests = <Map<String, Object?>>[];
  int withdrawals = 0;

  @override
  Future<User> getMyProfile({bool forceRefresh = false}) async => user;

  @override
  Future<DobCorrection?> getDobCorrection() async => latest;

  @override
  Future<DobCorrection> requestDobCorrection({
    required DateTime dateOfBirth,
    required bool confirmUnderMinimumAge,
    required String lang,
  }) async {
    requests.add({
      'date_of_birth': dateOfBirth,
      'confirm_under_minimum_age': confirmUnderMinimumAge,
      'lang': lang,
    });
    final failure = refusal;
    if (failure != null) throw failure;
    return latest = DobCorrection(
      requestedDate: dateOfBirth,
      underMinimumAge: !DateOfBirthField.isOldEnough(dateOfBirth),
      status: DobCorrectionStatus.pending,
      createdAt: DateTime.utc(2026, 12, 14, 10),
    );
  }

  @override
  Future<void> cancelDobCorrection() async {
    withdrawals++;
    latest = null;
  }
}

DioException _refused(String code, int status) {
  final options = RequestOptions(path: '/users/me/dob-correction');
  return DioException(
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {'code': code, 'detail': 'refused'},
    ),
  );
}

Widget _screen(User user, _FakeRepo repo, {double? textScale}) {
  FlutterSecureStorage.setMockInitialValues({});
  return ProviderScope(
    overrides: [
      myProfileProvider.overrideWith(() => _FakeMyProfile(user)),
      profileRepositoryProvider.overrideWithValue(repo),
      isOnlineProvider.overrideWith((ref) => Stream.value(true)),
    ],
    child: MaterialApp(
      builder: textScale == null
          ? null
          : (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const DateOfBirthScreen(),
    ),
  );
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(DateOfBirthScreen)))!;

/// What the date picker hands the field once a day is chosen.
Future<void> _pick(WidgetTester tester, DateTime day) async {
  tester.widget<DateOfBirthField>(find.byType(DateOfBirthField)).onChanged(day);
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view first: below the fold a tap lands on nothing.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'When the screen opens, Then it shows the date, where it came from, '
      'and the form', (tester) async {
    final user = _user(source: 'google');
    await tester.pumpWidget(_screen(user, _FakeRepo(user)));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    expect(find.text('January 1, 2000'), findsOneWidget);
    expect(find.text(l10n.dobSourceGoogle), findsOneWidget);
    expect(find.text(l10n.dobCorrectionIntro), findsOneWidget);
    expect(find.byType(DateOfBirthField), findsOneWidget);
    expect(find.text(l10n.dobCorrectionSubmit), findsOneWidget);
  });

  testWidgets(
      'When a new date is sent, Then the request carries it and the screen '
      'shows it waiting for a moderator', (tester) async {
    final user = _user();
    final repo = _FakeRepo(user);
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _pick(tester, _typo);
    await _tapVisible(tester, find.text(l10n.dobCorrectionSubmit));

    expect(repo.requests, [
      {'date_of_birth': _typo, 'confirm_under_minimum_age': false, 'lang': 'en'},
    ]);
    expect(find.text(l10n.dobCorrectionPendingTitle), findsOneWidget);
    expect(find.text(l10n.dobCorrectionPendingBody('March 12, 2001')), findsOneWidget);
    expect(find.text(l10n.dobCorrectionWithdraw), findsOneWidget);
    expect(find.byType(DateOfBirthField), findsNothing);
  });

  testWidgets('When the date picked is the current one, Then nothing is sent',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user);
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _pick(tester, _signedUp);
    await _tapVisible(tester, find.text(l10n.dobCorrectionSubmit));

    expect(find.text(l10n.apiErrorDobSameAsCurrent), findsOneWidget);
    expect(repo.requests, isEmpty);
  });

  testWidgets(
      'Given a date under 16, Then the warning comes first; Cancel sends '
      'nothing, Send anyway sends it confirmed', (tester) async {
    final user = _user();
    final repo = _FakeRepo(user);
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    // The field itself lets a date under 16 through: the warning decides.
    await _pick(tester, _child);
    expect(find.text(l10n.registerDobTooYoung(kMinimumAge)), findsNothing);

    await _tapVisible(tester, find.text(l10n.dobCorrectionSubmit));
    expect(find.text(l10n.dobCorrectionUnderageBody(kMinimumAge, kUnderageErasureDays)),
        findsOneWidget);
    await tester.tap(find.text(l10n.cancel).last);
    await tester.pumpAndSettle();
    expect(repo.requests, isEmpty);

    await _tapVisible(tester, find.text(l10n.dobCorrectionSubmit));
    await tester.tap(find.text(l10n.dobCorrectionUnderageSend));
    await tester.pumpAndSettle();
    expect(repo.requests.single['confirm_under_minimum_age'], isTrue);
    expect(find.text(l10n.dobCorrectionPendingUnderage(kMinimumAge)), findsOneWidget);
  });

  testWidgets(
      'Given a request waiting, When it is withdrawn, Then the form comes back',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user,
        latest: DobCorrection(
          requestedDate: _typo,
          underMinimumAge: false,
          status: DobCorrectionStatus.pending,
          createdAt: DateTime.utc(2026, 12, 14, 10),
        ));
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _tapVisible(tester, find.text(l10n.dobCorrectionWithdraw));
    expect(find.text(l10n.dobCorrectionWithdrawConfirm('March 12, 2001')), findsOneWidget);
    await tester.tap(find.text(l10n.dobCorrectionWithdraw).last);
    await tester.pumpAndSettle();

    expect(repo.withdrawals, 1);
    expect(find.text(l10n.dobCorrectionWithdrawn), findsOneWidget);
    expect(find.byType(DateOfBirthField), findsOneWidget);
  });

  for (final (status, said) in [
    (DobCorrectionStatus.approved, 'approved'),
    (DobCorrectionStatus.declined, 'declined'),
  ]) {
    testWidgets('Given the last request was $said, Then the form says so',
        (tester) async {
      final user = _user(source: status == DobCorrectionStatus.approved ? 'corrected' : 'self');
      final repo = _FakeRepo(user,
          latest: DobCorrection(
            requestedDate: _typo,
            underMinimumAge: false,
            status: status,
            createdAt: DateTime.utc(2026, 12, 13, 10),
            decidedAt: DateTime.utc(2026, 12, 14, 12),
          ));
      await tester.pumpWidget(_screen(user, repo));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester);

      expect(
        find.text(status == DobCorrectionStatus.approved
            ? l10n.dobCorrectionLastApproved('December 14, 2026')
            : l10n.dobCorrectionLastDeclined('December 14, 2026')),
        findsOneWidget,
      );
      expect(find.byType(DateOfBirthField), findsOneWidget);
    });
  }

  testWidgets(
      'When the server says the daily limit is reached, '
      'Then the screen says so in its own words and stays on the form',
      (tester) async {
    final user = _user();
    final repo = _FakeRepo(user, refusal: _refused('dob_correction_limited', 429));
    await tester.pumpWidget(_screen(user, repo));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await _pick(tester, _typo);
    await _tapVisible(tester, find.text(l10n.dobCorrectionSubmit));

    expect(find.text(l10n.apiErrorDobCorrectionLimited), findsOneWidget);
    expect(find.byType(DateOfBirthField), findsOneWidget);
  });

  for (final waiting in [false, true]) {
    testWidgets(
        'On a phone with large text, the screen lays out without overflow '
        '(${waiting ? 'a request waiting' : 'the form'})', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final user = _user();
      final repo = _FakeRepo(user,
          latest: waiting
              ? DobCorrection(
                  requestedDate: _child,
                  underMinimumAge: true,
                  status: DobCorrectionStatus.pending,
                  createdAt: DateTime.utc(2026, 12, 14, 10),
                )
              : null);

      await tester.pumpWidget(_screen(user, repo, textScale: 1.5));
      await tester.pumpAndSettle();

      // An overflow is reported as an exception, which fails the test.
      expect(tester.takeException(), isNull);
      expect(find.byType(DateOfBirthScreen), findsOneWidget);
    });
  }
}
