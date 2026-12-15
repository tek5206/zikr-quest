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
