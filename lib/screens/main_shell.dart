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
/// a raised bubble that pokes through an actual notch cut in the bar's own
/// top edge (not just floating above a flat edge) and slides smoothly to
/// the new destination when the selection changes, instead of vanishing
/// and reappearing. Settings (account, preferences, activity, about) has
/// no tab of its own — it's reached from the hamburger menu at the top of
/// each of these screens instead.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with SingleTickerProviderStateMixin {
  // The real source of truth is mainShellTabIndexProvider (see providers.dart
  // for why — other tabs listen to it to reset their own transient state
  // when they stop being the visible one). This field just mirrors it for
  // convenience inside this widget's own build methods below.
  int _index = 0;

  /// Drives the bubble/notch slide: runs 0→1 once per tab change, read by
  /// both [_glassNavBar] (the notch) and [_overlayBubbleRow] (the bubble)
  /// so the two stay in perfect lockstep rather than drifting a frame apart
  /// the way two separately-animated implicit widgets could.
  late final AnimationController _slideCtrl;

  /// The x the bubble/notch is animating *from* and *to*, in the bar's own
  /// coordinate space (see [_slotCenterX]) — null until the first tab
  /// change, before which the bubble just sits at its resting slot.
  double? _fromX;
  double? _toX;

  static const _tabs = [
    HomeDashboardScreen(),
    HomeScreen(),
    NamesScreen(),
    DuasScreen(),
    NafileScreen(),
  ];

  /// Asset + l10n-key for each tab index (same order as [_tabs]) — looked
  /// up by [_index] so the one, single sliding bubble (see
  /// [_overlayBubbleRow]) always shows the currently/newly-selected
  /// destination's icon and label, wherever it currently sits on its way
  /// there.
  static const _tabAssets = [
    'assets/icons/home_nav.png',
    'assets/icons/tasbih.png',
    'assets/icons/allah.png',
    'assets/icons/dua_hands.png',
    'assets/icons/nafile.png',
  ];
  static const _tabLabelKeys = [
    'homeTab',
    'dhikrsTab',
    'namesTab',
    'duasTab',
    'nafileTab',
  ];

  /// Left-to-right order tab indices actually appear in across the bar —
  /// Home sits dead center, not at index order. Used by [_slotCenterX] to
  /// work out where a given tab's slot actually is on screen.
  static const _visualOrder = [1, 2, 0, 3, 4];
  static const _slotWidth = 60.0;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  /// The x-center of [tabIndex]'s slot, in the bar's own content coordinate
  /// space (`0` at the inner-padded bar's left edge, `barWidth` at its
  /// right). Five fixed-[_slotWidth] slots spaced evenly across [barWidth]
  /// — the same spaceEvenly math the real tap-target row below
  /// ([_glassNavBar]'s `navBar` argument, built in [build]) already lays
  /// itself out with (two Expanded pairs around a fixed-width Home slot),
  /// which works out to exactly this formula since all five slots share
  /// one width: proving it is just algebra, but it means this can compute
  /// each slot's real on-screen center without needing to measure that row
  /// via a GlobalKey or LayoutBuilder.
  double _slotCenterX(int tabIndex, double barWidth) {
    final pos = _visualOrder.indexOf(tabIndex);
    final gap = (barWidth - _slotWidth * _visualOrder.length) / (_visualOrder.length + 1);
    return gap * (pos + 1) + _slotWidth * pos + _slotWidth / 2;
  }

  /// The bar's available inner content width — the screen width minus
  /// [_glassNavBar]'s and [_overlayBubbleRow]'s identical 18+18 side
  /// padding. Both of those read this the same way, so a slot's computed
  /// center always lines up between the two layers.
  double _barWidth(BuildContext context) => MediaQuery.sizeOf(context).width - 36;

  /// The bubble/notch's current x while a slide is in flight (or its
  /// resting x when it isn't) — shared by [_glassNavBar] and
  /// [_overlayBubbleRow] so both read off the one [_slideCtrl] tick.
  double _currentX(double barWidth) {
    if (_fromX == null || _toX == null) return _slotCenterX(_index, barWidth);
    final t = Curves.easeOutCubic.transform(_slideCtrl.value);
    return _fromX! + (_toX! - _fromX!) * t;
  }

  /// Selects [index], kicking off the slide from the current slot to the
  /// new one. A no-op if it's already selected (tapping the active tab
  /// shouldn't restart the animation from itself).
  void _select(int index) {
    if (index == _index) return;
    final barWidth = _barWidth(context);
    setState(() {
      _fromX = _slotCenterX(_index, barWidth);
      _toX = _slotCenterX(index, barWidth);
      _index = index;
    });
    ref.read(mainShellTabIndexProvider.notifier).state = index;
    _slideCtrl.forward(from: 0);
  }

  /// Tints a line-art PNG icon, dimmed when its destination isn't selected.
  /// White rather than a dark tone — the bar itself is a dark floating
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
  /// always hit-testable, always at the same fixed slot (see
  /// [_slotCenterX]'s doc comment for why that slot's x can be computed
  /// without measuring this row). The raised bubble a SELECTED item pops
  /// up into is drawn separately, by [_overlayBubbleRow] in an unclipped
  /// layer above the whole Scaffold (see that method's doc comment for
  /// why) — so here a selected item just fades its own flat icon+label out
  /// to nothing, leaving that slot for the bubble to sit over once it
  /// arrives.
  Widget _sideItem(String asset, String label, int index) {
    final selected = _index == index;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _select(index),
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
                const SizedBox(height: 6),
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

  /// The floating layer that draws the *one* sliding bubble — a sibling of
  /// the Scaffold itself (see [build]), not part of the bottom nav bar's
  /// own widget tree at all. An earlier version tried to live inside the
  /// bar (splitting [_glassNavBar] into a clipped background + an
  /// unclipped foreground Stack) so a bubble could paint past the bar's
  /// top edge; back when Home was still a separate FAB, that changed the
  /// bottomNavigationBar widget's own layout behavior enough to throw off
  /// Scaffold's FloatingActionButtonLocation.centerDocked geometry, so Home
  /// ended up floating free somewhere over the page instead of docked to
  /// the bar. Keeping [_glassNavBar] exactly as it always was and
  /// overlaying the bubble from outside the Scaffold avoids touching that
  /// geometry.
  ///
  /// There used to be five of these, one per slot, each fading/scaling its
  /// own bubble in and out independently when it became (or stopped being)
  /// the selected one. Now there's exactly one bubble, always showing
  /// [_index]'s own asset/label, whose x position (from [_currentX])
  /// animates between slots instead -- a true sliding indicator rather
  /// than a swap.
  ///
  /// `IgnorePointer`'d end to end: every tap still lands on the real
  /// (now invisible-when-selected) [_sideItem] button underneath, at that
  /// button's own fixed slot — only this bubble moves.
  Widget _overlayBubbleRow(AppLanguage lang) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: IgnorePointer(
        child: SafeArea(
          top: false,
          // Matches _glassNavBar's own Padding exactly (same numbers, same
          // order) so this overlay's coordinate space lines up
          // pixel-for-pixel with the real floating pill underneath — the x
          // this bubble slides to is computed against that same width (see
          // _barWidth).
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
            child: SizedBox(
              height: 68,
              child: AnimatedBuilder(
                animation: _slideCtrl,
                builder: (context, _) {
                  final x = _currentX(_barWidth(context));
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: x - 29,
                        // The column's top, not its center: lands the
                        // 58-tall bubble's own vertical center at y=0 (the
                        // bar's own top edge, see _glassNavBar), so it
                        // pokes exactly half out of the notch cut beneath
                        // it, the label sitting below that.
                        top: -29,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _navBubble(_tabAssets[_index]),
                            const SizedBox(height: 8),
                            Text(
                              S.t(lang, _tabLabelKeys[_index]),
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
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Cross-fades between the five tabs instead of an instant swap -- while
  /// still keeping every tab permanently mounted, same as before, so each
  /// one's own scroll position and provider-backed state survives being
  /// switched away from (the tab-reset pattern in providers.dart still
  /// fires the same way either way, since that's driven by
  /// mainShellTabIndexProvider, not by this widget's own lifecycle). All
  /// five sit stacked on top of each other and are always painted; only
  /// their opacity/vertical offset differs between the selected one and
  /// the rest, and every non-selected one is IgnorePointer'd so a tap can
  /// never land on content ghosting through from underneath mid-transition.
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
  /// gradient fill (the bar itself is dark, so this is what carries the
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
  /// screen edges on every side — the tab content scrolls underneath it
  /// (Scaffold below has `extendBody: true`, and each tab reserves bottom
  /// padding via AppTheme.navBarClearance so its last item never sits
  /// under it). Its top edge now carries an actual notch (via
  /// [_NotchedBarPainter]/[_NotchedBarClipper], both built from
  /// [CircularNotchedRectangle] — the same shape Flutter's own
  /// BottomAppBar+FAB docking uses) centered on [_currentX], rather than a
  /// flat edge with the bubble just floating in front of it: the bubble in
  /// [_overlayBubbleRow] now visibly pokes *through* the bar instead of
  /// merely hovering over it, and the notch slides in lockstep with the
  /// bubble since both read the same [_slideCtrl] tick. Forced to stay
  /// left-to-right regardless of the app's language — unlike the screen
  /// content, chrome like this shouldn't mirror in Arabic (see the same
  /// treatment on AppBar leading icons).
  ///
  /// The shadow still just follows the pill's plain rounded-rect silhouette
  /// (BoxDecoration can't shadow an arbitrary notched Path) — exactly how
  /// Flutter's own BottomAppBar+FAB notch looks too, so this reads as
  /// expected rather than a cut corner.
  ///
  /// The margin/SafeArea handling here and in [_overlayBubbleRow] must stay
  /// in lockstep (same numbers, same order) or the bubble/notch drift out
  /// of alignment with the pill's own slots.
  Widget _glassNavBar(Widget navBar) {
    const cornerRadius = 34.0;
    const notchRadius = 36.0;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(cornerRadius),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.charcoalNavy.withAlpha(110),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SizedBox(
              height: 68,
              child: AnimatedBuilder(
                animation: _slideCtrl,
                builder: (context, _) {
                  final x = _currentX(_barWidth(context));
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _NotchedBarPainter(
                            notchCenterX: x,
                            notchRadius: notchRadius,
                            cornerRadius: cornerRadius,
                          ),
                        ),
                      ),
                      ClipPath(
                        clipper: _NotchedBarClipper(
                          notchCenterX: x,
                          notchRadius: notchRadius,
                          cornerRadius: cornerRadius,
                        ),
                        child: navBar,
                      ),
                    ],
                  );
                },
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
          // Home (index 0, the dashboard) is just the center one of five
          // equal destinations — flat like the other four when it isn't
          // selected and raised into the same kind of bubble as them, via
          // _overlayBubbleRow, when it is. Zikirler (index 1) is its own
          // separate tab/screen, the plain dhikr-picking list.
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

/// The bar's own outline, as a single [Path]: a [cornerRadius]-rounded rect
/// the full size of the bar, with a [CircularNotchedRectangle] bite taken
/// out of its top edge centered at [notchCenterX] — the exact mechanism
/// Flutter's own BottomAppBar uses to cut a FAB-shaped notch, reused here
/// for the nav bar's raised-bubble slot instead of a FAB. Shared by
/// [_NotchedBarPainter] (the fill) and [_NotchedBarClipper] (so the icon
/// row painted on top is clipped to the exact same outline, including the
/// notch — otherwise an InkWell ripple near the notch could paint across
/// it).
Path _notchedBarPath(Size size, double notchCenterX, double notchRadius, double cornerRadius) {
  final host = Rect.fromLTWH(0, 0, size.width, size.height);
  final guest = Rect.fromCircle(center: Offset(notchCenterX, 0), radius: notchRadius);
  final notched = const CircularNotchedRectangle().getOuterPath(host, guest);
  final rounded = Path()..addRRect(RRect.fromRectAndRadius(host, Radius.circular(cornerRadius)));
  return Path.combine(PathOperation.intersect, notched, rounded);
}

/// Paints the nav bar's own fill (the same charcoal-to-navy gradient it
/// always had) in the notched outline from [_notchedBarPath].
class _NotchedBarPainter extends CustomPainter {
  _NotchedBarPainter({
    required this.notchCenterX,
    required this.notchRadius,
    required this.cornerRadius,
  });

  final double notchCenterX;
  final double notchRadius;
  final double cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _notchedBarPath(size, notchCenterX, notchRadius, cornerRadius);
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppTheme.charcoalNavy, AppTheme.navy],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NotchedBarPainter oldDelegate) =>
      oldDelegate.notchCenterX != notchCenterX ||
      oldDelegate.notchRadius != notchRadius ||
      oldDelegate.cornerRadius != cornerRadius;
}

/// Clips the tap-target icon row to the same notched outline the fill is
/// painted in, so an InkWell ripple can never paint past the bar's real
/// edge or across the notch cut.
class _NotchedBarClipper extends CustomClipper<Path> {
  _NotchedBarClipper({
    required this.notchCenterX,
    required this.notchRadius,
    required this.cornerRadius,
  });

  final double notchCenterX;
  final double notchRadius;
  final double cornerRadius;

  @override
  Path getClip(Size size) => _notchedBarPath(size, notchCenterX, notchRadius, cornerRadius);

  @override
  bool shouldReclip(covariant _NotchedBarClipper oldClipper) =>
      oldClipper.notchCenterX != notchCenterX ||
      oldClipper.notchRadius != notchRadius ||
      oldClipper.cornerRadius != cornerRadius;
}
