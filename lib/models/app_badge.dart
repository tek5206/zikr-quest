/// Uygulamadaki tüm rozet tanımları.
///
/// Bir rozet kazanılıp kazanılmadığı [BadgeStats] üzerinden hesaplanır;
/// Firestore'a sadece "kazanıldı" bilgisi (id + tarih) yazılır.
class AppBadge {
  final String id;
  final String title;
  final String description;
  final String emoji;

  /// Path of the line-art PNG icon shown for this badge (profile grid and
  /// the "new badge earned" snackbar) instead of the emoji.
  final String iconAsset;

  const AppBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.iconAsset,
  });
}

/// Rozet kriterlerini kontrol etmek için gereken anlık istatistikler.
class BadgeStats {
  final int totalAllTime;
  final int todayTotal;
  final int weekTotal;
  final int monthTotal;
  final int currentStreak;
  final int dailyTarget;
  final int weeklyTarget;
  final int monthlyTarget;

  /// Whether every one of the 99 Names of Allah has been recited at least
  /// as many times as its own Abjad (ebced) value, at least once each.
  final bool allNamesComplete;

  const BadgeStats({
    required this.totalAllTime,
    required this.todayTotal,
    required this.weekTotal,
    required this.monthTotal,
    required this.currentStreak,
    required this.dailyTarget,
    required this.weeklyTarget,
    required this.monthlyTarget,
    this.allNamesComplete = false,
  });
}

const List<AppBadge> allBadges = [
  AppBadge(
    id: 'first_100',
    title: 'First Step',
    description: 'Recite 100 dhikr in total',
    emoji: '🌱',
    iconAsset: 'assets/icons/badge_first_step.png',
  ),
  AppBadge(
    id: 'total_1000',
    title: 'Dedicated',
    description: 'Recite 1,000 dhikr in total',
    emoji: '🔥',
    iconAsset: 'assets/icons/badge_dedicated.png',
  ),
  AppBadge(
    id: 'total_10000',
    title: 'Devoted',
    description: 'Recite 10,000 dhikr in total',
    emoji: '🏆',
    iconAsset: 'assets/icons/badge_devoted.png',
  ),
  AppBadge(
    id: 'streak_7',
    title: '7-Day Streak',
    description: 'Recite dhikr 7 days in a row',
    emoji: '📿',
    iconAsset: 'assets/icons/badge_streak_7.png',
  ),
  AppBadge(
    id: 'streak_30',
    title: '30-Day Streak',
    description: 'Recite dhikr 30 days in a row',
    emoji: '🌙',
    iconAsset: 'assets/icons/badge_streak_30.png',
  ),
  AppBadge(
    id: 'daily_target',
    title: 'Daily Goal',
    description: 'Complete your daily target',
    emoji: '☀️',
    iconAsset: 'assets/icons/badge_daily.png',
  ),
  AppBadge(
    id: 'weekly_target',
    title: 'Weekly Goal',
    description: 'Complete your weekly target',
    emoji: '⭐',
    iconAsset: 'assets/icons/badge_weekly.png',
  ),
  AppBadge(
    id: 'monthly_target',
    title: 'Monthly Goal',
    description: 'Complete your monthly target',
    emoji: '💎',
    iconAsset: 'assets/icons/badge_monthly.png',
  ),
  AppBadge(
    id: 'names_completionist',
    title: 'The Most Beautiful Names',
    description: 'Recite every one of the 99 Names to its full count',
    emoji: '🕌',
    iconAsset: 'assets/icons/badge_completionist.png',
  ),
];

/// Verilen istatistiklere göre hangi rozetlerin kazanılmış olması
/// gerektiğini (id seti olarak) döndürür.
Set<String> evaluateEarnedBadges(BadgeStats s) {
  final earned = <String>{};
  if (s.totalAllTime >= 100) earned.add('first_100');
  if (s.totalAllTime >= 1000) earned.add('total_1000');
  if (s.totalAllTime >= 10000) earned.add('total_10000');
  if (s.currentStreak >= 7) earned.add('streak_7');
  if (s.currentStreak >= 30) earned.add('streak_30');
  if (s.dailyTarget > 0 && s.todayTotal >= s.dailyTarget) {
    earned.add('daily_target');
  }
  if (s.weeklyTarget > 0 && s.weekTotal >= s.weeklyTarget) {
    earned.add('weekly_target');
  }
  if (s.monthlyTarget > 0 && s.monthTotal >= s.monthlyTarget) {
    earned.add('monthly_target');
  }
  if (s.allNamesComplete) earned.add('names_completionist');
  return earned;
}
