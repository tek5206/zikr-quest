import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/dua.dart';
import '../state/locale_provider.dart';
import 'dua_category_screen.dart';
import 'duas_screen.dart' show prophetCategories;

/// Lists each prophet (Âdem, Nuh, İbrahim, Yusuf, Eyyûb, Süleyman,
/// Zekeriyya, Musa, Yunus, Lût, Şuayb, Yakub, İsa) as its own card. Reached
/// from the "Prophets' Duas" card on [DuasScreen]; tapping a prophet opens
/// their duas in [DuaCategoryScreen], same as any other category.
class ProphetsDuasScreen extends ConsumerWidget {
  const ProphetsDuasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final lang = ref.watch(languageProvider);
    // Keep the enum's natural (chronological-ish) ordering.
    final categories =
        DuaCategory.values.where((c) => prophetCategories.contains(c)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'duaProphetsTitle'))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          final count = duasFor(category).length;
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: scheme.primaryContainer,
                child: Text(category.emoji, style: const TextStyle(fontSize: 20)),
              ),
              title: Text(
                category.localizedLabel(lang),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(S.t(lang, count == 1 ? 'duaCount' : 'duaCountPlural', {'n': '$count'})),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => DuaCategoryScreen(category: category)),
              ),
            ),
          );
        },
      ),
    );
  }
}
