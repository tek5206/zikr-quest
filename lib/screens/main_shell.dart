import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import 'duas_screen.dart';
import 'home_screen.dart';
import 'nafile_screen.dart';
import 'names_screen.dart';

/// The app's root screen once signed in: a bottom navigation bar switching
/// between the dhikr list (Home), the 99 Names of Allah, Duas, and the
/// Nafile (voluntary) prayers guide. Settings (account, preferences,
/// activity, about) no longer has its own tab — it's reached from the
/// hamburger menu at the top of each of these four screens instead, which
/// freed up the fourth nav slot for Nafile.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  static const _tabs = [
    HomeScreen(),
    NamesScreen(),
    DuasScreen(),
    NafileScreen(),
  ];

  /// Tints a line-art PNG icon to match the gold nav bar. Selected sits on
  /// top of the navy indicator pill (see AppTheme._navBarTheme) and is drawn
  /// a bit larger so the selected destination visibly fills more of its
  /// slot, rather than just a small icon floating in empty space.
  static Widget _navIcon(String asset, {required bool selected}) {
    return Opacity(
      opacity: selected ? 1 : 0.62,
      child: Image.asset(
        asset,
        width: selected ? 27 : 24,
        height: selected ? 27 : 24,
        color: selected ? Colors.white : AppTheme.charcoalNavy,
        colorBlendMode: BlendMode.srcIn,
      ),
    );
  }

  /// A frosted-glass wrapper around the stock [NavigationBar]: the bar's own
  /// theme background is made transparent (see AppTheme._navBarTheme) and
  /// this supplies the actual look — a blurred, semi-transparent gold pane
  /// floating over the tab content, which scrolls underneath it (Scaffold
  /// below has `extendBody: true`, and each tab reserves bottom padding via
  /// AppTheme.navBarClearance so its last item never sits under the glass).
  Widget _glassNavBar(Widget navBar) {
    return ClipRRect(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: _glassNavBar(
        NavigationBar(
          backgroundColor: Colors.transparent,
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: _navIcon('assets/icons/tasbih.png', selected: false),
              selectedIcon: _navIcon('assets/icons/tasbih.png', selected: true),
              label: S.t(lang, 'dhikrsTab'),
            ),
            NavigationDestination(
              icon: _navIcon('assets/icons/allah.png', selected: false),
              selectedIcon: _navIcon('assets/icons/allah.png', selected: true),
              label: S.t(lang, 'namesTab'),
            ),
            NavigationDestination(
              icon: _navIcon('assets/icons/dua_hands.png', selected: false),
              selectedIcon: _navIcon('assets/icons/dua_hands.png', selected: true),
              label: S.t(lang, 'duasTab'),
            ),
            NavigationDestination(
              icon: _navIcon('assets/icons/nafile.png', selected: false),
              selectedIcon: _navIcon('assets/icons/nafile.png', selected: true),
              label: S.t(lang, 'nafileTab'),
            ),
          ],
        ),
      ),
    );
  }
}
