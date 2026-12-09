import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/dua.dart';
import '../state/locale_provider.dart';
import 'dua_category_screen.dart';
import 'prophets_duas_screen.dart';

/// The 13 individual-prophet categories, which are not shown as their own
/// cards here — instead they're folded into a single "Prophets' Duas" card
/// that opens [ProphetsDuasScreen], a dedicated sub-page listing each
/// prophet separately.
const Set<DuaCategory> prophetCategories = {
  DuaCategory.adam,
  DuaCategory.nuh,
  DuaCategory.ibrahim,
  DuaCategory.yusuf,
  DuaCategory.ayyub,
  DuaCategory.sulaiman,
  DuaCategory.zakariya,
  DuaCategory.musa,
  DuaCategory.yunus,
  DuaCategory.lut,
  DuaCategory.shuayb,
  DuaCategory.yaqub,
  DuaCategory.isa,
};

/// Shows the dua (supplication) categories. Tapping a regular category
/// opens the list of duas in it; tapping "Prophets' Duas" instead opens a
/// sub-page listing each prophet separately (see [ProphetsDuasScreen]).
class DuasScreen extends ConsumerWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final lang = ref.watch(languageProvider);

    // Build the card list in the enum's natural order, but collapse the
    // first prophet category encountered into a single combined card and
    // skip the rest.
    final cards = <Widget>[];
    var prophetsCardAdded = false;
    for (final category in DuaCategory.values) {
      if (prophetCategories.contains(category)) {
        if (!prophetsCardAdded) {
          prophetsCardAdded = true;
          final prophetDuaCount =
              prophetCategories.fold(0, (sum, c) => sum + duasFor(c).length);
          cards.add(
            _CategoryCard(
              emoji: '📜',
              title: S.t(lang, 'duaProphetsTitle'),
              subtitle: S.t(lang, 'prophetsCount', {'n': '${prophetCategories.length}'}) +
                  ' · ' +
                  S.t(lang, prophetDuaCount == 1 ? 'duaCount' : 'duaCountPlural',
                      {'n': '$prophetDuaCount'}),
              scheme: scheme,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProphetsDuasScreen()),
              ),
            ),
          );
        }
        continue;
      }
      final count = duasFor(category).length;
      cards.add(
        _CategoryCard(
          emoji: category.emoji,
          title: category.localizedLabel(lang),
          subtitle: S.t(lang, count == 1 ? 'duaCount' : 'duaCountPlural', {'n': '$count'}),
          scheme: scheme,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DuaCategoryScreen(category: category)),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(lang, 'duasTitle')),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) => cards[index],
      ),
    );
  }
}

/// A single tappable category card — reused for both a regular dua
/// category and the combined "Prophets' Duas" entry.
class _CategoryCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final ColorScheme scheme;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.scheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: scheme.primaryContainer,
          child: Text(emoji, style: const TextStyle(fontSize: 20)),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
