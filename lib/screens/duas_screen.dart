import 'package:flutter/material.dart';

import '../models/dua.dart';
import 'dua_category_screen.dart';

/// Shows the dua (supplication) categories. Tapping one opens the list of
/// duas in that category.
class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Duas')),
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
                category.label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text('$count ${count == 1 ? 'dua' : 'duas'}'),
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
