import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/dua_translations.dart';
import '../l10n/strings.dart';
import '../models/divine_name.dart';
import '../models/dua.dart';
import '../state/favorites_provider.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import 'counter_screen.dart';
import 'dua_category_screen.dart';
import '../widgets/ltr_app_bar.dart';

/// The user's favorited dhikrs, Names of Allah, and duas — starred from
/// their respective screens, all listed together here.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final favoriteIds = ref.watch(favoritesProvider).toList();

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'favorites')))),
      body: favoriteIds.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_border,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      S.t(lang, 'noFavoritesYet'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favoriteIds.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) => _FavoriteTile(id: favoriteIds[i], lang: lang),
            ),
    );
  }
}

/// One row — resolves a favorited id back to its dhikr, Name of Allah, or
/// dua, and opens the right screen on tap.
class _FavoriteTile extends ConsumerWidget {
  final String id;
  final AppLanguage lang;

  const _FavoriteTile({required this.id, required this.lang});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget tile({
      required String title,
      required String subtitle,
      required bool rtlTitle,
      required VoidCallback onTap,
    }) {
      return ListTile(
        leading: const Icon(Icons.star, color: AppTheme.gold),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: rtlTitle ? TextDirection.rtl : TextDirection.ltr,
        ),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: onTap,
        trailing: IconButton(
          tooltip: S.t(lang, 'removeFromFavorites'),
          icon: const Icon(Icons.close, size: 18),
          onPressed: () => ref.read(favoritesProvider.notifier).toggle(id),
        ),
      );
    }

    if (id.startsWith('esma_')) {
      final number = int.tryParse(id.substring('esma_'.length));
      final matches = divineNames.where((n) => n.number == number);
      if (matches.isEmpty) return const SizedBox.shrink();
      final name = matches.first;
      final translit = ContentTranslations.nameTransliteration(name, lang);
      return tile(
        title: translit.isEmpty ? name.arabic : translit,
        subtitle: ContentTranslations.nameMeaning(name, lang),
        rtlTitle: translit.isEmpty,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CounterScreen(dhikr: name.toDhikr())),
        ),
      );
    }

    final catalog = ref.watch(dhikrListProvider);
    final dhikrMatches = catalog.where((d) => d.id == id);
    if (dhikrMatches.isNotEmpty) {
      final dhikr = dhikrMatches.first;
      final translit = ContentTranslations.dhikrTransliteration(dhikr, lang);
      return tile(
        title: translit.isEmpty ? dhikr.arabic : translit,
        subtitle: ContentTranslations.dhikrMeaning(dhikr, lang),
        rtlTitle: translit.isEmpty,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CounterScreen(dhikr: dhikr)),
        ),
      );
    }

    final duaMatches = duas.where((d) => d.id == id);
    if (duaMatches.isNotEmpty) {
      final dua = duaMatches.first;
      return tile(
        title: dua.transliteration,
        subtitle: DuaTranslations.meaning(dua, lang),
        rtlTitle: false,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DuaCategoryScreen(category: dua.category)),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
