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
  static Widget _navIcon(String asset, {required bool selected, double size = 23}) {
    return Opacity(
      opacity: selected ? 1 : 0.6,
      child: Image.asset(
        asset,
        width: size,
        height: size,
        color: selected ? AppTheme.navy : AppTheme.charcoalNavy,
        colorBlendMode: BlendMode.srcIn,
      ),
    );
  }

  /// One of the three flat side destinations (everything except Home, which
  /// is the raised center button below). Selecting one now echoes the
  /// Home button's own raised look: the icon lifts into a small frosted
  /// glass bubble sitting just above the bar's resting line — its own
  /// blur, white-gradient sheen and drop shadow, same glassmorphism
  /// language as [_glassNavBar] itself — while an unselected item stays
  /// flat, dim, inline icon-over-label. Fixed-width (rather than the old
  /// bare content sized to its own children) so the bubble's extra width
  /// doesn't nudge the row's spaceEvenly spacing around as it animates in.
  Widget _sideItem(String asset, String label, int index) {
    final selected = _index == index;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => _index = index),
      child: SizedBox(
        width: 60,
        height: 68,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: selected ? 0 : 1,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _navIcon(asset, selected: false),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.charcoalNavy.withAlpha(158),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IgnorePointer(
              ignoring: !selected,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: selected ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        scale: selected ? 1 : 0.5,
                        child: Transform.translate(
                          // Pushed up enough to clear the bar's own top
                          // edge (y=0 of this 68-tall box) the same way
                          // the center Home button straddles it — see the
                          // _glassNavBar doc comment for how the bar no
                          // longer clips this.
                          offset: const Offset(0, -22),
                          child: _navBubble(asset),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -22),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The bubble a selected side item's icon pops up into — deliberately
  /// styled just like [_homeButton] (navy fill, gold ring, white icon,
  /// drop shadow) rather than a different look of its own, so every
  /// destination raises into the *same* kind of button when active; only
  /// [_homeButton] is bigger and permanently raised, being the bar's one
  /// always-on-top destination.
  Widget _navBubble(String asset) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.navy,
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.gold, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.charcoalNavy.withAlpha(90),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Image.asset(
        asset,
        width: 21,
        height: 21,
        color: Colors.white,
        colorBlendMode: BlendMode.srcIn,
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
  ///
  /// The blurred gold pane and the row of tap targets are two separate
  /// layers rather than one nested tree: the pane alone is clipped to the
  /// bar's rounded top corners, while the tap-target row sits on top,
  /// unclipped. That's what lets a selected side item's bubble (see
  /// [_sideItem]) actually poke up past the bar's top edge instead of
  /// being cut off at it — the same thing the raised Home button always
  /// got "for free" by living in Scaffold's separate floatingActionButton
  /// slot. The outer Stack's own size still comes from the pane alone (the
  /// tap-target layer is Positioned.fill to match it), so this doesn't
  /// change how tall Scaffold thinks the bar is, which keeps the Home
  /// button's centerDocked position exactly where it was.
  Widget _glassNavBar(Widget navBar) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  // A top-to-bottom gradient instead of a flat fill, plus
                  // the thin bright rim below — the two things that read
                  // as "glass" rather than just "a translucent gold bar":
                  // a soft highlight where light would catch the pane's
                  // top edge, fading toward its own base color lower down.
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.gold.withAlpha(176),
                      AppTheme.gold.withAlpha(224),
                    ],
                  ),
                  border: const Border(
                    top: BorderSide(color: Colors.white70, width: 0.8),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.charcoalNavy.withAlpha(46),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: const SafeArea(top: false, child: SizedBox(height: 68)),
              ),
            ),
          ),
          Positioned.fill(child: SafeArea(top: false, child: navBar)),
        ],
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
