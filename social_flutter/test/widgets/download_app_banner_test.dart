// test/widgets/download_app_banner_test.dart — the web app's Download banner.
//
// Download always shows and always has somewhere to go: the visitor's own
// store once the server says it is live (the two tags it writes into
// index.html, overridden here), otherwise the homepage's download section.
// Until 2026-12-09 the button appeared only for a build given
// ANDROID_DOWNLOAD_URL, which production never was, so it never showed.
// url_launcher is heard on its method channel, which is what it uses under
// `flutter test`.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/api/store_links.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/download_app_banner.dart';

const _play =
    'https://play.google.com/store/apps/details?id=com.ismailkarroud.ntripi';
const _launcher = MethodChannel('plugins.flutter.io/url_launcher');

/// The banner with [links] as the page was served, and every URL handed to
/// url_launcher.
Future<List<String>> _pump(
  WidgetTester tester, {
  StoreLinks links = const StoreLinks(playStore: _play),
  VoidCallback? onDismiss,
}) async {
  final launched = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_launcher, (
    call,
  ) async {
    if (call.method == 'launch') {
      launched.add((call.arguments as Map)['url'] as String);
      return true;
    }
    return null;
  });
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _launcher,
      null,
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [storeLinksProvider.overrideWithValue(links)],
      child: MaterialApp(
        theme: buildNtripiTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DownloadAppBanner(onDismiss: onDismiss ?? () {}),
        ),
      ),
    ),
  );
  return launched;
}

Future<void> _tapDownload(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'Download'));
  await tester.pump();
}

void main() {
  testWidgets(
    'on Android, Download opens Google Play',
    (tester) async {
      final launched = await _pump(tester);
      await _tapDownload(tester);
      expect(launched, [_play]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'on an iPhone, Download opens the homepage until the App Store is live',
    (tester) async {
      final launched = await _pump(tester);
      await _tapDownload(tester);
      expect(launched, [kGetTheAppUrl]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'on a computer, Download opens the homepage, which offers both stores',
    (tester) async {
      final launched = await _pump(tester);
      await _tapDownload(tester);
      expect(launched, [kGetTheAppUrl]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'with no store live, Download still shows and opens the homepage',
    (tester) async {
      final launched = await _pump(tester, links: const StoreLinks());
      expect(find.widgetWithText(TextButton, 'Download'), findsOneWidget);
      await _tapDownload(tester);
      expect(launched, [kGetTheAppUrl]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('✕ dismisses the banner', (tester) async {
    var dismissed = 0;
    await _pump(tester, onDismiss: () => dismissed++);
    await tester.tap(find.byIcon(Icons.close));
    expect(dismissed, 1);
  });
}
