// test/widgets/download_app_banner_test.dart — the web app's Download banner.
//
// Download always shows and always has somewhere to go: the visitor's own
// store once the server says it is live (the two tags it writes into
// index.html, overridden here), otherwise the homepage's download section.
// Until 2026-12-09 the button appeared only for a build given
// ANDROID_DOWNLOAD_URL, which production never was, so it never showed.
//
// The shell shows the banner only in the web build (kIsWeb, a compile-time
// constant), which `flutter test` never is, so the banner is tested on its own.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/api/store_links.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/download_app_banner.dart';

import '../support/url_launches.dart';

const _play =
    'https://play.google.com/store/apps/details?id=com.ismailkarroud.ntripi';
const _appStore = 'https://apps.apple.com/app/id1234567890';
const _bothLive = StoreLinks(playStore: _play, appStore: _appStore);
const _download = Key('downloadBanner.download');
const _dismiss = Key('downloadBanner.dismiss');

/// The banner in a 360 px browser — the narrowest phone it meets, so a row
/// that no longer fits fails the test — with [links] as the server wrote them
/// into the page.
Future<void> _pump(
  WidgetTester tester, {
  StoreLinks links = const StoreLinks(playStore: _play),
  VoidCallback? onDismiss,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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
}

Future<void> _tapDownload(WidgetTester tester) async {
  await tester.tap(find.byKey(_download));
  await tester.pump();
}

void main() {
  testWidgets(
    'Given Google Play is live, When an Android visitor taps Download, '
    'Then the Play listing opens outside the app',
    (tester) async {
      final launches = recordUrlLaunches();
      await _pump(tester);

      await _tapDownload(tester);

      expect(launches, hasLength(1));
      expect(launches.single.url, Uri.parse(_play));
      // externalApplication: Android's browser hands play.google.com to the
      // Play Store app, where an in-app view would keep it in the page.
      expect(launches.single.inApp, isFalse);
      expect(launches.single.appOnly, isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Given only Google Play is live, When an iPhone visitor taps Download, '
    'Then the homepage\'s download section opens, never Google Play',
    (tester) async {
      final launches = recordUrlLaunches();
      await _pump(tester);

      await _tapDownload(tester);

      expect(launches.map((l) => l.url), [Uri.parse(kGetTheAppUrl)]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Given the App Store is live, When an iPhone visitor taps Download, '
    'Then the App Store listing opens',
    (tester) async {
      final launches = recordUrlLaunches();
      await _pump(tester, links: _bothLive);

      await _tapDownload(tester);

      expect(launches.map((l) => l.url), [Uri.parse(_appStore)]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Given both stores are live, When a computer visitor taps Download, '
    'Then the homepage\'s download section opens, which offers both',
    (tester) async {
      final launches = recordUrlLaunches();
      await _pump(tester, links: _bothLive);

      await _tapDownload(tester);

      expect(launches.map((l) => l.url), [Uri.parse(kGetTheAppUrl)]);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets(
    'Given no store is live yet, When an Android visitor taps Download, '
    'Then the button is there and opens the homepage\'s download section',
    (tester) async {
      final launches = recordUrlLaunches();
      await _pump(tester, links: const StoreLinks());

      expect(
        find.descendant(
          of: find.byKey(_download),
          matching: find.text('Download'),
        ),
        findsOneWidget,
      );
      await _tapDownload(tester);

      expect(launches.map((l) => l.url), [Uri.parse(kGetTheAppUrl)]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Given the banner, When ✕ is tapped, Then it is dismissed and nothing opens',
    (tester) async {
      final launches = recordUrlLaunches();
      var dismissed = 0;
      await _pump(tester, onDismiss: () => dismissed++);

      await tester.tap(find.byKey(_dismiss));
      await tester.pump();

      expect(dismissed, 1);
      expect(launches, isEmpty);
    },
  );
}
