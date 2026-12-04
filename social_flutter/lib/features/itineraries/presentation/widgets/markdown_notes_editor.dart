// widgets/markdown_notes_editor.dart — Markdown-source notes editor with
// a small formatting toolbar (B, I, H1, H2, bullet, numbered) and an
// Edit/Preview toggle. In readOnly mode it renders MarkdownBody only.
//
// User-supplied links are intentionally inert: typed link syntax renders
// as plain unstyled text and tapping does nothing. This avoids exposing
// a phishing surface in shared/public itinerary notes.

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/utils/markdown_plain_text.dart';
import 'package:ntripi/shared/widgets/expandable_text.dart';
import 'package:ntripi/shared/widgets/field_help.dart';

class MarkdownNotesEditor extends StatefulWidget {
  final TextEditingController controller;
  final bool readOnly;

  /// The heading inside the box. Null: none — a section label above it
  /// already names the text.
  final String? label;
  final String? helpTitle;
  final String? helpMessage;

  /// Shown in the empty field.
  final String? hintText;

  const MarkdownNotesEditor({
    super.key,
    required this.controller,
    required this.readOnly,
    this.label,
    this.helpTitle,
    this.helpMessage,
    this.hintText,
  });

  @override
  State<MarkdownNotesEditor> createState() => _MarkdownNotesEditorState();
}

class _MarkdownNotesEditorState extends State<MarkdownNotesEditor> {
  bool _previewMode = false;

  @override
  Widget build(BuildContext context) {
    if (widget.readOnly) {
      return _ReadOnlyNotes(text: widget.controller.text, label: widget.label);
    }

    // nt.border, not dividerColor: the theme never sets dividerColor, so that
    // falls through to M3's outlineVariant — a grey against the green hairline
    // every card and field around this one is drawn with.
    final borderColor = context.nt.border;
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w500,
        );
    final label = widget.label;
    final hasHelp =
        widget.helpTitle != null && widget.helpMessage != null;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        // A field's, like the ones inputDecorationTheme draws around it.
        borderRadius: BorderRadius.circular(NtripiRadius.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 0),
              child: hasHelp
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label, style: labelStyle),
                        const SizedBox(width: 2),
                        FieldHelpIcon(
                          helpTitle: widget.helpTitle!,
                          helpMessage: widget.helpMessage!,
                          size: 16,
                        ),
                      ],
                    )
                  : Text(label, style: labelStyle),
            ),
          _Toolbar(
            controller: widget.controller,
            previewMode: _previewMode,
            onTogglePreview: (v) => setState(() => _previewMode = v),
            disabled: _previewMode,
          ),
          const Divider(height: 1),
          if (_previewMode)
            _PreviewBody(text: widget.controller.text)
          else
            TextField(
              controller: widget.controller,
              minLines: 4,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: InputBorder.none,
                isDense: true,
                hintText: widget.hintText,
              ),
            ),
        ],
      ),
    );
  }
}

class _ReadOnlyNotes extends StatelessWidget {
  final String text;
  final String? label;
  const _ReadOnlyNotes({required this.text, required this.label});

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label case final label?) ...[
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
        ],
        InertMarkdownBody(data: text),
      ],
    );
  }
}

class _PreviewBody extends StatelessWidget {
  final String text;
  const _PreviewBody({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: text.trim().isEmpty
          ? Text(
              AppLocalizations.of(context)!.nothingToPreview,
              style: TextStyle(
                color: Theme.of(context).hintColor,
                fontStyle: FontStyle.italic,
              ),
            )
          : InertMarkdownBody(data: text),
    );
  }
}

/// Markdown renderer used everywhere notes are displayed.
///
/// Intentional choices:
/// - `md.ExtensionSet.none` — no GFM extensions, no www auto-linking.
/// - No `onTapLink` — taps on link nodes do nothing.
/// - `styleSheet.a` matches body text — typed link syntax is visually
///   indistinguishable from regular text, so users don't perceive
///   user-supplied URLs as clickable.
/// - `imageBuilder` draws an image as its description text and never loads
///   it: `![alt](https://…)` (or a `data:`, `file:` or asset address) would
///   otherwise show a picture no image check ever saw, from a host that learns
///   who is reading — the renderer's default loads every one of them.
class InertMarkdownBody extends StatelessWidget {
  final String data;

  /// Merged over the theme's body text — paragraphs, list items, links — so a
  /// note drawn smaller than the body keeps its size once unfolded. Headings
  /// keep the theme's.
  final TextStyle? style;

  const InertMarkdownBody({super.key, required this.data, this.style});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = MarkdownStyleSheet.fromTheme(theme);
    final bodyStyle = theme.textTheme.bodyMedium?.merge(style);
    return MarkdownBody(
      data: data,
      selectable: true,
      softLineBreak: true,
      extensionSet: md.ExtensionSet.none,
      styleSheet: base.copyWith(p: bodyStyle, listBullet: bodyStyle, a: bodyStyle),
      imageBuilder: (_, _, alt) => (alt == null || alt.trim().isEmpty)
          ? const SizedBox.shrink()
          : Text(alt, style: bodyStyle),
    );
  }
}

/// A markdown text folded to [maxLines] lines of its words without the markup
/// — never a `**` or a `#` — with "view more" opening it in place, formatted
/// by [InertMarkdownBody]. Folded to one line there is no link: a tap on the
/// line opens it (see [ExpandableText.maxLines]). A text short enough to need
/// no fold shows formatted at once. A trip's description and best-time note, a
/// stop's notes on its card and a review's note fold through it.
class FoldedMarkdown extends StatelessWidget {
  const FoldedMarkdown(
    this.data, {
    super.key,
    this.maxLines = 2,
    this.style,
    this.expandOnTextTap = false,
  });

  final String data;
  final int maxLines;

  /// Merged over the theme's body text, folded and unfolded alike.
  final TextStyle? style;

  /// See [ExpandableText.expandOnTextTap] — off where the text sits inside
  /// something with a tap of its own.
  final bool expandOnTextTap;

  @override
  Widget build(BuildContext context) {
    return ExpandableText(
      data,
      maxLines: maxLines,
      foldedText: markdownPlainText(data),
      style: Theme.of(context).textTheme.bodyMedium?.merge(style),
      expandOnTextTap: expandOnTextTap,
      expandedBuilder: (context, text) =>
          InertMarkdownBody(data: text, style: style),
    );
  }
}

class _Toolbar extends StatelessWidget {
  final TextEditingController controller;
  final bool previewMode;
  final ValueChanged<bool> onTogglePreview;
  final bool disabled;

  const _Toolbar({
    required this.controller,
    required this.previewMode,
    required this.onTogglePreview,
    required this.disabled,
  });

  void _wrap(String marker, {required String placeholder}) {
    final sel = controller.selection;
    final text = controller.text;
    if (!sel.isValid) {
      final insertion = '$marker$placeholder$marker';
      controller.value = TextEditingValue(
        text: text + insertion,
        selection: TextSelection(
          baseOffset: text.length + marker.length,
          extentOffset: text.length + marker.length + placeholder.length,
        ),
      );
      return;
    }
    if (sel.isCollapsed) {
      final insertion = '$marker$placeholder$marker';
      final newText = text.replaceRange(sel.start, sel.end, insertion);
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: sel.start + marker.length,
          extentOffset: sel.start + marker.length + placeholder.length,
        ),
      );
    } else {
      final selected = text.substring(sel.start, sel.end);
      final newText =
          text.replaceRange(sel.start, sel.end, '$marker$selected$marker');
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: sel.start + marker.length,
          extentOffset: sel.start + marker.length + selected.length,
        ),
      );
    }
  }

  void _prefixLines(String prefix) {
    final text = controller.text;
    final sel = controller.selection;
    final hasSel = sel.isValid;

    final start = hasSel ? sel.start : text.length;
    final end = hasSel ? sel.end : text.length;

    final (lineStart, lineEnd) = _lineRange(text, start, end);

    final block = text.substring(lineStart, lineEnd);
    final newBlock =
        block.split('\n').map((line) => '$prefix$line').join('\n');
    final newText = text.replaceRange(lineStart, lineEnd, newBlock);

    final addedTotal = newBlock.length - block.length;
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: end + addedTotal),
    );
  }

  void _prefixOrdered() {
    final text = controller.text;
    final sel = controller.selection;
    final hasSel = sel.isValid;

    final start = hasSel ? sel.start : text.length;
    final end = hasSel ? sel.end : text.length;

    final (lineStart, lineEnd) = _lineRange(text, start, end);

    final block = text.substring(lineStart, lineEnd);
    final lines = block.split('\n');
    final newBlock = [
      for (var i = 0; i < lines.length; i++) '${i + 1}. ${lines[i]}',
    ].join('\n');
    final newText = text.replaceRange(lineStart, lineEnd, newBlock);

    final addedTotal = newBlock.length - block.length;
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: end + addedTotal),
    );
  }

  // Returns the (lineStart, lineEnd) byte range of all lines touched by the
  // [start, end] selection. lineStart is 0 when the selection starts at the
  // very beginning of the document — guarded explicitly because
  // String.lastIndexOf throws RangeError on a negative start argument.
  static (int, int) _lineRange(String text, int start, int end) {
    final lineStart =
        start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
    var lineEnd = text.indexOf('\n', end);
    if (lineEnd == -1) lineEnd = text.length;
    return (lineStart, lineEnd);
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = disabled
        ? Theme.of(context).disabledColor
        : Theme.of(context).iconTheme.color;

    Widget btn({
      required IconData icon,
      required String tooltip,
      required VoidCallback action,
    }) {
      return IconButton(
        icon: Icon(icon, size: 18, color: iconColor),
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        onPressed: disabled ? null : action,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  btn(
                    icon: Icons.format_bold,
                    tooltip: AppLocalizations.of(context)!.mdBoldTooltip,
                    action: () => _wrap('**', placeholder: 'bold'),
                  ),
                  btn(
                    icon: Icons.format_italic,
                    tooltip: AppLocalizations.of(context)!.mdItalicTooltip,
                    action: () => _wrap('*', placeholder: 'italic'),
                  ),
                  btn(
                    icon: Icons.title,
                    tooltip: AppLocalizations.of(context)!.mdHeading1Tooltip,
                    action: () => _prefixLines('# '),
                  ),
                  btn(
                    icon: Icons.text_fields,
                    tooltip: AppLocalizations.of(context)!.mdHeading2Tooltip,
                    action: () => _prefixLines('## '),
                  ),
                  btn(
                    icon: Icons.format_list_bulleted,
                    tooltip: AppLocalizations.of(context)!.mdBulletListTooltip,
                    action: () => _prefixLines('- '),
                  ),
                  btn(
                    icon: Icons.format_list_numbered,
                    tooltip: AppLocalizations.of(context)!.mdNumberedListTooltip,
                    action: _prefixOrdered,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SegmentedButton<bool>(
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: WidgetStatePropertyAll(
                TextStyle(fontSize: 11),
              ),
            ),
            segments: [
              ButtonSegment(value: false, label: Text(AppLocalizations.of(context)!.mdEditTab)),
              ButtonSegment(value: true, label: Text(AppLocalizations.of(context)!.mdPreviewTab)),
            ],
            selected: {previewMode},
            onSelectionChanged: (s) => onTogglePreview(s.first),
            showSelectedIcon: false,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

