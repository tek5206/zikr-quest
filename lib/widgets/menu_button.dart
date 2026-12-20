import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../screens/settings_screen.dart';

/// Hamburger-menu button used as the `leading` widget on every top-level
/// tab's app bar. Settings (which already contains Profile at the top) used
/// to be its own bottom-nav tab; it's now reached from here instead, since
/// the bottom nav has only four slots and Nafile Prayers took its place.
class MenuButton extends ConsumerWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return IconButton(
      tooltip: S.t(lang, 'menu'),
      icon: const Icon(Icons.menu),
      onPressed: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => DraggableScrollableSheet(
          initialChildSize: 0.62,
          minChildSize: 0.4,
          maxChildSize: 0.94,
          expand: false,
          builder: (ctx, scrollController) => ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: SettingsScreen(embedded: true, scrollController: scrollController),
          ),
        ),
      ),
    );
  }
}
