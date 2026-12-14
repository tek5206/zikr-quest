import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fixed-size, portrait "share your win" card — rendered off-screen and
/// captured as a PNG for sharing (WhatsApp, Instagram, etc.). Used for both
/// a newly earned badge and a completed dhikr target, so both share one
/// consistent, branded design instead of a plain screenshot.
class AchievementShareCard extends StatelessWidget {
  /// Logical size the card is laid out at; captured at a higher pixel
  /// ratio (see [showAchievementShareSheet]) for a crisp, high-res PNG.
  static const Size size = Size(360, 640);

  final String kicker;
  final String headline;
  final String subtitle;
  final String? statLine;
  final Widget icon;

  const AchievementShareCard({
    super.key,
    required this.kicker,
    required this.headline,
    required this.subtitle,
    required this.icon,
    this.statLine,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.width,
      height: size.height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.navy, AppTheme.charcoalNavy],
          ),
        ),
        child: Stack(
          children: [
            // Soft decorative glow sitting behind the icon circle.
            Positioned(
              top: 118,
              left: size.width / 2 - 140,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [AppTheme.gold.withAlpha(75), AppTheme.gold.withAlpha(0)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/icons/tasbih.png',
                        width: 18,
                        height: 18,
                        color: AppTheme.gold,
                        colorBlendMode: BlendMode.srcIn,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ZIKR QUEST',
                        style: TextStyle(
                          color: Colors.white.withAlpha(205),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 128,
                    height: 128,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withAlpha(15),
                        border: Border.all(color: AppTheme.gold, width: 2),
                      ),
                      child: Center(child: icon),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    kicker.toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.gold,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withAlpha(200),
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                  const Spacer(),
                  if (statLine != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(18),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withAlpha(30)),
                      ),
                      child: Text(
                        statLine!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
