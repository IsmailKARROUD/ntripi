// features/profile/providers/email_change_provider.dart
//
// The signed-in account's email change in progress, or null. autoDispose: read
// by the profile editor's Email address row and the change-email screen only.
// A request or a cancel adopts the server's answer; nothing is downloaded after
// the app's own write.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/providers/reload_keeps_content.dart';
import 'package:ntripi/features/profile/domain/email_change.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';

final emailChangeProvider =
    AsyncNotifierProvider.autoDispose<EmailChangeNotifier, EmailChange?>(
  EmailChangeNotifier.new,
);

class EmailChangeNotifier extends AsyncNotifier<EmailChange?>
    with ReloadKeepsContent<EmailChange?> {
  @override
  Future<EmailChange?> build() =>
      ref.read(profileRepositoryProvider).getEmailChange();

  /// On opening the screen, resuming the app or a pull: the change may have
  /// completed in a browser meanwhile. What is shown stays while it reloads.
  Future<ReloadFailure?> refresh() async {
    if (!isOnlineNowRef(ref)) return null;
    return reloadKeepingContent(
      () => ref.read(profileRepositoryProvider).getEmailChange(),
    );
  }

  /// Ask for the change; throws what the server refused, for the screen to say.
  Future<void> request({
    required String newEmail,
    required bool lostOldAddress,
    required String lang,
    String? password,
    String? googleIdToken,
  }) async {
    final answer = await ref.read(profileRepositoryProvider).requestEmailChange(
          newEmail: newEmail,
          lostOldAddress: lostOldAddress,
          lang: lang,
          password: password,
          googleIdToken: googleIdToken,
        );
    if (!ref.mounted) return;
    state = AsyncData(answer);
  }

  Future<void> cancel() async {
    await ref.read(profileRepositoryProvider).cancelEmailChange();
    if (!ref.mounted) return;
    state = const AsyncData(null);
  }
}
