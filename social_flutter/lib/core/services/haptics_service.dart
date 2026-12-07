// core/services/haptics_service.dart — one-shot UI haptic cues.
//
// The companion to sfx_service.dart, and built the same way: every cue goes
// through fire(), which is also where the user's on/off preference is read, so
// a new call site cannot forget to check it.
//
// Two engines, and the split is deliberate. Flutter's own HapticFeedback drives
// every derived tap pattern: no dependency, no android.permission.VIBRATE, the
// correct iOS Taptic Engine feel, and — the part a package cannot buy back —
// obedience to the OS-level haptics setting on both platforms.
//
// What it cannot express is a *duration*: its five members are fixed-length
// platform constants, and stacking them only ever approximates a buzz. So a cue
// whose specification is a length rather than a shape reaches for the vibration
// package, and nothing else may. That costs the OS-level setting on Android —
// Vibrator is not performHapticFeedback and does not consult it — which leaves
// hapticsEnabledProvider as the only switch standing over the buzz.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import 'package:ntripi/core/providers/haptics_enabled_provider.dart';

/// How hard one tap in a cue lands.
enum HapticWeight { selection, light, medium, heavy }

/// One tap, and how long after the previous one it falls.
class HapticStep {
  const HapticStep(this.weight, this.delayMs) : durationMs = 0;

  /// A sustained buzz of [durationMs] instead of a discrete tap. [weight] is
  /// not decoration: it is the tap this step degrades to everywhere the
  /// duration API is missing — web, both simulators, pre-Core-Haptics iOS, and
  /// `flutter test` — so the cue is never simply silent there.
  const HapticStep.buzz(this.durationMs, this.delayMs, this.weight);

  final HapticWeight weight;

  /// Milliseconds to wait *before* this tap. 0 on the first step of every cue.
  final int delayMs;

  /// 0 for a discrete tap; otherwise how long the buzz should be held.
  final int durationMs;
}

/// The haptic cues the app can fire.
///
/// Every cue below except `selection` and `rating` is derived from the
/// waveform of the sound it is paired with in Sfx, by `scripts/analyze_sfx.py`
/// — re-run it after swapping any asset in assets/SFX/. A cue that outlasts its
/// sound fails test/services/haptics_service_test.dart until it is re-derived.
///
/// How many taps and how hard each lands come from the analysis; *when* they
/// land does not. The taps fire as a short burst at the head of the cue rather
/// than at the accents' real times, because Delete_itinerary.wav saves its
/// loudest moment for 2913 ms, long after the trip is gone. `open` and `fold`
/// are one tap each, as hard as their sound's strongest accent — the owner's
/// choice on 2026-12-07, when both sounds were cut to under half a second.
///
/// The 60 ms spacing is the perceptual floor — closer together and two taps
/// smear into one buzz.
enum Haptic {
  /// A bare acknowledgement: the long-press affordance, every switch flip, and
  /// each row a duration wheel passes. The analysis does not derive it — the
  /// long press and the wheel have no sound at all, and a toggle wants the
  /// smallest tap there is however loud its own 136 ms blip happens to be.
  selection([HapticStep(HapticWeight.selection, 0)]),

  /// A rating glyph taking a score — 20 ms *per star*, so the buzz runs 20 ms
  /// at one star to 100 ms at five and the hand feels the score it just gave.
  /// Fire it with `scale:` set to the star under the finger; on its own this
  /// member is only the unit.
  ///
  /// The only cue specified as a length rather than a shape, and so the only
  /// one that reaches past HapticFeedback to the vibration package.
  rating([HapticStep.buzz(20, 0, HapticWeight.medium)]),

  /// A trip opening: one tap, heavy — Open_itinerary.wav peaks low and dull.
  open([HapticStep(HapticWeight.heavy, 0)]),

  /// Folding closed: one tap, medium — fold-a-map.wav peaks loud but bright.
  fold([HapticStep(HapticWeight.medium, 0)]),

  /// Two light crinkles and the dull thud that ends the sound (brightness 0.05,
  /// the deepest onset in any of the four assets).
  delete([
    HapticStep(HapticWeight.light, 0),
    HapticStep(HapticWeight.light, 120),
    HapticStep(HapticWeight.heavy, 120),
  ]),

  /// One bright tick — the sound has exactly one onset, so the cue has one tap.
  arrival([HapticStep(HapticWeight.medium, 0)]);

  const Haptic(this.steps);
  final List<HapticStep> steps;
}

class HapticsService {
  HapticsService(this._ref) {
    // Probed once here rather than on demand, so the first buzz never waits on
    // a platform round trip. A cue that beats the answer reads null and takes
    // its fallback tap — which only the very first one ever can.
    unawaited(_probeBuzz());
  }

  final Ref _ref;

  /// Bumped by every fire(). A running sequence abandons itself once this no
  /// longer matches its own token, so a rapid second cue replaces the first
  /// instead of interleaving with it — the same restart-don't-stutter rule
  /// SfxService gets from _player.stop().
  int _token = 0;

  /// Latched the first time the platform channel turns out not to exist (web,
  /// and under `flutter test`). Only MissingPluginException may set it: a
  /// transient failure must not cost a real device its haptics for the session.
  bool _unsupported = false;

  /// Whether this device can hold a buzz for a given duration. Null until the
  /// probe lands, false wherever the API is absent or has since failed.
  ///
  /// Kept separate from [_unsupported] on purpose: that latch kills every cue
  /// for the session, and a missing vibration channel — routine on web and
  /// under `flutter test` — must cost the buzz its duration, never the app its
  /// taps. The two channels fail independently.
  bool? _canBuzz;

  /// Fires [haptic] and returns immediately.
  ///
  /// Synchronous and void on purpose — callers must never await a decorative
  /// cue, least of all SfxService.play(), which fires this before the awaits on
  /// its own audio path precisely so the tap and the sound land together.
  ///
  /// [scale] multiplies the length of every buzz step, which is how a cue says
  /// "this much" rather than merely "this happened" — Haptic.rating is one
  /// star's worth and the call site passes the star. It does nothing to a tap:
  /// HapticFeedback's constants have no length to stretch, so a scaled derived
  /// cue is not wrong, just unchanged.
  void fire(Haptic haptic, {int scale = 1}) {
    if (_unsupported) return;
    if (!_ref.read(hapticsEnabledProvider)) return;
    unawaited(_run(haptic, ++_token, scale));
  }

  Future<void> _probeBuzz() async {
    try {
      // hasVibrator() is false on both simulators and on web, where the plugin
      // has no implementation at all; hasCustomVibrationsSupport() is what
      // separates a device that can hold a length from one that can only tick.
      _canBuzz = await Vibration.hasVibrator() &&
          await Vibration.hasCustomVibrationsSupport();
    } catch (_) {
      _canBuzz = false;
    }
  }

  Future<void> _run(Haptic haptic, int token, int scale) async {
    for (final step in haptic.steps) {
      if (step.delayMs > 0) {
        await Future<void>.delayed(Duration(milliseconds: step.delayMs));
        if (token != _token) return; // a newer cue took over mid-sequence
      }
      final durationMs = step.durationMs * scale;
      if (durationMs > 0 && _canBuzz == true) {
        try {
          await Vibration.vibrate(duration: durationMs);
          continue;
        } catch (_) {
          // Stop asking, then fall through to the tap below — a buzz that
          // cannot be held is still better served by a tap than by nothing.
          _canBuzz = false;
        }
      }
      try {
        await _tap(step.weight);
      } on MissingPluginException {
        _unsupported = true;
        return;
      } catch (_) {
        // Never surfaced, never rethrown — same reasoning as the audio cue: a
        // haptic that did not fire has no failure the user can act on.
      }
    }
  }

  Future<void> _tap(HapticWeight weight) {
    switch (weight) {
      case HapticWeight.selection:
        return HapticFeedback.selectionClick();
      case HapticWeight.light:
        return HapticFeedback.lightImpact();
      case HapticWeight.medium:
        return HapticFeedback.mediumImpact();
      case HapticWeight.heavy:
        return HapticFeedback.heavyImpact();
    }
  }
}

final hapticsServiceProvider =
    Provider<HapticsService>(HapticsService.new);
