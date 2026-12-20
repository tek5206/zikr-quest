import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../screens/settings_screen.dart';

/// Hamburger-menu button used as the `leading` widget on every top-level
/// tab's app bar. Settings (which already contains Profile at the top) used
/// to be its own bottom-nav tab; it's now reached from here instead, since
/// the bottom nav has only four slots and Nafile Prayers took its place.
///
/// Opens as a partial-width panel sliding in from the left edge, over a
/// dimmed scrim covering the rest of the screen — rather than the vertical
/// half-sheet used for other in-app menus. Forced to stay left-to-right
/// (always slides in from the physical left, never the right) regardless of
/// the app's language, same as the rest of this app's chrome (nav bar, back
/// button) — see [SettingsScreen]'s embedded header for why.
class MenuButton extends ConsumerWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return IconButton(
      tooltip: S.t(lang, 'menu'),
      icon: const Icon(Icons.menu),
      onPressed: () => showGeneralDialog<void>(
        context: context,
        barrierLabel: S.t(lang, 'menu'),
        barrierDismissible: true,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, __, ___) => const SizedBox.shrink(),
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero)
                    .animate(curved),
                child: FractionallySizedBox(
                  widthFactor: 0.78,
                  heightFactor: 1,
                  child: Material(
                    elevation: 12,
                    borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)),
                    clipBehavior: Clip.antiAlias,
                    child: SafeArea(
                      child: SettingsScreen(embedded: true),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
