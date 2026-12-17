import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// E-posta/şifre, Google ve Apple ile girişi tek bir yerden yöneten katman.
///
/// UI katmanı FirebaseAuth/GoogleSignIn/SignInWithApple'ı doğrudan bilmez,
/// sadece bu repository'yi kullanır.
class AuthRepository {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  AuthRepository({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
      : _auth = auth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  /// `userChanges()`, not `authStateChanges()`, on purpose: linking a guest
  /// session to a real account (`upgradeWith*`) keeps the same uid, so it is
  /// *not* a sign-in/sign-out event and `authStateChanges()` never fires for
  /// it — the UI would keep showing "Guest" forever. `userChanges()` also
  /// fires on profile/credential updates like this, so isGuest, display
  /// name etc. refresh immediately after an upgrade.
  Stream<User?> get authStateChanges => _auth.userChanges();
  User? get currentUser => _auth.currentUser;

  /// True when there is no "real" (email/Google/Apple) account signed in —
  /// either nobody is signed in yet, or the current session is an anonymous
  /// guest session created by [ensureSignedIn].
  bool get isGuest => _auth.currentUser?.isAnonymous ?? true;

  /// Called once on every app start. If a session (guest or real) already
  /// exists, returns it untouched; otherwise silently creates an anonymous
  /// "guest" session so the app is usable — counting, goals, badges, cloud
  /// sync — without ever showing a login screen first.
  Future<User> ensureSignedIn() async {
    final existing = _auth.currentUser;
    if (existing != null) return existing;
    final credential = await _auth.signInAnonymously();
    return credential.user!;
  }

  /// Upgrades the current guest session to a real email/password account,
  /// keeping all of the guest's local and cloud data under the same uid.
  /// If that email is already registered to a *different* account, falls
  /// back to a normal sign-in to that account instead (the guest's data
  /// stays on this device, tied to the old, now-abandoned anonymous uid).
  Future<UserCredential> upgradeWithEmail({
    required String email,
    required String password,
  }) {
    return _linkOrFallback(
      EmailAuthProvider.credential(email: email, password: password),
      fallback: () => signInWithEmail(email: email, password: password),
    );
  }

  Future<UserCredential?> upgradeWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // kullanıcı iptal etti

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _linkOrFallback(credential, fallback: () => _auth.signInWithCredential(credential));
  }

  Future<UserCredential> upgradeWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final credential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
      accessToken: appleCredential.authorizationCode,
    );
    final result =
        await _linkOrFallback(credential, fallback: () => _auth.signInWithCredential(credential));
    await _applyAppleNameIfNeeded(appleCredential, result.user);
    return result;
  }

  /// Apple only ever returns `givenName`/`familyName` on the very first
  /// authorization a user grants this app (every later sign-in returns
  /// null for both, by Apple's own design) — so this has to be captured and
  /// stored right here, the one moment it's available, or it's lost for
  /// good. Firebase Auth does not do this automatically for Sign in with
  /// Apple the way it does for Google.
  Future<void> _applyAppleNameIfNeeded(
    AuthorizationCredentialAppleID appleCredential,
    User? user,
  ) async {
    if (user == null) return;
    if (user.displayName != null && user.displayName!.isNotEmpty) return;
    final fullName = [appleCredential.givenName, appleCredential.familyName]
        .where((part) => part != null && part.isNotEmpty)
        .join(' ');
    if (fullName.isEmpty) return;
    await user.updateDisplayName(fullName);
    await user.reload();
  }

  /// Links [credential] to the current anonymous user when possible, so the
  /// guest's existing data (same uid) carries straight over. If Firebase
  /// reports the credential already belongs to another account, signs into
  /// that account instead via [fallback].
  Future<UserCredential> _linkOrFallback(
    AuthCredential credential, {
    required Future<UserCredential> Function() fallback,
  }) async {
    final current = _auth.currentUser;
    if (current != null && current.isAnonymous) {
      try {
        return await current.linkWithCredential(credential);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'credential-already-in-use' || e.code == 'email-already-in-use') {
          return fallback();
        }
        rethrow;
      }
    }
    return fallback();
  }

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // kullanıcı iptal etti

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  /// Apple, replay saldırılarına karşı bir "nonce" (tek kullanımlık rastgele
  /// değer) ister: ham halini Apple'a yolluyoruz, SHA-256'sını Firebase'e.
  Future<UserCredential> signInWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
      accessToken: appleCredential.authorizationCode,
    );

    final result = await _auth.signInWithCredential(oauthCredential);
    await _applyAppleNameIfNeeded(appleCredential, result.user);
    return result;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Permanently deletes the signed-in Firebase Auth account. Firebase
  /// requires a "recent" login for this; if the current session is old,
  /// this transparently re-authenticates with the same provider (Google or
  /// Apple) the user originally signed in with and retries once. For an
  /// email/password account there is no silent way to do that, so it
  /// rethrows a `requires-recent-login` error — the caller catches this and
  /// asks the user to sign out and back in first.
  ///
  /// Call `FirestoreRepository.deleteAllUserData` with this user's uid
  /// *before* calling this, so the cloud data is gone before the account
  /// (and its auth token) stops being valid.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code != 'requires-recent-login') rethrow;
      await _reauthenticate(user);
      await user.delete();
    }
    await _googleSignIn.signOut();
  }

  Future<void> _reauthenticate(User user) async {
    final providerId =
        user.providerData.isNotEmpty ? user.providerData.first.providerId : null;
    switch (providerId) {
      case 'google.com':
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          throw FirebaseAuthException(
            code: 'reauth-cancelled',
            message: 'Re-authentication was cancelled.',
          );
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await user.reauthenticateWithCredential(credential);
        break;
      case 'apple.com':
        final rawNonce = _generateNonce();
        final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
        final appleCredential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: hashedNonce,
        );
        final oauthCredential = OAuthProvider('apple.com').credential(
          idToken: appleCredential.identityToken,
          rawNonce: rawNonce,
          accessToken: appleCredential.authorizationCode,
        );
        await user.reauthenticateWithCredential(oauthCredential);
        break;
      default:
        // Email/password (or nothing we can silently redo) — surface the
        // original error so the UI can ask the user to sign in again.
        throw FirebaseAuthException(
          code: 'requires-recent-login',
          message: 'Please sign in again to confirm account deletion.',
        );
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }
}
