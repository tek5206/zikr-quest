import 'package:flutter/material.dart';

/// Brand palette — deep forest green + warm gold, used consistently across
/// the whole app (buttons, app bars, nav bar, progress ring, counter
/// screens). `navy`/`charcoalNavy` keep their old names so every screen
/// that already references them re-themes automatically; the colors
/// themselves are now green, not navy.
class AppTheme {
  /// Primary dark brand color — deep forest green.
  static const navy = Color(0xFF0C3B2E);

  /// Darkest neutral — a near-black green used for dark-mode backgrounds
  /// and surfaces, kept in the same family as [navy] rather than a plain
  /// grey-black.
  static const charcoalNavy = Color(0xFF13251E);

  /// Brand gold accent.
  static const gold = Color(0xFFFFBA00);

  /// Muted sage green — a secondary accent for things that shouldn't
  /// compete with gold (secondary badges, subtler highlights).
  static const sage = Color(0xFF6D9773);

  /// Warm ochre — a tertiary accent, used sparingly (e.g. links sitting on
  /// a white card, where plain gold reads too pale).
  static const ochre = Color(0xFFB46617);

  /// A soft, light tint of [gold] used as the overall page background in
  /// light mode — keeps the brand gold present everywhere without the
  /// full-saturation color fighting with body text.
  static const goldTint = Color(0xFFFBF3DC);

  /// Nav bar: bold gold background with charcoal-navy icons/labels, used in
  /// both themes so it reads as a clear, branded anchor at the bottom of
  /// every screen. Kept compact (lower height, smaller icons handled in
  /// MainShell) and the selected tab gets a solid navy pill behind a white
  /// icon, rather than a faint tint — same look in light and dark mode
  /// since the bar itself stays gold in both.
  static NavigationBarThemeData get _navBarTheme => NavigationBarThemeData(
        height: 60,
        backgroundColor: gold,
        indicatorColor: navy,
        indicatorShape: const StadiumBorder(),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          final selected = states.contains(MaterialState.selected);
          return TextStyle(
            color: charcoalNavy.withAlpha(selected ? 255 : 158),
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      );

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
      scaffoldBackgroundColor: goldTint,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      navigationBarTheme: _navBarTheme,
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
      navigationBarTheme: _navBarTheme,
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
