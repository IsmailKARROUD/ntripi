// shared/widgets/expandable_text.dart — a text folded to a few lines, with
// "… view more" / "view less" when it does not fit; folded to one line, it
// ends in "…" alone and the line itself opens and folds it.
//
// The one widget for it: a trip's description and best-time note, stop-card
// notes, trip-wide note chips, review notes and a transport leg's thoughts. Two
// private copies had grown apart, and both measured the overflow with a bare
// TextPainter — no theme font, no text scaler, no bold-text — so under large
// accessibility text a note rendered ellipsised with no link to the rest of it.
//
// A markdown text folds to its words without the markup ([foldedText]) and
// opens to the formatted text ([expandedBuilder]); one short enough to need no
// fold shows formatted at once. Until 2026-11-09 a short note showed its `**`
// and `#` as typed, because only "view more" ever formatted it.
//
// A one-line fold has no room for a link (a note chip is one line tall): a tap
// on the line opens it, and a tap on it or anywhere else on its page folds it.
// Until 2026-12-04 a trip-wide note longer than the screen could not be read
// in full outside edit mode.
//
// Folding brings the text's top back into view when it had scrolled off: "view
// less" at the end of a long description left the reader deep in the stops.
//
// Never place it under IntrinsicHeight: the overflow check is a LayoutBuilder,
// which throws on an intrinsic query (the 2026-09-29 parallel-stops freeze,
// test/widgets/parallel_stop_group_layout_test.dart).

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';

class ExpandableText extends StatefulWidget {
  const ExpandableText(
    this.text, {
    super.key,
    this.maxLines = 2,
    this.foldedText,
    this.style,
    this.linkStyle,
    this.expandedBuilder,
    this.expandOnTextTap = false,
    this.onExpandedChanged,
  }) : assert(maxLines > 1 || expandOnTextTap,
            'A one-line fold has no link: only a tap on its text opens it.');

  final String text;

  /// Lines shown while folded. One line has no "view more" / "view less": the
  /// line ends in "…", a tap on it opens it, and a tap on it or anywhere else
  /// on its page folds it.
  final int maxLines;

  /// What the fold measures and shows, when not [text] itself — a markdown
  /// text's words without the markup (markdown_plain_text.dart).
  final String? foldedText;

  /// Defaults to 13/1.4 in `nt.text2`.
  final TextStyle? style;

  /// The "view more" / "view less" link. Defaults to 12/w600 in `nt.forest`.
  final TextStyle? linkStyle;

  /// Renders the unfolded text, and a text short enough to need no fold —
  /// markdown passes `InertMarkdownBody`. Defaults to the same plain text,
  /// unclamped. Opened from one line, it keeps its own taps (selecting text)
  /// and folds only on a tap elsewhere.
  final Widget Function(BuildContext context, String text)? expandedBuilder;

  /// Tapping the folded text unfolds it too. Off where the text sits inside
  /// something with a tap of its own (a stop card opens its stop). Required
  /// for one line, where the text is the only way in.
  final bool expandOnTextTap;

  /// Called each time the text opens (true) or folds (false) — never for the
  /// first build.
  final ValueChanged<bool>? onExpandedChanged;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _expanded = false;

  /// A pointer that went down elsewhere on the page while a one-line text was
  /// open, followed to its lift: a tap folds the text, a scroll does not.
  int? _outsidePointer;
  Offset _outsideDown = Offset.zero;
  double _outsideSlop = kTouchSlop;

  bool get _oneLine => widget.maxLines == 1;

  @override
  void dispose() {
    _stopFollowing();
    super.dispose();
  }

  /// Whether the text needs more than [ExpandableText.maxLines] at [maxWidth],
  /// measured with everything `Text` renders it with — measuring with less is
  /// how a folded note ended up with no link.
  bool _overflows(
      BuildContext context, String text, TextStyle style, double maxWidth) {
    var effective = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: effective),
      maxLines: widget.maxLines,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: maxWidth);
    final overflows = painter.didExceedMaxLines;
    painter.dispose();
    return overflows;
  }

  void _toggle() => _setExpanded(!_expanded);

  void _setExpanded(bool expanded) {
    if (expanded == _expanded) return;
    setState(() => _expanded = expanded);
    widget.onExpandedChanged?.call(expanded);
    if (!expanded) _revealAfterFold();
  }

  /// A pointer went down outside an open one-line text. Not a tap yet: it
  /// folds the text only if it lifts close to where it went down.
  void _onTapOutside(PointerDownEvent event) {
    if (!_expanded || _outsidePointer != null) return;
    if (KeepFoldsOpen._pointers.contains(event.pointer)) return;
    if (!_landsOnThisPage(event)) return;
    _outsidePointer = event.pointer;
    _outsideDown = event.position;
    _outsideSlop = computeHitSlop(
        event.kind, MediaQuery.maybeGestureSettingsOf(context));
    GestureBinding.instance.pointerRouter
        .addRoute(event.pointer, _followOutsidePointer);
  }

  void _followOutsidePointer(PointerEvent event) {
    if (event is PointerMoveEvent) {
      // Past the slop it is a scroll or a drag, which leaves the text open.
      if ((event.position - _outsideDown).distance > _outsideSlop) {
        _stopFollowing();
      }
    } else if (event is PointerUpEvent) {
      _stopFollowing();
      if (mounted) _setExpanded(false);
    } else if (event is PointerCancelEvent) {
      // Also how a long-press that opens a sheet ends: a push cancels pointers.
      _stopFollowing();
    }
  }

  void _stopFollowing() {
    final pointer = _outsidePointer;
    if (pointer == null) return;
    _outsidePointer = null;
    GestureBinding.instance.pointerRouter
        .removeRoute(pointer, _followOutsidePointer);
  }

  /// Whether [event] went down on this text's own page — not on the selection
  /// toolbar (Copy) or its handles, which draw in an overlay entry above it.
  /// (A sheet or dialog above the page silences [TapRegion] by itself.)
  bool _landsOnThisPage(PointerDownEvent event) {
    final page = ModalRoute.of(context)?.subtreeContext?.findRenderObject();
    if (page == null) return true;
    final hit = HitTestResult();
    GestureBinding.instance.hitTestInView(hit, event.position, event.viewId);
    return hit.path.any((entry) => identical(entry.target, page));
  }

  /// After a fold, brings the text's top back into view if it had scrolled
  /// off the top of its scroll view. Never scrolls down.
  void _revealAfterFold() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
      final text = context.findRenderObject();
      final viewport = scrollable?.context.findRenderObject();
      if (scrollable == null ||
          scrollable.axisDirection != AxisDirection.down ||
          text is! RenderBox ||
          !text.attached ||
          viewport is! RenderBox) {
        return;
      }
      final position = scrollable.position;
      if (!position.hasPixels || !position.hasContentDimensions) return;
      // A page drawn under the status bar does not show what lies beneath it.
      final visibleTop = math.max(viewport.localToGlobal(Offset.zero).dy,
          MediaQuery.paddingOf(context).top);
      final hidden = visibleTop - text.localToGlobal(Offset.zero).dy;
      if (hidden <= 0) return;
      position.animateTo(
        math.max(position.minScrollExtent, position.pixels - hidden),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _tappable(Widget child) => GestureDetector(
        onTap: _toggle,
        behavior: HitTestBehavior.opaque,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final style = widget.style ??
        TextStyle(fontSize: 13, height: 1.4, color: nt.text2);
    final linkStyle = widget.linkStyle ??
        TextStyle(fontSize: 12, color: nt.forest, fontWeight: FontWeight.w600);

    return LayoutBuilder(
      builder: (context, constraints) {
        final foldedText = widget.foldedText ?? widget.text;
        final overflows =
            _overflows(context, foldedText, style, constraints.maxWidth);
        final builder = widget.expandedBuilder;
        final Widget body;
        if (_expanded || !overflows) {
          final formatted =
              builder?.call(context, widget.text) ?? Text(widget.text, style: style);
          if (builder != null && !_expanded && !widget.expandOnTextTap) {
            // A short text inside something with a tap of its own (a stop card
            // opens its stop) must not take that tap: selectable markdown would.
            body = IgnorePointer(child: formatted);
          } else if (_oneLine && _expanded && builder == null) {
            body = _tappable(formatted);
          } else {
            body = formatted;
          }
        } else {
          final folded = Text(
            foldedText,
            style: style,
            maxLines: widget.maxLines,
            overflow: TextOverflow.ellipsis,
          );
          body = widget.expandOnTextTap ? _tappable(folded) : folded;
        }

        if (_oneLine) {
          if (!overflows && !_expanded) return body;
          return TapRegion(
            // Only while open, and not on a route or tab out of sight.
            enabled: _expanded && TickerMode.valuesOf(context).enabled,
            onTapOutside: _onTapOutside,
            child: Semantics(
              container: true,
              expanded: _expanded,
              child: body,
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            body,
            if (overflows || _expanded)
              Semantics(
                // Its own node, so the link is not merged into a surrounding row.
                container: true,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggle,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      _expanded ? l10n.viewLess : l10n.viewMore,
                      style: linkStyle,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Taps on what this wraps never fold an open one-line [ExpandableText]: "See
/// translation" swaps the very text being read, and must leave it open.
class KeepFoldsOpen extends StatelessWidget {
  const KeepFoldsOpen({super.key, required this.child});

  final Widget child;

  /// Pointers down on any [KeepFoldsOpen] right now. The app-wide tap-outside
  /// check hears a pointer after the widgets under it, so the id is here first.
  static final Set<int> _pointers = <int>{};

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (event) => _pointers.add(event.pointer),
        onPointerUp: (event) => _pointers.remove(event.pointer),
        onPointerCancel: (event) => _pointers.remove(event.pointer),
        child: child,
      );
}
