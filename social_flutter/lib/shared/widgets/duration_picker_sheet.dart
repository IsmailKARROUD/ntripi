// shared/widgets/duration_picker_sheet.dart — the days/hours/minutes wheel.
//
// One sheet for every place that asks for a duration: the stop form's "Time
// to spend", the transport leg's "Duration" and a trip's "Recommended time to
// spend". The trip's is a minimum for a whole trip, so it leaves the minutes
// wheel out and is picked in days and hours.
//
// Deliberately NOT a CupertinoPicker. That widget hard-codes
// overAndUnderCenterOpacity = 0.447 (cupertino/picker.dart) and does not expose
// it, so every row but the centred one lands near 2.9:1 against the sheet's
// ground — under WCAG's 4.5:1, and unreachable by any colour choice, since black
// is already as dark as ink gets. ListWheelScrollView exposes that opacity; that single
// parameter is the whole reason for the rewrite. Dropping Cupertino also drops
// CupertinoColors, which resolve against the *OS* appearance whenever no
// ancestor supplies a brightness — wrong in an app whose theme is chosen
// independently of the system (themeModeProvider).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/services/haptics_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';

/// A duration as the forms store it. Kept as three fields rather than a
/// [Duration] because the wheels are three fields — "2 d" and "48 h" are the
/// same length of time but not the same answer to put back on the wheel.
typedef DurationParts = ({int days, int hours, int minutes});

/// [minutes] on the wheels: days, hours, minutes — all zero for null.
DurationParts durationPartsOf(int? minutes) {
  final total = minutes ?? 0;
  return (
    days: total ~/ (24 * 60),
    hours: total % (24 * 60) ~/ 60,
    minutes: total % 60,
  );
}

/// What the wheels picked, in minutes — null when every wheel is at zero,
/// which is how a value is cleared.
int? minutesOrNull(DurationParts parts) {
  final total = parts.days * 24 * 60 + parts.hours * 60 + parts.minutes;
  return total > 0 ? total : null;
}

// CupertinoPicker's own eyeballed geometry (cupertino/picker.dart:20-22),
// copied verbatim so the wheel keeps exactly the feel it had.
const double _diameterRatio = 1.07;
const double _perspective = 0.003;
const double _squeeze = 1.45;
const double _itemExtent = 44;

// The point of the exercise: legible off-centre rows. Cupertino's 0.447 is what
// made the numbers look washed out against the sheet.
const double _overAndUnderCenterOpacity = 0.9;

// Tap-a-row-to-centre-it, the other behaviour CupertinoPicker gave us for free
// (picker.dart:32-33).
const Duration _tapToScrollDuration = Duration(milliseconds: 300);
const Curve _tapToScrollCurve = Curves.easeInOut;

/// Opens the duration sheet and resolves to what the user picked, or `null` if
/// they cancelled or dismissed it.
///
/// Callers apply the result only when it is non-null, so a dismissed sheet
/// cannot half-apply — unlike the two `temp*`-locals-plus-outer-`setState`
/// blocks this replaces.
///
/// Leave [minutes] out for a duration picked in days and hours: the sheet then
/// has no minutes wheel and answers `minutes: 0`.
Future<DurationParts?> showDurationPickerSheet({
  required BuildContext context,
  required String title,
  required int days,
  required int hours,
  int? minutes,
}) {
  // No backgroundColor: bottomSheetTheme already paints nt.surface, the one ground.
  return showModalBottomSheet<DurationParts>(
    context: context,
    useRootNavigator: true,
    builder:
        (_) => _DurationPickerSheet(
          title: title,
          days: days,
          hours: hours,
          minutes: minutes,
        ),
  );
}

class _DurationPickerSheet extends StatefulWidget {
  const _DurationPickerSheet({
    required this.title,
    required this.days,
    required this.hours,
    required this.minutes,
  });

  final String title;
  final int days;
  final int hours;

  /// Null: no minutes wheel.
  final int? minutes;

  @override
  State<_DurationPickerSheet> createState() => _DurationPickerSheetState();
}

class _DurationPickerSheetState extends State<_DurationPickerSheet> {
  late int _days = widget.days;
  late int _hours = widget.hours;
  late int _minutes = widget.minutes ?? 0;

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Hand-drawn rather than showDragHandle: true, so it matches the
          // place-type sheet pixel for pixel.
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: nt.text3.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(NtripiRadius.pill),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel, style: TextStyle(color: nt.text2)),
                ),
                Flexible(
                  child: Text(
                    widget.title.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: nt.text2,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                TextButton(
                  onPressed:
                      () => Navigator.of(context).pop((
                        days: _days,
                        hours: _hours,
                        minutes: _minutes,
                      )),
                  child: Text(
                    l10n.doneTooltip,
                    style: TextStyle(
                      color: nt.forest,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: Stack(
              children: [
                // One band across all three wheels, the way a native
                // multi-component picker reads. IgnorePointer because
                // tap-to-scroll lives on the rows themselves.
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Container(
                        height: _itemExtent,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: nt.mist,
                          borderRadius: BorderRadius.circular(NtripiRadius.inset),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _DurationWheel(
                        count: 366,
                        initialItem: _days,
                        labelBuilder: (i) => '$i ${l10n.daysLabel}',
                        onChanged: (i) => _days = i,
                      ),
                    ),
                    Expanded(
                      child: _DurationWheel(
                        count: 24,
                        initialItem: _hours,
                        labelBuilder: (i) => '$i ${l10n.hoursLabel}',
                        onChanged: (i) => _hours = i,
                      ),
                    ),
                    if (widget.minutes != null)
                      Expanded(
                        child: _DurationWheel(
                          count: 60,
                          initialItem: _minutes,
                          labelBuilder:
                              (i) =>
                                  '${i.toString().padLeft(2, '0')} '
                                  '${l10n.minutesLabel}',
                          onChanged: (i) => _minutes = i,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationWheel extends ConsumerStatefulWidget {
  const _DurationWheel({
    required this.count,
    required this.initialItem,
    required this.labelBuilder,
    required this.onChanged,
  });

  final int count;
  final int initialItem;
  final String Function(int index) labelBuilder;
  final ValueChanged<int> onChanged;

  @override
  ConsumerState<_DurationWheel> createState() => _DurationWheelState();
}

class _DurationWheelState extends ConsumerState<_DurationWheel> {
  late final _controller = FixedExtentScrollController(
    initialItem: widget.initialItem,
  );
  late int _selected = widget.initialItem;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleChanged(int index) {
    setState(() => _selected = index); // repaints the bold/ink centre row
    widget.onChanged(index);
    // One tick per row on every platform, not iOS only as CupertinoPicker does:
    // on Android selectionClick is CLOCK_TICK, Android's own clock-picker tick.
    // Through HapticsService, which reads the app's Haptics switch.
    ref.read(hapticsServiceProvider).fire(Haptic.selection);
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return ListWheelScrollView.useDelegate(
      controller: _controller,
      physics: const FixedExtentScrollPhysics(),
      itemExtent: _itemExtent,
      diameterRatio: _diameterRatio,
      perspective: _perspective,
      squeeze: _squeeze,
      overAndUnderCenterOpacity: _overAndUnderCenterOpacity,
      onSelectedItemChanged: _handleChanged,
      // Builder, not a List.generate: the days wheel is 366 rows and only a
      // handful are ever on screen.
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: widget.count,
        builder: (context, index) {
          final selected = index == _selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap:
                () => _controller.animateToItem(
                  index,
                  duration: _tapToScrollDuration,
                  curve: _tapToScrollCurve,
                ),
            child: Center(
              child: Text(
                widget.labelBuilder(index),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? nt.bark : nt.text2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
