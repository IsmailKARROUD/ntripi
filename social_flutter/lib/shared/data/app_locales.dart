import 'dart:ui' show Locale;

import 'package:ntripi/l10n/app_localizations.dart';

/// A UI language the app ships translations for.
///
/// No flag: a language is no one country's (English, Arabic, Spanish and French
/// are each spoken in many) — every list names it in its own words instead.
class AppLocale {
  final String code;

  /// Native/self name — fallback label when [localeLabel] can't resolve one.
  final String nativeLabel;

  const AppLocale({
    required this.code,
    required this.nativeLabel,
  });
}

/// Single source of truth for the app's supported UI languages.
/// Keep in sync with the l10n .arb files (main.dart wires supportedLocales
/// from AppLocalizations.supportedLocales, so no separate list to update).
const List<AppLocale> kAppLocales = [
  AppLocale(code: 'en', nativeLabel: 'English'),
  AppLocale(code: 'fr', nativeLabel: 'Français'),
  AppLocale(code: 'ar', nativeLabel: 'العربية'),
  AppLocale(code: 'es', nativeLabel: 'Español'),
  AppLocale(code: 'de', nativeLabel: 'Deutsch'),
  AppLocale(code: 'zh', nativeLabel: '简体中文'),
];

/// Codes only — for membership checks (e.g. system-locale fallback).
final Set<String> kAppLocaleCodes = {for (final l in kAppLocales) l.code};

/// The first of the device's languages ([preferred], most wanted first) that
/// the app ships, else English — the order the website's `resolve_lang` walks
/// Accept-Language in, so a shared link's page and the sign-in screen after it
/// speak the same language.
Locale firstSupportedLocale(Iterable<Locale> preferred) {
  for (final locale in preferred) {
    if (kAppLocaleCodes.contains(locale.languageCode)) {
      return Locale(locale.languageCode);
    }
  }
  return const Locale('en');
}

/// Localized display name for a UI-language [code], falling back to English.
String localeLabel(AppLocalizations l10n, String code) => switch (code) {
      'fr' => l10n.languageFrench,
      'ar' => l10n.languageArabic,
      'es' => l10n.languageSpanish,
      'de' => l10n.languageGerman,
      'zh' => l10n.languageChinese,
      _ => l10n.languageEnglish,
    };
