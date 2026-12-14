import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_providers.dart';
import '../../state/profile_providers.dart';
import '../main_shell.dart';

/// The app's entry point. There is no login wall: on first launch this
/// silently creates an anonymous "guest" session (via authBootstrapProvider)
/// and goes straight to MainShell — counting, goals, badges and cloud sync
/// all work immediately, with no account required. A real account is only
/// ever reached later, as an opt-in upgrade from Settings.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrap = ref.watch(authBootstrapProvider);
    final authState = ref.watch(authStateChangesProvider);

    if (bootstrap.hasError) {
      return _ErrorScaffold(error: bootstrap.error!);
    }

    return authState.when(
      data: (user) {
        if (user == null) {
          // ensureSignedIn henüz authStateChanges'e yansımadı — bir sonraki
          // frame'de gelecek.
          return const _LoadingScaffold();
        }
        // Create the Firestore profile document on first sign-in if missing.
        ref.read(firestoreRepositoryProvider).ensureUserProfile(
              uid: user.uid,
              email: user.email,
              displayName: user.displayName,
            );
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
