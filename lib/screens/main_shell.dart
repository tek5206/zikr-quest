import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import 'duas_screen.dart';
import 'home_screen.dart';
import 'names_screen.dart';
import 'profile_screen.dart';

/// The app's root screen once signed in: a bottom navigation bar switching
/// between the dhikr list (Home), the 99 Names of Allah, Duas, and the
/// user's Profile tab.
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
    ProfileScreen(),
  ];

  /// Tints a line-art PNG icon to match the gold nav bar: a bold, filled-in
  /// silhouette when selected (full opacity), the thin outline when not
  /// (softened) — the same outline/filled pairing Material icons use.
  static Widget _navIcon(String asset, {required bool selected}) {
    return Opacity(
      opacity: selected ? 1 : 0.62,
      child: Image.asset(
        selected ? asset.replaceFirst('.png', '_filled.png') : asset,
        width: 24,
        height: 24,
        color: AppTheme.charcoalNavy,
        colorBlendMode: BlendMode.srcIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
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
            icon: _navIcon('assets/icons/user.png', selected: false),
            selectedIcon: _navIcon('assets/icons/user.png', selected: true),
            label: S.t(lang, 'profileTab'),
          ),
        ],
      ),
    );
  }
}
