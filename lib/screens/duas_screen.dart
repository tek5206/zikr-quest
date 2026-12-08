import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/dua.dart';
import '../state/locale_provider.dart';
import '../widgets/language_menu_button.dart';
import 'dua_category_screen.dart';

/// Shows the dua (supplication) categories. Tapping one opens the list of
/// duas in that category.
class DuasScreen extends ConsumerWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(lang, 'duasTitle')),
        actions: const [LanguageMenuButton()],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: DuaCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final category = DuaCategory.values[index];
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
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DuaCategoryScreen(category: category),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
