import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/purchase_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>((ref) => PurchaseService());

/// All three premium plans' store listings (price, title) — re-fetched
/// whenever the support screen invalidates it (its "try again" button)
/// after an unavailable/not-found result.
final premiumCatalogProvider = FutureProvider<PremiumCatalog>((ref) {
  return ref.read(purchaseServiceProvider).queryPremiumProducts();
});
