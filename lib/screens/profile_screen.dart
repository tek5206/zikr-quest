import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/badge_translations.dart';
import '../l10n/content_translations.dart';
import '../l10n/dua_translations.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../models/dhikr.dart';
import '../models/divine_name.dart';
import '../models/dua.dart';
import '../models/goal_targets.dart';
import '../state/auth_providers.dart';
import '../state/favorites_provider.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../theme/app_theme.dart';
import 'counter_screen.dart';
import 'dua_category_screen.dart';

/// Profile tab: streak, editable daily/weekly/monthly target progress,
/// the badge collection (earned ones in color, locked ones dimmed), and a
/// Settings section (currently just the app language).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showLanguagePicker(BuildContext context, WidgetRef ref, AppLanguage lang) async {
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(S.t(lang, 'chooseLanguage'), style: Theme.of(ctx).textTheme.titleMedium),
            ),
            ...AppLanguage.values.map((l) {
              final isSelected = l == lang;
              return ListTile(
                title: Text('${l.nativeName} (${l.englishName})'),
                trailing: isSelected ? const Icon(Icons.check, color: AppTheme.navy) : null,
                onTap: () => Navigator.of(ctx).pop(l),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (selected != null) {
      ref.read(languageProvider.notifier).setLanguage(selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(badgeStatsProvider);
    final earnedAsync = ref.watch(earnedBadgesProvider);
    final earned = earnedAsync.asData?.value ?? <String>{};
    final user = ref.watch(authStateChangesProvider).asData?.value;
    final lang = ref.watch(languageProvider);
    final favoriteIds = ref.watch(favoritesProvider).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(lang, 'profileTitle')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    child: Text(
                      (user?.email?.substring(0, 1) ?? '?').toUpperCase(),
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? user?.email ?? S.t(lang, 'guest'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(S.t(lang, 'dayStreak', {'n': '${stats.currentStreak}'})),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(S.t(lang, 'settings'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(S.t(lang, 'language')),
              subtitle: Text(lang.nativeName),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLanguagePicker(context, ref, lang),
            ),
          ),
          const SizedBox(height: 24),
          if (favoriteIds.isNotEmpty) ...[
            Text(S.t(lang, 'favorites'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (int i = 0; i < favoriteIds.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _FavoriteTile(id: favoriteIds[i], lang: lang),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          Text(S.t(lang, 'myGoals'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _GoalProgressTile(
            label: S.t(lang, 'daily'),
            current: stats.todayTotal,
            target: stats.dailyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: S.t(lang, 'dailyTarget'),
              initial: stats.dailyTarget,
              onSave: (v) => _saveTargets(ref, daily: v),
            ),
          ),
          _GoalProgressTile(
            label: S.t(lang, 'weekly'),
            current: stats.weekTotal,
            target: stats.weeklyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: S.t(lang, 'weeklyTarget'),
              initial: stats.weeklyTarget,
              onSave: (v) => _saveTargets(ref, weekly: v),
            ),
          ),
          _GoalProgressTile(
            label: S.t(lang, 'monthly'),
            current: stats.monthTotal,
            target: stats.monthlyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: S.t(lang, 'monthlyTarget'),
              initial: stats.monthlyTarget,
              onSave: (v) => _saveTargets(ref, monthly: v),
            ),
          ),
          const SizedBox(height: 24),
          Text(S.t(lang, 'badges'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allBadges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.62,
            ),
            itemBuilder: (context, i) {
              final badge = allBadges[i];
              final isEarned = earned.contains(badge.id);
              return _BadgeTile(badge: badge, earned: isEarned, lang: lang);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _saveTargets(WidgetRef ref, {int? daily, int? weekly, int? monthly}) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final current =
        ref.read(targetsProvider).asData?.value ?? const GoalTargets();
    final updated = current.copyWith(
      dailyTarget: daily,
      weeklyTarget: weekly,
      monthlyTarget: monthly,
    );
    ref.read(firestoreRepositoryProvider).updateTargets(uid, updated);
  }

  Future<void> _editTarget(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required int initial,
    required void Function(int) onSave,
  }) async {
    final lang = ref.read(languageProvider);
    final controller = TextEditingController(text: initial.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(suffixText: S.t(lang, 'dhikrUnit')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(controller.text);
              Navigator.of(ctx).pop(v);
            },
            child: Text(S.t(lang, 'save')),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      onSave(result);
    }
  }
}

class _GoalProgressTile extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final VoidCallback onEdit;

  const _GoalProgressTile({
    required this.label,
    required this.current,
    required this.target,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target == 0 ? 0.0 : (current / target).clamp(0, 1).toDouble();
    final complete = current >= target && target > 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text('$current / $target'),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: complete ? Colors.green : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final AppBadge badge;
  final bool earned;
  final AppLanguage lang;

  const _BadgeTile({required this.badge, required this.earned, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: earned ? 1.0 : 0.4,
      child: Card(
        color: earned ? AppTheme.gold.withAlpha(30) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: earned
              ? const BorderSide(color: AppTheme.charcoalNavy, width: 1.4)
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                badge.iconAsset,
                width: earned ? 44 : 34,
                height: earned ? 44 : 34,
                color: earned ? AppTheme.gold : AppTheme.charcoalNavy,
                colorBlendMode: BlendMode.srcIn,
              ),
              const SizedBox(height: 6),
              Text(
                BadgeTranslations.title(badge, lang),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: earned ? FontWeight.w800 : FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                BadgeTranslations.description(badge, lang),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row in the Profile "Favorites" list — resolves a favorited id back
/// to its dhikr, Name of Allah, or dua, and opens the right screen on tap.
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

    final dhikrMatches = builtInDhikrs.where((d) => d.id == id);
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
