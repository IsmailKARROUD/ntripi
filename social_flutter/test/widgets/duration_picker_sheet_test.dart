// The duration wheel must not silently revert to Cupertino defaults.
//
// CupertinoPicker draws every off-centre row at a hard-coded 44.7% opacity and
// inks its rows with CupertinoColors.label — pure black, resolved against the
// *OS* appearance rather than the app's theme. Over nt.sand that lands near
// 2.9:1, which is what made "Time to spend" unreadable in light mode. These
// tests pin the two properties that fixed it (the rows carry the app's own ink,
// selected and not) and the contract the call sites depend on: Cancel applies
// nothing.
//
// Two later rules (2026-12-07): a trip's recommended time leaves `minutes` out
// and gets days and hours only; and every row a wheel passes ticks once, on
// Android as on an iPhone, where CupertinoPicker ticks on iOS alone.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ntripi/core/services/haptics_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/duration_picker_sheet.dart';

/// Records every cue instead of firing it.
class _RecordingHaptics implements HapticsService {
  final fired = <Haptic>[];

  @override
  void fire(Haptic haptic, {int scale = 1}) => fired.add(haptic);
}

/// A wheel turning at 60 Hz. pumpAndSettle's default 100 ms step moves the
/// wheel past more than one row per frame, and a skipped row never ticks.
const _frame = Duration(milliseconds: 16);

/// The tick is felt on both phones; until 2026-12-07 it was the iPhone's alone.
final _phones = TargetPlatformVariant(
  const {TargetPlatform.android, TargetPlatform.iOS},
);

/// Pumps a themed host and returns a context under its Navigator.
Future<BuildContext> _pumpHost(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  late BuildContext ctx;
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildNtripiTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const Text('host');
            },
          ),
        ),
      ),
    ),
  );
  return ctx;
}

TextStyle _styleOf(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!;

void main() {
  testWidgets('rows use the app ink, not the Cupertino default', (
    tester,
  ) async {
    final ctx = await _pumpHost(tester);
    showDurationPickerSheet(
      context: ctx,
      title: 'Time to spend',
      days: 0,
      hours: 2,
      minutes: 0,
    );
    await tester.pumpAndSettle();

    final nt = NtripiColors.light;

    final selected = _styleOf(tester, '2 h');
    expect(selected.color, nt.bark);
    expect(selected.fontWeight, FontWeight.w700);

    // The row that CupertinoPicker would have drawn at 44.7% opacity.
    final neighbour = _styleOf(tester, '3 h');
    expect(neighbour.color, nt.text2);
    expect(neighbour.fontWeight, FontWeight.w500);
  });

  testWidgets('Cancel resolves to null and Done to the current parts', (
    tester,
  ) async {
    var ctx = await _pumpHost(tester);
    final cancelled = showDurationPickerSheet(
      context: ctx,
      title: 'Time to spend',
      days: 1,
      hours: 2,
      minutes: 3,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await cancelled, isNull);

    ctx = await _pumpHost(tester);
    final done = showDurationPickerSheet(
      context: ctx,
      title: 'Time to spend',
      days: 1,
      hours: 2,
      minutes: 3,
    );
    await tester.pumpAndSettle();
    expect(find.text('03 min'), findsOneWidget); // a stop's minutes wheel
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(await done, (days: 1, hours: 2, minutes: 3));
  });

  testWidgets(
    'left without minutes, the sheet is days and hours, and Done answers '
    'minutes 0',
    (tester) async {
      final ctx = await _pumpHost(tester);
      final done = showDurationPickerSheet(
        context: ctx,
        title: 'Recommended time to spend',
        days: 1,
        hours: 2,
      );
      await tester.pumpAndSettle();

      expect(find.text('1 d'), findsOneWidget);
      expect(find.text('2 h'), findsOneWidget);
      // Every row of a minutes wheel ends in " min" ("03 min" above).
      expect(find.textContaining(' min'), findsNothing);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(await done, (days: 1, hours: 2, minutes: 0));
    },
  );

  group('the tick', () {
    testWidgets(
      'opening ticks nothing; a tapped row ticks once for every row the wheel '
      'passes, either way',
      (tester) async {
        final haptics = _RecordingHaptics();
        final ctx = await _pumpHost(
          tester,
          overrides: [hapticsServiceProvider.overrideWith((_) => haptics)],
        );
        showDurationPickerSheet(
          context: ctx,
          title: 'Time to spend',
          days: 0,
          hours: 2,
          minutes: 0,
        );
        await tester.pumpAndSettle();
        expect(haptics.fired, isEmpty);

        await tester.tap(find.text('5 h')); // 3 h, 4 h, 5 h
        await tester.pumpAndSettle(_frame);
        expect(haptics.fired, List.filled(3, Haptic.selection));

        haptics.fired.clear();
        await tester.tap(find.text('3 h')); // 4 h, 3 h
        await tester.pumpAndSettle(_frame);
        expect(haptics.fired, List.filled(2, Haptic.selection));
      },
      variant: _phones,
    );

    testWidgets(
      'a drag ticks once for every row it turns the wheel by',
      (tester) async {
        final haptics = _RecordingHaptics();
        final ctx = await _pumpHost(
          tester,
          overrides: [hapticsServiceProvider.overrideWith((_) => haptics)],
        );
        final done = showDurationPickerSheet(
          context: ctx,
          title: 'Recommended time to spend',
          days: 0,
          hours: 2,
        );
        await tester.pumpAndSettle();

        // Upward, in finger-sized steps, as a real drag arrives.
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('2 h')),
        );
        for (var i = 0; i < 14; i++) {
          await gesture.moveBy(const Offset(0, -10));
          await tester.pump(_frame);
        }
        await gesture.up();
        await tester.pumpAndSettle(_frame);

        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        final picked = (await done)!;
        expect(picked.hours, greaterThan(2));
        expect(haptics.fired, List.filled(picked.hours - 2, Haptic.selection));
      },
      variant: _phones,
    );
  });
}
