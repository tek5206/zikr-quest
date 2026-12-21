import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firestore_repository.dart';
import '../models/app_badge.dart';
import '../models/divine_name.dart';
import '../models/goal_targets.dart';
import '../models/user_profile.dart';
import '../services/analytics_service.dart';
import 'auth_providers.dart';
import 'providers.dart';

/// Tek bir FirestoreRepository örneği.
final firestoreRepositoryProvider = Provider<FirestoreRepository>((ref) {
  return FirestoreRepository();
});

/// Giriş yapmış kullanıcının uid'si (yoksa null).
final currentUidProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  return authState.asData?.value?.uid;
});

/// Kullanıcının düzenlenebilir profil bilgisi (şimdilik sadece görünen ad).
/// Giriş yoksa Firebase Auth kullanıcısından (varsa) türetilir.
final userProfileProvider = StreamProvider<UserProfile>((ref) {
  final uid = ref.watch(currentUidProvider);
  final authUser = ref.watch(authStateChangesProvider).asData?.value;
  if (uid == null) {
    return Stream.value(
      UserProfile(displayName: authUser?.displayName, email: authUser?.email),
    );
  }
  return ref.watch(firestoreRepositoryProvider).profileStream(uid).map(
        (p) => UserProfile(
          displayName: p.displayName ?? authUser?.displayName,
          email: p.email ?? authUser?.email,
        ),
      );
});

/// Kullanıcının bulut üzerindeki hedefleri (giriş yoksa varsayılan hedefler).
final targetsProvider = StreamProvider<GoalTargets>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return Stream.value(const GoalTargets());
  }
  return ref.watch(firestoreRepositoryProvider).targetsStream(uid);
});

/// Kullanıcının bulutta kazanılmış olarak işaretli rozet id'leri.
final earnedBadgesProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return Stream.value(<String>{});
  }
  return ref.watch(firestoreRepositoryProvider).earnedBadgeIdsStream(uid);
});

/// Anlık (yerel Hive verisinden hesaplanan) istatistikler; her tap sonrası
/// yeniden okunması için `ref.refresh` ile tetiklenir.
final badgeStatsProvider = Provider<BadgeStats>((ref) {
  final repo = ref.watch(dhikrRepositoryProvider);
  final targets = ref.watch(targetsProvider).asData?.value ?? const GoalTargets();
  final allNamesComplete = divineNames.every(
    (n) => repo.totalFor('esma_${n.number}') >= n.abjadValue,
  );
  return BadgeStats(
    totalAllTime: repo.totalAllTime,
    todayTotal: repo.todayTotalAll,
    weekTotal: repo.weekTotalAll,
    monthTotal: repo.monthTotalAll,
    currentStreak: repo.currentStreak,
    dailyTarget: targets.dailyTarget,
    weeklyTarget: targets.weeklyTarget,
    monthlyTarget: targets.monthlyTarget,
    allNamesComplete: allNamesComplete,
  );
});

/// Kaçırılmış ama kazası henüz kılınmamış vakit namazı sayısı — Ana
/// ekrandaki kaza hatırlatma rozetinde kullanılır. [PrayerTrackerScreen]'de
/// bir namaz kaçırıldı/kaza kılındı olarak işaretlendiğinde
/// `ref.invalidate(pendingQadaCountProvider)` ile yeniden hesaplanır.
final pendingQadaCountProvider = Provider<int>((ref) {
  return ref.watch(dhikrRepositoryProvider).pendingQadaCount;
});

/// The detail list behind [pendingQadaCountProvider]'s count — every
/// outstanding kaza record (date + which vakit prayer), newest first.
/// Invalidated the same way, from [PrayerTrackerScreen].
final pendingQadaRecordsProvider = Provider<List<({DateTime date, String vakitId})>>((ref) {
  return ref.watch(dhikrRepositoryProvider).pendingQadaRecords;
});

/// Her zikir tıklamasından sonra çağrılır: güncel istatistiklere göre
/// kriterleri karşılanan ama bulutta henüz işaretlenmemiş rozetleri bulur,
/// Firestore'a yazar ve kullanıcıya göstermek üzere geri döner.
Future<List<AppBadge>> checkAndAwardBadges(WidgetRef ref) async {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return const [];

  // ignore: unused_result
  ref.invalidate(badgeStatsProvider);
  final stats = ref.read(badgeStatsProvider);
  final qualifies = evaluateEarnedBadges(stats);

  final alreadyEarned = ref.read(earnedBadgesProvider).asData?.value ?? <String>{};
  final newlyEarnedIds = qualifies.difference(alreadyEarned);
  if (newlyEarnedIds.isEmpty) return const [];

  final repo = ref.read(firestoreRepositoryProvider);
  final newBadges = <AppBadge>[];
  for (final id in newlyEarnedIds) {
    await repo.awardBadge(uid, id);
    newBadges.add(allBadges.firstWhere((b) => b.id == id));
    unawaited(AnalyticsService.badgeEarned(id));
  }
  return newBadges;
}

/// Pushes this user's current display name + stats to the public
/// `profiles/{uid}` doc that the "arkadaş ekle" lookup and the leaderboard
/// read from. Called at a few natural checkpoints (app start, a completed
/// dhikr target, opening the leaderboard) — not on every tap.
Future<void> syncPublicProfileStats(WidgetRef ref) async {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return;
  // ignore: unused_result
  ref.invalidate(badgeStatsProvider);
  final stats = ref.read(badgeStatsProvider);
  final profile = ref.read(userProfileProvider).asData?.value;
  await ref.read(firestoreRepositoryProvider).syncPublicProfile(
        uid: uid,
        displayName: profile?.displayName,
        totalAllTime: stats.totalAllTime,
        weekTotal: stats.weekTotal,
        currentStreak: stats.currentStreak,
      );
}
