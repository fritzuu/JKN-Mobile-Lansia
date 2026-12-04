import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';
import 'status_badge.dart';

/// Unified selectable radio/choice card.
/// Gap spacing is ALWAYS managed externally by the parent so margins are never inside [InkWell].
class ElderChoiceCard extends StatelessWidget {
  const ElderChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.subtitle,
    this.badgeLabel,
    this.badgeTone = StatusTone.info,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final String? badgeLabel;
  final StatusTone badgeTone;
  final IconData? icon;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Semantics(
      button: true,
      selected: selected,
      label: subtitle != null ? '$title. $subtitle' : title,
      child: Material(
        color: selected ? palette.surfaceSoft : palette.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: palette.minButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? palette.primaryBlue : palette.border,
                width: selected ? palette.activeBorderWidth : palette.borderWidth,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected ? palette.primaryBlue : palette.surfaceSoft,
                      borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                    ),
                    child: Icon(
                      icon,
                      size: 24,
                      color: selected ? Colors.white : palette.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: palette.bodyStyle(17).copyWith(
                              fontWeight: FontWeight.w800,
                              color: selected ? palette.deepNavy : palette.textPrimary,
                            ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: palette.mutedStyle(16),
                        ),
                      ],
                      if (badgeLabel != null && badgeLabel!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        StatusBadge(
                          label: badgeLabel!,
                          palette: palette,
                          tone: badgeTone,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 28,
                  color: selected ? palette.primaryBlue : palette.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
