// features/follows/presentation/follow_list_screen.dart
//
// Tabbed Followers / Following screen — Editorial redesign.
// Opens on the Followers tab when type == FollowListType.followers,
// and on the Following tab otherwise.
//
// Followers tab:
//   · "FOLLOW REQUESTS" section (only on own profile, when requests exist)
//     with Confirm / Decline inline action buttons.
//   · "ALL FOLLOWERS" section — on own profile, a Remove pill per row.
//
// Following tab:
//   · "PEOPLE YOU FOLLOW" section — on own profile, a Following pill per row
//     that unfollows.
//
// Both sections use card-grouped rows with avatar-initials fallback.

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/destructive_actions.dart';
import 'package:ntripi/features/follows/presentation/follow_actions.dart';
import 'package:ntripi/features/follows/providers/follow_provider.dart';
import 'package:ntripi/features/profile/presentation/open_profile.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/shared/models/follow.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/content_column.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';
import 'package:ntripi/shared/widgets/reload_report.dart';

enum FollowListType { followers, following }

class FollowListScreen extends ConsumerStatefulWidget {
  final String userId;
  final FollowListType type;
  final String profileBaseRoute;

  const FollowListScreen({
    super.key,
    required this.userId,
    required this.type,
    this.profileBaseRoute = '/profile',
  });

  @override
  ConsumerState<FollowListScreen> createState() =>
      _FollowListScreenState();
}

class _FollowListScreenState extends ConsumerState<FollowListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex:
          widget.type == FollowListType.followers ? 0 : 1,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final followersAsync =
        ref.watch(followersProvider(widget.userId));
    final followingAsync =
        ref.watch(followingProvider(widget.userId));

    // Determine if this is the current user's own list.
    final myProfile = ref.watch(myProfileProvider).value;
    final isOwnProfile = myProfile?.id == widget.userId;

    // Pending requests — only relevant when viewing own profile.
    final pendingRequests = isOwnProfile
        ? ref.watch(followRequestsProvider).value ?? []
        : <FollowRequestItem>[];

    // Tab labels show the profile's totals: the loaded list is only the pages
    // fetched so far, so its length undercounts anyone past the first page.
    final profile = isOwnProfile
        ? myProfile
        : ref.watch(userProfileProvider(widget.userId)).value;
    final followerCount =
        profile?.followersCount ?? followersAsync.value?.length ?? 0;
    final followingCount =
        profile?.followingCount ?? followingAsync.value?.length ?? 0;

    // Handle for the top-bar title.
    final handle = isOwnProfile
        ? (myProfile?.handle ?? '')
        : ref
                .watch(userProfileProvider(widget.userId))
                .value
                ?.handle ??
            '';

    return Scaffold(
      backgroundColor: nt.surface,
      body: ContentColumn(
          child: Column(
            children: [
              // ── Top bar ───────────────────────────────────────────
              SafeArea(
                bottom: false,
                child: _TopBar(handle: handle),
              ),

              // ── Tab bar ───────────────────────────────────────────
              Container(
                color: nt.sand,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: nt.forest,
                  indicatorWeight: 2.5,
                  labelColor: nt.forest,
                  unselectedLabelColor: nt.text2,
                  labelStyle: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                  dividerColor: nt.border,
                  tabs: [
                    Tab(text: AppLocalizations.of(context)!.followersTabLabel(followerCount)),
                    Tab(text: AppLocalizations.of(context)!.followingTabLabel(followingCount)),
                  ],
                ),
              ),

              // ── Tab content ───────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Followers
                    RefreshIndicator(
                      // Awaited: unawaited, the spinner ended at once while
                      // the lists were still on their way.
                      onRefresh: () => reportReloads(context, [
                        ref
                            .read(followersProvider(widget.userId).notifier)
                            .refresh(),
                        if (isOwnProfile)
                          ref.read(followRequestsProvider.notifier).refresh(),
                      ]),
                      child: _LoadMoreOnScroll(
                        onNearEnd: () => ref
                            .read(followersProvider(widget.userId).notifier)
                            .loadMore(),
                        child: _FollowersTab(
                          followersAsync: followersAsync,
                          hasMore: ref
                              .read(followersProvider(widget.userId).notifier)
                              .hasMore,
                          pendingRequests: pendingRequests,
                          isOwnProfile: isOwnProfile,
                          onUserTap: (id) => openProfile(context, id,
                              base: widget.profileBaseRoute),
                        ),
                      ),
                    ),
                    // Following
                    RefreshIndicator(
                      onRefresh: () => reportReloads(context, [
                        ref
                            .read(followingProvider(widget.userId).notifier)
                            .refresh(),
                      ]),
                      child: _LoadMoreOnScroll(
                        onNearEnd: () => ref
                            .read(followingProvider(widget.userId).notifier)
                            .loadMore(),
                        child: _FollowingTab(
                          followingAsync: followingAsync,
                          hasMore: ref
                              .read(followingProvider(widget.userId).notifier)
                              .hasMore,
                          isOwnProfile: isOwnProfile,
                          onUserTap: (id) => openProfile(context, id,
                              base: widget.profileBaseRoute),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Top bar
// ═══════════════════════════════════════════════════════════════════════════

class _TopBar extends StatelessWidget {
  final String handle;
  const _TopBar({required this.handle});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: nt.bark,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Text(
              handle.isNotEmpty ? handle : '',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: nt.bark,
                letterSpacing: -0.2,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.search_rounded),
            color: nt.bark,
            onPressed: null,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Followers tab
// ═══════════════════════════════════════════════════════════════════════════

class _FollowersTab extends ConsumerWidget {
  final AsyncValue<List<FollowerListItem>> followersAsync;
  final bool hasMore;
  final List<FollowRequestItem> pendingRequests;
  final bool isOwnProfile;
  final ValueChanged<String> onUserTap;

  const _FollowersTab({
    required this.followersAsync,
    this.hasMore = false,
    required this.pendingRequests,
    required this.isOwnProfile,
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    return followersAsync.when(
      loading: () =>
          const Center(child: NTripiSkeleton()),
      error: (error, _) => _PrivateListPlaceholder(
          message: extractErrorMessage(error, AppLocalizations.of(context)!)),
      data: (followers) => ListView(
        padding:
            const EdgeInsets.only(bottom: 80),
        children: [
          // Pending requests (own profile only)
          if (isOwnProfile && pendingRequests.isNotEmpty) ...[
            SectionLabel(
              icon: Icons.hourglass_empty_rounded,
              label: AppLocalizations.of(context)!.followRequestsSectionLabel(pendingRequests.length),
              color: nt.amber,
            ),
            SectionCard(
              children: [
                for (var i = 0; i < pendingRequests.length; i++)
                  _PendingRequestRow(
                    request: pendingRequests[i],
                    isLast: i == pendingRequests.length - 1,
                  ),
              ],
            ),
          ],

          // All followers
          if (followers.isNotEmpty) ...[
            SectionLabel(
              icon: Icons.group_rounded,
              label: AppLocalizations.of(context)!.allFollowersSection,
            ),
            SectionCard(
              children: [
                for (var i = 0; i < followers.length; i++)
                  _UserRow(
                    user: followers[i],
                    isLast: i == followers.length - 1,
                    onTap: () => onUserTap(followers[i].id),
                    trailing: isOwnProfile
                        ? _RowActionPill(
                            key: Key('removeFollower_${followers[i].id}'),
                            label: l10n.removeFollowerButton,
                            semanticLabel: l10n
                                .removeFollowerSemantics(followers[i].username),
                            run: (context, ref, onConfirmed) =>
                                confirmAndRemoveFollower(
                              context,
                              ref,
                              userId: followers[i].id,
                              username: followers[i].username,
                              onConfirmed: onConfirmed,
                            ),
                          )
                        : null,
                  ),
              ],
            ),
            if (hasMore) const _NextPageLoader(),
          ] else if (pendingRequests.isEmpty)
            _EmptyListPlaceholder(
              message: AppLocalizations.of(context)!.noFollowersYet,
              icon: Icons.group_outlined,
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Following tab
// ═══════════════════════════════════════════════════════════════════════════

class _FollowingTab extends StatelessWidget {
  final AsyncValue<List<FollowerListItem>> followingAsync;
  final bool hasMore;
  final bool isOwnProfile;
  final ValueChanged<String> onUserTap;

  const _FollowingTab({
    required this.followingAsync,
    this.hasMore = false,
    required this.isOwnProfile,
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return followingAsync.when(
      loading: () =>
          const Center(child: NTripiSkeleton()),
      error: (error, _) => _PrivateListPlaceholder(
          message: extractErrorMessage(error, AppLocalizations.of(context)!)),
      data: (following) {
        if (following.isEmpty) {
          return _EmptyListPlaceholder(
            message: AppLocalizations.of(context)!.notFollowingAnyone,
            icon: Icons.person_add_outlined,
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            SectionLabel(
              icon: Icons.person_rounded,
              label: AppLocalizations.of(context)!.peopleYouFollow,
            ),
            SectionCard(
              children: [
                for (var i = 0; i < following.length; i++)
                  _UserRow(
                    user: following[i],
                    isLast: i == following.length - 1,
                    onTap: () => onUserTap(following[i].id),
                    trailing: isOwnProfile
                        ? _RowActionPill(
                            key: Key('unfollow_${following[i].id}'),
                            label: l10n.followingButton,
                            semanticLabel:
                                l10n.unfollowSemantics(following[i].username),
                            run: (context, ref, onConfirmed) =>
                                confirmAndUnfollow(
                              context,
                              ref,
                              userId: following[i].id,
                              username: following[i].username,
                              onConfirmed: onConfirmed,
                            ),
                          )
                        : null,
                  ),
              ],
            ),
            if (hasMore) const _NextPageLoader(),
          ],
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Paging
// ═══════════════════════════════════════════════════════════════════════════

/// Asks for the next page as a tab's list nears its end. A listener rather than
/// a ScrollController: each TabBarView page owns its own scrollable.
class _LoadMoreOnScroll extends StatelessWidget {
  final VoidCallback onNearEnd;
  final Widget child;

  const _LoadMoreOnScroll({required this.onNearEnd, required this.child});

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // depth 0 only: the TabBarView's own horizontal scroll must not page.
        if (notification.depth == 0 &&
            notification.metrics.axis == Axis.vertical &&
            notification.metrics.extentAfter < 400) {
          onNearEnd();
        }
        return false;
      },
      child: child,
    );
  }
}

class _NextPageLoader extends StatelessWidget {
  const _NextPageLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(child: NTripiRingLoader(size: 36)),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Row widgets
// ═══════════════════════════════════════════════════════════════════════════

class _UserRow extends StatelessWidget {
  final FollowerListItem user;
  final bool isLast;
  final VoidCallback onTap;

  /// Takes the chevron's place — the own-list action pill. The rest of the
  /// row still opens the profile.
  final Widget? trailing;

  const _UserRow({
    required this.user,
    required this.isLast,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final displayName = user.displayName ?? '@${user.username}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 12),
            child: Row(
              children: [
                AvatarInitials(
                    name: displayName,
                    avatarUrl: user.avatarUrl,
                    userId: null), // the row opens the profile
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              displayName,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: nt.bark,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                          if (user.isPrivate) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.lock_rounded,
                                size: 13, color: nt.text3),
                          ],
                        ],
                      ),
                      Text(
                        '@${user.username}',
                        style: TextStyle(
                            fontSize: 12,
                            color: nt.text2,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ] else
                  Icon(Icons.chevron_right,
                      size: 18, color: nt.text3),
              ],
            ),
          ),
        ),
        if (!isLast)
          Container(
              height: 1,
              margin: const EdgeInsetsDirectional.only(start: 70),
              color: nt.border),
      ],
    );
  }
}

/// Own-list row action — Remove on Followers, Following on Following. Runs a
/// confirm-then-request flow and shows a spinner from confirmation until it
/// settles. Success needs no state here: the list drops the row itself.
class _RowActionPill extends ConsumerStatefulWidget {
  final String label;
  final String semanticLabel;

  /// The confirm-then-request flow. Calls `onConfirmed` once the user agrees —
  /// the moment the spinner starts.
  final Future<bool> Function(
      BuildContext context, WidgetRef ref, VoidCallback onConfirmed) run;

  const _RowActionPill({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.run,
  });

  @override
  ConsumerState<_RowActionPill> createState() => _RowActionPillState();
}

class _RowActionPillState extends ConsumerState<_RowActionPill> {
  bool _busy = false;

  Future<void> _tap() async {
    await widget.run(context, ref, () {
      if (mounted) setState(() => _busy = true);
    });
    // On success the row leaves the list in the same frame, so this reset is
    // never seen; after a failure or a cancel it brings the pill back.
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_busy) return const NTripiRingLoader(size: 20);
    return OfflineGate(
      builder: (_) => _ActionPill(
        label: widget.label,
        semanticLabel: widget.semanticLabel,
        filled: false,
        onTap: _tap,
      ),
    );
  }
}

// Pending follow-request row — Confirm + Decline buttons inline.
class _PendingRequestRow extends ConsumerStatefulWidget {
  final FollowRequestItem request;
  final bool isLast;

  const _PendingRequestRow(
      {required this.request, required this.isLast});

  @override
  ConsumerState<_PendingRequestRow> createState() =>
      _PendingRequestRowState();
}

class _PendingRequestRowState
    extends ConsumerState<_PendingRequestRow> {
  bool _loading = false;

  Future<void> _accept() async {
    setState(() => _loading = true);
    try {
      await ref
          .read(followRequestsProvider.notifier)
          .acceptRequest(widget.request.followId);
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e, AppLocalizations.of(context)!))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decline() async {
    final l10n = AppLocalizations.of(context)!;
    // Tier 2: the requester is never told they were declined, so a mis-tap
    // can only be fixed by asking them to send a new request.
    final confirmed = await confirmDestructiveAction(
      context: context,
      icon: Icons.person_remove_rounded,
      title: l10n.declineRequestTitle,
      message: l10n.declineRequestMessage(widget.request.username),
      confirmLabel: l10n.declineRequestConfirm,
    );
    if (!confirmed || !mounted) return;

    setState(() => _loading = true);
    try {
      await ref
          .read(followRequestsProvider.notifier)
          .rejectRequest(widget.request.followId);
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e, AppLocalizations.of(context)!))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final r = widget.request;
    final displayName = r.displayName ?? '@${r.username}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // A look at the requester before answering.
              AvatarInitials(
                  name: displayName,
                  avatarUrl: r.avatarUrl,
                  userId: r.followerId),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wraps: only the photo opens the profile, so the whole
                    // name is read here.
                    Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: nt.bark,
                        letterSpacing: -0.1,
                      ),
                    ),
                    Text(
                      '@${r.username}',
                      style: TextStyle(
                          fontSize: 12,
                          color: nt.text2,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (_loading)
                const NTripiRingLoader(size: 20)
              else
                OfflineGate(
                  builder: (_) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ActionPill(
                          key: Key('confirmRequest_${widget.request.followId}'),
                          label: AppLocalizations.of(context)!.confirmButton,
                          filled: true,
                          onTap: _accept),
                      const SizedBox(width: 6),
                      _ActionPill(
                        key: Key('declineRequest_${widget.request.followId}'),
                        icon: Icons.close_rounded,
                        filled: false,
                        onTap: _decline,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (!widget.isLast)
          Container(
              height: 1,
              margin: const EdgeInsetsDirectional.only(start: 70),
              color: nt.border),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Small building blocks
// ═══════════════════════════════════════════════════════════════════════════

class _ActionPill extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final bool filled;
  final VoidCallback onTap;

  /// What a screen reader announces instead of [label], when the visible word
  /// alone is ambiguous in a list ("Remove" — remove whom?).
  final String? semanticLabel;

  const _ActionPill({
    super.key,
    this.label,
    this.icon,
    required this.filled,
    required this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    // onPrimary, not white — the filled chip lightens in dark mode
    final onFill = Theme.of(context).colorScheme.onPrimary;
    // One button node with its own tap action: a bare GestureDetector reads
    // as plain text, not as something that can be pressed.
    return Semantics(
      container: true,
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: filled ? nt.forest : Colors.transparent,
            borderRadius: BorderRadius.circular(NtripiRadius.button),
            border: filled
                ? null
                : Border.all(color: nt.border, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon,
                    size: 16,
                    color: filled ? onFill : nt.bark),
              if (label != null)
                Text(
                  label!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: filled ? onFill : nt.bark,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Error / private-list placeholder.
class _PrivateListPlaceholder extends StatelessWidget {
  final String message;
  const _PrivateListPlaceholder({required this.message});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline_rounded,
              size: 48, color: nt.text3),
          const SizedBox(height: 8),
          Text(message,
              style: TextStyle(color: nt.text2),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// Empty state.
class _EmptyListPlaceholder extends StatelessWidget {
  final String message;
  final IconData icon;
  const _EmptyListPlaceholder(
      {required this.message, required this.icon});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: nt.text3),
          const SizedBox(height: 8),
          Text(message,
              style: TextStyle(color: nt.text2)),
        ],
      ),
    );
  }
}
