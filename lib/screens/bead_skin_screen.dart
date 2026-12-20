import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/bead_skin.dart';
import '../state/bead_skin_provider.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import 'support_screen.dart';
import '../widgets/ltr_app_bar.dart';

/// Lets the user pick a decorative "skin" for the counter screen's tasbih
/// beads — the original colored glass beads, or a country flag / mosque
/// photo worn on every bead (see [ProgressRing] in widgets/progress_ring.dart,
/// which actually renders the chosen skin).
class BeadSkinScreen extends ConsumerWidget {
  const BeadSkinScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final selected = ref.watch(beadSkinProvider);
    final premiumUnlocked = ref.watch(premiumUnlockedProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'beadSkinTitle')))),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: BeadSkin.values.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 6,
          childAspectRatio: 0.8,
        ),
        itemBuilder: (context, i) {
          final skin = BeadSkin.values[i];
          final locked = skin.isPremium && !premiumUnlocked;
          return _SkinTile(
            skin: skin,
            isSelected: skin == selected,
            locked: locked,
            label: S.t(lang, skin.labelKey),
            onTap: () {
              if (locked) {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(SnackBar(
                    content: Text(S.t(lang, 'beadSkinPremiumLocked')),
                    action: SnackBarAction(
                      label: S.t(lang, 'supportScreenTitle'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SupportScreen()),
                      ),
                    ),
                  ));
                return;
              }
              ref.read(beadSkinProvider.notifier).setSkin(skin);
            },
          );
        },
      ),
    );
  }
}

class _SkinTile extends StatelessWidget {
  final BeadSkin skin;
  final bool isSelected;
  final bool locked;
  final String label;
  final VoidCallback onTap;

  const _SkinTile({
    required this.skin,
    required this.isSelected,
    required this.locked,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asset = skin.assetPath;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? AppTheme.charcoalNavy : Colors.white,
                  border: Border.all(
                    color: isSelected ? AppTheme.gold : (isDark ? Colors.white24 : Colors.black12),
                    width: isSelected ? 3 : 1.4,
                  ),
                  image: asset == null
                      ? null
                      : DecorationImage(
                          image: AssetImage(asset),
                          fit: BoxFit.cover,
                          // Kilitli (henüz satın alınmamış premium) temalar
                          // soluklaştırılıp üzerine kilit ikonu konuyor —
                          // teşhir amaçlı ama seçilemez.
                          colorFilter: locked
                              ? ColorFilter.mode(Colors.black.withAlpha(110), BlendMode.darken)
                              : null,
                        ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: AppTheme.gold.withAlpha(90), blurRadius: 10)]
                      : null,
                ),
                // "Classic" has no photo — show the app's own tasbih glyph
                // instead, tinted to match the theme.
                child: asset == null
                    ? Padding(
                        padding: const EdgeInsets.all(15),
                        child: Image.asset(
                          'assets/icons/tasbih.png',
                          color: isDark ? AppTheme.gold : AppTheme.navy,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      )
                    : null,
              ),
              if (locked)
                const Positioned(
                  right: -2,
                  bottom: -2,
                  child: _LockBadge(),
                )
              else if (isSelected)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: AppTheme.gold, shape: BoxShape.circle),
                    child: const Icon(Icons.check, size: 14, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

/// Henüz "Destekle" satın alımıyla açılmamış premium bir temanın sağ alt
/// köşesine konan küçük kilit rozeti.
class _LockBadge extends StatelessWidget {
  const _LockBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
      child: const Icon(Icons.lock, size: 12, color: Colors.white),
    );
  }
}
