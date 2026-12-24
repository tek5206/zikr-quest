import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:intl/intl.dart';

import '../constants/legal_links.dart';
import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../services/purchase_service.dart';
import '../state/bead_skin_provider.dart';
import '../state/locale_provider.dart';
import '../state/purchase_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/legal_links_card.dart' show openLegalLink;
import '../widgets/ltr_app_bar.dart';

/// Where "Premium'a Geç" (Upgrade to Premium) actually happens: reached
/// from Settings, and from the "unlock with Support" prompts throughout
/// the app. Shows three premium plans — Monthly and Annual (auto-renewing
/// subscriptions) and Lifetime (a one-time purchase) — all unlocking the
/// exact same premium set, so someone can pick whatever commitment level
/// actually suits them. Lifetime is picked by default and marked
/// "Bestseller"; Annual carries a "Save {percent}%" badge against paying
/// monthly all year. Each tile shows the store's own localized price once
/// it's configured there, or a cosmetic target price until then (see
/// `purchase_service.dart`). The purchase's actual result (success/
/// failure) is handled app-wide by the stream listener in app.dart, not
/// here — this screen only starts the request and lets the resulting
/// unlocked state (watched from [premiumStateProvider]) redraw itself
/// underneath.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  bool _busy = false;
  PremiumPlan _selectedPlan = PremiumPlan.lifetime;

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
    final premiumState = ref.watch(premiumStateProvider);
    final catalogAsync = ref.watch(premiumCatalogProvider);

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
          if (premiumState.isActive)
            _UnlockedBanner(lang: lang, plan: premiumState.plan!, expiry: premiumState.expiry)
          else
            catalogAsync.when(
              data: (catalog) => _PremiumOffer(
                catalog: catalog,
                busy: _busy,
                lang: lang,
                selectedPlan: _selectedPlan,
                onSelectPlan: (plan) => setState(() => _selectedPlan = plan),
                onBuy: _buy,
                onRetry: () => ref.invalidate(premiumCatalogProvider),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => _ErrorSection(
                text: S.t(lang, 'supportUnavailable'),
                lang: lang,
                onRetry: () => ref.invalidate(premiumCatalogProvider),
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

/// Shown once any plan is active, in place of the plan picker: which plan
/// ("Current plan: ...") and, for a subscription, the client-side estimated
/// renewal date (see [PremiumUnlockNotifier] — there's no server-side
/// receipt verification in this app, so this date is an approximation, not
/// one read from the store).
class _UnlockedBanner extends StatelessWidget {
  final AppLanguage lang;
  final PremiumPlan plan;
  final DateTime? expiry;
  const _UnlockedBanner({required this.lang, required this.plan, this.expiry});

  String _planTitle() => switch (plan) {
        PremiumPlan.monthly => S.t(lang, 'premiumMonthlyPlanTitle'),
        PremiumPlan.annual => S.t(lang, 'premiumAnnualPlanTitle'),
        PremiumPlan.lifetime => S.t(lang, 'premiumLifetimePlanTitle'),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.gold.withAlpha(40),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, color: AppTheme.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.t(lang, 'supportAlreadyUnlocked'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  S.t(lang, 'premiumActivePlanSummary', {'plan': _planTitle()}),
                  style: const TextStyle(fontSize: 12.5),
                ),
                if (expiry != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      S.t(lang, 'premiumRenewsOnLabel', {'date': DateFormat.yMMMd().format(expiry!)}),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The three plan tiles plus, directly under them, the action area — a
/// real "Continue" button for the currently-selected plan with the store's
/// price once that plan's product is configured, or the
/// not-found/unavailable/retry treatment otherwise. Monthly/Annual also
/// carry the required auto-renewal disclosure and Privacy/Terms links
/// right under the button.
///
/// Until a plan's product actually exists in both store consoles, there is
/// no real store price to show on its tile — a target price is shown
/// there instead so the pricing design reads as finished rather than
/// blank. It's cosmetic only: the "Continue" button below still reflects
/// the real purchasability of the selected plan, and once a plan's store
/// listing is live its tile switches to the store's own localized price
/// automatically.
class _PremiumOffer extends StatelessWidget {
  final PremiumCatalog catalog;
  final bool busy;
  final AppLanguage lang;
  final PremiumPlan selectedPlan;
  final ValueChanged<PremiumPlan> onSelectPlan;
  final Future<void> Function(ProductDetails) onBuy;
  final VoidCallback onRetry;

  const _PremiumOffer({
    required this.catalog,
    required this.busy,
    required this.lang,
    required this.selectedPlan,
    required this.onSelectPlan,
    required this.onBuy,
    required this.onRetry,
  });

  static const Map<PremiumPlan, String> _targetPrices = {
    PremiumPlan.monthly: '£3.99',
    PremiumPlan.annual: '£11.99',
    PremiumPlan.lifetime: '£19.99',
  };

  static const Map<PremiumPlan, String> _titleKeys = {
    PremiumPlan.monthly: 'premiumMonthlyPlanTitle',
    PremiumPlan.annual: 'premiumAnnualPlanTitle',
    PremiumPlan.lifetime: 'premiumLifetimePlanTitle',
  };

  static const Map<PremiumPlan, String> _subtitleKeys = {
    PremiumPlan.monthly: 'premiumMonthlyPlanSubtitle',
    PremiumPlan.annual: 'premiumAnnualPlanSubtitle',
    PremiumPlan.lifetime: 'premiumLifetimePlanSubtitle',
  };

  // Hand-kept in sync with the cosmetic target prices above (£3.99/mo,
  // i.e. £47.88/yr, vs £11.99/yr — a ~75% saving) rather than computed
  // from the store's own localized price strings — those arrive in
  // whatever currency/format the store returns and parsing them back into
  // a number just to recompute this badge isn't worth the risk of getting
  // it wrong for some locale. Revisit this number if the real prices
  // configured in the store consoles end up meaningfully different.
  static const int _annualSavingsPercent = 75;

  @override
  Widget build(BuildContext context) {
    final selectedProduct = catalog.forPlan(selectedPlan);
    final selectedPrice = selectedProduct?.price ?? _targetPrices[selectedPlan]!;

    return Column(
      children: [
        for (final plan in PremiumPlan.values) ...[
          if (plan != PremiumPlan.values.first) const SizedBox(height: 14),
          _PlanTile(
            title: S.t(lang, _titleKeys[plan]!),
            subtitle: S.t(lang, _subtitleKeys[plan]!),
            price: catalog.forPlan(plan)?.price ?? _targetPrices[plan]!,
            selected: plan == selectedPlan,
            badge: switch (plan) {
              PremiumPlan.annual => _PlanBadge.savings,
              PremiumPlan.lifetime => _PlanBadge.bestseller,
              PremiumPlan.monthly => _PlanBadge.none,
            },
            badgeText: switch (plan) {
              PremiumPlan.annual =>
                S.t(lang, 'premiumSavingsBadge', {'percent': '$_annualSavingsPercent'}),
              PremiumPlan.lifetime => S.t(lang, 'premiumBestsellerBadge'),
              PremiumPlan.monthly => null,
            },
            onTap: () => onSelectPlan(plan),
          ),
        ],
        const SizedBox(height: 22),
        switch (catalog.status) {
          PremiumProductStatus.available => FilledButton(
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
          PremiumProductStatus.notFound =>
            _ErrorSection(text: S.t(lang, 'supportProductNotFound'), lang: lang, onRetry: onRetry),
          PremiumProductStatus.storeUnavailable =>
            _ErrorSection(text: S.t(lang, 'supportUnavailable'), lang: lang, onRetry: onRetry),
          PremiumProductStatus.loading => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
        },
        if (selectedPlan != PremiumPlan.lifetime) ...[
          const SizedBox(height: 14),
          _SubscriptionDisclosure(lang: lang),
        ],
      ],
    );
  }
}

enum _PlanBadge { none, savings, bestseller }

/// One selectable plan row: a radio-style leading indicator, the plan's
/// name and its payment-cadence subtitle on the left, its price on the
/// right. The selected tile gets the same solid ochre "hero" treatment the
/// single lifetime offer card used to have; the other two stay as plain
/// outlined rows so the selected one keeps drawing the eye. A plan can
/// also carry a small ribbon badge ("Save X%"/"Bestseller") floating over
/// its top-right corner, independent of whether it's the selected one.
class _PlanTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final bool selected;
  final _PlanBadge badge;
  final String? badgeText;
  final VoidCallback onTap;

  const _PlanTile({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.selected,
    required this.badge,
    required this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.gold : AppTheme.navy;
    final subtitleColor =
        selected ? Colors.white.withAlpha(225) : Theme.of(context).colorScheme.onSurfaceVariant;

    final tile = InkWell(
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
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: selected ? Colors.white : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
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

    if (badge == _PlanBadge.none || badgeText == null) return tile;

    final badgeColor = badge == _PlanBadge.savings ? AppTheme.gold : AppTheme.ochre;
    final badgeTextColor = badge == _PlanBadge.savings ? AppTheme.charcoalNavy : Colors.white;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(padding: const EdgeInsets.only(top: 9), child: tile),
        Positioned(
          top: 0,
          right: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(40),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              badgeText!,
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: badgeTextColor),
            ),
          ),
        ),
      ],
    );
  }
}

/// The App Store / Play Store-required auto-renewal disclosure, shown only
/// under the buy button when a subscription (Monthly/Annual) is the
/// currently-selected plan — Lifetime has nothing to disclose, since it
/// never renews. Links to the same hosted Privacy Policy / Terms of Use
/// used elsewhere in the app (see legal_links_card.dart).
class _SubscriptionDisclosure extends StatelessWidget {
  final AppLanguage lang;
  const _SubscriptionDisclosure({required this.lang});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      children: [
        Text(
          S.t(lang, 'premiumSubscriptionDisclosure'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: color, height: 1.35),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: () => openLegalLink(context, LegalLinks.privacyPolicy, lang),
              child: Text(S.t(lang, 'privacyPolicyLink'), style: const TextStyle(fontSize: 11.5)),
            ),
            TextButton(
              onPressed: () => openLegalLink(context, LegalLinks.termsOfUse, lang),
              child: Text(S.t(lang, 'termsOfUseLink'), style: const TextStyle(fontSize: 11.5)),
            ),
          ],
        ),
      ],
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
