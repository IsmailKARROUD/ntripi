// features/auth/presentation/widgets/auth_field_label.dart — the small label
// over a sign-in or sign-up field, and its "?" when the field has help.
//
// The label wraps. In one Row with its "?", a long one ran off a narrow phone
// at large text and took the "?" with it; Login and Register each kept a copy
// of that Row until 2026-12-04.

import 'package:flutter/material.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/shared/widgets/field_help.dart';

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key, this.helpTitle, this.helpMessage});

  final String text;

  /// The "?" shows only when both are given.
  final String? helpTitle;
  final String? helpMessage;

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final labelStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: nt.text2,
    );
    final helpTitle = this.helpTitle;
    final helpMessage = this.helpMessage;
    if (helpTitle == null || helpMessage == null) {
      return Text(text, style: labelStyle);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(child: Text(text, style: labelStyle)),
        const SizedBox(width: 2),
        FieldHelpIcon(
          helpTitle: helpTitle,
          helpMessage: helpMessage,
          size: 16,
          color: nt.text2,
        ),
      ],
    );
  }
}
