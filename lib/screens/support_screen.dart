import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../services/purchase_service.dart';
import '../state/bead_skin_provider.dart';
import '../state/locale_provider.dart';
import '../state/purchase_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/ltr_app_bar.dart';

/// Where "Premium'a Geç" (Upgrade to Premium) actually happens: reached
/// from Settings, and from the "unlock with Support" prompts throughout
/// the app. Shows three one-time, non-subscription "Destekle" price tiers
/// — not three feature tiers, all three unlock the exact same premium set
/// — so someone who'd be put off by a single, higher price still has an
/// accessible way in, while someone who wants to give more still can. The
/// middle tier is picked by default and marked "Recommended". Each tile
/// shows the store's own localized price once it's configured there, or a
/// cosmetic target price until then (see `purchase_service.dart`). The
/// purchase's actual result (success/failure) is handled app-wide by the
/// stream listener in app.dart, not here — this screen only starts the
/// request and lets the resulting unlocked state (watched from
/// [premiumUnlockedProvider]) redraw itself underneath.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  bool _busy = false;
  SupportTier _selectedTier = SupportTier.regular;

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _buy(ProductDetails product) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(purchaseServiceProvider).buy(product);
    } catch (_) {
      _showSnack(S.t(ref.read(languageProvider), 'genericErrorTryAgain'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final lang = ref.read(languageProvider);
    try {
      await ref.read(purchaseServiceProvider).restore();
      _showSnack(S.t(lang, 'supportRestoreInProgress'));
    } catch (_) {
      _showSnack(S.t(lang, 'genericErrorTryAgain'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final unlocked = ref.watch(premiumUnlockedProvider);
    final catalogAsync = ref.watch(supportCatalogProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'supportScreenTitle')))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        children: [
          const Center(child: AppLogo(size: 84)),
          const SizedBox(height: 18),
          Text(
            S.t(lang, 'supportHeadline'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            S.t(lang, 'supportDescription'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 24),
          _FeatureComparisonTable(lang: lang),
          const SizedBox(height: 32),
          if (unlocked)
            _UnlockedBanner(text: S.t(lang, 'supportAlreadyUnlocked'))
          else
            catalogAsync.when(
              data: (catalog) => _SupportOffer(
                catalog: catalog,
                busy: _busy,
                lang: lang,
                selectedTier: _selectedTier,
                onSelectTier: (tier) => setState(() => _selectedTier = tier),
                onBuy: _buy,
                onRetry: () => ref.invalidate(supportCatalogProvider),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => _ErrorSection(
                text: S.t(lang, 'supportUnavailable'),
                lang: lang,
                onRetry: () => ref.invalidate(supportCatalogProvider),
              ),
            ),
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: _busy ? null : _restore,
              child: Text(S.t(lang, 'supportRestoreButton')),
            ),
          ),
        ],
      ),
    );
  }
}

/// One line of [_FeatureComparisonTable]: an icon + label + one-line
/// description on the left, and either a plain value string or a
/// positive/negative status for the Free and Premium columns.
class _CompareFeature {
  final IconData icon;
  final String label;
  final String description;
  // Either a short value string (e.g. "5 basic") or a bool status
  // (check/cross) — a row uses one pair or the other, never both.
  final String? freeValue;
  final String? premiumValue;
  final bool? freeStatus;
  final bool? premiumStatus;

  const _CompareFeature.value({
    required this.icon,
    required this.label,
    required this.description,
    required String free,
    required String premium,
  })  : freeValue = free,
        premiumValue = premium,
        freeStatus = null,
        premiumStatus = null;

  const _CompareFeature.status({
    required this.icon,
    required this.label,
    required this.description,
    required bool free,
    required bool premium,
  })  : freeValue = null,
        premiumValue = null,
        freeStatus = free,
        premiumStatus = premium;
}

/// A "Free vs. Premium" comparison card: a gold-highlighted Premium column
/// running the full height of the table (the standard pricing-page way of
/// drawing the eye to the better option), each row carrying an icon and a
/// one-line description under its name rather than a bare label. Limited,
/// deliberately, to the things that actually differ between the two tiers
/// in this app (bead skins, the PDF stats export, the yearly heatmap,
/// cloud backup) — nothing here is a feature the app doesn't really have.
class _FeatureComparisonTable extends StatelessWidget {
  final AppLanguage lang;
  const _FeatureComparisonTable({required this.lang});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? Colors.white : AppTheme.charcoalNavy;
    final descColor = Theme.of(context).colorScheme.onSurfaceVariant;
    final premiumTint = AppTheme.gold.withAlpha(isDark ? 32 : 24);

    final features = [
      _CompareFeature.value(
        icon: Icons.palette_outlined,
        label: S.t(lang, 'supportCompareBeadSkinsRow'),
        description: S.t(lang, 'supportCompareBeadSkinsDesc'),
        free: S.t(lang, 'supportCompareBeadSkinsFree'),
        premium: S.t(lang, 'supportCompareBeadSkinsPremium'),
      ),
      _CompareFeature.status(
        icon: Icons.picture_as_pdf_outlined,
        label: S.t(lang, 'supportComparePdfRow'),
        description: S.t(lang, 'supportComparePdfDesc'),
        free: false,
        premium: true,
      ),
      _CompareFeature.status(
        icon: Icons.calendar_view_month_rounded,
        label: S.t(lang, 'supportCompareHeatmapRow'),
        description: S.t(lang, 'supportCompareHeatmapDesc'),
        free: false,
        premium: true,
      ),
      _CompareFeature.status(
        icon: Icons.cloud_sync_outlined,
        label: S.t(lang, 'supportCompareBackupRow'),
        description: S.t(lang, 'supportCompareBackupDesc'),
        free: false,
        premium: true,
      ),
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.workspace_premium_rounded, size: 18, color: AppTheme.gold),
                const SizedBox(width: 6),
                Text(
                  S.t(lang, 'supportCompareTitle'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Column headers — the Premium one sits on the same gold tint
            // that continues down behind every row below it, with just its
            // top corners rounded so it reads as one continuous highlighted
            // column rather than a separate chip per row.
            // Wrapped in IntrinsicHeight for the same reason as the one in
            // _featureRow below: CrossAxisAlignment.stretch on a Row needs
            // a finite height to stretch its children to, which a bare Row
            // inside a Column doesn't have on its own.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Expanded(flex: 5, child: SizedBox()),
                  Expanded(
                    flex: 3,
                    child: Text(
                      S.t(lang, 'supportCompareFreeHeader'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        letterSpacing: 0.2,
                        color: descColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: premiumTint,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      ),
                      child: Text(
                        S.t(lang, 'supportComparePremiumHeader'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          letterSpacing: 0.2,
                          color: AppTheme.gold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < features.length; i++)
              _featureRow(
                context,
                features[i],
                labelColor: labelColor,
                descColor: descColor,
                premiumTint: premiumTint,
                isLast: i == features.length - 1,
              ),
          ],
        ),
      ),
    );
  }

  Widget _featureRow(
    BuildContext context,
    _CompareFeature feature, {
    required Color labelColor,
    required Color descColor,
    required Color premiumTint,
    required bool isLast,
  }) {
    // IntrinsicHeight first measures how tall this row's content actually
    // wants to be, then hands that finite height down — without it,
    // CrossAxisAlignment.stretch tries to stretch every child (including
    // the Text/Icon ones) to the Row's own cross-axis size, which inside a
    // plain Column is unbounded ("BoxConstraints forces an infinite
    // height") and crashes. This is what lets the premium column's tint
    // actually reach the row's full height instead of just wrapping its
    // own content.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  margin: const EdgeInsets.only(top: 1),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (labelColor == Colors.white ? Colors.white : AppTheme.navy)
                        .withAlpha(labelColor == Colors.white ? 24 : 16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(feature.icon, size: 15, color: labelColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: labelColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        feature.description,
                        style: TextStyle(fontSize: 11, color: descColor, height: 1.25),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Center(child: _cellValue(context, feature.freeValue, feature.freeStatus, false)),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: premiumTint,
              borderRadius: isLast
                  ? const BorderRadius.vertical(bottom: Radius.circular(12))
                  : BorderRadius.zero,
            ),
            child: Center(
              child: _cellValue(context, feature.premiumValue, feature.premiumStatus, true),
            ),
          ),
          ),
        ],
      ),
    );
  }

  /// Either the plain value text, or a small filled circular check/cross
  /// badge — reads less like a raw Material icon and more like a deliberate
  /// pricing-table glyph.
  Widget _cellValue(BuildContext context, String? value, bool? status, bool isPremiumColumn) {
    if (value != null) {
      return Text(
        value,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: isPremiumColumn ? FontWeight.w700 : FontWeight.w500,
          color: isPremiumColumn ? AppTheme.gold : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }
    final positive = status ?? false;
    final color = positive ? AppTheme.gold : Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(color: color.withAlpha(positive ? 46 : 28), shape: BoxShape.circle),
      child: Icon(
        positive ? Icons.check_rounded : Icons.close_rounded,
        size: 14,
        color: color,
      ),
    );
  }
}

class _UnlockedBanner extends StatelessWidget {
  final String text;
  const _UnlockedBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.gold.withAlpha(40),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppTheme.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/// The three tier tiles plus, directly under them, the action area — a
/// real "Continue" button for the currently-selected tier with the store's
/// price once that tier's product is configured, or the
/// not-found/unavailable/retry treatment otherwise.
///
/// Until a tier's product actually exists in both store consoles, there is
/// no real store price to show on its tile — a target price is shown
/// there instead so the pricing design reads as finished rather than
/// blank. It's cosmetic only: the "Continue" button below still reflects
/// the real purchasability of the selected tier, and once a tier's store
/// listing is live its tile switches to the store's own localized price
/// automatically.
class _SupportOffer extends StatelessWidget {
  final SupportCatalog catalog;
  final bool busy;
  final AppLanguage lang;
  final SupportTier selectedTier;
  final ValueChanged<SupportTier> onSelectTier;
  final Future<void> Function(ProductDetails) onBuy;
  final VoidCallback onRetry;

  const _SupportOffer({
    required this.catalog,
    required this.busy,
    required this.lang,
    required this.selectedTier,
    required this.onSelectTier,
    required this.onBuy,
    required this.onRetry,
  });

  static const Map<SupportTier, String> _targetPrices = {
    SupportTier.small: '£4.99',
    SupportTier.regular: '£9.99',
    SupportTier.large: '£19.99',
  };

  static const Map<SupportTier, String> _titleKeys = {
    SupportTier.small: 'supportTierSmallTitle',
    SupportTier.regular: 'supportTierRegularTitle',
    SupportTier.large: 'supportTierLargeTitle',
  };

  @override
  Widget build(BuildContext context) {
    final selectedProduct = catalog.forTier(selectedTier);
    final selectedPrice = selectedProduct?.price ?? _targetPrices[selectedTier]!;

    return Column(
      children: [
        for (final tier in SupportTier.values) ...[
          if (tier != SupportTier.values.first) const SizedBox(height: 10),
          _TierTile(
            title: S.t(lang, _titleKeys[tier]!),
            price: catalog.forTier(tier)?.price ?? _targetPrices[tier]!,
            selected: tier == selectedTier,
            recommended: tier == SupportTier.regular,
            lang: lang,
            onTap: () => onSelectTier(tier),
          ),
        ],
        const SizedBox(height: 22),
        switch (catalog.status) {
          SupportProductStatus.available => FilledButton(
              onPressed: busy || selectedProduct == null ? null : () => onBuy(selectedProduct),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                minimumSize: const Size.fromHeight(50),
              ),
              child: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  : Text(S.t(lang, 'supportBuyButton', {'price': selectedPrice})),
            ),
          SupportProductStatus.notFound =>
            _ErrorSection(text: S.t(lang, 'supportProductNotFound'), lang: lang, onRetry: onRetry),
          SupportProductStatus.storeUnavailable =>
            _ErrorSection(text: S.t(lang, 'supportUnavailable'), lang: lang, onRetry: onRetry),
          SupportProductStatus.loading => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
        },
      ],
    );
  }
}

/// One selectable price tier row: a radio-style leading indicator, the
/// tier's name (plus a small "Recommended" badge on the middle tier) and
/// the shared "one-time payment" subtitle on the left, its price on the
/// right. The selected tile gets the same solid ochre "hero" treatment
/// the single lifetime offer card used to have; the other two stay as
/// plain outlined rows so the selected one keeps drawing the eye.
class _TierTile extends StatelessWidget {
  final String title;
  final String price;
  final bool selected;
  final bool recommended;
  final AppLanguage lang;
  final VoidCallback onTap;

  const _TierTile({
    required this.title,
    required this.price,
    required this.selected,
    required this.recommended,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.gold : AppTheme.navy;
    final subtitleColor =
        selected ? Colors.white.withAlpha(225) : Theme.of(context).colorScheme.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.ochre : null,
          borderRadius: BorderRadius.circular(16),
          border: selected
              ? null
              : Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppTheme.ochre.withAlpha(90),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: selected ? Colors.white : null,
                          ),
                        ),
                      ),
                      if (recommended) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: selected ? Colors.white.withAlpha(60) : AppTheme.gold.withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            S.t(lang, 'supportRecommendedBadge'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: selected ? Colors.white : AppTheme.ochre,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    S.t(lang, 'premiumLifetimePlanSubtitle'),
                    style: TextStyle(fontSize: 12, color: subtitleColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: selected ? Colors.white : accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorSection extends StatelessWidget {
  final String text;
  final AppLanguage lang;
  final VoidCallback onRetry;
  const _ErrorSection({required this.text, required this.lang, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(S.t(lang, 'supportRetryButton')),
        ),
      ],
    );
  }
}
