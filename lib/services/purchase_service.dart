import 'package:in_app_purchase/in_app_purchase.dart';

/// Premium is a one-time, non-subscription "Destekle" (Support) purchase —
/// three different one-time price points, not three different feature
/// tiers: any of the three unlocks the exact same premium set (every
/// premium bead skin, the PDF stats export, the yearly heatmaps, the
/// locked stats sections, cloud backup — see [premiumUnlockedProvider] in
/// bead_skin_provider.dart). A single price turns away anyone who finds it
/// too steep, so this instead lets someone support at whatever level
/// actually suits them, same as e.g. a "buy me a coffee/meal/feast" picker
/// — the middle tier is the one the screen nudges people toward as the
/// recommended default.
///
/// Each identifier must be created in both App Store Connect and Google
/// Play Console as a non-consumable (iOS) / managed (Android) in-app
/// product before [PurchaseService.querySupportProducts] will report it as
/// found. Until then its tile still shows (with a cosmetic target price —
/// see `support_screen.dart`), but can't actually be bought.
enum SupportTier { small, regular, large }

extension SupportTierProductId on SupportTier {
  String get productId => switch (this) {
        SupportTier.small => kSupportSmallProductId,
        SupportTier.regular => kSupportRegularProductId,
        SupportTier.large => kSupportLargeProductId,
      };
}

const String kSupportSmallProductId = 'com.enes.zikrquest.support_small';
// Kept as the original single-product id from before the 3-tier pricing
// redesign, so a store listing already created under this id (if any)
// keeps working as the "regular"/recommended tier rather than orphaning it.
const String kSupportRegularProductId = 'com.enes.zikrquest.support';
const String kSupportLargeProductId = 'com.enes.zikrquest.support_large';

const List<String> kSupportProductIds = [
  kSupportSmallProductId,
  kSupportRegularProductId,
  kSupportLargeProductId,
];

enum SupportProductStatus {
  /// Still asking the store for its listings.
  loading,

  /// The store answered and at least one of the three tiers was found —
  /// each tier's own [SupportCatalog.productsById] entry (or lack of one)
  /// decides whether that specific tile is actually buyable.
  available,

  /// The store answered, but none of the three ids exist yet — the
  /// expected state until they're created in both store consoles.
  notFound,

  /// The device/platform can't reach a store at all right now (e.g. no
  /// App Store/Play sign-in, or IAP disabled by the OS).
  storeUnavailable,
}

/// All three tiers' store listings at once. [productsById] only holds
/// entries the store actually returned — a tier whose id isn't in it yet
/// (most likely all three, until the products are created in the store
/// consoles) just shows its cosmetic target price instead of a real one.
class SupportCatalog {
  final SupportProductStatus status;
  final Map<String, ProductDetails> productsById;
  const SupportCatalog(this.status, this.productsById);

  ProductDetails? forTier(SupportTier tier) => productsById[tier.productId];
}

/// Thin wrapper around the `in_app_purchase` plugin, scoped to the app's
/// three support-tier products. Keeping all store calls behind one small
/// class (rather than spreading `InAppPurchase.instance` calls across
/// screens) is what makes it possible to swap in server-side receipt
/// verification later without touching any UI code.
class PurchaseService {
  final InAppPurchase _iap = InAppPurchase.instance;

  /// Fires for every purchase/restore the store reports, for the lifetime
  /// of the app — listened to once, in app.dart, so a purchase started
  /// from any screen (or restored from a previous install) is caught no
  /// matter which screen is on top when the store responds.
  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  /// Looks up all three support tiers' store listings in one query.
  Future<SupportCatalog> querySupportProducts() async {
    if (!await _iap.isAvailable()) {
      return const SupportCatalog(SupportProductStatus.storeUnavailable, {});
    }
    final response = await _iap.queryProductDetails(kSupportProductIds.toSet());
    if (response.productDetails.isEmpty) {
      return const SupportCatalog(SupportProductStatus.notFound, {});
    }
    final byId = {for (final p in response.productDetails) p.id: p};
    return SupportCatalog(SupportProductStatus.available, byId);
  }

  Future<void> buy(ProductDetails product) {
    return _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  /// Re-asks the store for purchases already made on this Apple/Google
  /// account — called once on every app launch (app.dart) so a reinstall
  /// or a new device picks the purchase back up automatically, and also
  /// exposed as a manual "Restore purchases" button (required by App
  /// Store review guidelines for non-consumables).
  Future<void> restore() => _iap.restorePurchases();

  Future<void> completePurchase(PurchaseDetails details) {
    if (details.pendingCompletePurchase) {
      return _iap.completePurchase(details);
    }
    return Future<void>.value();
  }
}
