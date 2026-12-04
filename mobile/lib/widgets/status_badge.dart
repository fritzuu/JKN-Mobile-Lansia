import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';

enum StatusTone { success, info, warning, danger, neutral }

/// Rounded status badge with clear contrast and zero color-only ambiguity.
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
          const Color(0xFFECFDF5),
          const Color(0xFF065F46),
          const Color(0xFF059669),
        ),
      StatusTone.info => (
          const Color(0xFFEFF6FF),
          const Color(0xFF1E3A8A),
          const Color(0xFF2563EB),
        ),
      StatusTone.warning => (
          const Color(0xFFFFFBEB),
          const Color(0xFF92400E),
          const Color(0xFFD97706),
        ),
      StatusTone.danger => (
          const Color(0xFFFEF2F2),
          const Color(0xFF991B1B),
          const Color(0xFFDC2626),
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
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: palette.highContrastBorders ? const Color(0xFF0F172A) : borderColor,
          width: palette.highContrastBorders ? 2.0 : 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5 * palette.fontScaleFactor,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
