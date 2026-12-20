// Tests AuthRepository (lib/auth/auth_repository.dart) against
// firebase_auth_mocks instead of a real Firebase project — covers the
// guest-session bootstrap (ensureSignedIn/isGuest) and basic email sign-up/
// sign-in/sign-out. Google/Apple sign-in aren't covered here: both go
// through native, platform-channel-based plugins (google_sign_in,
// sign_in_with_apple) that aren't meaningfully mockable in a plain
// `flutter test` run.

import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikr_quest/auth/auth_repository.dart';

void main() {
  group('ensureSignedIn / isGuest', () {
    test('creates a new anonymous guest session when nobody is signed in', () async {
      final auth = MockFirebaseAuth();
      final repo = AuthRepository(auth: auth);

      expect(auth.currentUser, isNull);

      final user = await repo.ensureSignedIn();

      expect(user, isNotNull);
      expect(user.isAnonymous, isTrue);
      expect(repo.isGuest, isTrue);
      expect(auth.currentUser?.uid, user.uid);
    });

    test('returns the existing session untouched rather than creating a new one', () async {
      final existingUser = MockUser(uid: 'already-signed-in', isAnonymous: true);
      final auth = MockFirebaseAuth(signedIn: true, mockUser: existingUser);
      final repo = AuthRepository(auth: auth);

      final user = await repo.ensureSignedIn();

      expect(user.uid, 'already-signed-in');
    });

    test('isGuest is false for a real (non-anonymous) signed-in user', () {
      final realUser = MockUser(uid: 'real-user', isAnonymous: false, email: 'a@b.com');
      final auth = MockFirebaseAuth(signedIn: true, mockUser: realUser);
      final repo = AuthRepository(auth: auth);

      expect(repo.isGuest, isFalse);
    });

    test('isGuest is true when nobody is signed in at all', () {
      final auth = MockFirebaseAuth();
      final repo = AuthRepository(auth: auth);

      expect(repo.isGuest, isTrue);
    });
  });

  // signOut() and the upgrade*/signInWith* paths aren't covered here: all of
  // them touch GoogleSignIn (directly, or via the shared _linkOrFallback
  // helper), which is a native platform-channel plugin with no handler
  // registered in a plain `flutter test` run — calling it would throw
  // MissingPluginException regardless of FirebaseAuth being mocked.
  group('email sign-up / sign-in', () {
    test('signUpWithEmail signs the new account in', () async {
      final auth = MockFirebaseAuth();
      final repo = AuthRepository(auth: auth);

      final credential = await repo.signUpWithEmail(email: 'new@user.com', password: 'secret12');

      expect(credential.user, isNotNull);
      expect(auth.currentUser, isNotNull);
      expect(repo.isGuest, isFalse);
    });

    test('signInWithEmail signs an existing account in', () async {
      final auth = MockFirebaseAuth();
      await auth.createUserWithEmailAndPassword(email: 'existing@user.com', password: 'secret12');
      await auth.signOut();
      final repo = AuthRepository(auth: auth);

      final credential =
          await repo.signInWithEmail(email: 'existing@user.com', password: 'secret12');

      expect(credential.user?.email, 'existing@user.com');
      expect(auth.currentUser, isNotNull);
    });
  });
}
