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
import '../widgets/ltr_app_bar.dart';

/// Where the "Destekle" (Support) purchase actually happens: reached from
/// Settings, and from the "unlock with Support" prompts on the bead-skin
/// picker and the stats screen's PDF-export button. Shows the store's own
/// localized price, starts the purchase, and offers the required "restore
/// purchases" button. The purchase's actual result (success/failure) is
/// handled app-wide by the stream listener in app.dart, not here — this
/// screen only starts the request and lets the resulting unlocked state
/// (watched from [premiumUnlockedProvider]) redraw itself underneath.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  bool _busy = false;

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
    final productAsync = ref.watch(supportProductProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'supportScreenTitle')))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        children: [
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.gold.withAlpha(isDark ? 36 : 46),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.favorite_rounded,
                size: 40,
                color: isDark ? AppTheme.gold : AppTheme.navy,
              ),
            ),
          ),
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
          const SizedBox(height: 28),
          _BenefitRow(icon: Icons.auto_awesome_mosaic_rounded, text: S.t(lang, 'supportBenefitSkins')),
          const SizedBox(height: 10),
          _BenefitRow(icon: Icons.picture_as_pdf_rounded, text: S.t(lang, 'supportBenefitPdf')),
          const SizedBox(height: 32),
          if (unlocked)
            _UnlockedBanner(text: S.t(lang, 'supportAlreadyUnlocked'))
          else
            productAsync.when(
              data: (info) => _ProductSection(
                info: info,
                busy: _busy,
                lang: lang,
                onBuy: _buy,
                onRetry: () => ref.invalidate(supportProductProvider),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => _ErrorSection(
                text: S.t(lang, 'supportUnavailable'),
                lang: lang,
                onRetry: () => ref.invalidate(supportProductProvider),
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

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _BenefitRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.gold),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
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

class _ProductSection extends StatelessWidget {
  final SupportProductInfo info;
  final bool busy;
  final AppLanguage lang;
  final Future<void> Function(ProductDetails) onBuy;
  final VoidCallback onRetry;

  const _ProductSection({
    required this.info,
    required this.busy,
    required this.lang,
    required this.onBuy,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    switch (info.status) {
      case SupportProductStatus.available:
        final product = info.product!;
        return FilledButton(
          onPressed: busy ? null : () => onBuy(product),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.navy,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                )
              : Text(S.t(lang, 'supportBuyButton', {'price': product.price})),
        );
      case SupportProductStatus.notFound:
        return _ErrorSection(text: S.t(lang, 'supportProductNotFound'), lang: lang, onRetry: onRetry);
      case SupportProductStatus.storeUnavailable:
        return _ErrorSection(text: S.t(lang, 'supportUnavailable'), lang: lang, onRetry: onRetry);
      case SupportProductStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator()),
        );
    }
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
