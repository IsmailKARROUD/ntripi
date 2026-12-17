// test/core/api/api_error_codes_test.dart
//
// A code with no case here falls through to the server's English `detail` in
// every locale. These three were translated in all six .arb files long before
// anything mapped them.

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/api/api_error_codes.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/l10n/app_localizations_en.dart';
import 'package:ntripi/l10n/app_localizations_fr.dart';

void main() {
  final en = AppLocalizationsEn();

  test('the signup age-gate codes are localized', () {
    expect(localizedApiError('underage', en), en.errorUnderage);
    expect(localizedApiError('dob_required', en), en.errorDobRequired);
  });

  test('the email-change codes are localized', () {
    expect(localizedApiError('email_same_as_current', en),
        en.apiErrorEmailSameAsCurrent);
    expect(localizedApiError('email_change_limited', en),
        en.apiErrorEmailChangeLimited);
  });

  test('the date-of-birth correction codes are localized', () {
    expect(localizedApiError('dob_not_declared', en), en.apiErrorDobNotDeclared);
    expect(localizedApiError('dob_same_as_current', en), en.apiErrorDobSameAsCurrent);
    expect(localizedApiError('underage_confirmation_required', en),
        en.apiErrorUnderageConfirmationRequired);
    expect(localizedApiError('dob_correction_limited', en),
        en.apiErrorDobCorrectionLimited);
  });

  test('a Google account mismatch on delete is localized', () {
    expect(localizedApiError('google_account_mismatch', en),
        en.apiErrorGoogleAccountMismatch);
  });

  group('google_email_unverified, an account already uses the Google address',
      () {
    for (final lang in ['en', 'fr', 'es', 'de', 'ar', 'zh']) {
      test(
          'Given a reader in "$lang", '
          'When the code is localized, '
          'Then they get their own string, which names the way through', () {
        final l10n = lookupAppLocalizations(Locale(lang));

        final message = localizedApiError('google_email_unverified', l10n);

        expect(message, l10n.apiErrorGoogleEmailUnverified);
        // The server's English detail is what an unmapped code would show.
        expect(
          message,
          isNot('This email is already registered. Sign in with your password.'),
        );
        if (lang != 'en') {
          expect(message, isNot(en.apiErrorGoogleEmailUnverified));
        }
        // It names the way through: verifying the address with Google.
        expect(message, contains('Google'));
      });
    }
  });

  test('another locale gets its own string, not the English one', () {
    final fr = AppLocalizationsFr();
    expect(localizedApiError('underage', fr), fr.errorUnderage);
    expect(fr.errorUnderage, isNot(en.errorUnderage));
  });

  group('email_unavailable, the address of an erased suspended account', () {
    // How each language would give the reason away, if a rewording ever did.
    const giveaways = {
      'en': ['suspend', 'banned', 'blocked'],
      'fr': ['suspendu', 'banni', 'bloqué'],
      'es': ['suspendid', 'bloquead', 'expulsad'],
      'de': ['gesperrt', 'sperre', 'blockiert'],
      'ar': ['موقوف', 'حظر', 'محظور'],
      'zh': ['停用', '封', '屏蔽'],
    };

    for (final lang in giveaways.keys) {
      test(
          'Given a reader in "$lang", '
          'When the code is localized, '
          'Then they get their own string and no reason', () {
        final l10n = lookupAppLocalizations(Locale(lang));

        final message = localizedApiError('email_unavailable', l10n);

        expect(message, l10n.apiErrorEmailUnavailable);
        expect(message, isNotEmpty);
        if (lang != 'en') expect(message, isNot(en.apiErrorEmailUnavailable));
        // Anyone can type anyone's address at sign-up: the message must not
        // tell them that person was suspended.
        for (final word in giveaways[lang]!) {
          expect(message!.toLowerCase(), isNot(contains(word)));
        }
      });
    }
  });

  test('an unknown code still returns null so the caller can fall back', () {
    expect(localizedApiError('no_such_code', en), isNull);
  });
}
