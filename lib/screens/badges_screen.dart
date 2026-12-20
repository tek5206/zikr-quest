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
import '../widgets/ltr_app_bar.dart';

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
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'badges')))),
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

/// A shield/medal silhouette — flat rounded top, straight sides, then two
/// diagonals converging to a point at the bottom — used so earned
/// achievements read as an actual "badge" rather than a plain rounded card.
class _ShieldClipper extends CustomClipper<Path> {
  const _ShieldClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    const r = 14.0;
    final shoulderY = h * 0.66;
    return Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, shoulderY)
      ..lineTo(w / 2, h)
      ..lineTo(0, shoulderY)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Strokes the same shield outline as [_ShieldClipper] in gold, for earned
/// badges — the clipper alone only shapes the fill, it can't also draw a
/// border, so this paints one on top.
class _ShieldBorderPainter extends CustomPainter {
  const _ShieldBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = const _ShieldClipper().getClip(size);
    final paint = Paint()
      ..color = AppTheme.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BadgeTile extends StatelessWidget {
  final AppBadge badge;
  final bool earned;
  final AppLanguage lang;
  final VoidCallback? onTap;

  const _BadgeTile({required this.badge, required this.earned, required this.lang, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: earned ? 1.0 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          // Without this, the non-positioned ClipPath child gets loose
          // constraints and shrink-wraps to its content instead of filling
          // the grid cell, so the shield would be the wrong size.
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: const _ShieldClipper(),
              child: Container(
                decoration: BoxDecoration(
                  color: earned ? AppTheme.navy : Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 10, 6, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          badge.iconAsset,
                          width: earned ? 40 : 32,
                          height: earned ? 40 : 32,
                          // Locked badges used a hardcoded charcoalNavy tint,
                          // which is also this app's dark-theme background
                          // color — so on dark mode the icon vanished into
                          // the card. A theme-aware muted color stays
                          // visible (and dim) in both themes.
                          color:
                              earned ? AppTheme.gold : Theme.of(context).colorScheme.onSurfaceVariant,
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
            ),
            if (earned)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: const _ShieldBorderPainter()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
