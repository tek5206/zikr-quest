import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_providers.dart';
import '../home_screen.dart';
import 'login_screen.dart';

/// Uygulamanın giriş noktası: giriş yapılmışsa HomeScreen, yapılmamışsa
/// LoginScreen gösterir. authStateChangesProvider her değiştiğinde (giriş,
/// çıkış) otomatik olarak doğru ekrana geçer.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);

    return authState.when(
      data: (user) => user == null ? const LoginScreen() : const HomeScreen(),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: Center(child: Text('Bir hata oluştu: $error')),
      ),
    );
  }
}
