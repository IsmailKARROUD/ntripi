// core/api/store_links.dart — where the web app's Download sends a visitor.
//
// The store listings are server settings (PLAY_STORE_URL, APP_STORE_URL), the
// same ones every download button on the site follows. The backend writes them
// into two <meta> tags of web/index.html at serve time (social_api main.py
// _SPAStaticFiles, app_links.web_app_store_meta), so launch day for a store is
// a variable change: no rebuild, and the web app never disagrees with the site.
// The tags are read in a browser (store_links_web.dart); a phone has no
// index.html and reads nothing (store_links_io.dart).

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/api/api_endpoints.dart';

import 'package:ntripi/core/api/store_links_io.dart'
    if (dart.library.js_interop) 'package:ntripi/core/api/store_links_web.dart';

/// The two tags' names — a contract with social_api's
/// `app_links.PLAY_STORE_META` / `APP_STORE_META` and with web/index.html.
/// Change all three in the same commit.
const kPlayStoreMetaName = 'ntripi-play-store-url';
const kAppStoreMetaName = 'ntripi-app-store-url';

/// The homepage's download section — social_api's `app_links.GET_THE_APP_PATH`.
/// The page decides there: a phone's own live store, the store buttons on a
/// computer, otherwise a message that the app is coming soon to that store.
const kGetTheAppUrl = '$kShareBaseUrl/#get-the-app';

/// The store listings the server configured; empty means not live yet.
@immutable
class StoreLinks {
  const StoreLinks({this.playStore = '', this.appStore = ''});

  final String playStore;
  final String appStore;
}

/// What the page was served with — read once; tests override it.
final storeLinksProvider = Provider<StoreLinks>((ref) => readStoreLinks());

/// Where Download sends a visitor on [platform]: their own store once it is
/// live, otherwise the homepage's download section — the share pages' rule.
/// A computer always goes to the homepage, which offers both stores.
Uri downloadUrlFor(TargetPlatform platform, StoreLinks links) {
  final store = switch (platform) {
    TargetPlatform.android => links.playStore,
    TargetPlatform.iOS => links.appStore,
    _ => '',
  };
  final uri = Uri.tryParse(store.trim());
  // Only an https listing, as the server's startup check requires.
  if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) return uri;
  return Uri.parse(kGetTheAppUrl);
}
