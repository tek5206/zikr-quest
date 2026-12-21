import 'package:in_app_purchase/in_app_purchase.dart';

/// Premium is a single lifetime, one-time "Destekle" (Support) purchase —
/// never a subscription, matching what the app's own marketing/website
/// says. It unlocks every premium bead skin, the PDF stats export, the
/// yearly heatmap and cloud backup (see [premiumUnlockedProvider] in
/// bead_skin_provider.dart).
///
/// This exact identifier must be created in both App Store Connect and
/// Google Play Console as a non-consumable (iOS) / managed (Android)
/// in-app product before [PurchaseService.querySupportProduct] will report
/// it as [SupportProductStatus.available]. Until then it reports
/// [SupportProductStatus.notFound], which the UI shows plainly rather than
/// letting the user tap into a purchase that can't succeed.
const String kSupportProductId = 'com.enes.zikrquest.support';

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

/// Thin wrapper around the `in_app_purchase` plugin, scoped to the app's
/// single premium product. Keeping all store calls behind one small class
/// (rather than spreading `InAppPurchase.instance` calls across screens) is
/// what makes it possible to swap in server-side receipt verification later
/// without touching any UI code.
class PurchaseService {
  final InAppPurchase _iap = InAppPurchase.instance;

  /// Fires for every purchase/restore the store reports, for the lifetime
  /// of the app — listened to once, in app.dart, so a purchase started
  /// from any screen (or restored from a previous install) is caught no
  /// matter which screen is on top when the store responds.
  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  /// Looks up the Support product's store listing.
  Future<SupportProductInfo> querySupportProduct() async {
    if (!await _iap.isAvailable()) {
      return const SupportProductInfo(SupportProductStatus.storeUnavailable);
    }
    final response = await _iap.queryProductDetails({kSupportProductId});
    if (response.productDetails.isEmpty) {
      return const SupportProductInfo(SupportProductStatus.notFound);
    }
    return SupportProductInfo(SupportProductStatus.available, response.productDetails.first);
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
