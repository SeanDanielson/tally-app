import 'package:flutter/material.dart';

/// Tally's palette. Deliberately tiny in the skeleton — one bold, friendly
/// accent that everything else derives from. Richer theming (display font for
/// headings, win-moment colours) lands in the polish slice.
abstract final class AppColors {
  /// The single bold, friendly accent the Material 3 scheme is seeded from.
  static const Color seed = Color(0xFF5B4BF0);
}

/// The centralized Material 3 theme.
///
/// All styling flows from here rather than ad-hoc per-widget colours, so the
/// look can evolve in one place.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: const AppBarTheme(centerTitle: false),
    );
  }
}
