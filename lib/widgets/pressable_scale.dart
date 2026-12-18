import 'package:flutter/material.dart';

/// Wraps a tappable card/list item so it visibly grows and lifts (deeper
/// shadow) while pressed, then eases back, before the tap's action runs —
/// a small bit of "life" on top of the plain ripple every menu/list row in
/// the app uses, without needing a redesign of each individual card.
///
/// This is driven by an explicit [AnimationController] rather than just
/// toggling a bool on tap-down/tap-up: a normal quick tap holds the finger
/// down for only a few milliseconds, which isn't enough time for a single
/// frame to render the "pressed" state before tap-up reverts it and `onTap`
/// fires — so with a naive bool + AnimatedScale, the animation never
/// actually gets painted on a quick tap. Instead, a tap always plays the
/// full press-then-release animation (forced by `await`ing it) before
/// calling `onTap`, so it's visible every time, not just on a slow press.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
  );
  late final Animation<double> _scale = Tween<double>(begin: 1.0, end: 1.05)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (widget.onTap == null) return;
    // Always play the full grow-then-settle cycle — holding the finger
    // down longer just repeats the hold, it never skips the animation —
    // so the effect is visible on every tap, fast or slow.
    await _controller.forward();
    if (!mounted) return;
    await _controller.reverse();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap == null ? null : _handleTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) {
          return Transform.scale(
            scale: _scale.value,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20 + (26 * _controller.value).round()),
                    blurRadius: 10 + (8 * _controller.value),
                    offset: Offset(0, 4 + (4 * _controller.value)),
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
