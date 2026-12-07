/// Uygulamadaki tüm rozet tanımları.
///
/// Bir rozet kazanılıp kazanılmadığı [BadgeStats] üzerinden hesaplanır;
/// Firestore'a sadece "kazanıldı" bilgisi (id + tarih) yazılır.
class AppBadge {
  final String id;
  final String title;
  final String description;
  final String emoji;

  const AppBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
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

  const BadgeStats({
    required this.totalAllTime,
    required this.todayTotal,
    required this.weekTotal,
    required this.monthTotal,
    required this.currentStreak,
    required this.dailyTarget,
    required this.weeklyTarget,
    required this.monthlyTarget,
  });
}

const List<AppBadge> allBadges = [
  AppBadge(
    id: 'first_100',
    title: 'İlk Adım',
    description: 'Toplamda 100 zikir çek',
    emoji: '🌱',
  ),
  AppBadge(
    id: 'total_1000',
    title: 'Azimli',
    description: 'Toplamda 1.000 zikir çek',
    emoji: '🔥',
  ),
  AppBadge(
    id: 'total_10000',
    title: 'Vakıf',
    description: 'Toplamda 10.000 zikir çek',
    emoji: '🏆',
  ),
  AppBadge(
    id: 'streak_7',
    title: '7 Gün Serisi',
    description: '7 gün üst üste zikir çek',
    emoji: '📿',
  ),
  AppBadge(
    id: 'streak_30',
    title: '30 Gün Serisi',
    description: '30 gün üst üste zikir çek',
    emoji: '🌙',
  ),
  AppBadge(
    id: 'daily_target',
    title: 'Günlük Hedef',
    description: 'Günlük hedefini tamamla',
    emoji: '☀️',
  ),
  AppBadge(
    id: 'weekly_target',
    title: 'Haftalık Hedef',
    description: 'Haftalık hedefini tamamla',
    emoji: '⭐',
  ),
  AppBadge(
    id: 'monthly_target',
    title: 'Aylık Hedef',
    description: 'Aylık hedefini tamamla',
    emoji: '💎',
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
  return earned;
}
