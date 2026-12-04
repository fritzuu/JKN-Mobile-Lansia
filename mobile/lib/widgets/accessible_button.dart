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
/// optional two-line guidance text, tremor anti-bounce protection, and unified theme tokens.
class AccessibleButton extends StatefulWidget {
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
  State<AccessibleButton> createState() => _AccessibleButtonState();
}

class _AccessibleButtonState extends State<AccessibleButton> {
  DateTime? _lastTapAt;

  void _handleTap() {
    final VoidCallback? callback = widget.onPressed;
    if (callback == null) {
      return;
    }
    if (widget.palette.largeTouchSpacing) {
      final DateTime now = DateTime.now();
      if (_lastTapAt != null &&
          now.difference(_lastTapAt!) < const Duration(milliseconds: 350)) {
        return;
      }
      _lastTapAt = now;
    }
    callback();
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final (Color bg, Color fg, Color borderColor) = switch (widget.variant) {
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

    final double resolvedMinHeight = widget.minHeight ?? palette.minButtonHeight;
    final bool disabled = widget.onPressed == null;
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    final Widget buttonContent = Container(
      constraints: BoxConstraints(minHeight: resolvedMinHeight),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: disabled ? bg.withValues(alpha: 0.45) : bg,
        borderRadius: radius,
        border: Border.all(
          color: disabled ? borderColor.withValues(alpha: 0.45) : borderColor,
          width: palette.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (widget.icon != null) ...<Widget>[
            Icon(
              widget.icon,
              size: 22 * palette.fontScaleFactor.clamp(1.0, 1.25),
              color: fg,
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  widget.subtitle != null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: <Widget>[
                Text(
                  widget.label,
                  textAlign: widget.subtitle != null ? TextAlign.left : TextAlign.center,
                  style: palette.bodyStyle(16).copyWith(
                        fontWeight: FontWeight.w800,
                        color: fg,
                        height: 1.25,
                      ),
                ),
                if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.left,
                    style: palette.mutedStyle(16).copyWith(
                          fontWeight: FontWeight.w600,
                          color: fg == Colors.white ? const Color(0xFFF1F5F9) : palette.textSecondary,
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

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.subtitle != null ? '${widget.label}. ${widget.subtitle}' : widget.label,
      child: SizedBox(
        width: widget.fullWidth ? double.infinity : null,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: disabled ? null : _handleTap,
            borderRadius: radius,
            child: buttonContent,
          ),
        ),
      ),
    );
  }
}
