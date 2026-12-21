import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/friend_profile.dart';
import '../models/goal_targets.dart';
import '../models/user_profile.dart';

/// Kullanıcıya özel bulut verisi: hedefler + kazanılan rozetler + arkadaşlar.
///
/// Yapı:
///   users/{uid}                   -> { email, displayName, createdAt, targets: {...} }
///   users/{uid}/badges/{badgeId}  -> { earnedAt }
///   users/{uid}/friends/{friendUid} -> { addedAt }
///   profiles/{uid}                -> { displayName, totalAllTime, weekTotal,
///                                       currentStreak, updatedAt } — herkese
///                                       açık, yalnızca sahibi tarafından
///                                       yazılabilen küçük bir özet; arkadaş
///                                       kodu ile bulma ve liderlik tablosu
///                                       bunu kullanır (hassas veri tutmaz).
class FirestoreRepository {
  final FirebaseFirestore _db;

  FirestoreRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _badgesCol(String uid) =>
      _userDoc(uid).collection('badges');

  CollectionReference<Map<String, dynamic>> _friendsCol(String uid) =>
      _userDoc(uid).collection('friends');

  CollectionReference<Map<String, dynamic>> get _profilesCol => _db.collection('profiles');

  /// Kullanıcı ilk defa giriş yaptığında profil dokümanını oluşturur
  /// (zaten varsa, createdAt/targets'a dokunmaz). Apple ile girişte ad/soyad
  /// sadece ilk authorization anında gelir ve Firebase Auth tarafı bunu
  /// senkron olmayan bir adımda (updateDisplayName + reload) işler; bu
  /// yüzden doküman çoktan oluşmuş ama o sırada displayName henüz boşsa,
  /// burada sonradan gelen adı eksiksiz şekilde yama (merge) olarak yazar —
  /// aksi halde Firestore'daki kayıt, kullanıcının gerçek adını hiç
  /// görmeyebilirdi.
  Future<void> ensureUserProfile({
    required String uid,
    String? email,
    String? displayName,
  }) async {
    final doc = await _userDoc(uid).get();
    if (doc.exists) {
      final data = doc.data();
      final hasName = (data?['displayName'] as String?)?.isNotEmpty == true;
      final hasEmail = data?['email'] != null;
      final patch = <String, dynamic>{};
      if (!hasName && displayName != null && displayName.isNotEmpty) {
        patch['displayName'] = displayName;
      }
      if (!hasEmail && email != null) {
        patch['email'] = email;
      }
      if (patch.isNotEmpty) {
        await _userDoc(uid).set(patch, SetOptions(merge: true));
      }
      return;
    }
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

  // ---- Sosyal katman: arkadaşlar + liderlik tablosu -----------------------

  /// Bu kullanıcının güncel görünen adını ve istatistiklerini `profiles/{uid}`
  /// altına yazar. Her dokunuşta değil; sadece birkaç doğal anda çağrılır
  /// (uygulama açılışı, bir hedef tamamlandığında, liderlik tablosu
  /// açıldığında) — yazma sayısını makul tutmak için.
  Future<void> syncPublicProfile({
    required String uid,
    String? displayName,
    required int totalAllTime,
    required int weekTotal,
    required int currentStreak,
  }) {
    return _profilesCol.doc(uid).set({
      'displayName': displayName,
      'totalAllTime': totalAllTime,
      'weekTotal': weekTotal,
      'currentStreak': currentStreak,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// "Arkadaş ekle" önizlemesi için tek bir herkese açık profil; kod
  /// (= arkadaşın uid'si) hiçbir kullanıcıya ait değilse null döner.
  Future<FriendProfile?> findPublicProfile(String uid) async {
    final doc = await _profilesCol.doc(uid).get();
    if (!doc.exists) return null;
    return FriendProfile.fromMap(doc.id, doc.data());
  }

  /// Kullanıcının arkadaş olarak eklediği herkesin uid listesi.
  Stream<List<String>> friendUidsStream(String uid) {
    return _friendsCol(uid).snapshots().map(
          (snap) => snap.docs.map((d) => d.id).toList(),
        );
  }

  Future<void> addFriend(String myUid, String friendUid) {
    return _friendsCol(myUid).doc(friendUid).set({
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFriend(String myUid, String friendUid) {
    return _friendsCol(myUid).doc(friendUid).delete();
  }

  /// Verilen uid'lerin herkese açık profillerini getirir (liderlik
  /// tablosunu oluşturmak için). Firestore'un `whereIn` sınırı 30 olduğu
  /// için, çok uzun bir arkadaş listesine karşı önlem olarak parçalara
  /// bölünüyor.
  Future<List<FriendProfile>> getPublicProfiles(List<String> uids) async {
    if (uids.isEmpty) return const [];
    final results = <FriendProfile>[];
    for (var i = 0; i < uids.length; i += 30) {
      final end = (i + 30 > uids.length) ? uids.length : i + 30;
      final chunk = uids.sublist(i, end);
      final snap =
          await _profilesCol.where(FieldPath.documentId, whereIn: chunk).get();
      results.addAll(snap.docs.map((d) => FriendProfile.fromMap(d.id, d.data())));
    }
    return results;
  }

  // ---- Local-data backup/restore -------------------------------------------
  //
  // A manual snapshot of everything DhikrRepository keeps locally (see its
  // exportAllDataForBackup/restoreAllDataFromBackup), stored as one field on
  // the same users/{uid} doc used for targets. Premium-gated and triggered
  // explicitly from BackupScreen — not a continuous sync.

  Future<void> uploadLocalBackup(String uid, Map<String, dynamic> data) {
    return _userDoc(uid).set({
      'localBackup': data,
      'localBackupUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// The raw backup map, or null if this account has never backed up.
  Future<Map<String, dynamic>?> downloadLocalBackup(String uid) async {
    final doc = await _userDoc(uid).get();
    final raw = doc.data()?['localBackup'];
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw as Map);
  }

  /// When the last backup was taken, or null if there isn't one yet — shown
  /// on BackupScreen so the user knows how stale (or fresh) it is before
  /// they decide whether to back up again or restore.
  Future<DateTime?> localBackupUpdatedAt(String uid) async {
    final doc = await _userDoc(uid).get();
    final ts = doc.data()?['localBackupUpdatedAt'];
    return ts is Timestamp ? ts.toDate() : null;
  }

  // ---- Account deletion ---------------------------------------------------

  /// Deletes every piece of cloud data tied to [uid]: earned badges,
  /// friends list, the private `users/{uid}` doc, and the public
  /// `profiles/{uid}` leaderboard entry. Called right before deleting the
  /// Firebase Auth account itself (see `AuthRepository.deleteAccount`), so
  /// nothing is left behind once the sign-in is gone. Does not touch other
  /// users' `friends/{uid}` subcollection entries that point at this uid —
  /// those simply stop resolving to a public profile and quietly drop off
  /// their leaderboard the next time it refreshes.
  Future<void> deleteAllUserData(String uid) async {
    final badgesSnap = await _badgesCol(uid).get();
    final friendsSnap = await _friendsCol(uid).get();

    final batch = _db.batch();
    for (final doc in badgesSnap.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in friendsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_userDoc(uid));
    batch.delete(_profilesCol.doc(uid));
    await batch.commit();
  }
}
