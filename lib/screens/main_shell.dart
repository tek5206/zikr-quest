import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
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
  /// is the raised center button below). The tap target itself — it stays
  /// here, at the bar's own flat layer, always hit-testable. The raised
  /// bubble a SELECTED item pops up into is drawn separately, by
  /// [_overlayBubbleRow] in an unclipped layer above the whole Scaffold
  /// (see that method's doc comment for why) — so here a selected item
  /// just fades its own flat icon+label out to nothing, leaving that slot
  /// for the overlay to fill in.
  Widget _sideItem(String asset, String label, int index) {
    final selected = _index == index;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => _index = index),
      child: SizedBox(
        width: 60,
        height: 68,
        child: AnimatedOpacity(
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
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The floating layer that draws the *selected* side item's raised
  /// bubble — a sibling of the Scaffold itself (see [build]), not part of
  /// the bottom nav bar's own widget tree at all. Earlier this tried to
  /// live inside the bar (splitting [_glassNavBar] into a clipped
  /// background + an unclipped foreground Stack) so the bubble could
  /// paint past the bar's top edge; that changed the bottomNavigationBar
  /// widget's own layout behavior in a way that threw off Scaffold's
  /// FloatingActionButtonLocation.centerDocked geometry, so the real Home
  /// button (and, transiently, the bubble) ended up floating free
  /// somewhere up over the page instead of docked to the bar. Keeping
  /// [_glassNavBar] exactly as it always was and overlaying the bubble
  /// from outside the Scaffold avoids touching that geometry at all.
  ///
  /// `IgnorePointer`'d end to end: every tap still lands on the real
  /// (now invisible-when-selected) [_sideItem] button underneath. This
  /// rebuilds the exact same Expanded/SizedBox(64)/Expanded skeleton as
  /// the real nav row so a slot here lines up pixel-for-pixel with its
  /// counterpart below, without having to hand-compute spaceEvenly math.
  Widget _overlayBubbleRow(AppLanguage lang) {
    Widget slot(String asset, String label, int index) {
      final selected = _index == index;
      return SizedBox(
        width: 60,
        height: 68,
        child: !selected
            ? null
            // OverflowBox, not just a Stack with clipBehavior.none: the
            // bubble+label column (~77 tall) is taller than this 68-tall
            // slot, and a Stack's non-positioned children are still
            // *constrained* to its own size (clipBehavior only controls
            // painting, not layout) -- so the Column was being handed a
            // max height of 68 regardless and overflowing it by ~8px,
            // throwing Flutter's real "RenderFlex overflowed" error, not
            // just painting past the edge as intended. OverflowBox hands
            // its child unbounded constraints instead, so it lays out at
            // its natural size and only *paints* outside the slot.
            : OverflowBox(
                maxHeight: double.infinity,
                alignment: Alignment.bottomCenter,
                child: Transform.translate(
                  // Pushed up enough to clear the bar's own top edge,
                  // the same way the center Home button straddles it.
                  offset: const Offset(0, -26),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _navBubble(asset),
                      const SizedBox(height: 5),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: IgnorePointer(
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      slot('assets/icons/tasbih.png', S.t(lang, 'dhikrsTab'), 1),
                      slot('assets/icons/allah.png', S.t(lang, 'namesTab'), 2),
                    ],
                  ),
                ),
                const SizedBox(width: 64),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      slot('assets/icons/dua_hands.png', S.t(lang, 'duasTab'), 3),
                      slot('assets/icons/nafile.png', S.t(lang, 'nafileTab'), 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The bubble a selected side item's icon pops up into — deliberately
  /// styled and sized just like [_homeButton] (navy fill, gold ring, white
  /// icon, drop shadow, nearly the same 64-ish size) rather than a smaller
  /// look of its own, so every destination raises into practically the
  /// *same* button when active — only [_homeButton] is permanently raised
  /// rather than popping up on selection, being the bar's one fixed,
  /// always-there destination.
  Widget _navBubble(String asset) {
    return Container(
      width: 58,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.navy,
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.gold, width: 2.4),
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
        width: 28,
        height: 28,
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
  /// Deliberately a single clipped tree, nothing fancier — the bar itself
  /// never needs to let anything poke up past its own top edge; that's
  /// handled entirely by [_overlayBubbleRow] painting in its own layer
  /// above the whole Scaffold instead (see that method's doc comment for
  /// why splitting this widget to do it in-place broke Home's docking).
  Widget _glassNavBar(Widget navBar) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: DecoratedBox(
            decoration: BoxDecoration(
              // A top-to-bottom gradient instead of a flat fill, plus the
              // thin bright rim below — the two things that read as "glass"
              // rather than just "a translucent gold bar": a soft highlight
              // where light would catch the pane's top edge, fading toward
              // its own base color lower down.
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
  ///
  /// Only one raised circle is ever meant to be on screen at a time — the
  /// currently-selected destination's. Since this button is otherwise
  /// drawn unconditionally (it's the Scaffold's permanent FAB, not one of
  /// the four side slots a tap can swap out), it fades itself away
  /// whenever a side item is selected instead, leaving just that item's
  /// own bubble (see [_overlayBubbleRow]) up. It stays tappable throughout
  /// (AnimatedOpacity alone doesn't block hit-testing) so it's still
  /// there to bring Home back.
  Widget _homeButton() {
    final selected = _index == 0;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: selected ? 1 : 0,
      child: SizedBox(
        width: 64,
        height: 64,
        child: Material(
          color: AppTheme.navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
            side: const BorderSide(color: AppTheme.gold, width: 2.4),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Stack(
      // The Scaffold is unchanged from before (see _glassNavBar's and
      // _sideItem's doc comments for why); _overlayBubbleRow is a second,
      // independent layer stacked on top of the whole thing purely to
      // paint the selected side item's raised bubble past the bar's edge,
      // without touching the Scaffold's own FAB-docking geometry at all.
      clipBehavior: Clip.none,
      children: [
        Scaffold(
          extendBody: true,
          body: IndexedStack(index: _index, children: _tabs),
          floatingActionButton: Directionality(
            textDirection: TextDirection.ltr,
            child: _homeButton(),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          // Left and right zones are both Expanded with flex: 1 — equal
          // width — so the fixed-width center gap they sandwich (reserved
          // for the raised Home button) lands exactly in the middle of the
          // bar. Home itself (index 0, the dashboard) is reachable only
          // through the raised button — Zikirler is its own separate
          // tab/screen (index 1), the plain dhikr-picking list, same as it
          // always was before Home grew a dashboard of its own.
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
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _overlayBubbleRow(lang),
        ),
      ],
    );
  }
}
