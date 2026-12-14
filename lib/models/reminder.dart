/// Kullanıcının kendi eklediği bir günlük hatırlatma saati — ör. "her gün
/// 07:30'da bildirim gönder". Saf model: UI (TimeOfDay) ve bildirim
/// zamanlama tarafı bunu kendi ihtiyaçlarına göre yorumlar.
class Reminder {
  final String id;
  final int hour;
  final int minute;
  final bool enabled;

  const Reminder({
    required this.id,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  Reminder copyWith({bool? enabled}) => Reminder(
        id: id,
        hour: hour,
        minute: minute,
        enabled: enabled ?? this.enabled,
      );

  /// Sıralama ve karşılaştırma için: gün içindeki dakika sayısı.
  int get minuteOfDay => hour * 60 + minute;

  Map<String, dynamic> toMap() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
      };

  factory Reminder.fromMap(Map map) => Reminder(
        id: map['id'] as String,
        hour: map['hour'] as int,
        minute: map['minute'] as int,
        enabled: map['enabled'] as bool? ?? true,
      );
}
