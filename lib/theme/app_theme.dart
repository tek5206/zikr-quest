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

  /// A clear mid-blue used only for the "nafile prayed" calendar indicator
  /// — kept well apart from [gold] (used for "qada done") so the two don't
  /// read as the same status at a glance, and saturated enough to stay
  /// visible on both the pale [sageTint] light background and the near-
  /// black [charcoalNavy] dark background.
  static const nafileAccent = Color(0xFF2F80ED);

  /// A soft, light tint of [gold] — kept around for small warm highlight
  /// chips (e.g. the Ayah-of-the-day card and stat tiles on the home
  /// dashboard) where a gold-tinted accent still reads well sitting inside
  /// a white card. No longer the overall page background — see [sageTint]
  /// for that.
  static const goldTint = Color(0xFFFBF3DC);

  /// A pale tint of [sage] used as the overall page background in light
  /// mode — same soft, low-saturation paper feel as the old gold-tinted
  /// background, just on-brand with the green side of the palette instead.
  static const sageTint = Color(0xFFE7F0E8);

  /// The one card-background formula used everywhere in the app: a plain
  /// white card over the pale [sageTint] page in light mode, this same
  /// deep green over the near-black [charcoalNavy] page in dark mode.
  /// Prefer this (or a bare `Card()`, which already picks it up via
  /// [light]/[dark]'s `cardTheme`) over reaching for a ColorScheme surface
  /// tone directly, so a custom `Container`-as-card never quietly drifts
  /// to a different grey/tint than every other card on screen.
  static Color cardColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? navy : Colors.white;

  /// Extra bottom padding tab screens reserve so their last list item isn't
  /// hidden under the floating glass nav bar (see MainShell), which floats
  /// over the content rather than reserving its own layout space. Sized to
  /// clear not just the bar itself but the raised Home button, which (via
  /// FloatingActionButtonLocation.centerDocked) straddles the bar's top
  /// edge and pokes up well above it — a smaller value left list items
  /// peeking out from under that button on phones with a bottom safe-area
  /// inset (the home-indicator gesture bar).
  static const navBarClearance = 148.0;

  /// Nav bar: charcoal-navy icons/labels over whatever background is behind
  /// them, used in both themes so it reads as a clear, branded anchor at the
  /// bottom of every screen. The bar itself is transparent here — MainShell
  /// wraps it in a frosted-glass pane (blur + semi-transparent gold) that
  /// supplies the actual background, so content can show through it. Sized
  /// a little taller than a bare-minimum compact bar, and the selected
  /// label steps up in size along with the larger selected icon (see
  /// MainShell._navIcon), so the active tab visibly fills more of its slot
  /// rather than just a small icon floating in space — the selected tab
  /// also gets a solid navy pill behind a white icon, rather than a faint
  /// tint — same look in light and dark mode.
  static NavigationBarThemeData get _navBarTheme => NavigationBarThemeData(
        height: 68,
        backgroundColor: Colors.transparent,
        indicatorColor: navy,
        indicatorShape: const StadiumBorder(),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          final selected = states.contains(MaterialState.selected);
          return TextStyle(
            color: charcoalNavy.withAlpha(selected ? 255 : 158),
            fontSize: selected ? 12.5 : 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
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
      scaffoldBackgroundColor: sageTint,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      navigationBarTheme: _navBarTheme,
      // One formula everywhere: a plain white card sits on the pale
      // [sageTint] page background. Only the color is pinned here —
      // elevation/margin are left at their Material defaults so existing
      // call sites that already set their own spacing aren't affected.
      cardTheme: const CardThemeData(color: Colors.white),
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
      // Same formula as light mode, same family of colors: a card one
      // shade up from the near-black [charcoalNavy] page background,
      // using the brand's own deep green rather than an auto-derived
      // grey tone, so every card everywhere reads as one consistent
      // dark palette instead of each screen picking its own.
      cardTheme: const CardThemeData(color: navy),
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
