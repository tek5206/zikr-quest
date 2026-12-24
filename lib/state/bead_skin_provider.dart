import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bead_skin.dart';
import '../services/purchase_service.dart';
import 'providers.dart';

/// Currently selected tasbih bead skin (classic glass beads, or a country
/// flag / mosque photo), persisted via [DhikrRepository]'s meta box so it
/// survives app restarts.
class BeadSkinNotifier extends StateNotifier<BeadSkin> {
  BeadSkinNotifier(this._ref) : super(beadSkinFromCode(_ref.read(dhikrRepositoryProvider).beadSkinCode));

  final Ref _ref;

  Future<void> setSkin(BeadSkin skin) async {
    state = skin;
    await _ref.read(dhikrRepositoryProvider).setBeadSkinCode(skin.code);
  }
}

final beadSkinProvider = StateNotifierProvider<BeadSkinNotifier, BeadSkin>((ref) {
  return BeadSkinNotifier(ref);
});

/// Which premium plan (if any) is currently active, and — for a
/// subscription — when it's next due to lapse unless it renews. [plan] is
/// null when nothing is active at all.
class PremiumState {
  final PremiumPlan? plan;
  final DateTime? expiry;
  const PremiumState({this.plan, this.expiry});

  static const none = PremiumState();

  bool get isActive => plan != null;
}

/// Kullanıcının premium içeriğini (boncuk temaları, PDF dışa aktarma,
/// yıllık ısı haritası, kilitli istatistik bölümleri, bulut yedekleme) hangi
/// plandan açtığını tutar: hiçbiri, aylık/yıllık abonelik ya da ömür boyu
/// tek seferlik satın alma. Gerçek satın alma akışı başarılı bir
/// in_app_purchase satın alması/geri yüklemesi/yenilemesi sonrası
/// [activate]'i çağırır (bkz. app.dart).
class PremiumUnlockNotifier extends StateNotifier<PremiumState> {
  PremiumUnlockNotifier(this._ref) : super(_computeInitial(_ref)) {
    refresh();
  }

  final Ref _ref;

  static PremiumState _computeInitial(Ref ref) {
    final repo = ref.read(dhikrRepositoryProvider);
    // Grandfather clause: a supporter from before Monthly/Annual/Lifetime
    // existed only ever set the legacy flag below, with no plan code on
    // file at all (its default is 'none') — treat that specific
    // combination, alone, as Lifetime so they're never downgraded by this
    // redesign.
    if (repo.hasPremiumBeadSkins && repo.premiumPlanCode == 'none') {
      return const PremiumState(plan: PremiumPlan.lifetime);
    }
    final plan = _planFromCode(repo.premiumPlanCode);
    if (plan == null) return PremiumState.none;
    if (plan == PremiumPlan.lifetime) return PremiumState(plan: plan);
    final expiry = repo.premiumExpiry;
    if (expiry == null || !expiry.isAfter(DateTime.now())) return PremiumState.none;
    return PremiumState(plan: plan, expiry: expiry);
  }

  static PremiumPlan? _planFromCode(String code) {
    for (final p in PremiumPlan.values) {
      if (p.name == code) return p;
    }
    return null;
  }

  /// Re-checks a subscription's stored expiry against the current time —
  /// called on every app resume (see app.dart's lifecycle observer) so a
  /// subscription that quietly lapsed while the app was in the background
  /// (or simply wasn't renewed) is reflected without needing a fresh
  /// purchase event. Never downgrades Lifetime, which has no expiry.
  void refresh() {
    final plan = state.plan;
    if (plan == null || plan == PremiumPlan.lifetime) return;
    final expiry = state.expiry;
    if (expiry == null || !expiry.isAfter(DateTime.now())) {
      state = PremiumState.none;
    }
  }

  /// Records a successful purchase, restore, or renewal of [plan].
  ///
  /// A renewal always extends the expiry from *now*, not from the old
  /// expiry — if the store fires the renewal event a little late, or the
  /// user resubscribes after a short lapse, this still lands on the
  /// correct date; stacking onto the old expiry instead could drift ahead
  /// of the real billing date over several renewals.
  Future<void> activate(PremiumPlan plan) async {
    final repo = _ref.read(dhikrRepositoryProvider);
    final coverage = plan.coverage;
    if (coverage == null) {
      state = const PremiumState(plan: PremiumPlan.lifetime);
      await repo.setPremiumPlanCode(PremiumPlan.lifetime.name);
      await repo.setPremiumExpiry(null);
      await repo.setHasPremiumBeadSkins(true); // legacy flag, kept in sync
      return;
    }
    final expiry = DateTime.now().add(coverage);
    state = PremiumState(plan: plan, expiry: expiry);
    await repo.setPremiumPlanCode(plan.name);
    await repo.setPremiumExpiry(expiry);
    await repo.setHasPremiumBeadSkins(true);
  }
}

final premiumStateProvider = StateNotifierProvider<PremiumUnlockNotifier, PremiumState>((ref) {
  return PremiumUnlockNotifier(ref);
});

/// Whether ANY premium plan is currently active — what nearly every other
/// screen in the app actually watches (bead skins, PDF export, the locked
/// stats sections...), so those call sites stay a plain bool rather than
/// each unwrapping [PremiumState] itself.
final premiumUnlockedProvider = Provider<bool>((ref) => ref.watch(premiumStateProvider).isActive);
