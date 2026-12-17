// features/profile/providers/dob_correction_provider.dart
//
// The signed-in account's date-of-birth correction: the pending one, else the
// latest decision, or null. autoDispose: read by the profile editor's Date of
// birth row and the date-of-birth screen only. A request or a withdrawal adopts
// the server's answer; nothing is downloaded after the app's own write.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/providers/reload_keeps_content.dart';
import 'package:ntripi/features/profile/domain/dob_correction.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';

final dobCorrectionProvider =
    AsyncNotifierProvider.autoDispose<DobCorrectionNotifier, DobCorrection?>(
  DobCorrectionNotifier.new,
);

class DobCorrectionNotifier extends AsyncNotifier<DobCorrection?>
    with ReloadKeepsContent<DobCorrection?> {
  @override
  Future<DobCorrection?> build() =>
      ref.read(profileRepositoryProvider).getDobCorrection();

  /// On opening the screen, resuming the app or a pull: a moderator may have
  /// decided meanwhile. What is shown stays while it reloads.
  Future<ReloadFailure?> refresh() async {
    if (!isOnlineNowRef(ref)) return null;
    return reloadKeepingContent(
      () => ref.read(profileRepositoryProvider).getDobCorrection(),
    );
  }

  /// Ask a moderator; throws what the server refused, for the screen to say.
  Future<void> request({
    required DateTime dateOfBirth,
    required bool confirmUnderMinimumAge,
    required String lang,
  }) async {
    final answer = await ref.read(profileRepositoryProvider).requestDobCorrection(
          dateOfBirth: dateOfBirth,
          confirmUnderMinimumAge: confirmUnderMinimumAge,
          lang: lang,
        );
    if (!ref.mounted) return;
    state = AsyncData(answer);
  }

  Future<void> withdraw() async {
    await ref.read(profileRepositoryProvider).cancelDobCorrection();
    if (!ref.mounted) return;
    state = const AsyncData(null);
  }
}
