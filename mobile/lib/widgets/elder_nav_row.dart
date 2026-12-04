import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';
import 'status_badge.dart';

/// Unified navigation/action row used on Home, Menu Lainnya, Profile, and Notifications.
class ElderNavRow extends StatelessWidget {
  const ElderNavRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.palette,
    required this.onTap,
    this.iconBg,
    this.iconColor,
    this.trailingBadgeLabel,
    this.trailingBadgeTone = StatusTone.info,
    this.backgroundColor,
    this.borderColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final JknPalette palette;
  final VoidCallback onTap;
  final Color? iconBg;
  final Color? iconColor;
  final String? trailingBadgeLabel;
  final StatusTone trailingBadgeTone;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(palette.cardRadius);

    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: Material(
        color: backgroundColor ?? palette.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: BoxConstraints(minHeight: palette.minButtonHeight + 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: borderColor ?? palette.border,
                width: palette.borderWidth,
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: palette.iconBoxSize,
                  height: palette.iconBoxSize,
                  decoration: BoxDecoration(
                    color: iconBg ?? palette.surfaceSoft,
                    borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                  ),
                  child: Icon(
                    icon,
                    size: 26,
                    color: iconColor ?? palette.primaryBlue,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: palette.cardTitleStyle,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: palette.mutedStyle(16),
                      ),
                      if (trailingBadgeLabel != null) ...<Widget>[
                        const SizedBox(height: 8),
                        StatusBadge(
                          label: trailingBadgeLabel!,
                          palette: palette,
                          tone: trailingBadgeTone,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 30,
                  color: palette.primaryBlue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
