import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/dua.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/menu_button.dart';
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
              icon: Icons.auto_stories_outlined,
              title: S.t(lang, 'duaProphetsTitle'),
              subtitle: S.t(lang, 'prophetsCount', {'n': '${prophetCategories.length}'}) +
                  ' · ' +
                  S.t(lang, prophetDuaCount == 1 ? 'duaCount' : 'duaCountPlural',
                      {'n': '$prophetDuaCount'}),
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
          icon: category.icon,
          title: category.localizedLabel(lang),
          subtitle: S.t(lang, count == 1 ? 'duaCount' : 'duaCountPlural', {'n': '$count'}),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DuaCategoryScreen(category: category)),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: LtrAppBar(AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'duasTitle')),
      )),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, AppTheme.navBarClearance),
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
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: DuaCategoryIcon(icon: icon, isDark: isDark),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// A single, consistent icon-in-a-tinted-circle treatment for every dua
/// category — gold tint with a navy/gold icon, matching the rest of the
/// app's branded badge language (see settings_screen.dart's `_IconBadge`),
/// used in place of a per-category emoji so the category list reads as one
/// deliberately-designed set rather than a grab-bag of different emoji.
class DuaCategoryIcon extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  const DuaCategoryIcon({super.key, required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.gold.withAlpha(isDark ? 36 : 46),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 22, color: isDark ? AppTheme.gold : AppTheme.navy),
    );
  }
}
