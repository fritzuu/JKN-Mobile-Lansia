import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';
import 'elder_section_card.dart';

/// Sky-blue layered wave header with contrast-backed typography,
/// grandparents illustration, Mobile JKN brand chip, and standardized Mode Lansia control.
class JknHeroHeader extends StatelessWidget {
  const JknHeroHeader({
    super.key,
    required this.palette,
    required this.eyebrow,
    required this.headline,
    this.subtitle,
    required this.onOpenElderSettings,
    this.elderBadgeText = 'Mode Lansia',
    this.extraAction,
  });

  final JknPalette palette;
  final String eyebrow;
  final String headline;
  final String? subtitle;
  final VoidCallback onOpenElderSettings;
  final String elderBadgeText;
  final Widget? extraAction;

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final int heroAvatarPx = ((palette.isJumbo ? 84 : 102) * dpr).round();
    final int logoCachePx = (32 * dpr).round();
    final int waveCachePx = (MediaQuery.sizeOf(context).width * dpr).round().clamp(320, 960);

    return RepaintBoundary(
      child: Stack(
        children: <Widget>[
        Positioned.fill(
          child: Image.asset(
            'assets/images/hero-wave-bg.jpg',
            cacheWidth: waveCachePx,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFF60A5FA), Color(0xFFE0F2FE)],
                ),
              ),
            ),
          ),
        ),
        if (palette.warmAntiGlare)
          Positioned.fill(
            child: ColoredBox(
              color: const Color(0xFFFEF3C7).withValues(alpha: 0.34),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 52,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    palette.background.withValues(alpha: 0.0),
                    palette.background,
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: palette.itemSpacing,
                    spacing: palette.itemSpacing,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Container(
                        constraints: BoxConstraints(minHeight: palette.compactButtonHeight),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surface.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(palette.controlRadius),
                          border: Border.all(
                            color: palette.border,
                            width: palette.borderWidth,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/images/logo-mobile-jkn.png',
                                width: 32,
                                height: 32,
                                cacheWidth: logoCachePx,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Icon(
                                  Icons.health_and_safety_rounded,
                                  size: 24,
                                  color: palette.emerald,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Mobile JKN',
                                style: palette.bodyStyle(16).copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: palette.deepNavy,
                                      height: 1.1,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElderCompactButton(
                        key: const Key('hero-mode-lansia-button'),
                        label: elderBadgeText,
                        icon: Icons.accessibility_new_rounded,
                        palette: palette,
                        tone: ElderCompactTone.primarySoft,
                        onPressed: onOpenElderSettings,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.surface.withValues(alpha: palette.warmAntiGlare ? 0.90 : 0.84),
                    borderRadius: BorderRadius.circular(palette.cardRadius),
                    border: Border.all(
                      color: palette.highContrastBorders
                          ? palette.border
                          : palette.surface.withValues(alpha: 0.9),
                      width: palette.borderWidth,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              eyebrow,
                              style: palette.bodyStyle(16).copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: palette.textSecondary,
                                  ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              headline,
                              style: palette.titleStyle(23).copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: palette.textPrimary,
                                    height: 1.18,
                                  ),
                            ),
                            if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 5),
                              Text(
                                subtitle!,
                                style: palette.mutedStyle(16),
                              ),
                            ],
                            if (extraAction != null) ...<Widget>[
                              const SizedBox(height: 12),
                              extraAction!,
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: palette.isJumbo ? 84 : 102,
                        height: palette.isJumbo ? 84 : 102,
                        child: Image.asset(
                          'assets/images/lansia-hero.png',
                          cacheWidth: heroAvatarPx,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.elderly_rounded,
                            size: 62,
                            color: palette.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}
