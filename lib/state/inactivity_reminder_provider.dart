import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Ayarlar → Hatırlatmalar ekranındaki "hiç çekmediysen hatırlat" bölümünün
/// durumu — kullanıcının kendi eklediği sabit saatli [Reminder] listesinden
/// (bkz. [remindersProvider]) ayrı, tek bir ayar: açık/kapalı + saat.
/// Gerçek zamanlama mantığı tamamen [DhikrRepository] içinde
/// (_syncInactivityReminder); bu sınıf sadece UI'ın o duruma reaktif
/// erişip değiştirebilmesi için ince bir sarmalayıcı.
class InactivityReminderSettings {
  final bool enabled;
  final int hour;
  final int minute;

  const InactivityReminderSettings({
    required this.enabled,
    required this.hour,
    required this.minute,
  });
}

class InactivityReminderNotifier extends StateNotifier<InactivityReminderSettings> {
  final Ref _ref;

  InactivityReminderNotifier(this._ref)
      : super(InactivityReminderSettings(
          enabled: _ref.read(dhikrRepositoryProvider).inactivityReminderEnabled,
          hour: _ref.read(dhikrRepositoryProvider).inactivityReminderHour,
          minute: _ref.read(dhikrRepositoryProvider).inactivityReminderMinute,
        ));

  /// Bildirim izni verilmezse ayar değiştirilmez ve false döner, çağıran
  /// taraf kullanıcıyı bilgilendirebilsin diye.
  Future<bool> setEnabled(bool enabled) async {
    final granted = await _ref.read(dhikrRepositoryProvider).setInactivityReminderEnabled(enabled);
    if (granted) {
      state = InactivityReminderSettings(enabled: enabled, hour: state.hour, minute: state.minute);
    }
    return granted;
  }

  Future<void> setTime(int hour, int minute) async {
    await _ref.read(dhikrRepositoryProvider).setInactivityReminderTime(hour, minute);
    state = InactivityReminderSettings(enabled: state.enabled, hour: hour, minute: minute);
  }
}

final inactivityReminderProvider =
    StateNotifierProvider<InactivityReminderNotifier, InactivityReminderSettings>((ref) {
  return InactivityReminderNotifier(ref);
});
