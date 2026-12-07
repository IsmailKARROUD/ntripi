// test/support/fake_accelerometer.dart
//
// A phone's accelerometer, for the shake gesture's tests: hands out a stream
// each time one is opened (as accelerometerEventStream does), counts the
// listeners on them, and sends readings stamped with an exact sensor time.

import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

class FakeAccelerometer {
  final List<StreamController<AccelerometerEvent>> _streams = [];

  /// The epoch the readings' times count from.
  static final DateTime _start = DateTime.utc(2026, 12, 5, 12);

  /// The sensor time [ms] milliseconds into the test.
  static DateTime at(int ms) => _start.add(Duration(milliseconds: ms));

  /// Opens a new stream — pass this where an accelerometer stream factory goes.
  Stream<AccelerometerEvent> open() {
    final controller = StreamController<AccelerometerEvent>();
    _streams.add(controller);
    return controller.stream;
  }

  /// How many streams were ever opened.
  int get opened => _streams.length;

  /// How many are listened to right now.
  int get listening => _streams.where((s) => s.hasListener).length;

  /// The most recently opened stream.
  StreamController<AccelerometerEvent>? get current =>
      _streams.isEmpty ? null : _streams.last;

  /// A reading, in m/s², at [ms] into the test, sent to every open stream.
  Future<void> readAt(int ms, {double x = 0, double y = 0, double z = 0}) async {
    final reading = AccelerometerEvent(x, y, z, at(ms));
    for (final stream in _streams) {
      if (stream.hasListener) stream.add(reading);
    }
    // Lets the listener run before the test looks.
    await Future<void>.delayed(Duration.zero);
  }

  /// A sharp jolt — about 3 g — at [ms] into the test.
  Future<void> spikeAt(int ms) => readAt(ms, x: 30);
}
