import 'package:flutter/material.dart';

import '../models/jkn_models.dart';

/// Visual tokens computed from the current [ElderPrefs] accessibility state.
class JknPalette {
  const JknPalette({
    required this.background,
    required this.surface,
    required this.surfaceSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.borderWidth,
    required this.primaryBlue,
    required this.deepNavy,
    required this.emerald,
    required this.amber,
    required this.dangerRed,
    required this.minButtonHeight,
    required this.cardRadius,
    required this.sectionSpacing,
    required this.fontScaleFactor,
    required this.isJumbo,
    required this.isEkstra,
    required this.warmAntiGlare,
    required this.highContrastBorders,
    required this.largeTouchSpacing,
    required this.reduceMotion,
  });

  final Color background;
  final Color surface;
  final Color surfaceSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final double borderWidth;
  final Color primaryBlue;
  final Color deepNavy;
  final Color emerald;
  final Color amber;
  final Color dangerRed;
  final double minButtonHeight;
  final double cardRadius;
  final double sectionSpacing;
  final double fontScaleFactor;
  final bool isJumbo;
  final bool isEkstra;
  final bool warmAntiGlare;
  final bool highContrastBorders;
  final bool largeTouchSpacing;
  final bool reduceMotion;

  /// Builds dynamic color & sizing tokens tuned to the user's [prefs].
  factory JknPalette.fromPrefs(ElderPrefs prefs) {
    final bool warm = prefs.warmAntiGlare;
    final bool highContrast = prefs.highContrastBorders;
    final bool largeTouch = prefs.largeTouchSpacing;
    final bool jumbo = prefs.isJumbo;
    final bool ekstra = prefs.isEkstra;

    final double scaleFactor = switch (prefs.textScale) {
      TextScale.besar => 1.0,
      TextScale.ekstra => 1.15,
      TextScale.jumbo => 1.30,
    };

    return JknPalette(
      background: warm ? const Color(0xFFFAF6EE) : const Color(0xFFF2F6FC),
      surface: warm ? const Color(0xFFFFFBF2) : const Color(0xFFFFFFFF),
      surfaceSoft: warm ? const Color(0xFFF4E8CB) : const Color(0xFFEFF6FF),
      textPrimary: const Color(0xFF0F172A),
      textSecondary: highContrast ? const Color(0xFF1E293B) : const Color(0xFF475569),
      border: highContrast ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
      borderWidth: highContrast ? 2.5 : 1.5,
      primaryBlue: highContrast ? const Color(0xFF004A99) : const Color(0xFF005EB8),
      deepNavy: const Color(0xFF0C2D57),
      emerald: highContrast ? const Color(0xFF046C4E) : const Color(0xFF00875A),
      amber: const Color(0xFFB45309),
      dangerRed: const Color(0xFFB91C1C),
      minButtonHeight: largeTouch ? 66.0 : 56.0,
      cardRadius: 20.0,
      sectionSpacing: largeTouch ? 20.0 : 14.0,
      fontScaleFactor: scaleFactor,
      isJumbo: jumbo,
      isEkstra: ekstra,
      warmAntiGlare: warm,
      highContrastBorders: highContrast,
      largeTouchSpacing: largeTouch,
      reduceMotion: prefs.reduceMotion,
    );
  }

  TextStyle titleStyle([double baseSize = 20]) => TextStyle(
        fontSize: baseSize * fontScaleFactor,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        height: 1.25,
      );

  TextStyle bodyStyle([double baseSize = 17]) => TextStyle(
        fontSize: baseSize * fontScaleFactor,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      );

  TextStyle mutedStyle([double baseSize = 15.5]) => TextStyle(
        fontSize: baseSize * fontScaleFactor,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        height: 1.35,
      );
}

/// Builds the top-level Material [ThemeData] aligned with Mobile JKN tokens.
ThemeData buildJknThemeData(JknPalette palette) {
  final ColorScheme scheme = ColorScheme.light(
    primary: palette.primaryBlue,
    onPrimary: Colors.white,
    secondary: palette.emerald,
    onSecondary: Colors.white,
    error: palette.dangerRed,
    onError: Colors.white,
    surface: palette.surface,
    onSurface: palette.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    cardColor: palette.surface,
    dividerColor: palette.border,
    splashFactory: palette.reduceMotion ? NoSplash.splashFactory : InkRipple.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surface,
      foregroundColor: palette.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: palette.titleStyle(18),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.border, width: palette.borderWidth),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.border, width: palette.borderWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.primaryBlue, width: 2.5),
      ),
      labelStyle: palette.mutedStyle(15),
      hintStyle: palette.mutedStyle(15),
    ),
  );
}
