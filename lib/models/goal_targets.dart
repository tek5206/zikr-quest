/// Kullanıcının günlük/haftalık/aylık zikir hedefleri (toplam zikir adedi,
/// tüm zikir türleri birleşik sayılır) ve isteğe bağlı olarak zikir bazında
/// (tek bir zikrin kendi günlük hedefi) belirlenen hedefler.
class GoalTargets {
  final int dailyTarget;
  final int weeklyTarget;
  final int monthlyTarget;

  /// dhikrId -> o zikrin günlük hedefi. Bir zikir burada yoksa, o zikir için
  /// ayrı bir hedef belirlenmemiş demektir (sadece genel günlük/haftalık/
  /// aylık toplam hedefler geçerli olur).
  final Map<String, int> dhikrTargets;

  const GoalTargets({
    this.dailyTarget = 100,
    this.weeklyTarget = 700,
    this.monthlyTarget = 3000,
    this.dhikrTargets = const {},
  });

  GoalTargets copyWith({
    int? dailyTarget,
    int? weeklyTarget,
    int? monthlyTarget,
    Map<String, int>? dhikrTargets,
  }) {
    return GoalTargets(
      dailyTarget: dailyTarget ?? this.dailyTarget,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
      dhikrTargets: dhikrTargets ?? this.dhikrTargets,
    );
  }

  /// Returns a copy with [dhikrId]'s per-dhikr target set to [target], or
  /// removed entirely when [target] is null or <= 0.
  GoalTargets withDhikrTarget(String dhikrId, int? target) {
    final updated = Map<String, int>.from(dhikrTargets);
    if (target == null || target <= 0) {
      updated.remove(dhikrId);
    } else {
      updated[dhikrId] = target;
    }
    return copyWith(dhikrTargets: updated);
  }

  Map<String, dynamic> toMap() => {
        'dailyTarget': dailyTarget,
        'weeklyTarget': weeklyTarget,
        'monthlyTarget': monthlyTarget,
        'dhikrTargets': dhikrTargets,
      };

  factory GoalTargets.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const GoalTargets();
    final rawDhikrTargets = map['dhikrTargets'] as Map<String, dynamic>?;
    return GoalTargets(
      dailyTarget: (map['dailyTarget'] as num?)?.toInt() ?? 100,
      weeklyTarget: (map['weeklyTarget'] as num?)?.toInt() ?? 700,
      monthlyTarget: (map['monthlyTarget'] as num?)?.toInt() ?? 3000,
      dhikrTargets: rawDhikrTargets == null
          ? const {}
          : rawDhikrTargets.map(
              (key, value) => MapEntry(key, (value as num).toInt()),
            ),
    );
  }
}
