// Cross-platform NSFW image pre-check — the fast/free client tier of the
// two-tier moderation pipeline (the backend image scan is the
// un-bypassable authority). This gives the user instant feedback and drops
// obvious NSFW uploads before they ever hit the network.
//
// The platform files only score a picture (conditional import, the same shape
// as api_connection_pool.dart):
//   - mobile/desktop → nsfw_precheck_io.dart   (flutter_litert + bundled model)
//   - web            → nsfw_precheck_web.dart   (ONNX Runtime Web via JS interop)
// Both run the same network (Marqo's ViT-tiny/16 at 384, 2 classes — see
// assets/models/README.md) and return its NSFW probability. This file is the
// one decision over it — threshold and time budget — so a picture a phone
// refuses is refused on the web too.
//
// CONTRACT: isLikelyNsfw answers false on ANY failure (model missing, load
// error, inference error, unsupported platform) and when the model cannot
// answer within kNsfwPrecheckBudget. The pre-filter never blocks a legitimate
// upload, nor holds the picker — the backend is the source of truth.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:ntripi/core/moderation/nsfw_precheck_io.dart'
    if (dart.library.js_interop) 'package:ntripi/core/moderation/nsfw_precheck_web.dart'
    as platform;

/// An NSFW probability above this refuses the picture. The model was trained
/// with label smoothing 0.1, so its confident answers sit near 0.95: a line
/// close to 1 would almost never refuse.
const double kNsfwThreshold = 0.75;

/// The longest the pre-check may hold the picker. The model loads in the
/// background when an upload screen opens; a pick made before it is ready (on
/// the web it is about 27 MB to download) goes on unchecked to the server's
/// scan rather than wait on a spinner.
const Duration kNsfwPrecheckBudget = Duration(seconds: 5);

/// Fire-and-forget model load; call when an upload UI mounts so the check is
/// ready by the time the user picks.
void warmUpNsfwPrecheck() => platform.warmUpNsfwModel();

/// True when [imageBytes] should be refused before it is uploaded.
Future<bool> isLikelyNsfw(Uint8List imageBytes) =>
    nsfwVerdict(platform.nsfwScore(imageBytes));

/// The decision over a scoring that may fail, never answer, or answer null.
@visibleForTesting
Future<bool> nsfwVerdict(
  Future<double?> scoring, {
  Duration budget = kNsfwPrecheckBudget,
}) async {
  try {
    final score = await scoring.timeout(budget, onTimeout: () => null);
    if (kDebugMode) debugPrint('NSFW score: $score');
    if (score == null) return false;
    return score > kNsfwThreshold;
  } catch (e) {
    // Any failure → allow the upload; the backend scan is authoritative.
    if (kDebugMode) debugPrint('NSFW pre-check errored (allowing): $e');
    return false;
  }
}
