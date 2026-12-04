import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';

enum AccessibleButtonVariant {
  primary,
  emerald,
  amber,
  navy,
  secondary,
  danger,
  dangerOutline,
}

/// High-affordance action button built for elderly users with generous hit targets,
/// optional two-line guidance text, and adaptive high-contrast border styling.
class AccessibleButton extends StatelessWidget {
  const AccessibleButton({
    super.key,
    required this.label,
    required this.palette,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.variant = AccessibleButtonVariant.primary,
    this.fullWidth = true,
    this.minHeight,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final JknPalette palette;
  final VoidCallback? onPressed;
  final AccessibleButtonVariant variant;
  final bool fullWidth;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color borderColor) = switch (variant) {
      AccessibleButtonVariant.primary => (
          palette.primaryBlue,
          Colors.white,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.primaryBlue,
        ),
      AccessibleButtonVariant.emerald => (
          palette.emerald,
          Colors.white,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.emerald,
        ),
      AccessibleButtonVariant.amber => (
          palette.amber,
          Colors.white,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.amber,
        ),
      AccessibleButtonVariant.navy => (
          palette.deepNavy,
          Colors.white,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.deepNavy,
        ),
      AccessibleButtonVariant.secondary => (
          palette.surface,
          palette.textPrimary,
          palette.border,
        ),
      AccessibleButtonVariant.danger => (
          palette.dangerRed,
          Colors.white,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.dangerRed,
        ),
      AccessibleButtonVariant.dangerOutline => (
          palette.surface,
          palette.dangerRed,
          palette.dangerRed,
        ),
    };

    final double resolvedMinHeight = minHeight ?? palette.minButtonHeight;
    final bool disabled = onPressed == null;

    final Widget buttonContent = Container(
      constraints: BoxConstraints(minHeight: resolvedMinHeight),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: disabled ? bg.withValues(alpha: 0.45) : bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: disabled ? borderColor.withValues(alpha: 0.45) : borderColor,
          width: variant == AccessibleButtonVariant.secondary ||
                  variant == AccessibleButtonVariant.dangerOutline ||
                  palette.highContrastBorders
              ? palette.borderWidth
              : 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 22 * palette.fontScaleFactor.clamp(1.0, 1.25), color: fg),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  subtitle != null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: <Widget>[
                Text(
                  label,
                  textAlign: subtitle != null ? TextAlign.left : TextAlign.center,
                  style: TextStyle(
                    fontSize: 16 * palette.fontScaleFactor,
                    fontWeight: FontWeight.w800,
                    color: fg,
                    height: 1.25,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 13.5 * palette.fontScaleFactor,
                      fontWeight: FontWeight.w600,
                      color: fg.withValues(alpha: 0.9),
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: buttonContent,
        ),
      ),
    );
  }
}
