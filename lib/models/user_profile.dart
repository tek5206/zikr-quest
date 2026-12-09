/// The small bit of profile info the user can edit about themselves —
/// stored in Firestore at `users/{uid}` alongside their targets.
class UserProfile {
  final String? displayName;
  final String? email;

  const UserProfile({this.displayName, this.email});

  UserProfile copyWith({String? displayName, String? email}) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
    );
  }

  factory UserProfile.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const UserProfile();
    return UserProfile(
      displayName: map['displayName'] as String?,
      email: map['email'] as String?,
    );
  }
}
