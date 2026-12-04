import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';
import 'accessible_button.dart';

/// Elderly-friendly confirmation dialog preventing accidental calls, cancellations, or deletions.
Future<bool> showElderConfirmDialog({
  required BuildContext context,
  required JknPalette palette,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal, Kembali',
  bool isDanger = false,
  IconData icon = Icons.help_outline_rounded,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      return Dialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.cardRadius),
          side: BorderSide(color: palette.border, width: palette.borderWidth),
        ),
        child: SingleChildScrollView(
          padding: palette.cardPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: palette.iconBoxSize,
                    height: palette.iconBoxSize,
                    decoration: BoxDecoration(
                      color: isDanger
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                    ),
                    child: Icon(
                      icon,
                      size: 28,
                      color: isDanger ? palette.dangerRed : palette.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(title, style: palette.sectionTitleStyle),
                  ),
                ],
              ),
              SizedBox(height: palette.itemSpacing + 4),
              Text(message, style: palette.bodyStyle(16)),
              SizedBox(height: palette.sectionSpacing),
              AccessibleButton(
                label: confirmLabel,
                palette: palette,
                variant: isDanger
                    ? AccessibleButtonVariant.danger
                    : AccessibleButtonVariant.emerald,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              SizedBox(height: palette.itemSpacing),
              AccessibleButton(
                label: cancelLabel,
                palette: palette,
                variant: AccessibleButtonVariant.secondary,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
