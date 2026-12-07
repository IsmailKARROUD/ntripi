// features/bug_report/domain/shake_detector.dart
//
// Tells a deliberate shake from a phone being carried, set down or jostled,
// from a stream of accelerometer readings. It replaced the `shake` package
// (2026-12-07), which pinned sensors_plus to 6.x — the last line that always
// applies the Kotlin Gradle Plugin — and had no release since 2025-04. The rule
// is that package's, unchanged, so the gesture feels the same:
//
//   a reading above [kShakeThresholdGravity] is a spike; a spike within
//   [kShakeSlop] of the last one is the same movement and is ignored; the
//   count starts over once [kShakeCountReset] passes without one; every spike
//   that brings the count to [minimumShakeCount] or beyond is a shake.
//
// What it adds: [start] is idempotent. The package's startListening() replaced
// a live subscription without cancelling it, so a `resumed` arriving while it
// already listened left an accelerometer listener nothing could stop.

import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

/// Standard gravity, m/s². A phone at rest reads about this much.
const double kStandardGravity = 9.80665;

/// A reading stronger than this many g is a spike.
const double kShakeThresholdGravity = 2.7;

/// A spike this soon after the last one belongs to the same movement.
const Duration kShakeSlop = Duration(milliseconds: 500);

/// The count starts over after this long without a spike.
const Duration kShakeCountReset = Duration(seconds: 3);

class ShakeDetector {
  ShakeDetector({
    required Stream<AccelerometerEvent> Function() events,
    required this.onShake,
    this.minimumShakeCount = 1,
  }) : _events = events;

  final Stream<AccelerometerEvent> Function() _events;

  /// Called for every spike that brings the count to [minimumShakeCount] or
  /// beyond — the caller decides how often a shake may act.
  final void Function() onShake;

  final int minimumShakeCount;

  StreamSubscription<AccelerometerEvent>? _subscription;
  DateTime? _lastSpike;
  int _count = 0;

  bool get isListening => _subscription != null;

  /// Starts listening. Calling it while listening does nothing — a second
  /// subscription would outlive [stop].
  void start() {
    if (_subscription != null) return;
    _subscription = _events().listen(_onReading);
  }

  /// Stops listening and forgets any spikes counted so far, so a shake cannot
  /// be completed by half of one before a pause and half after it.
  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _lastSpike = null;
    _count = 0;
  }

  void _onReading(AccelerometerEvent event) {
    final gForce = math.sqrt(
          event.x * event.x + event.y * event.y + event.z * event.z,
        ) /
        kStandardGravity;
    if (gForce <= kShakeThresholdGravity) return;

    // The sensor's own time, not arrival time: readings can arrive batched.
    final at = event.timestamp;
    final last = _lastSpike;
    if (last != null && at.difference(last) < kShakeSlop) return;
    if (last == null || at.difference(last) > kShakeCountReset) _count = 0;

    _lastSpike = at;
    _count++;
    if (_count >= minimumShakeCount) onShake();
  }
}
