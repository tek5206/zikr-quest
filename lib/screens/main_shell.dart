import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import 'duas_screen.dart';
import 'home_dashboard_screen.dart';
import 'home_screen.dart';
import 'nafile_screen.dart';
import 'names_screen.dart';

/// The app's root screen once signed in: a raised center button for the
/// Home dashboard, and a bottom navigation bar switching between the dhikr
/// list (Zikirler), the 99 Names of Allah, Duas, and the Nafile (voluntary)
/// prayers guide. Settings (account, preferences, activity, about) no
/// longer has its own tab — it's reached from the hamburger menu at the
/// top of each of these screens instead.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  static const _tabs = [
    HomeDashboardScreen(),
    HomeScreen(),
    NamesScreen(),
    DuasScreen(),
    NafileScreen(),
  ];

  /// Tints a line-art PNG icon, dimmed when its destination isn't selected.
  static Widget _navIcon(String asset, {required bool selected}) {
    return Opacity(
      opacity: selected ? 1 : 0.6,
      child: Image.asset(
        asset,
        width: 23,
        height: 23,
        color: selected ? AppTheme.navy : AppTheme.charcoalNavy,
        colorBlendMode: BlendMode.srcIn,
      ),
    );
  }

  /// One of the three flat side destinations (everything except Home, which
  /// is the raised center button below). A plain tap target — icon above a
  /// label, bolder/darker when selected — rather than the pill-indicator
  /// look the old 4-destination NavigationBar used, since that widget
  /// can't lay out an empty center gap for the Home button to float over.
  /// Returns bare content (no outer Expanded) so callers control how much
  /// width each side of the center gap gets.
  Widget _sideItem(String asset, String label, int index) {
    final selected = _index == index;
    return InkWell(
      onTap: () => setState(() => _index = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _navIcon(asset, selected: selected),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: selected ? 11.5 : 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: AppTheme.charcoalNavy.withAlpha(selected ? 255 : 158),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A frosted-glass wrapper: a blurred, semi-transparent gold pane floating
  /// over the tab content, which scrolls underneath it (Scaffold below has
  /// `extendBody: true`, and each tab reserves bottom padding via
  /// AppTheme.navBarClearance so its last item never sits under the glass).
  /// Forced to stay left-to-right regardless of the app's language — unlike
  /// the screen content, chrome like this shouldn't mirror in Arabic (see
  /// the same treatment on AppBar leading icons).
  Widget _glassNavBar(Widget navBar) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppTheme.gold.withAlpha(214),
              border: const Border(
                top: BorderSide(color: Colors.white54, width: 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.charcoalNavy.withAlpha(46),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(top: false, child: navBar),
          ),
        ),
      ),
    );
  }

  /// The raised, protruding Home button at dead center of the nav bar,
  /// straddling its top edge (via FloatingActionButtonLocation.centerDocked
  /// below) rather than sitting flush with the other destinations. Jumps to
  /// the Home dashboard (index 0) — today's stats, the most-pulled dhikrs,
  /// a kaza reminder, and the dhikr verses — which is a separate screen
  /// from the plain dhikr-picking list, now its own "Zikirler" tab.
  Widget _homeButton() {
    final selected = _index == 0;
    return SizedBox(
      width: 64,
      height: 64,
      child: Material(
        color: AppTheme.navy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: BorderSide(
            color: selected ? AppTheme.gold : Colors.white.withAlpha(140),
            width: selected ? 2.4 : 1.4,
          ),
        ),
        elevation: 6,
        shadowColor: AppTheme.charcoalNavy.withAlpha(120),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => setState(() => _index = 0),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Image.asset(
              'assets/icons/home_nav.png',
              width: 34,
              height: 34,
              color: Colors.white,
              colorBlendMode: BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _tabs),
      floatingActionButton: Directionality(
        textDirection: TextDirection.ltr,
        child: _homeButton(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // Left and right zones are both Expanded with flex: 1 — equal width —
      // so the fixed-width center gap they sandwich (reserved for the raised
      // Home button) lands exactly in the middle of the bar. Home itself
      // (index 0, the dashboard) is reachable only through the raised
      // button — Zikirler is its own separate tab/screen (index 1), the
      // plain dhikr-picking list, same as it always was before Home grew a
      // dashboard of its own.
      bottomNavigationBar: _glassNavBar(
        SizedBox(
          height: 68,
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _sideItem('assets/icons/tasbih.png', S.t(lang, 'dhikrsTab'), 1),
                    _sideItem('assets/icons/allah.png', S.t(lang, 'namesTab'), 2),
                  ],
                ),
              ),
              const SizedBox(width: 64), // reserved gap under the raised Home button
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _sideItem('assets/icons/dua_hands.png', S.t(lang, 'duasTab'), 3),
                    _sideItem('assets/icons/nafile.png', S.t(lang, 'nafileTab'), 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
