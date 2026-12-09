// core/api/store_links_web.dart — the store links in a browser: the two
// <meta> tags the backend fills in index.html. A missing tag reads as empty,
// which sends Download to the homepage's download section.

import 'package:ntripi/core/api/store_links.dart';
import 'package:web/web.dart' as web;

StoreLinks readStoreLinks() => StoreLinks(
      playStore: _meta(kPlayStoreMetaName),
      appStore: _meta(kAppStoreMetaName),
    );

String _meta(String name) {
  try {
    return web.document
            .querySelector('meta[name="$name"]')
            ?.getAttribute('content') ??
        '';
  } catch (_) {
    return '';
  }
}
