import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/reminder.dart';
import '../services/notification_service.dart';
import 'locale_provider.dart';
import 'providers.dart';

/// Kullanıcının Ayarlar → Hatırlatmalar'dan ekleyip kaldırdığı günlük
/// hatırlatma saatleri. Her değişiklikte Hive'a kaydedilir ve bildirimler
/// iptal edilip yeniden kurulur.
class RemindersNotifier extends StateNotifier<List<Reminder>> {
  final Ref _ref;

  RemindersNotifier(this._ref) : super(_ref.read(dhikrRepositoryProvider).reminders) {
    // Uygulama her açıldığında (ör. telefon yeniden başlatıldıktan sonra da)
    // mevcut hatırlatmaları yeniden kurmak için.
    _reschedule();
  }

  Future<void> _reschedule() async {
    final lang = _ref.read(languageProvider);
    await NotificationService.instance.rescheduleAll(
      state,
      title: S.t(lang, 'reminderNotifTitle'),
      body: S.t(lang, 'reminderNotifBody'),
    );
    // rescheduleAll() içindeki cancelAll() "hiç çekmediysen hatırlat"
    // bildirimini de siliyor; bu yüzden onu da hemen yeniden kuruyoruz.
    await _ref.read(dhikrRepositoryProvider).resyncInactivityReminder();
  }

  void _persistAndReschedule() {
    _ref.read(dhikrRepositoryProvider).saveReminders(state);
    _reschedule();
  }

  /// Yeni bir hatırlatma ekler. Bildirim izni verilmezse hiçbir şey
  /// eklenmez ve false döner — çağıran taraf buna göre kullanıcıyı
  /// bilgilendirebilir.
  Future<bool> addReminder(int hour, int minute) async {
    final granted = await NotificationService.instance.requestPermission();
    if (!granted) return false;

    final reminder = Reminder(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      hour: hour,
      minute: minute,
    );
    state = [...state, reminder]..sort((a, b) => a.minuteOfDay.compareTo(b.minuteOfDay));
    _persistAndReschedule();
    return true;
  }

  /// Var olan bir hatırlatmanın saatini değiştirir (açık/kapalı durumu
  /// korunur).
  void updateTime(String id, int hour, int minute) {
    state = [
      for (final r in state)
        r.id == id ? Reminder(id: r.id, hour: hour, minute: minute, enabled: r.enabled) : r,
    ]..sort((a, b) => a.minuteOfDay.compareTo(b.minuteOfDay));
    _persistAndReschedule();
  }

  void removeReminder(String id) {
    state = state.where((r) => r.id != id).toList();
    _persistAndReschedule();
  }

  void setEnabled(String id, bool enabled) {
    state = [
      for (final r in state) r.id == id ? r.copyWith(enabled: enabled) : r,
    ];
    _persistAndReschedule();
  }
}

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, List<Reminder>>((ref) {
  return RemindersNotifier(ref);
});
