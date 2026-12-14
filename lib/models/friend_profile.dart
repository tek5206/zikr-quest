/// A friend's (or your own) public leaderboard entry — read from the
/// `profiles/{uid}` Firestore doc, which every user pushes their own
/// display name + current stats to (see `FirestoreRepository
/// .syncPublicProfile`). Deliberately holds nothing but what's needed to
/// show someone on the leaderboard or an "add friend" preview — no email,
/// no targets.
class FriendProfile {
  final String uid;
  final String? displayName;
  final int totalAllTime;
  final int weekTotal;
  final int currentStreak;

  const FriendProfile({
    required this.uid,
    required this.totalAllTime,
    required this.weekTotal,
    required this.currentStreak,
    this.displayName,
  });

  factory FriendProfile.fromMap(String uid, Map<String, dynamic>? map) {
    return FriendProfile(
      uid: uid,
      displayName: map?['displayName'] as String?,
      totalAllTime: (map?['totalAllTime'] as num?)?.toInt() ?? 0,
      weekTotal: (map?['weekTotal'] as num?)?.toInt() ?? 0,
      currentStreak: (map?['currentStreak'] as num?)?.toInt() ?? 0,
    );
  }
}
