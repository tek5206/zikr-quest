import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/badge_translations.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../theme/app_theme.dart';

/// The full badge collection — earned ones in color, locked ones dimmed.
class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earnedAsync = ref.watch(earnedBadgesProvider);
    final earned = earnedAsync.asData?.value ?? <String>{};
    final lang = ref.watch(languageProvider);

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
          return _BadgeTile(badge: badge, earned: isEarned, lang: lang);
        },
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
      opacity: earned ? 1.0 : 0.45,
      child: Card(
        color: earned ? AppTheme.navy : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: earned
              ? const BorderSide(color: AppTheme.gold, width: 1.4)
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
    );
  }
}
