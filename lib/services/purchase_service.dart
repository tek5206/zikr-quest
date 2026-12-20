import 'package:in_app_purchase/in_app_purchase.dart';

/// Premium is offered as 3 plans — monthly and annual auto-renewing
/// subscriptions, plus a lifetime one-time purchase — all unlocking the
/// exact same thing (every premium bead skin and the PDF stats export, see
/// [premiumUnlockedProvider] in bead_skin_provider.dart). [kSupportProductId]
/// is kept as the lifetime plan's id (unchanged from the app's original
/// single-product "Destekle" purchase) so nothing changes for whichever
/// store listing already exists under that id.
///
/// These exact identifiers must be created in both App Store Connect and
/// Google Play Console — the monthly/annual ones as auto-renewing
/// subscriptions, the lifetime one as a non-consumable (iOS) / managed
/// (Android) in-app product — before [PurchaseService.queryPlans] will
/// report them as [SupportProductStatus.available]. Until then it reports
/// [SupportProductStatus.notFound] for whichever plan isn't set up yet,
/// which the UI shows plainly rather than letting the user tap into a
/// purchase that can't succeed.
const String kPremiumMonthlyProductId = 'com.enes.zikrquest.premium_monthly';
const String kPremiumAnnualProductId = 'com.enes.zikrquest.premium_annual';
const String kSupportProductId = 'com.enes.zikrquest.support';

/// All 3 plan ids — anything purchased under any one of these unlocks the
/// same premium features (see app.dart's purchase-stream listener).
const Set<String> kPremiumProductIds = {
  kPremiumMonthlyProductId,
  kPremiumAnnualProductId,
  kSupportProductId,
};

enum PremiumPlan { monthly, annual, lifetime }

extension PremiumPlanProductId on PremiumPlan {
  String get productId => switch (this) {
        PremiumPlan.monthly => kPremiumMonthlyProductId,
        PremiumPlan.annual => kPremiumAnnualProductId,
        PremiumPlan.lifetime => kSupportProductId,
      };
}

enum SupportProductStatus {
  /// Still asking the store for its listing.
  loading,

  /// Found, with a localized price ready to show.
  available,

  /// The store answered, but has no product with this id — the expected
  /// state until it's created in both store consoles.
  notFound,

  /// The device/platform can't reach a store at all right now (e.g. no
  /// App Store/Play sign-in, or IAP disabled by the OS).
  storeUnavailable,
}

class SupportProductInfo {
  final SupportProductStatus status;
  final ProductDetails? product;
  const SupportProductInfo(this.status, [this.product]);
}

/// Thin wrapper around the `in_app_purchase` plugin, scoped to the app's 3
/// premium plans. Keeping all store calls behind one small class (rather
/// than spreading `InAppPurchase.instance` calls across screens) is what
/// makes it possible to swap in server-side receipt verification later
/// without touching any UI code.
class PurchaseService {
  final InAppPurchase _iap = InAppPurchase.instance;

  /// Fires for every purchase/restore the store reports, for the lifetime
  /// of the app — listened to once, in app.dart, so a purchase started
  /// from any screen (or restored from a previous install) is caught no
  /// matter which screen is on top when the store responds.
  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  /// Looks up all 3 plans' store listings in one round trip.
  Future<Map<PremiumPlan, SupportProductInfo>> queryPlans() async {
    if (!await _iap.isAvailable()) {
      return {
        for (final plan in PremiumPlan.values)
          plan: const SupportProductInfo(SupportProductStatus.storeUnavailable),
      };
    }
    final response = await _iap.queryProductDetails(kPremiumProductIds);
    final byId = {for (final p in response.productDetails) p.id: p};
    return {
      for (final plan in PremiumPlan.values)
        plan: byId.containsKey(plan.productId)
            ? SupportProductInfo(SupportProductStatus.available, byId[plan.productId])
            : const SupportProductInfo(SupportProductStatus.notFound),
    };
  }

  /// Subscriptions and non-consumables both go through this same call in
  /// the `in_app_purchase` plugin — auto-renewal itself is configured on
  /// the product in the store console, not chosen here.
  Future<void> buy(ProductDetails product) {
    return _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  /// Re-asks the store for purchases already made on this Apple/Google
  /// account — called once on every app launch (app.dart) so a reinstall
  /// or a new device picks the purchase back up automatically, and also
  /// exposed as a manual "Restore purchases" button (required by App
  /// Store review guidelines for non-consumables, and useful for
  /// subscriptions too).
  Future<void> restore() => _iap.restorePurchases();

  Future<void> completePurchase(PurchaseDetails details) {
    if (details.pendingCompletePurchase) {
      return _iap.completePurchase(details);
    }
    return Future<void>.value();
  }
}
