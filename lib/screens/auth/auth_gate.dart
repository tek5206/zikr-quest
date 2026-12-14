import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_providers.dart';
import '../../state/profile_providers.dart';
import '../main_shell.dart';

/// The app's entry point. There is no login wall: as soon as there is no
/// session at all — on first launch, or right after a sign-out — this
/// silently creates a new anonymous "guest" session and goes straight to
/// MainShell. Counting, goals, badges and cloud sync all work immediately,
/// with no account required; a real account is only ever reached later, as
/// an opt-in upgrade from Settings.
class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  bool _startingGuestSession = false;
  Object? _guestSessionError;
  String? _profileEnsuredForUid;

  /// Firestore'da profil dokümanının var olduğundan emin olur. `build()`
  /// her tetiklendiğinde değil, kullanıcı başına yalnızca bir kez çağrılır;
  /// ve Firestore o an geçici olarak erişilemezse (ör. cihaz anlık offline)
  /// hatayı yutar — yakalanmamış bir exception olarak konsola düşmez, yerel
  /// kullanım bundan etkilenmez ve bir sonraki rebuild'de tekrar denenir.
  void _ensureUserProfile(User user) {
    if (_profileEnsuredForUid == user.uid) return;
    _profileEnsuredForUid = user.uid;
    ref
        .read(firestoreRepositoryProvider)
        .ensureUserProfile(uid: user.uid, email: user.email, displayName: user.displayName)
        .then((_) => syncPublicProfileStats(ref))
        .catchError((Object e) {
      debugPrint('ensureUserProfile basarisiz, sonraki denemede tekrar denenecek: $e');
      _profileEnsuredForUid = null;
    });
  }

  Future<void> _ensureGuestSession() async {
    if (_startingGuestSession) return;
    _startingGuestSession = true;
    try {
      await ref.read(authRepositoryProvider).ensureSignedIn();
      _guestSessionError = null;
    } catch (e) {
      _guestSessionError = e;
      if (mounted) setState(() {});
    } finally {
      _startingGuestSession = false;
    }
  }

  @override
  void initState() {
    super.initState();
    // First launch: no session yet at all.
    _ensureGuestSession();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateChangesProvider);

    // Right after a sign-out, the stream emits null — that is the cue to
    // open a fresh guest session right away, instead of waiting forever.
    ref.listen<AsyncValue<User?>>(authStateChangesProvider, (previous, next) {
      if (next.hasValue && next.value == null) {
        _ensureGuestSession();
      }
    });

    if (_guestSessionError != null) {
      return _ErrorScaffold(error: _guestSessionError!);
    }

    return authState.when(
      data: (user) {
        if (user == null) {
          // ensureSignedIn is already running (initState/listener above);
          // the next stream emission will carry the new guest user.
          return const _LoadingScaffold();
        }
        // Create the Firestore profile document on first sign-in if missing.
        _ensureUserProfile(user);
        return const MainShell();
      },
      loading: () => const _LoadingScaffold(),
      error: (error, stack) => _ErrorScaffold(error: error),
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorScaffold extends StatelessWidget {
  final Object error;
  const _ErrorScaffold({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Something went wrong: $error')),
    );
  }
}
