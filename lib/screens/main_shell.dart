import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import 'duas_screen.dart';
import 'home_dashboard_screen.dart';
import 'home_screen.dart';
import 'nafile_screen.dart';
import 'names_screen.dart';

/// The app's root screen once signed in: a bottom navigation bar across
/// five destinations — the Home dashboard at dead center, flanked by the
/// dhikr list (Zikirler), the 99 Names of Allah, Duas, and the Nafile
/// (voluntary) prayers guide. Whichever is selected pops its icon up into
/// a raised bubble; the rest sit flat. Settings (account, preferences,
/// activity, about) has no tab of its own — it's reached from the
/// hamburger menu at the top of each of these screens instead.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  // The real source of truth is mainShellTabIndexProvider (see providers.dart
  // for why — other tabs listen to it to reset their own transient state
  // when they stop being the visible one). This field just mirrors it for
  // convenience inside this widget's own build methods below.
  int _index = 0;

  static const _tabs = [
    HomeDashboardScreen(),
    HomeScreen(),
    NamesScreen(),
    DuasScreen(),
    NafileScreen(),
  ];

  /// Tints a line-art PNG icon, dimmed when its destination isn't selected.
  /// White rather than a dark tone — the bar itself is now a dark floating
  /// pill (see [_glassNavBar]), so a flat/unselected icon needs to read
  /// against that dark fill rather than the old light-gold one.
  static Widget _navIcon(String asset, {required bool selected, double size = 23}) {
    return Opacity(
      opacity: selected ? 1 : 0.75,
      child: Image.asset(
        asset,
        width: size,
        height: size,
        color: selected ? AppTheme.navy : Colors.white,
        colorBlendMode: BlendMode.srcIn,
      ),
    );
  }

  /// One of the bar's five destinations, Home (index 0) included — just
  /// the tap target itself, always present at the bar's own flat layer,
  /// always hit-testable. The raised bubble a SELECTED item pops up into
  /// is drawn separately, by [_overlayBubbleRow] in an unclipped layer
  /// above the whole Scaffold (see that method's doc comment for why) —
  /// so here a selected item just fades its own flat icon+label out to
  /// nothing, leaving that slot for the overlay to fill in.
  Widget _sideItem(String asset, String label, int index) {
    final selected = _index == index;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() => _index = index);
        ref.read(mainShellTabIndexProvider.notifier).state = index;
      },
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
                    color: Colors.white.withAlpha(168),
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

  /// The floating layer that draws the *selected* destination's raised
  /// bubble (Home included, now that it's just the center one of five
  /// equal destinations rather than its own permanently-raised
  /// FloatingActionButton) — a sibling of the Scaffold itself (see
  /// [build]), not part of the bottom nav bar's own widget tree at all.
  /// An earlier version tried to live inside the bar (splitting
  /// [_glassNavBar] into a clipped background + an unclipped foreground
  /// Stack) so a bubble could paint past the bar's top edge; back when
  /// Home was still a separate FAB, that changed the bottomNavigationBar
  /// widget's own layout behavior enough to throw off Scaffold's
  /// FloatingActionButtonLocation.centerDocked geometry, so Home ended up
  /// floating free somewhere over the page instead of docked to the bar.
  /// Keeping [_glassNavBar] exactly as it always was and overlaying every
  /// bubble from outside the Scaffold avoids touching that geometry.
  ///
  /// `IgnorePointer`'d end to end: every tap still lands on the real
  /// (now invisible-when-selected) [_sideItem] button underneath. This
  /// rebuilds the exact same Expanded/slot/Expanded skeleton as the real
  /// nav row so a slot here lines up pixel-for-pixel with its counterpart
  /// below, without having to hand-compute spaceEvenly math.
  Widget _overlayBubbleRow(AppLanguage lang) {
    Widget slot(String asset, String label, int index) {
      final selected = _index == index;
      return SizedBox(
        width: 60,
        height: 68,
        // AnimatedSwitcher, not a bare ternary: when the selected index
        // changes, the slot losing selection now fades+shrinks its bubble
        // away instead of it just vanishing, and the newly-selected slot's
        // bubble pops in with a matching fade+grow -- the "motion" transition
        // this nav bar was missing. The two states need distinct Keys or
        // AnimatedSwitcher has nothing to tell them apart and animate
        // between.
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: !selected
              ? const SizedBox.shrink(key: ValueKey('empty'))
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
                  key: const ValueKey('bubble'),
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
                            color: Colors.white,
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

    return Directionality(
      textDirection: TextDirection.ltr,
      child: IgnorePointer(
        child: SafeArea(
          top: false,
          // Matches _glassNavBar's own Padding exactly (same numbers, same
          // order) so this overlay's slots land pixel-for-pixel over the
          // real floating pill's slots underneath, now that the pill is
          // inset from the screen edges rather than flush with them.
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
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
                  slot('assets/icons/home_nav.png', S.t(lang, 'homeTab'), 0),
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
      ),
    );
  }

  /// Cross-fades between the five tabs instead of IndexedStack's instant
  /// swap -- while still keeping every tab permanently mounted, exactly
  /// like IndexedStack always did, so each one's own scroll position and
  /// provider-backed state survives being switched away from (the tab-reset
  /// pattern in providers.dart still fires the same way either way, since
  /// that's driven by mainShellTabIndexProvider, not by this widget's own
  /// lifecycle). All five sit stacked on top of each other and are always
  /// painted; only their opacity/vertical offset differs between the
  /// selected one and the rest, and every non-selected one is
  /// IgnorePointer'd so a tap can never land on content ghosting through
  /// from underneath mid-transition.
  Widget _animatedBody() {
    return Stack(
      children: [
        for (var i = 0; i < _tabs.length; i++)
          IgnorePointer(
            key: ValueKey('tab-$i'),
            ignoring: i != _index,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOut,
              opacity: i == _index ? 1 : 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
                offset: i == _index ? Offset.zero : const Offset(0, 0.02),
                child: _tabs[i],
              ),
            ),
          ),
      ],
    );
  }

  /// The bubble any selected destination's icon pops up into — Home
  /// included, now that every destination shares one look: a gold-to-ochre
  /// gradient fill (the bar itself is dark now, so this is what carries the
  /// brand's warm accent) with a dark icon for contrast on top of it, and a
  /// drop shadow to sell the "floating above the bar" effect.
  Widget _navBubble(String asset) {
    return Container(
      width: 58,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.gold, AppTheme.ochre],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.gold.withAlpha(110),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Image.asset(
        asset,
        width: 28,
        height: 28,
        color: AppTheme.charcoalNavy,
        colorBlendMode: BlendMode.srcIn,
      ),
    );
  }

  /// The nav bar itself: a dark, fully-rounded floating pill inset from the
  /// screen edges on every side (rather than the old edge-to-edge glass
  /// bar) — the tab content scrolls underneath it (Scaffold below has
  /// `extendBody: true`, and each tab reserves bottom padding via
  /// AppTheme.navBarClearance so its last item never sits under it). Forced
  /// to stay left-to-right regardless of the app's language — unlike the
  /// screen content, chrome like this shouldn't mirror in Arabic (see the
  /// same treatment on AppBar leading icons).
  ///
  /// Deliberately a single clipped tree, nothing fancier — the bar itself
  /// never needs to let anything poke up past its own top edge; that's
  /// handled entirely by [_overlayBubbleRow] painting in its own layer
  /// above the whole Scaffold instead (see that method's doc comment for
  /// why splitting this widget to do it in-place broke Home's docking). The
  /// margin/SafeArea handling here and in [_overlayBubbleRow] must stay in
  /// lockstep (same numbers, same order) or the floating bubble drifts out
  /// of alignment with the pill's own slots.
  Widget _glassNavBar(Widget navBar) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
          // The shadow has to live on an unclipped outer DecoratedBox (a
          // ClipRRect would clip the shadow itself away), with the actual
          // clipping -- keeping ripples and anything else the Row paints
          // inside the pill's rounded corners -- done by the ClipRRect
          // wrapping just the fill+content beneath it.
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.charcoalNavy.withAlpha(110),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  // A top-to-bottom gradient between two very close dark
                  // shades rather than a flat fill -- just enough depth to
                  // read as a solid object, not a flat cutout, without it
                  // looking glassy.
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppTheme.charcoalNavy, AppTheme.navy],
                  ),
                ),
                child: navBar,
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
      // paint the selected destination's raised bubble past the bar's
      // edge, without touching the Scaffold's own geometry at all.
      clipBehavior: Clip.none,
      children: [
        Scaffold(
          extendBody: true,
          body: _animatedBody(),
          // Home (index 0, the dashboard) is now just the center one of
          // five equal destinations — flat like the other four when it
          // isn't selected (no more permanently-raised FloatingActionButton
          // treatment) and raised into the same kind of bubble as them,
          // via _overlayBubbleRow, when it is. Zikirler (index 1) is its
          // own separate tab/screen, the plain dhikr-picking list.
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
                  _sideItem('assets/icons/home_nav.png', S.t(lang, 'homeTab'), 0),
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
