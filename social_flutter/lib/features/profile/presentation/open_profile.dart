// features/profile/presentation/open_profile.dart — the one way a tap on a
// person opens their profile, and the tap target a person's photo wears.
//
// A photo anywhere in the app — a trip's owner, a review, a notification, a
// follow request — opens whose it is (since 2026-12-14). UserAvatar,
// AvatarInitials and OwnerAttributionRow take a required, nullable userId and
// hand it to [OpensProfile]; a null says, at the call site, why this photo
// opens nothing.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';

/// Opens [userId]'s profile.
///
/// Someone else's is pushed over the current screen at [base] — the root-level
/// `/profile`, or `/search/profile` inside the Search tab, which keeps the bar.
///
/// Your own is your Profile tab. `/profile/<own id>` would show a stranger's
/// view of you, with a Follow button the server refuses; and the self profile
/// cannot be stacked over a root-level page, because its settings rows push
/// routes inside the tab shell (the second-shell collision in
/// navigation_ext.dart).
void openProfile(
  BuildContext context,
  String userId, {
  String base = '/profile',
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  // Only a profile already loaded: reading one that is not builds it, a GET.
  final myId = container.exists(myProfileProvider)
      ? container.read(myProfileProvider).value?.id
      : null;
  if (userId == myId) {
    context.go('/profile/me');
  } else {
    unawaited(context.push('$base/$userId'));
  }
}

/// Makes [child] — a person's photo, or their photo with their name beside it —
/// open [userId]'s profile on a tap, through [openProfile].
///
/// A photo alone ([circle]) draws its ripple over itself, where an ink splash
/// underneath would be hidden by the picture. A photo with the name beside it
/// draws a rounded one, as a row does. A null [userId] opens nothing: the
/// child alone.
class OpensProfile extends StatelessWidget {
  final String? userId;
  final Widget child;
  final bool circle;

  const OpensProfile({
    super.key,
    required this.userId,
    required this.child,
    this.circle = true,
  });

  @override
  Widget build(BuildContext context) {
    final id = userId;
    if (id == null) return child;
    void open() => openProfile(context, id);
    final label = AppLocalizations.of(context)!.openProfileTooltip;

    if (!circle) {
      return Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: open,
          borderRadius: BorderRadius.circular(NtripiRadius.tile),
          child: child,
        ),
      );
    }
    return Semantics(
      button: true,
      label: label,
      child: Stack(
        children: [
          child,
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: open),
            ),
          ),
        ],
      ),
    );
  }
}
