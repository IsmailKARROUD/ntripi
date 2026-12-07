// test/features/bug_report/shake_to_report_test.dart
//
// The shake gesture as the app mounts it — ShakeToReport in MaterialApp's
// builder, under the app's own NtripiFeedback — fed by a fake accelerometer:
// a shake opens the reporter, one jolt does not, the Settings switch silences
// it, and the app's lifecycle never leaves it holding more than one listener.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/bug_report/presentation/bug_report_sheet.dart';
import 'package:ntripi/features/bug_report/presentation/ntripi_feedback.dart';
import 'package:ntripi/features/bug_report/presentation/shake_to_report.dart';
import 'package:ntripi/features/bug_report/providers/accelerometer_events_provider.dart';
import 'package:ntripi/features/bug_report/providers/shake_report_enabled_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';

import '../../support/fake_accelerometer.dart';

Widget _app(FakeAccelerometer sensor) {
  return ProviderScope(
    overrides: [accelerometerEventsProvider.overrideWithValue(sensor.open)],
    child: NtripiFeedback(
      themeMode: ThemeMode.light,
      locale: const Locale('en'),
      child: MaterialApp(
        theme: buildNtripiTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ShakeToReport(child: child!),
        home: const Scaffold(body: Center(child: Text('any screen'))),
      ),
    ),
  );
}

/// The app moves through the lifecycle the way a phone reports it.
void _lifecycle(WidgetTester tester, List<AppLifecycleState> states) {
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

const _toBackground = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
];
const _toForeground = [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void main() {
  late FakeAccelerometer sensor;

  setUp(() {
    sensor = FakeAccelerometer();
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() {
    // Leave the binding as the next test expects to find it.
    TestWidgetsFlutterBinding.instance
        .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  Future<void> shake(WidgetTester tester, {int from = 0}) async {
    await tester.runAsync(() async {
      await sensor.spikeAt(from);
      await sensor.spikeAt(from + 600);
    });
    await tester.pumpAndSettle();
  }

  testWidgets('a shake opens the reporter', (tester) async {
    await tester.pumpWidget(_app(sensor));
    await tester.pumpAndSettle();
    expect(sensor.listening, 1);

    await shake(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(BugReportSheet), findsOneWidget);
  });

  testWidgets('one jolt does not', (tester) async {
    await tester.pumpWidget(_app(sensor));
    await tester.pumpAndSettle();

    await tester.runAsync(() => sensor.spikeAt(0));
    await tester.pumpAndSettle();

    expect(find.byType(BugReportSheet), findsNothing);
  });

  group('switched off in Settings', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues(
        {'ntripi_shake_report_enabled': 'false'}));

    // Before 2026-12-07 the switch was first read on the first shake, which
    // answered the default (on) while the saved "off" loaded.
    testWidgets('the first shake after launch does nothing', (tester) async {
      await tester.pumpWidget(_app(sensor));
      await tester.pumpAndSettle();

      await shake(tester);

      expect(find.byType(BugReportSheet), findsNothing);
    });

    testWidgets('the accelerometer is not listened to', (tester) async {
      await tester.pumpWidget(_app(sensor));
      await tester.pumpAndSettle();
      expect(sensor.listening, 0);

      // Coming back to the foreground does not turn it on either.
      _lifecycle(tester, [..._toBackground, ..._toForeground]);
      expect(sensor.listening, 0);
    });

    testWidgets('switched back on, a shake opens the reporter',
        (tester) async {
      await tester.pumpWidget(_app(sensor));
      await tester.pumpAndSettle();

      await ProviderScope.containerOf(tester.element(find.text('any screen')))
          .read(shakeReportEnabledProvider.notifier)
          .setEnabled(true);
      await tester.pumpAndSettle();
      expect(sensor.listening, 1);

      await shake(tester);
      expect(find.byType(BugReportSheet), findsOneWidget);
    });
  });

  testWidgets('in the background the accelerometer is let go',
      (tester) async {
    await tester.pumpWidget(_app(sensor));
    await tester.pumpAndSettle();

    _lifecycle(tester, _toBackground);
    expect(sensor.listening, 0);

    _lifecycle(tester, _toForeground);
    expect(sensor.listening, 1);

    await shake(tester);
    expect(find.byType(BugReportSheet), findsOneWidget);
  });

  testWidgets('back in the foreground, one shake still needs two jolts',
      (tester) async {
    await tester.pumpWidget(_app(sensor));
    await tester.pumpAndSettle();

    // One jolt, then the phone is put away and taken out again.
    await tester.runAsync(() => sensor.spikeAt(0));
    _lifecycle(tester, [..._toBackground, ..._toForeground]);
    await tester.runAsync(() => sensor.spikeAt(600));
    await tester.pumpAndSettle();

    expect(find.byType(BugReportSheet), findsNothing);
  });

  testWidgets(
      'launched before the app is active, resuming leaves one listener — '
      'the `shake` package left two, one of them unstoppable', (tester) async {
    // A phone can report `resumed` only after the first frame is up.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpWidget(_app(sensor));
    await tester.pumpAndSettle();
    expect(sensor.listening, 1);

    _lifecycle(tester, const [AppLifecycleState.resumed]);
    expect(sensor.listening, 1);

    _lifecycle(tester, _toBackground);
    expect(sensor.listening, 0);
  });

  testWidgets('leaving the tree lets the accelerometer go', (tester) async {
    await tester.pumpWidget(_app(sensor));
    await tester.pumpAndSettle();
    expect(sensor.listening, 1);

    await tester.pumpWidget(const SizedBox());
    expect(sensor.listening, 0);
  });
}
