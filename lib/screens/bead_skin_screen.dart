import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/bead_skin.dart';
import '../state/bead_skin_provider.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';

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

    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'beadSkinTitle'))),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: BeadSkin.values.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 18,
          crossAxisSpacing: 10,
          childAspectRatio: 0.8,
        ),
        itemBuilder: (context, i) {
          final skin = BeadSkin.values[i];
          return _SkinTile(
            skin: skin,
            isSelected: skin == selected,
            label: S.t(lang, skin.labelKey),
            onTap: () => ref.read(beadSkinProvider.notifier).setSkin(skin),
          );
        },
      ),
    );
  }
}

class _SkinTile extends StatelessWidget {
  final BeadSkin skin;
  final bool isSelected;
  final String label;
  final VoidCallback onTap;

  const _SkinTile({
    required this.skin,
    required this.isSelected,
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
                      : DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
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
              if (isSelected)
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
