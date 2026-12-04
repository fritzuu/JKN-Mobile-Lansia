import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';

/// Ultra-clean sky-blue layered wave header with big, crisp typography,
/// transparent grandparents illustration, authentic Mobile JKN logo, and Mode Lansia pill.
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
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: Image.asset(
            'assets/images/hero-wave-bg.jpg',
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
              color: const Color(0xFFFEF3C7).withValues(alpha: 0.24),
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
                    runSpacing: 8,
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: palette.highContrastBorders
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFBFDBFE),
                            width: 1.5,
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
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Icon(
                                  Icons.health_and_safety_rounded,
                                  size: 24,
                                  color: palette.emerald,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            const Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'mobile',
                                  style: TextStyle(
                                    fontSize: 11,
                                    height: 1.0,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0A56B3),
                                  ),
                                ),
                                Text(
                                  'JKN',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    height: 1.05,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          key: const Key('hero-mode-lansia-button'),
                          onTap: onOpenElderSettings,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 46),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: palette.highContrastBorders
                                    ? const Color(0xFF0F172A)
                                    : const Color(0xFFBFDBFE),
                                width: 1.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.accessibility_new_rounded,
                                  size: 20,
                                  color: Color(0xFF0A56B3),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  elderBadgeText,
                                  style: TextStyle(
                                    fontSize: 15 * palette.fontScaleFactor.clamp(1.0, 1.15),
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                  color: Color(0xFF0A56B3),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            eyebrow,
                            style: TextStyle(
                              fontSize: 16 * palette.fontScaleFactor,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A).withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            headline,
                            style: TextStyle(
                              fontSize: 24 * palette.fontScaleFactor,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF0F172A),
                              height: 1.18,
                            ),
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              subtitle!,
                              style: TextStyle(
                                fontSize: 15.5 * palette.fontScaleFactor,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E293B),
                              ),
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
                      width: palette.isJumbo ? 88 : 108,
                      height: palette.isJumbo ? 88 : 108,
                      child: Image.asset(
                        'assets/images/lansia-hero.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.elderly_rounded,
                          size: 62,
                          color: Color(0xFF0A56B3),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
