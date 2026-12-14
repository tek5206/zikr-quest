import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/friend_profile.dart';
import 'profile_providers.dart';

/// The uids of everyone the signed-in user (guest or real account) has
/// added as a friend. Empty — not an error — when there's no uid yet.
final friendUidsProvider = StreamProvider<List<String>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <String>[]);
  return ref.watch(firestoreRepositoryProvider).friendUidsStream(uid);
});

/// Bumping this invalidates [leaderboardProvider] — friends' stats aren't
/// live-streamed (just synced at a few checkpoints, see
/// `syncPublicProfileStats`), so this is how a pull-to-refresh or an
/// "I just added a friend" moment forces a re-fetch.
final leaderboardRefreshProvider = StateProvider<int>((ref) => 0);

/// You + your friends' public profiles, for the weekly leaderboard. Sort
/// by this week's total yourself at the call site if a different order is
/// ever needed; this provider returns them ranked already.
final leaderboardProvider = FutureProvider<List<FriendProfile>>((ref) async {
  ref.watch(leaderboardRefreshProvider);
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const [];
  final friendUids = ref.watch(friendUidsProvider).asData?.value ?? const [];
  final repo = ref.watch(firestoreRepositoryProvider);
  final profiles = await repo.getPublicProfiles([uid, ...friendUids]);
  profiles.sort((a, b) => b.weekTotal.compareTo(a.weekTotal));
  return profiles;
});
