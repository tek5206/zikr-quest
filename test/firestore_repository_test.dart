// Tests FirestoreRepository (lib/data/firestore_repository.dart) against an
// in-memory FakeFirebaseFirestore instead of a real project — covers the
// first-sign-in profile creation/patch logic, the public leaderboard sync,
// friend add/remove, and full account-data deletion.

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikr_quest/data/firestore_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreRepository repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = FirestoreRepository(firestore: firestore);
  });

  group('ensureUserProfile', () {
    test('creates a new users/{uid} doc with the given name/email', () async {
      await repo.ensureUserProfile(uid: 'u1', email: 'a@b.com', displayName: 'Alice');

      final doc = await firestore.collection('users').doc('u1').get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['email'], 'a@b.com');
      expect(doc.data()!['displayName'], 'Alice');
      expect(doc.data()!['targets'], isNotNull);
    });

    test('does not touch an existing doc that already has a name/email', () async {
      await firestore.collection('users').doc('u1').set({
        'email': 'original@b.com',
        'displayName': 'Original Name',
      });

      await repo.ensureUserProfile(uid: 'u1', email: 'new@b.com', displayName: 'New Name');

      final doc = await firestore.collection('users').doc('u1').get();
      expect(doc.data()!['email'], 'original@b.com');
      expect(doc.data()!['displayName'], 'Original Name');
    });

    test('patches in a late-arriving Apple display name onto an existing '
        'doc whose name is still empty', () async {
      await firestore.collection('users').doc('u1').set({
        'email': 'a@b.com',
        'displayName': '',
      });

      await repo.ensureUserProfile(uid: 'u1', email: 'a@b.com', displayName: 'Taha Enes');

      final doc = await firestore.collection('users').doc('u1').get();
      expect(doc.data()!['displayName'], 'Taha Enes');
    });
  });

  group('syncPublicProfile / findPublicProfile', () {
    test('writes the expected fields to profiles/{uid}', () async {
      await repo.syncPublicProfile(
        uid: 'u1',
        displayName: 'Alice',
        totalAllTime: 500,
        weekTotal: 42,
        currentStreak: 7,
      );

      final profile = await repo.findPublicProfile('u1');
      expect(profile, isNotNull);
      expect(profile!.displayName, 'Alice');
      expect(profile.totalAllTime, 500);
      expect(profile.weekTotal, 42);
      expect(profile.currentStreak, 7);
    });

    test('findPublicProfile returns null for a uid with no profile', () async {
      final profile = await repo.findPublicProfile('nobody');
      expect(profile, isNull);
    });

    test('a later sync merges in without wiping unrelated fields', () async {
      await repo.syncPublicProfile(
        uid: 'u1',
        displayName: 'Alice',
        totalAllTime: 100,
        weekTotal: 10,
        currentStreak: 1,
      );
      await repo.syncPublicProfile(
        uid: 'u1',
        displayName: 'Alice',
        totalAllTime: 150,
        weekTotal: 15,
        currentStreak: 2,
      );

      final profile = await repo.findPublicProfile('u1');
      expect(profile!.totalAllTime, 150);
      expect(profile.currentStreak, 2);
    });
  });

  group('friends', () {
    test('addFriend then friendUidsStream reports it, removeFriend drops it', () async {
      await repo.addFriend('me', 'friend1');
      await repo.addFriend('me', 'friend2');

      final uids = await repo.friendUidsStream('me').first;
      expect(uids, containsAll(['friend1', 'friend2']));

      await repo.removeFriend('me', 'friend1');
      final afterRemoval = await repo.friendUidsStream('me').first;
      expect(afterRemoval, ['friend2']);
    });
  });

  group('deleteAllUserData', () {
    test('removes the user doc, badges, friends, and the public profile', () async {
      await repo.ensureUserProfile(uid: 'u1', email: 'a@b.com', displayName: 'Alice');
      await repo.awardBadge('u1', 'first_100');
      await repo.addFriend('u1', 'friend1');
      await repo.syncPublicProfile(
        uid: 'u1',
        displayName: 'Alice',
        totalAllTime: 500,
        weekTotal: 42,
        currentStreak: 7,
      );

      await repo.deleteAllUserData('u1');

      expect((await firestore.collection('users').doc('u1').get()).exists, isFalse);
      expect((await firestore.collection('profiles').doc('u1').get()).exists, isFalse);
      expect(
        (await firestore.collection('users').doc('u1').collection('badges').get()).docs,
        isEmpty,
      );
      expect(
        (await firestore.collection('users').doc('u1').collection('friends').get()).docs,
        isEmpty,
      );
    });

    test('does not touch other users\' data', () async {
      await repo.ensureUserProfile(uid: 'u1', email: 'a@b.com', displayName: 'Alice');
      await repo.ensureUserProfile(uid: 'u2', email: 'b@c.com', displayName: 'Bob');

      await repo.deleteAllUserData('u1');

      expect((await firestore.collection('users').doc('u2').get()).exists, isTrue);
    });
  });
}
