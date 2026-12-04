// widgets/annotation_chip.dart — Colored chip for a stop or trip-wide note.
//
// Read on one line ending in "…" when it is longer: a tap opens the chip in
// place to the whole note, and a tap on it or anywhere else folds it back. In
// edit mode a tap opens the note's editor instead, which shows all of it.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/itineraries/domain/annotation.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/long_press_to_edit.dart';
import 'package:ntripi/shared/widgets/expandable_text.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';

/// Displays an annotation as a compact colored chip.
///
/// Colors convey intent at a glance:
///   advice  → green   (positive tip)
///   caution → orange  (be aware)
///   avoid   → red     (stay away)
///   info    → blue    (neutral)
class AnnotationChip extends ConsumerStatefulWidget {
  final Annotation annotation;

  /// Edit mode: a tap on the note opens its editor, and a pencil shows. Null
  /// in read mode, where a tap opens a long note in place instead.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Long-press to report this note. Null for the author and in edit mode.
  /// Deliberately without a visible affordance — a flag glyph on a chip this
  /// small would cost more of the text than it is worth.
  final VoidCallback? onReport;

  /// Owner shortcut in read mode: long-press opens the annotation editor.
  /// Mutually exclusive with [onReport] — an author never reports their own
  /// note, so the two never contend for the same press.
  final VoidCallback? onLongPressEdit;

  const AnnotationChip({
    super.key,
    required this.annotation,
    this.onEdit,
    this.onDelete,
    this.onReport,
    this.onLongPressEdit,
  });

  // Compact outline-icon variant; colors come from the shared editorial
  // pairs on NtripiColors so the chip follows the theme.
  static const _icons = {
    AnnotationType.advice: Icons.lightbulb_outline,
    AnnotationType.caution: Icons.warning_amber_outlined,
    AnnotationType.avoid: Icons.block,
    AnnotationType.info: Icons.info_outline,
  };

  @override
  ConsumerState<AnnotationChip> createState() => _AnnotationChipState();
}

class _AnnotationChipState extends ConsumerState<AnnotationChip> {
  static const double _fontSize = 14;

  // About DM Sans's own line height, stated so the icons can be put on the
  // first line of an opened note.
  static const double _lineHeight = 1.3;
  static const double _textPadding = 2;
  static const Duration _resize = Duration(milliseconds: 180);

  /// The note is open, read in full.
  bool _open = false;

  /// Opening or folding, until the chip's size settles.
  bool _resizing = false;

  final _sizeKey = GlobalKey();

  @override
  void didUpdateWidget(AnnotationChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Edit mode replaces the fold, so leaving it starts folded again.
    if (widget.onEdit != null) {
      _open = false;
      _resizing = false;
    }
  }

  void _onOpenChanged(bool open) {
    setState(() {
      _open = open;
      _resizing = true;
    });
    // A fold that leaves the size as it was starts no animation, so no onEnd.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = _sizeKey.currentContext?.findRenderObject();
      if (mounted &&
          _resizing &&
          size is RenderAnimatedSize &&
          !size.isAnimating) {
        setState(() => _resizing = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final annotation = widget.annotation;
    final onEdit = widget.onEdit;
    final onDelete = widget.onDelete;
    final config = (
      icon: AnnotationChip._icons[annotation.type]!,
      bg: annotation.type.bg(nt),
      fg: annotation.type.fg(nt),
    );
    // Edit/delete are mutations — offline the taps explain instead of firing.
    final online = ref.watch(isOnlineProvider).value ?? true;
    final VoidCallback? editTap =
        online ? onEdit : (onEdit != null ? () => showOfflineHint(context) : null);
    final VoidCallback? deleteTap = online
        ? onDelete
        : (onDelete != null ? () => showOfflineHint(context) : null);
    final deleteIcon = onDelete == null
        ? null
        : GestureDetector(
            onTap: deleteTap,
            child: Icon(Icons.close, size: 18, color: config.fg),
          );

    final Widget content;
    if (onEdit != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: 16, color: config.fg),
          const SizedBox(width: 4),
          Flexible(
            child: GestureDetector(
              onTap: editTap,
              child: Text(
                annotation.content,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: config.fg, fontSize: _fontSize),
              ),
            ),
          ),
          const SizedBox(width: 2),
          GestureDetector(
            onTap: editTap,
            child: Icon(Icons.edit_outlined, size: 16, color: config.fg),
          ),
          if (deleteIcon != null) deleteIcon,
        ],
      );
    } else {
      final line =
          MediaQuery.textScalerOf(context).scale(_fontSize) * _lineHeight;
      // Where centring puts an icon beside one line, so opening moves nothing.
      EdgeInsets onFirstLine(double icon) => EdgeInsets.only(
          top: math.max(0, _textPadding + (line - icon) / 2));
      // Always in the tree, so no state is rebuilt away. Never at a zero
      // duration: AnimatedSize then asserts in its own layout.
      content = AnimatedSize(
        key: _sizeKey,
        duration: _resize,
        curve: Curves.easeInOut,
        alignment: AlignmentDirectional.topStart,
        onEnd: () {
          if (mounted && _resizing) setState(() => _resizing = false);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: onFirstLine(16),
              child: Icon(config.icon, size: 16, color: config.fg),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(_textPadding),
                child: ExpandableText(
                  annotation.content,
                  maxLines: 1,
                  expandOnTextTap: true,
                  style: TextStyle(
                    color: config.fg,
                    fontSize: _fontSize,
                    height: _lineHeight,
                  ),
                  onExpandedChanged: _onOpenChanged,
                ),
              ),
            ),
            if (deleteIcon != null)
              Padding(padding: onFirstLine(18), child: deleteIcon),
          ],
        ),
      );
    }

    // The inner detectors only claim taps, so the long-press reaches this one.
    // Nesting is safe: onReport is null for the author and onLongPressEdit is
    // null for viewers, so exactly one of the two detectors is ever live.
    return LongPressToEdit(
      onEdit: widget.onLongPressEdit,
      child: GestureDetector(
      onLongPress: widget.onReport,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: config.bg,
          // A pill's round ends would make a tall open note a capsule.
          borderRadius: BorderRadius.circular(
              _open || _resizing ? NtripiRadius.tile : NtripiRadius.pill),
        ),
        child: content,
      ),
      ),
    );
  }
}
