/// Kullanıcının günlük/haftalık/aylık zikir hedefleri (toplam zikir adedi,
/// tüm zikir türleri birleşik sayılır).
class GoalTargets {
  final int dailyTarget;
  final int weeklyTarget;
  final int monthlyTarget;

  const GoalTargets({
    this.dailyTarget = 100,
    this.weeklyTarget = 700,
    this.monthlyTarget = 3000,
  });

  GoalTargets copyWith({
    int? dailyTarget,
    int? weeklyTarget,
    int? monthlyTarget,
  }) {
    return GoalTargets(
      dailyTarget: dailyTarget ?? this.dailyTarget,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
    );
  }

  Map<String, dynamic> toMap() => {
        'dailyTarget': dailyTarget,
        'weeklyTarget': weeklyTarget,
        'monthlyTarget': monthlyTarget,
      };

  factory GoalTargets.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const GoalTargets();
    return GoalTargets(
      dailyTarget: (map['dailyTarget'] as num?)?.toInt() ?? 100,
      weeklyTarget: (map['weeklyTarget'] as num?)?.toInt() ?? 700,
      monthlyTarget: (map['monthlyTarget'] as num?)?.toInt() ?? 3000,
    );
  }
}
