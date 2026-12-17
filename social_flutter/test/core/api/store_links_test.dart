// test/core/api/store_links_test.dart — where the web app's Download sends a
// visitor: their own store once the server says it is live, otherwise the
// homepage's download section, which shows a computer the store buttons and
// tells a phone its store is coming soon. The same rule as every download
// button on the site (social_api app_links.store_links).

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/api/store_links.dart';

const _play =
    'https://play.google.com/store/apps/details?id=com.ismailkarroud.ntripi';
const _appStore = 'https://apps.apple.com/app/id1234567890';
const _both = StoreLinks(playStore: _play, appStore: _appStore);

void main() {
  final home = Uri.parse(kGetTheAppUrl);

  test(
    'Given the share host, Then the homepage\'s download section is its '
    '#get-the-app, the server\'s GET_THE_APP_PATH',
    () => expect(kGetTheAppUrl, '$kShareBaseUrl/#get-the-app'),
  );

  group('downloadUrlFor', () {
    test(
      'Given both stores are live, When an Android visitor asks, '
      'Then Google Play',
      () => expect(downloadUrlFor(TargetPlatform.android, _both), Uri.parse(_play)),
    );

    test(
      'Given both stores are live, When an iPhone or iPad visitor asks, '
      'Then the App Store',
      () => expect(downloadUrlFor(TargetPlatform.iOS, _both), Uri.parse(_appStore)),
    );

    test(
      'Given only the other platform\'s store is live, When a phone asks, '
      'Then the homepage, never the other store',
      () {
        const playOnly = StoreLinks(playStore: _play);
        expect(downloadUrlFor(TargetPlatform.iOS, playOnly), home);
        const appStoreOnly = StoreLinks(appStore: _appStore);
        expect(downloadUrlFor(TargetPlatform.android, appStoreOnly), home);
      },
    );

    test('Given no store is live, When a phone asks, Then the homepage', () {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        expect(
          downloadUrlFor(platform, const StoreLinks()),
          home,
          reason: '$platform',
        );
      }
    });

    test(
      'Given both stores are live, When a computer asks, '
      'Then the homepage, which offers both',
      () {
        for (final platform in [
          TargetPlatform.macOS,
          TargetPlatform.windows,
          TargetPlatform.linux,
          TargetPlatform.fuchsia,
        ]) {
          expect(downloadUrlFor(platform, _both), home, reason: '$platform');
        }
      },
    );

    test(
      'Given a listing that is not an https URL with a host, '
      'When an Android visitor asks, Then the homepage, '
      'as the server\'s startup check requires',
      () {
        for (final url in [
          'http://play.google.com/store/apps/details?id=x',
          'javascript:alert(1)',
          'https://',
          '/store',
          'not a url',
          '   ',
        ]) {
          expect(
            downloadUrlFor(TargetPlatform.android, StoreLinks(playStore: url)),
            home,
            reason: url,
          );
        }
      },
    );

    test(
      'Given a listing with spaces around it, When an Android visitor asks, '
      'Then the listing itself',
      () => expect(
        downloadUrlFor(
          TargetPlatform.android,
          const StoreLinks(playStore: '  $_play\n'),
        ),
        Uri.parse(_play),
      ),
    );
  });

  test(
    'Given web/index.html, Then it declares both tags the browser reader '
    'looks for',
    () {
      // The backend writes the URLs into them (_SPAStaticFiles); a missing tag
      // would leave Download on the homepage for good, with nothing failing.
      final index = File('web/index.html').readAsStringSync();
      for (final name in [kPlayStoreMetaName, kAppStoreMetaName]) {
        expect(index, contains('<meta name="$name" content="">'), reason: name);
      }
    },
  );

  test(
    'Given a device, When the links are read, Then both are empty: '
    'there is no index.html',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final links = container.read(storeLinksProvider);

      expect(links.playStore, isEmpty);
      expect(links.appStore, isEmpty);
    },
  );
}
