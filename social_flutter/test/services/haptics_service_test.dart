// test/services/haptics_service_test.dart — how a cue picks its engine.
//
// HapticsService now drives two of them: HapticFeedback for the derived tap
// patterns, and the vibration package for the one cue specified as a length.
// The routing between them carries three claims the source only asserts in
// comments, and each is the kind that breaks silently:
//
//   · a buzz is only ever attempted where the device can hold one, and where it
//     cannot the step still fires — as its fallback tap, never as silence;
//   · a vibration failure costs the buzz its duration and nothing else. It must
//     not latch _unsupported, which would take every tap in the app with it for
//     the rest of the session;
//   · hapticsEnabledProvider still governs the buzz. It is the only switch left
//     standing over it, because Android's Vibrator does not consult the
//     OS-level touch-vibration setting the way performHapticFeedback does.
//
// And one the assets can break without a line of code changing: no cue may
// outlast the sound it is paired with. Trim a file in assets/SFX/ and the
// guard below fails until scripts/analyze_sfx.py has re-derived its cue.
//
// The fake platform is what makes the buzz branch reachable at all: the test
// host is neither Android nor iOS, so the real implementation answers
// hasVibrator() false before it ever reaches a method channel.

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/providers/haptics_enabled_provider.dart';
import 'package:ntripi/core/services/haptics_service.dart';
import 'package:ntripi/core/services/sfx_service.dart';
import 'package:vibration_platform_interface/vibration_platform_interface.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────

class _FakeVibration extends VibrationPlatform {
  _FakeVibration({this.canBuzz = true, this.failVibrate = false});

  final bool canBuzz;
  final bool failVibrate;

  /// The duration of every buzz actually requested, in order.
  final durations = <int>[];

  @override
  Future<bool> hasVibrator() async => canBuzz;

  @override
  Future<bool> hasCustomVibrationsSupport() async => canBuzz;

  @override
  Future<void> vibrate({
    int duration = 500,
    List<int> pattern = const [],
    int repeat = -1,
    List<int> intensities = const [],
    int amplitude = -1,
    double sharpness = 0.5,
  }) async {
    durations.add(duration);
    if (failVibrate) throw PlatformException(code: 'no_vibrator');
  }
}

class _FixedHapticsEnabled extends HapticsEnabledNotifier {
  _FixedHapticsEnabled(this._value);
  final bool _value;
  @override
  bool build() => _value;
}

// ── Lengths ───────────────────────────────────────────────────────────────

/// How long a WAV plays, from its header: the data chunk's size over the
/// format chunk's byte rate. [source] only names it in an error.
int _wavLengthMs(Uint8List bytes, String source) {
  final view = ByteData.sublistView(bytes);
  int? byteRate;
  int? dataBytes;
  // 'RIFF' <size> 'WAVE', then chunks: a 4-byte id, a 4-byte size, the body.
  var offset = 12;
  while (offset + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final size = view.getUint32(offset + 4, Endian.little);
    final body = offset + 8;
    if (id == 'fmt ') byteRate = view.getUint32(body + 8, Endian.little);
    // Never more than the file holds — an inflated size must not let a cue
    // that outlasts its sound pass.
    if (id == 'data') dataBytes = min(size, bytes.length - body);
    offset = body + size + size % 2; // chunks are padded to an even length
  }
  if (byteRate == null || byteRate == 0 || dataBytes == null) {
    throw StateError('$source is not a WAV this test can read');
  }
  return dataBytes * 1000 ~/ byteRate;
}

/// A 16-bit stereo PCM WAV of [ms] at [rate] Hz, with an odd-sized LIST chunk
/// ahead of the data — its padding byte is what a careless reader trips on.
/// [declaredDataBytes] writes a size other than the real one into the header.
Uint8List _wav({required int rate, required int ms, int? declaredDataBytes}) {
  const channels = 2;
  const blockAlign = channels * 2;
  final byteRate = rate * blockAlign;
  final dataBytes = byteRate * ms ~/ 1000;
  final out = BytesBuilder();
  void tag(String id) => out.add(id.codeUnits);
  void u32(int v) =>
      out.add(Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little));
  void u16(int v) =>
      out.add(Uint8List(2)..buffer.asByteData().setUint16(0, v, Endian.little));
  tag('RIFF');
  u32(0); // the RIFF size is never read
  tag('WAVE');
  tag('fmt ');
  u32(16);
  u16(1); // PCM
  u16(channels);
  u32(rate);
  u32(byteRate);
  u16(blockAlign);
  u16(16);
  tag('LIST');
  u32(3);
  out.add([1, 2, 3, 0]);
  tag('data');
  u32(declaredDataBytes ?? dataBytes);
  out.add(Uint8List(dataBytes));
  return out.toBytes();
}

/// When the last step of [haptic] ends: every delay, plus the held length of
/// the step that finishes last.
int _cueLengthMs(Haptic haptic) {
  var at = 0;
  var end = 0;
  for (final step in haptic.steps) {
    at += step.delayMs;
    end = max(end, at + step.durationMs);
  }
  return end;
}

// ── Harness ───────────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late VibrationPlatform originalPlatform;
  late List<String> taps;

  setUp(() {
    originalPlatform = VibrationPlatform.instance;
    taps = <String>[];
    // HapticFeedback rides SystemChannels.platform; with no handler installed
    // it throws MissingPluginException, which is the very thing under test.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        taps.add(call.arguments as String? ?? 'standard');
      }
      return null;
    });
  });

  tearDown(() {
    VibrationPlatform.instance = originalPlatform;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  /// Builds the service against [platform] and lets its constructor probe
  /// settle — nothing exposes that probe, so a cue fired sooner would take the
  /// fallback and prove nothing.
  Future<HapticsService> serviceWith(
    _FakeVibration platform, {
    bool hapticsEnabled = true,
  }) async {
    VibrationPlatform.instance = platform;
    final container = ProviderContainer(
      overrides: [
        hapticsEnabledProvider
            .overrideWith(() => _FixedHapticsEnabled(hapticsEnabled)),
      ],
    );
    addTearDown(container.dispose);
    final service = container.read(hapticsServiceProvider);
    await pumpEventQueue();
    return service;
  }

  /// Lets the fired cue run to completion — fire() is void and returns before
  /// its own sequence has started.
  Future<void> settle() => pumpEventQueue();

  // ═════════════════════════════════════════════════════════════════════════

  group('Haptic.rating', () {
    test('Given the cue, Then it is one 20 ms unit with a tap to fall back on',
        () {
      final steps = Haptic.rating.steps;

      expect(steps, hasLength(1));
      // Per star, not per tap — five of these is the 100 ms top of the range.
      expect(steps.single.durationMs, 20);
      expect(steps.single.delayMs, 0);
      // Not decoration — this is what fires wherever a duration is impossible.
      expect(steps.single.weight, HapticWeight.medium);
    });

    test('Given a derived cue, Then every step is a tap, never a buzz', () {
      for (final haptic in Haptic.values.where((h) => h != Haptic.rating)) {
        expect(haptic.steps.every((s) => s.durationMs == 0), isTrue,
            reason: '${haptic.name} should not have grown a duration');
      }
    });
  });

  group('Haptic.open and Haptic.fold', () {
    test(
        'Given the two trip cues, Then each is one tap as its sound starts, as '
        'hard as the sound\'s strongest accent', () {
      // scripts/analyze_sfx.py derives both: Open_itinerary.wav peaks low and
      // dull (heavy), fold-a-map.wav loud but bright (medium).
      final open = Haptic.open.steps;
      expect(open, hasLength(1));
      expect(open.single.delayMs, 0);
      expect(open.single.durationMs, 0);
      expect(open.single.weight, HapticWeight.heavy);

      final fold = Haptic.fold.steps;
      expect(fold, hasLength(1));
      expect(fold.single.delayMs, 0);
      expect(fold.single.durationMs, 0);
      expect(fold.single.weight, HapticWeight.medium);
    });
  });

  group('every cue fits inside its sound', () {
    test(
        'Given each sound in assets/SFX, Then the cue paired with it has '
        'finished by the time the sound has', () {
      for (final sfx in Sfx.values) {
        final path = 'assets/${sfx.path}';
        final soundMs = _wavLengthMs(File(path).readAsBytesSync(), path);
        expect(_cueLengthMs(sfx.haptic), lessThanOrEqualTo(soundMs),
            reason: '$path now plays $soundMs ms — re-derive '
                'Haptic.${sfx.haptic.name} with scripts/analyze_sfx.py');
      }
    });

    test(
        'Given a WAV, Then its length comes from the data chunk and the byte '
        'rate, never from a size the file does not hold', () {
      // The guard is only as good as this reader: one that overstated every
      // length would pass whatever the cues did.
      expect(_wavLengthMs(_wav(rate: 48000, ms: 471), 'wav'), 471);
      expect(_wavLengthMs(_wav(rate: 24000, ms: 334), 'wav'), 334);
      // A streaming writer leaves the data size at its maximum.
      expect(
        _wavLengthMs(
            _wav(rate: 48000, ms: 471, declaredDataBytes: 0xFFFFFFFF), 'wav'),
        471,
      );
    });
  });

  group('HapticsService buzz routing', () {
    test(
        'Given a device that can hold a buzz, When the rating cue fires at each '
        'star, Then the buzz grows 20 ms a star and never also taps', () async {
      final platform = _FakeVibration();
      final service = await serviceWith(platform);

      for (var star = 1; star <= 5; star++) {
        service.fire(Haptic.rating, scale: star);
        await settle();
      }

      // The whole point of the scale: the hand feels the score, not just the
      // tap. Five stars is 100 ms, one star is a fifth of it.
      expect(platform.durations, [20, 40, 60, 80, 100]);
      expect(taps, isEmpty);
    });

    test(
        'Given a derived cue, When it is fired with a scale, Then the scale is '
        'inert — a tap has no length to stretch', () async {
      final platform = _FakeVibration();
      final service = await serviceWith(platform);

      service.fire(Haptic.selection, scale: 5);
      await settle();

      expect(platform.durations, isEmpty);
      expect(taps, ['HapticFeedbackType.selectionClick']);
    });

    test(
        'Given a device that cannot, When the rating cue fires, '
        'Then it degrades to the fallback tap rather than to silence', () async {
      final platform = _FakeVibration(canBuzz: false);
      final service = await serviceWith(platform);

      service.fire(Haptic.rating, scale: 3);
      await settle();

      expect(platform.durations, isEmpty);
      expect(taps, ['HapticFeedbackType.mediumImpact']);
    });

    test(
        'Given haptics are switched off, When the rating cue fires, '
        'Then nothing buzzes and nothing taps', () async {
      final platform = _FakeVibration();
      final service = await serviceWith(platform, hapticsEnabled: false);

      service.fire(Haptic.rating, scale: 5);
      await settle();

      expect(platform.durations, isEmpty);
      expect(taps, isEmpty);
    });

    test(
        'Given the vibration channel fails, When the rating cue fires twice, '
        'Then the first falls back to a tap and the second stops asking',
        () async {
      final platform = _FakeVibration(failVibrate: true);
      final service = await serviceWith(platform);

      service.fire(Haptic.rating, scale: 5);
      await settle();
      service.fire(Haptic.rating, scale: 5);
      await settle();

      // Attempted once, then written off — but the cue still landed both times.
      expect(platform.durations, [100]);
      expect(taps, [
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.mediumImpact',
      ]);
    });

    test(
        'Given a vibration failure has already happened, When a tap-only cue '
        'fires, Then the taps are untouched — the two channels fail apart',
        () async {
      final platform = _FakeVibration(failVibrate: true);
      final service = await serviceWith(platform);

      service.fire(Haptic.rating, scale: 5);
      await settle();
      taps.clear();

      service.fire(Haptic.selection);
      await settle();

      expect(taps, ['HapticFeedbackType.selectionClick']);
    });
  });
}
