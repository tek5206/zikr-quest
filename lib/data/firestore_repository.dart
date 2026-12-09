import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/goal_targets.dart';
import '../models/user_profile.dart';

/// Kullanıcıya özel bulut verisi: hedefler + kazanılan rozetler.
///
/// Yapı:
///   users/{uid}                -> { email, displayName, createdAt, targets: {...} }
///   users/{uid}/badges/{badgeId} -> { earnedAt }
class FirestoreRepository {
  final FirebaseFirestore _db;

  FirestoreRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _badgesCol(String uid) =>
      _userDoc(uid).collection('badges');

  /// Kullanıcı ilk defa giriş yaptığında profil dokümanını oluşturur
  /// (zaten varsa dokunmaz).
  Future<void> ensureUserProfile({
    required String uid,
    String? email,
    String? displayName,
  }) async {
    final doc = await _userDoc(uid).get();
    if (doc.exists) return;
    await _userDoc(uid).set({
      'email': email,
      'displayName': displayName,
      'createdAt': FieldValue.serverTimestamp(),
      'targets': const GoalTargets().toMap(),
    });
  }

  /// The user's editable profile info (currently just their display name).
  Stream<UserProfile> profileStream(String uid) {
    return _userDoc(uid).snapshots().map((snap) => UserProfile.fromMap(snap.data()));
  }

  Future<void> updateProfile(String uid, {String? displayName}) {
    return _userDoc(uid).set(
      {if (displayName != null) 'displayName': displayName},
      SetOptions(merge: true),
    );
  }

  Stream<GoalTargets> targetsStream(String uid) {
    return _userDoc(uid).snapshots().map((snap) {
      final data = snap.data();
      return GoalTargets.fromMap(
        data?['targets'] as Map<String, dynamic>?,
      );
    });
  }

  Future<void> updateTargets(String uid, GoalTargets targets) {
    return _userDoc(uid).set(
      {'targets': targets.toMap()},
      SetOptions(merge: true),
    );
  }

  Stream<Set<String>> earnedBadgeIdsStream(String uid) {
    return _badgesCol(uid).snapshots().map(
          (snap) => snap.docs.map((d) => d.id).toSet(),
        );
  }

  /// Rozeti kazanılmış olarak işaretler (idempotent: zaten varsa üstüne yazar).
  Future<void> awardBadge(String uid, String badgeId) {
    return _badgesCol(uid).doc(badgeId).set({
      'earnedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
