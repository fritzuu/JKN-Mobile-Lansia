import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';

/// Standardized container card enforcing uniform surface color, radius,
/// border width, and inner padding from [JknPalette].
class ElderSectionCard extends StatelessWidget {
  const ElderSectionCard({
    super.key,
    required this.palette,
    required this.child,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.padding,
  });

  final JknPalette palette;
  final Widget child;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? palette.cardPadding,
      decoration: BoxDecoration(
        color: backgroundColor ?? palette.surface,
        borderRadius: BorderRadius.circular(palette.cardRadius),
        border: Border.all(
          color: borderColor ?? palette.border,
          width: borderWidth ?? palette.borderWidth,
        ),
      ),
      child: child,
    );
  }
}

enum ElderCompactTone {
  neutral,
  primarySoft,
  dangerSoft,
  amberSoft,
  emeraldSoft,
}

/// Standardized compact action button (`>= palette.compactButtonHeight`) used for
/// inline actions, AppBar buttons, sheet close buttons, and audio controls.
class ElderCompactButton extends StatefulWidget {
  const ElderCompactButton({
    super.key,
    required this.label,
    required this.palette,
    required this.onPressed,
    this.icon,
    this.tone = ElderCompactTone.neutral,
    this.fullWidth = false,
  });

  final String label;
  final IconData? icon;
  final JknPalette palette;
  final VoidCallback? onPressed;
  final ElderCompactTone tone;
  final bool fullWidth;

  @override
  State<ElderCompactButton> createState() => _ElderCompactButtonState();
}

class _ElderCompactButtonState extends State<ElderCompactButton> {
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
    final bool disabled = widget.onPressed == null;
    final (Color bg, Color fg, Color border) = switch (widget.tone) {
      ElderCompactTone.neutral => (
          palette.surface,
          palette.textPrimary,
          palette.border,
        ),
      ElderCompactTone.primarySoft => (
          palette.surfaceSoft,
          palette.primaryBlue,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.primaryBlue,
        ),
      ElderCompactTone.dangerSoft => (
          palette.warmAntiGlare ? const Color(0xFFFAE6E6) : const Color(0xFFFEF2F2),
          palette.dangerRed,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.dangerRed,
        ),
      ElderCompactTone.amberSoft => (
          palette.warmAntiGlare ? const Color(0xFFFAF0D7) : const Color(0xFFFFFBEB),
          palette.amber,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.amber,
        ),
      ElderCompactTone.emeraldSoft => (
          palette.warmAntiGlare ? const Color(0xFFE7F5ED) : const Color(0xFFECFDF5),
          palette.emerald,
          palette.highContrastBorders ? const Color(0xFF0F172A) : palette.emerald,
        ),
    };

    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.label,
      child: SizedBox(
        width: widget.fullWidth ? double.infinity : null,
        child: Material(
          color: disabled ? bg.withValues(alpha: 0.45) : bg,
          borderRadius: radius,
          child: InkWell(
            onTap: disabled ? null : _handleTap,
            borderRadius: radius,
            child: Container(
              constraints: BoxConstraints(minHeight: palette.compactButtonHeight),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: disabled ? border.withValues(alpha: 0.45) : border,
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
                      size: 20 * palette.fontScaleFactor.clamp(1.0, 1.25),
                      color: fg,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: palette.bodyStyle(16).copyWith(
                            fontWeight: FontWeight.w800,
                            color: fg,
                            height: 1.2,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
