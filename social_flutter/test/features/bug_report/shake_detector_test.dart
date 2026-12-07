// test/features/bug_report/shake_detector_test.dart
//
// The shake rule, on readings with exact sensor times: what counts as a spike,
// when two spikes are one movement, when the count starts over — and that the
// detector never holds more than one accelerometer listener.

import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/features/bug_report/domain/shake_detector.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../support/fake_accelerometer.dart';

void main() {
  late FakeAccelerometer sensor;
  late int shakes;
  late ShakeDetector detector;

  setUp(() {
    sensor = FakeAccelerometer();
    shakes = 0;
    detector = ShakeDetector(
      events: sensor.open,
      onShake: () => shakes++,
      minimumShakeCount: 2,
    )..start();
  });

  tearDown(() => detector.stop());

  group('a shake is two spikes', () {
    test('one spike is not a shake', () async {
      await sensor.spikeAt(0);
      expect(shakes, 0);
    });

    test('two spikes 600 ms apart are a shake', () async {
      await sensor.spikeAt(0);
      await sensor.spikeAt(600);
      expect(shakes, 1);
    });

    test('two spikes 300 ms apart are one movement, not a shake', () async {
      await sensor.spikeAt(0);
      await sensor.spikeAt(300);
      expect(shakes, 0);
    });

    test('a spike 500 ms after the last one counts', () async {
      await sensor.spikeAt(0);
      await sensor.spikeAt(500);
      expect(shakes, 1);
    });

    test('the count starts over after more than 3 s without a spike',
        () async {
      await sensor.spikeAt(0);
      await sensor.spikeAt(3500);
      expect(shakes, 0);
      await sensor.spikeAt(4100);
      expect(shakes, 1);
    });

    test('every further spike of a continuing shake is reported', () async {
      // The caller's cooldown decides how often a shake may act.
      await sensor.spikeAt(0);
      await sensor.spikeAt(600);
      await sensor.spikeAt(1200);
      expect(shakes, 2);
    });
  });

  group('what is a spike', () {
    test('a phone at rest, read on any axis, never is', () async {
      await sensor.readAt(0, z: kStandardGravity);
      await sensor.readAt(600, x: kStandardGravity);
      await sensor.readAt(1200, y: -kStandardGravity);
      expect(shakes, 0);
    });

    test('exactly 2.7 g is not; just above is', () async {
      const atThreshold = kShakeThresholdGravity * kStandardGravity;
      await sensor.readAt(0, x: atThreshold);
      await sensor.readAt(600, x: atThreshold);
      expect(shakes, 0);

      await sensor.readAt(1200, x: atThreshold + 0.1);
      await sensor.readAt(1800, x: atThreshold + 0.1);
      expect(shakes, 1);
    });

    test('the force is measured across all three axes', () async {
      // 2 g on each axis is about 3.46 g overall.
      const twoG = 2 * kStandardGravity;
      await sensor.readAt(0, x: twoG, y: twoG, z: twoG);
      await sensor.readAt(600, x: -twoG, y: -twoG, z: -twoG);
      expect(shakes, 1);
    });

    test('readings between spikes do not break up a shake', () async {
      await sensor.spikeAt(0);
      await sensor.readAt(200, z: kStandardGravity);
      await sensor.readAt(400, z: kStandardGravity);
      await sensor.spikeAt(600);
      expect(shakes, 1);
    });
  });

  group('one listener at most', () {
    test('start() while listening opens no second stream', () {
      detector.start();
      detector.start();
      expect(sensor.opened, 1);
      expect(sensor.listening, 1);
    });

    test('stop() cancels the listener', () {
      detector.stop();
      expect(sensor.listening, 0);
      expect(detector.isListening, isFalse);
    });

    test('stop() then start() listens again, once', () async {
      detector
        ..stop()
        ..start();
      expect(sensor.listening, 1);
      await sensor.spikeAt(0);
      await sensor.spikeAt(600);
      expect(shakes, 1);
    });

    test('half a shake before stop() and half after is not a shake',
        () async {
      await sensor.spikeAt(0);
      detector
        ..stop()
        ..start();
      await sensor.spikeAt(600);
      expect(shakes, 0);
    });

    test('readings sent after stop() are not heard', () async {
      await sensor.spikeAt(0);
      detector.stop();
      sensor.current!.add(AccelerometerEvent(30, 0, 0, FakeAccelerometer.at(600)));
      await Future<void>.delayed(Duration.zero);
      expect(shakes, 0);
    });
  });

  test('the event stream is opened only on start()', () {
    final idle = FakeAccelerometer();
    final waiting = ShakeDetector(events: idle.open, onShake: () {});
    expect(idle.opened, 0);
    waiting.start();
    expect(idle.opened, 1);
    waiting.stop();
  });

  test('a reading carries its own time, not arrival time', () async {
    // Two spikes delivered in one batch, 600 ms apart by the sensor's clock.
    final batch = [
      AccelerometerEvent(30, 0, 0, FakeAccelerometer.at(0)),
      AccelerometerEvent(30, 0, 0, FakeAccelerometer.at(600)),
    ];
    for (final reading in batch) {
      sensor.current!.add(reading);
    }
    await Future<void>.delayed(Duration.zero);
    expect(shakes, 1);
  });
}
