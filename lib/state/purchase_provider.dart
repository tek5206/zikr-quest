import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/purchase_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>((ref) => PurchaseService());

/// The "Destekle" product's store listing (price, title) — re-fetched
/// whenever the support screen invalidates it (its "try again" button) if
/// the first query came back unavailable/not-found.
final supportProductProvider = FutureProvider<SupportProductInfo>((ref) {
  return ref.read(purchaseServiceProvider).queryProduct();
});
