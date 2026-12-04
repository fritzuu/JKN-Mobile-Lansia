import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';

enum StatusTone { success, info, warning, danger, neutral }

/// Rounded pill badge using unified tokens with clear contrast and zero color-only ambiguity.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.palette,
    this.tone = StatusTone.info,
    this.icon,
  });

  final String label;
  final JknPalette palette;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color borderColor) = switch (tone) {
      StatusTone.success => (
          palette.warmAntiGlare ? const Color(0xFFE7F5ED) : const Color(0xFFECFDF5),
          const Color(0xFF03543F),
          const Color(0xFF047857),
        ),
      StatusTone.info => (
          palette.warmAntiGlare ? const Color(0xFFE8EEF8) : const Color(0xFFEFF6FF),
          const Color(0xFF1E3A8A),
          const Color(0xFF1D4ED8),
        ),
      StatusTone.warning => (
          palette.warmAntiGlare ? const Color(0xFFFAF0D7) : const Color(0xFFFFFBEB),
          const Color(0xFF78350F),
          const Color(0xFFB45309),
        ),
      StatusTone.danger => (
          palette.warmAntiGlare ? const Color(0xFFFAE6E6) : const Color(0xFFFEF2F2),
          const Color(0xFF991B1B),
          const Color(0xFFB91C1C),
        ),
      StatusTone.neutral => (
          palette.surfaceSoft,
          palette.textPrimary,
          palette.border,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(palette.badgeRadius),
        border: Border.all(
          color: palette.highContrastBorders ? const Color(0xFF0F172A) : borderColor,
          width: palette.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 17 * palette.fontScaleFactor.clamp(1.0, 1.25), color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: palette.badgeStyle(fg),
            ),
          ),
        ],
      ),
    );
  }
}
