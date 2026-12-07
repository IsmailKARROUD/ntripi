// features/bug_report/providers/accelerometer_events_provider.dart
//
// Where the shake gesture's accelerometer readings come from — a provider so a
// test can hand ShakeToReport readings of its own. Device data, not account
// data, so it is deliberately not in _userScopedProviders.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Opens a new accelerometer stream each time it is called.
final accelerometerEventsProvider =
    Provider<Stream<AccelerometerEvent> Function()>(
  // Pinned to 200 ms, the rate the gesture was tuned at (the `shake` package
  // used sensors_plus's default) — a faster rate would see more spikes.
  (ref) => () =>
      accelerometerEventStream(samplingPeriod: SensorInterval.normalInterval),
);
