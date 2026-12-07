import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_providers.dart';
import '../../state/profile_providers.dart';
import '../main_shell.dart';
import 'login_screen.dart';

/// The app's entry point: shows MainShell when signed in, LoginScreen
/// otherwise. Switches automatically whenever authStateChangesProvider
/// changes (sign-in, sign-out).
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);

    return authState.when(
      data: (user) {
        if (user == null) return const LoginScreen();
        // Create the Firestore profile document on sign-in if missing.
        ref.read(firestoreRepositoryProvider).ensureUserProfile(
              uid: user.uid,
              email: user.email,
              displayName: user.displayName,
            );
        return const MainShell();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: Center(child: Text('Something went wrong: $error')),
      ),
    );
  }
}
