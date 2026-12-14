import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

/// Giriş yapılıp yapılmadığını her yerden izlemek için.
/// null = henüz hiç oturum yok (ensureSignedIn tamamlanana kadar kısa bir
/// an), User = misafir (anonim) ya da gerçek hesapla giriş yapılmış kullanıcı.
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// Uygulama her açıldığında bir kere çalışır: oturum yoksa sessizce bir
/// misafir (anonim) oturum oluşturur. AuthGate bunu bekler, böylece hiçbir
/// kullanıcı giriş ekranıyla karşılaşmadan sayaca ulaşır.
final authBootstrapProvider = FutureProvider<void>((ref) async {
  await ref.watch(authRepositoryProvider).ensureSignedIn();
});

/// Şu anki oturum gerçek bir hesap mı yoksa misafir mi? Gerçek bir hesapla
/// bağlanana kadar (ya da henüz hiç oturum yokken) true döner.
final isGuestProvider = Provider<bool>((ref) {
  final user = ref.watch(authStateChangesProvider).asData?.value;
  return user?.isAnonymous ?? true;
});
