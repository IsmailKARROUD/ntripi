// features/auth/presentation/widgets/auth_header.dart — the row atop Register
// and the terms gate: Register's back button and the logo at the start edge,
// the theme and language pickers at the end.
//
// One row while it fits. At very large text, or on a narrow phone, the pickers
// stand below the logo: in one Row they ran off the screen (Register from about
// 1.58× text on a 360 px phone). Login gives its pickers a row of their own.

import 'package:flutter/material.dart';
import 'package:ntripi/core/ui/ntripi_logo.dart';
import 'package:ntripi/shared/widgets/locale_picker_button.dart';
import 'package:ntripi/shared/widgets/side_by_side_when_fits.dart';
import 'package:ntripi/shared/widgets/theme_picker_button.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, this.leading});

  /// Stands before the logo — Register's back button.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    return SideBySideWhenFits(
      runSpacing: 12,
      start: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 12)],
          const NtripiLogo(size: 28, showWordmark: true),
        ],
      ),
      // One form only: the pickers take keyboard focus, so no stackedEnd.
      end: const Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ThemePickerButton(),
            SizedBox(width: 8),
            LocalePickerButton(),
          ],
        ),
      ),
    );
  }
}
