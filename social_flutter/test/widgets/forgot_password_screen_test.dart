// test/widgets/forgot_password_screen_test.dart
//
// "Forgot password?" asks the server for an email in the app's language. The
// request carried the address alone until 2026-12-15, so every reset email
// arrived in English (auth_service.send_password_reset now takes `lang`).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/providers/locale_provider.dart';
import 'package:ntripi/features/auth/data/auth_repository.dart';
import 'package:ntripi/features/auth/presentation/forgot_password_screen.dart';
import 'package:ntripi/features/auth/providers/auth_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';

import '../support/recording_dio.dart';

class _French extends LocaleNotifier {
  @override
  Locale build() => const Locale('fr');
}

void main() {
  testWidgets('the request carries the app language, so the email arrives in it',
      (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    final rec = RecordingDio();
    rec.adapter.onPost(
      kForgotPasswordEndpoint,
      (server) => server.reply(200, {'detail': 'sent'}),
      data: Matchers.any,
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        authRepositoryProvider
            .overrideWithValue(AuthRepository(rec.dio, rec.dio)),
        localeProvider.overrideWith(_French.new),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
      child: const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ForgotPasswordScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
        tester.element(find.byType(ForgotPasswordScreen)))!;

    await tester.enterText(find.byType(TextFormField), 'amina@example.com');
    await tester.tap(find.text(l10n.forgotPasswordSubmit));
    await tester.pumpAndSettle();

    expect(rec.lines, ['POST $kForgotPasswordEndpoint']);
    expect(rec.sent.single.data, {'email': 'amina@example.com', 'lang': 'fr'});
    expect(find.text(l10n.forgotPasswordSentTitle), findsOneWidget);
  });
}
