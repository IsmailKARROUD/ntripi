// features/feed/providers/feed_providers.dart — Riverpod state for the public
// discovery feed.
//
// Providers:
//   feedSortProvider — current sort mode (Top / Recent). Watched by FeedNotifier
//                      so flipping the toggle re-fetches page 0 automatically.
//   feedProvider     — paginated list of FeedItem with infinite scroll. It
//                      also watches the app language: cards carry titles
//                      translated into it, so a language change re-fetches.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/providers/locale_provider.dart';
import 'package:ntripi/core/providers/reload_keeps_content.dart';
import 'package:ntripi/features/feed/data/feed_repository.dart';
import 'package:ntripi/features/feed/domain/feed_item.dart';

/// Feed sort mode. The [value] is the literal sent to the backend `sort` param.
enum FeedSort {
  recent('recent'),
  top('top');

  final String value;
  const FeedSort(this.value);
}

class FeedSortNotifier extends Notifier<FeedSort> {
  // The feed opens on Top, the best-rated trips first (the owner's choice,
  // 2026-12-14). An empty Top says so and stays: no quiet fallback to Recent.
  @override
  FeedSort build() => FeedSort.top;

  void set(FeedSort sort) => state = sort;
}

final feedSortProvider =
    NotifierProvider<FeedSortNotifier, FeedSort>(FeedSortNotifier.new);

class FeedNotifier extends AsyncNotifier<List<FeedItem>>
    with ReloadKeepsContent<List<FeedItem>> {
  int _offset = 0;
  bool _hasMore = true;
  bool _loadingMore = false;

  /// Whether another page may exist — drives the trailing load-more indicator.
  bool get hasMore => _hasMore;

  @override
  Future<List<FeedItem>> build() async {
    // Watching the sort provider means changing it re-runs build() on this same
    // notifier instance, re-fetching page 0 and resetting the offset for free.
    final sort = ref.watch(feedSortProvider);
    // In the URL, not Accept-Language: the HTTP cache keys on the URL, so one
    // cached page per language rather than one language served to all.
    final lang = ref.watch(localeProvider.select((l) => l.languageCode));
    final first = await ref
        .read(feedRepositoryProvider)
        .getFeed(sort: sort.value, offset: 0, lang: lang);
    _offset = first.length;
    _hasMore = first.length == kFeedPageSize;
    return first;
  }

  /// Append the next page. No-op while a load is in flight or the end is reached.
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore) return;
    final current = state.value;
    if (current == null) return;
    _loadingMore = true;
    try {
      final sort = ref.read(feedSortProvider);
      final next = await ref.read(feedRepositoryProvider).getFeed(
            sort: sort.value,
            offset: _offset,
            lang: ref.read(localeProvider).languageCode,
          );
      if (!ref.mounted) return; // disposed mid-request (logout)
      // A sort change or refresh rebuilt the list under this request; its page
      // belongs to the old one.
      if (!identical(state.value, current)) return;
      _offset += next.length;
      _hasMore = next.length == kFeedPageSize;
      // One trip published between pages shifts every row down one, so the
      // next page repeats the last card — skip ids already shown.
      final seen = {for (final item in current) item.itinerary.id};
      state = AsyncData([
        ...current,
        ...next.where((item) => !seen.contains(item.itinerary.id)),
      ]);
    } catch (_) {
      // Called unawaited from the scroll listener, where a throw is an
      // unhandled error; the rows shown stay, and the next scroll retries.
    } finally {
      _loadingMore = false;
    }
  }

  /// Pull-to-refresh / retry — re-fetch page 0, bypassing the HTTP cache. The
  /// cards stay on screen while it reloads.
  Future<ReloadFailure?> refresh() async {
    // Offline: keep cached AsyncData — a forced refresh could only degrade it.
    if (!isOnlineNowRef(ref)) return null;
    return reloadKeepingContent(
      () => ref.read(feedRepositoryProvider).getFeed(
            sort: ref.read(feedSortProvider).value,
            offset: 0,
            lang: ref.read(localeProvider).languageCode,
            forceRefresh: true,
          ),
      // Paging restarts only with the page shown: a dropped or failed reload
      // leaves the loaded pages, and their offset, as they were.
      onApply: (first) {
        _offset = first.length;
        _hasMore = first.length == kFeedPageSize;
      },
    );
  }
}

final feedProvider =
    AsyncNotifierProvider<FeedNotifier, List<FeedItem>>(() => FeedNotifier());
