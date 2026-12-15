// shared/widgets/user_avatar.dart — Reusable circular avatar widget.
//
// Shows the user's avatar image if avatarUrl is provided.
// Falls back to a person icon placeholder if null or on load error.
// Used in profile screens, search results, and follow request lists.
//
// A person's photo is drawn here or by AvatarInitials, never by a bare
// CircleAvatar with an image (test/profile_photo_guard_test.dart), so every
// photo decides whether it opens its owner's profile.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ntripi/core/cache/image_cache.dart';
import 'package:ntripi/features/profile/presentation/open_profile.dart';

class UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final double radius;

  /// Whose photo this is: a tap opens their profile ([openProfile]). Null
  /// where a tap means something else or nothing — the call site says why.
  /// Required, so no photo is drawn without deciding.
  final String? userId;

  const UserAvatar({
    super.key,
    required this.avatarUrl,
    required this.userId,
    this.radius = 30,
  });

  @override
  Widget build(BuildContext context) =>
      OpensProfile(userId: userId, child: _photo(context));

  Widget _photo(BuildContext context) {
    if (avatarUrl == null || avatarUrl!.isEmpty) {
      // Placeholder when no avatar is set.
      return CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          Icons.person,
          size: radius,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundImage: CachedNetworkImageProvider(
        absoluteImageUrl(avatarUrl!),
        cacheManager: NtripiImageCacheManager(),
      ),
      // Show placeholder on network image load error.
      onBackgroundImageError: (exception, stackTrace) {},
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: null,
    );
  }
}
