import 'package:flutter/material.dart';

import 'duas_screen.dart';
import 'home_screen.dart';
import 'names_screen.dart';
import 'profile_screen.dart';

/// The app's root screen once signed in: a bottom navigation bar switching
/// between the dhikr list (Home), the 99 Names of Allah, Duas, and the
/// user's Profile tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = [
    HomeScreen(),
    NamesScreen(),
    DuasScreen(),
    ProfileScreen(),
  ];

  /// Tints a line-art PNG icon like a Material [Icon] would — unselected
  /// tabs get the muted outline color, the selected tab gets the theme's
  /// primary color.
  static Widget _navIcon(BuildContext context, String asset, {required bool selected}) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Image.asset(
      asset,
      width: 24,
      height: 24,
      color: color,
      colorBlendMode: BlendMode.srcIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: _navIcon(context, 'assets/icons/tasbih.png', selected: false),
            selectedIcon: _navIcon(context, 'assets/icons/tasbih.png', selected: true),
            label: 'Dhikrs',
          ),
          NavigationDestination(
            icon: _navIcon(context, 'assets/icons/allah.png', selected: false),
            selectedIcon: _navIcon(context, 'assets/icons/allah.png', selected: true),
            label: '99 Names',
          ),
          NavigationDestination(
            icon: _navIcon(context, 'assets/icons/dua_hands.png', selected: false),
            selectedIcon: _navIcon(context, 'assets/icons/dua_hands.png', selected: true),
            label: 'Duas',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
