import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/purchase_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>((ref) => PurchaseService());

/// All 3 premium plans' store listings (price, title) — re-fetched whenever
/// the support screen invalidates it (its "try again" button) if the first
/// query came back unavailable/not-found for the plan the user picked.
final premiumPlansProvider = FutureProvider<Map<PremiumPlan, SupportProductInfo>>((ref) {
  return ref.read(purchaseServiceProvider).queryPlans();
});
