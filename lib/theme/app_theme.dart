import 'package:flutter/material.dart';

/// Brand palette — deep navy + warm gold, used consistently across the
/// whole app (buttons, app bars, nav bar, progress ring, counter screens).
class AppTheme {
  static const navy = Color(0xFF083C5D);
  static const charcoalNavy = Color(0xFF1D2731);
  static const gold = Color(0xFFFFBB39);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.light,
    ).copyWith(
      primary: navy,
      onPrimary: Colors.white,
      primaryContainer: gold.withAlpha(46),
      onPrimaryContainer: charcoalNavy,
      secondary: gold,
      onSecondary: charcoalNavy,
      tertiary: gold,
      onTertiary: charcoalNavy,
      surface: Colors.white,
      onSurface: charcoalNavy,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: gold.withAlpha(56),
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Colors.white,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: charcoalNavy,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: gold),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.dark,
    ).copyWith(
      primary: gold,
      onPrimary: charcoalNavy,
      primaryContainer: navy,
      onPrimaryContainer: gold,
      secondary: gold,
      onSecondary: charcoalNavy,
      tertiary: gold,
      onTertiary: charcoalNavy,
      surface: charcoalNavy,
      onSurface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: charcoalNavy,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: charcoalNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: charcoalNavy,
        indicatorColor: gold.withAlpha(56),
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: charcoalNavy,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: charcoalNavy,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: gold),
    );
  }
}
