import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/badge_translations.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/achievement_share_card.dart';
import '../widgets/achievement_share_sheet.dart';

/// The full badge collection — earned ones in color, locked ones dimmed.
/// Tapping an earned badge re-opens its shareable achievement card, so a
/// badge can be shared any time, not only the moment it's earned.
class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  Future<void> _share(BuildContext context, AppBadge badge, AppLanguage lang, BadgeStats stats) {
    return showAchievementShareSheet(
      context,
      card: AchievementShareCard(
        kicker: S.t(lang, 'badgeEarnedKicker'),
        headline: BadgeTranslations.title(badge, lang),
        subtitle: BadgeTranslations.description(badge, lang),
        statLine: S.t(lang, 'shareStatsLine', {
          'streak': '${stats.currentStreak}',
          'total': '${stats.totalAllTime}',
        }),
        icon: Image.asset(
          badge.iconAsset,
          width: 64,
          height: 64,
          color: AppTheme.gold,
          colorBlendMode: BlendMode.srcIn,
        ),
      ),
      shareLabel: S.t(lang, 'share'),
      closeLabel: S.t(lang, 'close'),
      shareText: S.t(lang, 'shareBadgeText', {'title': BadgeTranslations.title(badge, lang)}),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earnedAsync = ref.watch(earnedBadgesProvider);
    final earned = earnedAsync.asData?.value ?? <String>{};
    final lang = ref.watch(languageProvider);
    final stats = ref.watch(badgeStatsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'badges'))),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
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
          return _BadgeTile(
            badge: badge,
            earned: isEarned,
            lang: lang,
            onTap: isEarned ? () => _share(context, badge, lang, stats) : null,
          );
        },
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final AppBadge badge;
  final bool earned;
  final AppLanguage lang;
  final VoidCallback? onTap;

  const _BadgeTile({required this.badge, required this.earned, required this.lang, this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Opacity(
      opacity: earned ? 1.0 : 0.45,
      child: Card(
        color: earned ? AppTheme.navy : null,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: earned
              ? const BorderSide(color: AppTheme.gold, width: 1.4)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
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
                // Locked badges used a hardcoded charcoalNavy tint, which
                // is also this app's dark-theme background color — so on
                // dark mode the icon vanished into the card. A theme-aware
                // muted color stays visible (and dim) in both themes.
                color: earned ? AppTheme.gold : Theme.of(context).colorScheme.onSurfaceVariant,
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
                      color: earned ? Colors.white : null,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                BadgeTranslations.description(badge, lang),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      color: earned ? Colors.white.withAlpha(210) : null,
                    ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
