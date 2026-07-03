import 'package:flutter/material.dart';

/// Tally's palette. One bold, friendly accent that everything else derives
/// from, plus the celebration colours the win-moment confetti draws from.
abstract final class AppColors {
  /// The single bold, friendly accent the Material 3 scheme is seeded from.
  static const Color seed = Color(0xFF5B4BF0);

  /// The palette the win-moment confetti burst samples from. Kept separate
  /// from the seeded [ColorScheme] because confetti wants a handful of
  /// distinct, saturated hues rather than one derived accent.
  static const List<Color> confetti = [
    Color(0xFF5B4BF0),
    Color(0xFFFF6B6B),
    Color(0xFFFFC93C),
    Color(0xFF3DDC97),
    Color(0xFF4EA8FF),
  ];
}

/// The font family used for headings — a single, characterful display face
/// that gives the app personality without touching body text legibility.
const String _displayFontFamily = 'Gloock';

/// The centralized Material 3 theme.
///
/// All styling flows from here rather than ad-hoc per-widget colours or
/// fonts: a bold accent colour, a single display font reserved for headings,
/// and a clean, legible default (system) font for body text. The static
/// layout stays plain — playfulness lives in motion (see the win-moment
/// celebration and count-up numbers), not in visual noise here.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(
        fontFamily: _displayFontFamily,
      ),
      displayMedium: baseTextTheme.displayMedium?.copyWith(
        fontFamily: _displayFontFamily,
      ),
      displaySmall: baseTextTheme.displaySmall?.copyWith(
        fontFamily: _displayFontFamily,
      ),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontFamily: _displayFontFamily,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontFamily: _displayFontFamily,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontFamily: _displayFontFamily,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontFamily: _displayFontFamily,
      ),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
        ),
      ),
    );
  }
}
