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
/// from Settings, and from the "unlock with Support" prompts on the
/// bead-skin picker and the stats screen's PDF-export button. Shows 3
/// selectable plans (monthly/annual subscriptions, lifetime one-time) with
/// the store's own localized price for whichever ones are configured, lets
/// the user pick one, and starts the purchase for that plan. The purchase's
/// actual result (success/failure) is handled app-wide by the stream
/// listener in app.dart, not here — this screen only starts the request and
/// lets the resulting unlocked state (watched from [premiumUnlockedProvider])
/// redraw itself underneath.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  bool _busy = false;
  // Annual pre-selected: it's the plan carrying the "50% Discount" badge,
  // same as the reference layout this screen follows.
  PremiumPlan _selected = PremiumPlan.annual;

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
    final plansAsync = ref.watch(premiumPlansProvider);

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
            plansAsync.when(
              data: (plans) => _PlanPicker(
                plans: plans,
                selected: _selected,
                busy: _busy,
                lang: lang,
                onSelect: (plan) => setState(() => _selected = plan),
                onBuy: _buy,
                onRetry: () => ref.invalidate(premiumPlansProvider),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => _ErrorSection(
                text: S.t(lang, 'supportUnavailable'),
                lang: lang,
                onRetry: () => ref.invalidate(premiumPlansProvider),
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

/// The 3 plan cards plus, directly under them, a single action area that
/// tracks whichever plan is currently selected — a real "Continue" button
/// with the store's price when that plan's product is configured, or the
/// same not-found/unavailable/retry treatment the single-product screen
/// used to show, scoped to just the selected plan.
///
/// Until each plan's product actually exists in both store consoles, there
/// is no real store price to show on its card — these target prices are
/// shown there instead so the pricing design reads as finished rather than
/// blank. They're cosmetic only: the "Continue" button below the cards
/// still reflects the real purchasability of whichever plan is selected,
/// and once a plan's store listing is live its card switches to the
/// store's own localized price automatically.
const String _kMonthlyTargetPrice = '£2.99';
const String _kAnnualTargetPrice = '£12.99';
const String _kLifetimeTargetPrice = '£19.99';

class _PlanPicker extends StatelessWidget {
  final Map<PremiumPlan, SupportProductInfo> plans;
  final PremiumPlan selected;
  final bool busy;
  final AppLanguage lang;
  final ValueChanged<PremiumPlan> onSelect;
  final Future<void> Function(ProductDetails) onBuy;
  final VoidCallback onRetry;

  const _PlanPicker({
    required this.plans,
    required this.selected,
    required this.busy,
    required this.lang,
    required this.onSelect,
    required this.onBuy,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final selectedInfo = plans[selected] ?? const SupportProductInfo(SupportProductStatus.notFound);
    return Column(
      children: [
        _PlanCard(
          color: AppTheme.sage,
          title: S.t(lang, 'premiumMonthlyPlanTitle'),
          subtitle: S.t(lang, 'premiumMonthlyPlanSubtitle'),
          price: plans[PremiumPlan.monthly]?.product?.price ?? _kMonthlyTargetPrice,
          selected: selected == PremiumPlan.monthly,
          onTap: () => onSelect(PremiumPlan.monthly),
        ),
        const SizedBox(height: 14),
        _PlanCard(
          color: AppTheme.navy,
          title: S.t(lang, 'premiumAnnualPlanTitle'),
          subtitle: S.t(lang, 'premiumAnnualPlanSubtitle'),
          price: plans[PremiumPlan.annual]?.product?.price ?? _kAnnualTargetPrice,
          selected: selected == PremiumPlan.annual,
          badgeText: S.t(lang, 'premiumDiscountBadge'),
          onTap: () => onSelect(PremiumPlan.annual),
        ),
        const SizedBox(height: 14),
        _PlanCard(
          color: AppTheme.ochre,
          title: S.t(lang, 'premiumLifetimePlanTitle'),
          subtitle: S.t(lang, 'premiumLifetimePlanSubtitle'),
          price: plans[PremiumPlan.lifetime]?.product?.price ?? _kLifetimeTargetPrice,
          selected: selected == PremiumPlan.lifetime,
          badgeText: S.t(lang, 'premiumBestsellerBadge'),
          onTap: () => onSelect(PremiumPlan.lifetime),
        ),
        const SizedBox(height: 22),
        switch (selectedInfo.status) {
          SupportProductStatus.available => FilledButton(
              onPressed: busy ? null : () => onBuy(selectedInfo.product!),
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
                  : Text(S.t(lang, 'supportBuyButton', {'price': selectedInfo.product!.price})),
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

/// One selectable plan: a solid-color rounded tile with name, subtitle and
/// price, a check-circle + white ring when selected, and an optional small
/// badge pill overlapping its top-right corner ("50% Discount",
/// "Bestseller").
class _PlanCard extends StatelessWidget {
  final Color color;
  final String title;
  final String subtitle;
  final String? price;
  final bool selected;
  final String? badgeText;
  final VoidCallback onTap;

  const _PlanCard({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.selected,
    required this.onTap,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? Colors.white : Colors.transparent,
                width: 2.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withAlpha(90),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                if (selected) ...[
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                    alignment: Alignment.center,
                    child: Icon(Icons.check, size: 15, color: color),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(color: Colors.white.withAlpha(225), fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _PricePill(price: price),
              ],
            ),
          ),
          if (badgeText != null)
            Positioned(
              top: -12,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText!,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PricePill extends StatelessWidget {
  final String? price;
  const _PricePill({required this.price});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(60),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        // While a plan's store listing isn't configured yet (or the store
        // can't be reached), there's no real price to show — an em dash
        // reads as "pending" without implying a broken price.
        price ?? '—',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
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
