import 'package:flutter/material.dart';

import '../models/jkn_models.dart';

/// Visual & ergonomic tokens computed from the current [ElderPrefs] state.
///
/// Acts as the single source of truth for colors, radii, borders, spacing,
/// target heights, and scaled Atkinson Hyperlegible typography across the app.
class JknPalette {
  const JknPalette({
    required this.background,
    required this.surface,
    required this.surfaceSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.borderWidth,
    required this.activeBorderWidth,
    required this.primaryBlue,
    required this.deepNavy,
    required this.emerald,
    required this.amber,
    required this.dangerRed,
    required this.minButtonHeight,
    required this.compactButtonHeight,
    required this.cardRadius,
    required this.controlRadius,
    required this.badgeRadius,
    required this.iconBoxSize,
    required this.iconBoxRadius,
    required this.itemSpacing,
    required this.sectionSpacing,
    required this.cardPaddingValue,
    required this.fontScaleFactor,
    required this.isJumbo,
    required this.isEkstra,
    required this.warmAntiGlare,
    required this.highContrastBorders,
    required this.largeTouchSpacing,
    required this.reduceMotion,
  });

  static const String fontFamilyName = 'AtkinsonHyperlegible';

  final Color background;
  final Color surface;
  final Color surfaceSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final double borderWidth;
  final double activeBorderWidth;
  final Color primaryBlue;
  final Color deepNavy;
  final Color emerald;
  final Color amber;
  final Color dangerRed;

  /// Minimum interactive height for primary actions, choice cards, nav rows, and PIN pads.
  final double minButtonHeight;

  /// Minimum interactive height for compact inline/header buttons (>= 48dp, scales with tremor).
  final double compactButtonHeight;

  /// Standard radius for top-level container cards across every screen.
  final double cardRadius;

  /// Standard radius for controls, buttons, inputs, tabs, PIN keys, and choice cards.
  final double controlRadius;

  /// Standard pill radius for all status badges and tags.
  final double badgeRadius;

  /// Standard square container size for leading icons in nav/setting rows.
  final double iconBoxSize;

  /// Standard radius for [iconBoxSize] containers.
  final double iconBoxRadius;

  /// Standard gap between adjacent interactive items (always placed outside tap target).
  final double itemSpacing;

  /// Standard vertical gap between major sections.
  final double sectionSpacing;

  /// Standard inner padding for container cards.
  final double cardPaddingValue;

  final double fontScaleFactor;
  final bool isJumbo;
  final bool isEkstra;
  final bool warmAntiGlare;
  final bool highContrastBorders;
  final bool largeTouchSpacing;
  final bool reduceMotion;

  EdgeInsets get cardPadding => EdgeInsets.all(cardPaddingValue);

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
      textSecondary: highContrast ? const Color(0xFF1E293B) : const Color(0xFF334155),
      border: highContrast ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
      borderWidth: highContrast ? 2.5 : 1.5,
      activeBorderWidth: highContrast ? 3.0 : 2.0,
      primaryBlue: highContrast ? const Color(0xFF00408A) : const Color(0xFF0052A3),
      deepNavy: const Color(0xFF0C2D57),
      emerald: highContrast ? const Color(0xFF024E39) : const Color(0xFF03543F),
      amber: const Color(0xFF92400E),
      dangerRed: const Color(0xFF991B1B),
      minButtonHeight: largeTouch ? 66.0 : 56.0,
      compactButtonHeight: largeTouch ? 66.0 : 48.0,
      cardRadius: 20.0,
      controlRadius: 16.0,
      badgeRadius: 999.0,
      iconBoxSize: 48.0,
      iconBoxRadius: 14.0,
      itemSpacing: largeTouch ? 14.0 : 10.0,
      sectionSpacing: largeTouch ? 20.0 : 16.0,
      cardPaddingValue: largeTouch ? 20.0 : 16.0,
      fontScaleFactor: scaleFactor,
      isJumbo: jumbo,
      isEkstra: ekstra,
      warmAntiGlare: warm,
      highContrastBorders: highContrast,
      largeTouchSpacing: largeTouch,
      reduceMotion: prefs.reduceMotion,
    );
  }

  /// Scaled page-level heading (22sp base).
  TextStyle get pageTitleStyle => titleStyle(22);

  /// Scaled section heading (20sp base).
  TextStyle get sectionTitleStyle => titleStyle(20);

  /// Scaled card heading (18sp base).
  TextStyle get cardTitleStyle => titleStyle(18);

  /// Scaled bold heading with open-aperture font and minimum 16sp base.
  TextStyle titleStyle([double baseSize = 20]) => TextStyle(
        fontFamily: fontFamilyName,
        fontSize: (baseSize < 16 ? 16.0 : baseSize) * fontScaleFactor,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        height: 1.25,
      );

  /// Scaled readable body copy (17sp default, minimum 16sp base).
  TextStyle bodyStyle([double baseSize = 17]) => TextStyle(
        fontFamily: fontFamilyName,
        fontSize: (baseSize < 16 ? 16.0 : baseSize) * fontScaleFactor,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      );

  /// Scaled secondary copy meeting >= 7:1 contrast (16sp minimum base).
  TextStyle mutedStyle([double baseSize = 16]) => TextStyle(
        fontFamily: fontFamilyName,
        fontSize: (baseSize < 16 ? 16.0 : baseSize) * fontScaleFactor,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        height: 1.35,
      );

  /// Scaled badge/tag text (16sp minimum base).
  TextStyle badgeStyle([Color? color]) => TextStyle(
        fontFamily: fontFamilyName,
        fontSize: 16.0 * fontScaleFactor,
        fontWeight: FontWeight.w800,
        color: color ?? textPrimary,
        height: 1.2,
      );

  /// Scaled tabular numeric typography for NIK, JKN card number, queue code, and phone numbers.
  TextStyle tabularNumberStyle({
    double baseSize = 20,
    FontWeight weight = FontWeight.w800,
    Color? color,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: fontFamilyName,
        fontSize: (baseSize < 16 ? 16.0 : baseSize) * fontScaleFactor,
        fontWeight: weight,
        color: color ?? textPrimary,
        letterSpacing: letterSpacing,
        height: 1.2,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  /// Adds [FontFeature.tabularFigures] to an existing [TextStyle].
  TextStyle withTabular(TextStyle base) => base.copyWith(
        fontFamily: fontFamilyName,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );
}

/// Visual key capturing only [ElderPrefs] properties that affect [JknPalette] and [ThemeData].
class JknVisualKey {
  const JknVisualKey({
    required this.textScale,
    required this.warmAntiGlare,
    required this.highContrastBorders,
    required this.largeTouchSpacing,
    required this.reduceMotion,
  });

  factory JknVisualKey.fromPrefs(ElderPrefs prefs) {
    return JknVisualKey(
      textScale: prefs.textScale,
      warmAntiGlare: prefs.warmAntiGlare,
      highContrastBorders: prefs.highContrastBorders,
      largeTouchSpacing: prefs.largeTouchSpacing,
      reduceMotion: prefs.reduceMotion,
    );
  }

  final TextScale textScale;
  final bool warmAntiGlare;
  final bool highContrastBorders;
  final bool largeTouchSpacing;
  final bool reduceMotion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JknVisualKey &&
          other.textScale == textScale &&
          other.warmAntiGlare == warmAntiGlare &&
          other.highContrastBorders == highContrastBorders &&
          other.largeTouchSpacing == largeTouchSpacing &&
          other.reduceMotion == reduceMotion;

  @override
  int get hashCode => Object.hash(
        textScale,
        warmAntiGlare,
        highContrastBorders,
        largeTouchSpacing,
        reduceMotion,
      );
}

/// Caches [JknPalette] and [ThemeData] by [JknVisualKey] so non-visual state changes
/// (tab switching, status banners, medication check-offs) never rebuild [ThemeData].
class JknThemeCache {
  JknVisualKey? _lastKey;
  JknPalette? _cachedPalette;
  ThemeData? _cachedTheme;

  /// Counter of actual [ThemeData] allocations, useful for performance regression tests.
  int themeBuildCount = 0;

  (JknPalette, ThemeData) resolve(ElderPrefs prefs) {
    final JknVisualKey nextKey = JknVisualKey.fromPrefs(prefs);
    if (_lastKey == nextKey && _cachedPalette != null && _cachedTheme != null) {
      return (_cachedPalette!, _cachedTheme!);
    }
    final JknPalette palette = JknPalette.fromPrefs(prefs);
    final ThemeData theme = buildJknThemeData(palette);
    _lastKey = nextKey;
    _cachedPalette = palette;
    _cachedTheme = theme;
    themeBuildCount += 1;
    return (palette, theme);
  }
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

  final TextStyle buttonLabelStyle = palette.bodyStyle(16).copyWith(
        fontWeight: FontWeight.w800,
      );

  return ThemeData(
    useMaterial3: true,
    fontFamily: JknPalette.fontFamilyName,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    cardColor: palette.surface,
    dividerColor: palette.border,
    splashFactory: palette.reduceMotion ? NoSplash.splashFactory : InkRipple.splashFactory,
    textTheme: TextTheme(
      headlineSmall: palette.pageTitleStyle,
      titleLarge: palette.sectionTitleStyle,
      titleMedium: palette.cardTitleStyle,
      bodyLarge: palette.bodyStyle(17),
      bodyMedium: palette.mutedStyle(16),
      labelLarge: buttonLabelStyle,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surface,
      foregroundColor: palette.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: palette.titleStyle(19),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: Size(48, palette.minButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        backgroundColor: palette.primaryBlue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.controlRadius),
        ),
        textStyle: buttonLabelStyle,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(48, palette.compactButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        foregroundColor: palette.primaryBlue,
        backgroundColor: palette.surface,
        side: BorderSide(color: palette.border, width: palette.borderWidth),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.controlRadius),
        ),
        textStyle: buttonLabelStyle,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: Size(48, palette.compactButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        foregroundColor: palette.primaryBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.controlRadius),
        ),
        textStyle: buttonLabelStyle,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(palette.controlRadius),
        borderSide: BorderSide(color: palette.border, width: palette.borderWidth),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(palette.controlRadius),
        borderSide: BorderSide(color: palette.border, width: palette.borderWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(palette.controlRadius),
        borderSide: BorderSide(color: palette.primaryBlue, width: palette.activeBorderWidth),
      ),
      labelStyle: palette.mutedStyle(16),
      hintStyle: palette.mutedStyle(16),
    ),
  );
}
