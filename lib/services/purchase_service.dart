import 'package:in_app_purchase/in_app_purchase.dart';

/// Premium can be unlocked three ways: an auto-renewing Monthly or Annual
/// subscription, or a one-time Lifetime purchase — all three unlock the
/// exact same premium set (every premium bead skin, the PDF stats export,
/// the yearly heatmaps, the locked stats sections, cloud backup — see
/// [premiumUnlockedProvider] in bead_skin_provider.dart). Monthly/Annual
/// give someone a low-commitment way in; Lifetime suits someone who
/// already knows they'll keep using the app.
///
/// Each identifier must be created in both App Store Connect and Google
/// Play Console — Monthly/Annual as auto-renewing subscriptions, Lifetime
/// as a non-consumable (iOS) / managed (Android) product — before
/// [PurchaseService.queryPremiumProducts] will report it as found. Until
/// then its tile still shows (with a cosmetic target price — see
/// `support_screen.dart`), but can't actually be bought.
enum PremiumPlan { monthly, annual, lifetime }

extension PremiumPlanProductId on PremiumPlan {
  String get productId => switch (this) {
        PremiumPlan.monthly => kPremiumMonthlyProductId,
        PremiumPlan.annual => kPremiumAnnualProductId,
        PremiumPlan.lifetime => kPremiumLifetimeProductId,
      };

  /// How long one purchase/renewal of this plan covers, client-side — this
  /// app has no server-side receipt verification (documented trade-off,
  /// see [PurchaseService]), so a subscription's "is it still active"
  /// check is this approximate expiry window rather than a renewal date
  /// read from the store. The extra day past the nominal 30/365 absorbs a
  /// renewal the store processes slightly late. Null for Lifetime, which
  /// never expires.
  Duration? get coverage => switch (this) {
        PremiumPlan.monthly => const Duration(days: 31),
        PremiumPlan.annual => const Duration(days: 366),
        PremiumPlan.lifetime => null,
      };
}

const String kPremiumMonthlyProductId = 'com.enes.zikrquest.premium_monthly';
const String kPremiumAnnualProductId = 'com.enes.zikrquest.premium_annual';
// Kept as the original single-product id from before Monthly/Annual
// existed, so a store listing already created under this id (if any)
// keeps working as the Lifetime plan rather than orphaning it.
const String kPremiumLifetimeProductId = 'com.enes.zikrquest.support';

const List<String> kPremiumProductIds = [
  kPremiumMonthlyProductId,
  kPremiumAnnualProductId,
  kPremiumLifetimeProductId,
];

enum PremiumProductStatus {
  /// Still asking the store for its listings.
  loading,

  /// The store answered and at least one of the three plans was found —
  /// each plan's own [PremiumCatalog.forPlan] entry (or lack of one)
  /// decides whether that specific tile is actually buyable.
  available,

  /// The store answered, but none of the three ids exist yet — the
  /// expected state until they're created in both store consoles.
  notFound,

  /// The device/platform can't reach a store at all right now (e.g. no
  /// App Store/Play sign-in, or IAP disabled by the OS).
  storeUnavailable,
}

/// All three plans' store listings at once. [productsById] only holds
/// entries the store actually returned — a plan whose id isn't in it yet
/// (most likely all three, until the products are created in the store
/// consoles) just shows its cosmetic target price instead of a real one.
class PremiumCatalog {
  final PremiumProductStatus status;
  final Map<String, ProductDetails> productsById;
  const PremiumCatalog(this.status, this.productsById);

  ProductDetails? forPlan(PremiumPlan plan) => productsById[plan.productId];
}

/// Thin wrapper around the `in_app_purchase` plugin, scoped to the app's
/// three premium-plan products. Keeping all store calls behind one small
/// class (rather than spreading `InAppPurchase.instance` calls across
/// screens) is what makes it possible to swap in server-side receipt
/// verification later without touching any UI code.
class PurchaseService {
  final InAppPurchase _iap = InAppPurchase.instance;

  /// Fires for every purchase/restore/renewal the store reports, for the
  /// lifetime of the app — listened to once, in app.dart, so a purchase
  /// started from any screen (or restored from a previous install, or a
  /// subscription quietly auto-renewing) is caught no matter which screen
  /// is on top when the store responds.
  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  /// Looks up all three premium plans' store listings in one query.
  Future<PremiumCatalog> queryPremiumProducts() async {
    if (!await _iap.isAvailable()) {
      return const PremiumCatalog(PremiumProductStatus.storeUnavailable, {});
    }
    final response = await _iap.queryProductDetails(kPremiumProductIds.toSet());
    if (response.productDetails.isEmpty) {
      return const PremiumCatalog(PremiumProductStatus.notFound, {});
    }
    final byId = {for (final p in response.productDetails) p.id: p};
    return PremiumCatalog(PremiumProductStatus.available, byId);
  }

  /// Monthly/Annual (auto-renewing subscriptions) and Lifetime
  /// (non-consumable) are all started through this same plugin call — the
  /// store itself decides renewal behaviour from how the product id was
  /// configured in its console, not from anything passed here.
  Future<void> buy(ProductDetails product) {
    return _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  /// Re-asks the store for purchases already made on this Apple/Google
  /// account — called once on every app launch (app.dart) so a reinstall,
  /// a new device, or a subscription that renewed while the app was
  /// closed picks the purchase back up automatically, and also exposed as
  /// a manual "Restore purchases" button (required by App Store review
  /// guidelines for non-consumables).
  Future<void> restore() => _iap.restorePurchases();

  Future<void> completePurchase(PurchaseDetails details) {
    if (details.pendingCompletePurchase) {
      return _iap.completePurchase(details);
    }
    return Future<void>.value();
  }
}
