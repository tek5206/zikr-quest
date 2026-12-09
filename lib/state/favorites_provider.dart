import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// The set of favorited dhikr/Name ids (the star toggle on the counter
/// screen). Backed by [DhikrRepository], kept in memory as a [Set] so the
/// star icon updates immediately everywhere it's shown.
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier(this._ref)
      : super(Set<String>.from(_ref.read(dhikrRepositoryProvider).favoriteDhikrIds));

  final Ref _ref;

  Future<void> toggle(String dhikrId) async {
    await _ref.read(dhikrRepositoryProvider).toggleFavorite(dhikrId);
    state = Set<String>.from(_ref.read(dhikrRepositoryProvider).favoriteDhikrIds);
  }

  bool isFavorite(String dhikrId) => state.contains(dhikrId);
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier(ref);
});
