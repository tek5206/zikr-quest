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
    refresh();
  }

  /// Re-reads favorite ids straight from Hive. Needed when something other
  /// than [toggle] changes them underneath this in-memory state — e.g.
  /// deleting a favorited custom dhikr also un-favorites it (see
  /// [DhikrRepository.deleteCustomDhikr]), and that happens outside this
  /// notifier, so without this the star would keep showing until restart.
  void refresh() {
    state = Set<String>.from(_ref.read(dhikrRepositoryProvider).favoriteDhikrIds);
  }

  bool isFavorite(String dhikrId) => state.contains(dhikrId);
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  final notifier = FavoritesNotifier(ref);
  // A custom dhikr being deleted can silently drop it from favorites too;
  // re-sync whenever the custom catalog changes (add or delete) so a stale
  // star never lingers in memory.
  ref.listen(customDhikrsProvider, (_, __) => notifier.refresh());
  return notifier;
});
