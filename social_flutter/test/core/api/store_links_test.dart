// test/core/api/store_links_test.dart — where the web app's Download sends a
// visitor: their own store once the server says it is live, otherwise the
// homepage's download section, which decides for a computer and keeps the
// waitlist for a store not yet live. The same rule as every download button on
// the site (social_api app_links.store_links).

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

  test('the homepage section is the server\'s WAITLIST_PATH', () {
    expect(kGetTheAppUrl, '$kShareBaseUrl/#get-the-app');
  });

  group('a phone goes to its own store once it is live', () {
    test('Android: Google Play', () {
      expect(downloadUrlFor(TargetPlatform.android, _both), Uri.parse(_play));
    });

    test('iPhone and iPad: the App Store', () {
      expect(downloadUrlFor(TargetPlatform.iOS, _both), Uri.parse(_appStore));
    });

    test('never the other platform\'s store', () {
      const playOnly = StoreLinks(playStore: _play);
      expect(downloadUrlFor(TargetPlatform.iOS, playOnly), home);
      const appStoreOnly = StoreLinks(appStore: _appStore);
      expect(downloadUrlFor(TargetPlatform.android, appStoreOnly), home);
    });
  });

  test('a store not yet live sends a phone to the homepage', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      expect(downloadUrlFor(platform, const StoreLinks()), home, reason: '$platform');
    }
  });

  test('a computer always goes to the homepage, which offers both stores', () {
    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.fuchsia,
    ]) {
      expect(downloadUrlFor(platform, _both), home, reason: '$platform');
    }
  });

  test('only an https listing counts, as the server\'s startup check requires', () {
    for (final url in [
      'http://play.google.com/store/apps/details?id=x',
      'javascript:alert(1)',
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
  });

  test('web/index.html declares both tags the browser reader looks for', () {
    // The backend writes the URLs into them (_SPAStaticFiles); a missing tag
    // would leave Download on the homepage for good, with nothing failing.
    final index = File('web/index.html').readAsStringSync();
    for (final name in [kPlayStoreMetaName, kAppStoreMetaName]) {
      expect(index, contains('<meta name="$name" content="">'), reason: name);
    }
  });

  test('on a device nothing is read: there is no index.html', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final links = container.read(storeLinksProvider);
    expect(links.playStore, isEmpty);
    expect(links.appStore, isEmpty);
  });
}
