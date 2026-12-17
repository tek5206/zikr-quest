import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bead_skin.dart';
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

/// Kullanıcının premium boncuk temalarını (bkz. [BeadSkinX.isPremium])
/// "Destekle" satın alımıyla açıp açmadığı. Gerçek satın alma akışı
/// kurulana kadar bunu değiştirmenin tek yolu [PremiumUnlockNotifier.unlock]
/// — ileride bu, başarılı bir in_app_purchase satın alması/geri yüklemesi
/// tarafından çağrılacak.
class PremiumUnlockNotifier extends StateNotifier<bool> {
  PremiumUnlockNotifier(this._ref)
      : super(_ref.read(dhikrRepositoryProvider).hasPremiumBeadSkins);

  final Ref _ref;

  Future<void> unlock() async {
    state = true;
    await _ref.read(dhikrRepositoryProvider).setHasPremiumBeadSkins(true);
  }
}

final premiumUnlockedProvider = StateNotifierProvider<PremiumUnlockNotifier, bool>((ref) {
  return PremiumUnlockNotifier(ref);
});
