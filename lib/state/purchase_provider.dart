import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/purchase_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>((ref) => PurchaseService());

/// The Support product's store listing (price, title) — re-fetched whenever
/// the support screen invalidates it (its "try again" button) after an
/// unavailable/not-found result.
final supportProductProvider = FutureProvider<SupportProductInfo>((ref) {
  return ref.read(purchaseServiceProvider).querySupportProduct();
});
