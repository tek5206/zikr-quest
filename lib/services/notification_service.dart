import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder.dart';
import 'reminder_scheduling.dart' as scheduling;

/// Thin wrapper around flutter_local_notifications for the app's single use
/// case: daily repeating "don't forget your dhikr" reminders, at times the
/// user picks themselves in Settings → Reminders. Not exact-alarm based on
/// purpose (a reminder landing a few minutes late is fine, and this avoids
/// Android's special "exact alarm" permission friction).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'daily_reminders';
  static const _channelName = 'Daily reminders';
  static const _channelDescription = 'Daily dhikr reminder notifications';

  /// "Hiç zikir çekmediysen hatırlat" bildirimi için sabit, ayrı bir
  /// notification id — kullanıcının kendi eklediği hatırlatmalardan
  /// (bkz. [_notificationIdFor], reminder id'sinin hash'inden türetiliyor)
  /// bağımsız, hep aynı tek bildirimi iptal edip yeniden kurabilmek için.
  static const _inactivityNotificationId = 987654321;

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      // Tanınmayan/desteklenmeyen bölge adı: yerel saat dilimi ayarlanamazsa
      // varsayılana (UTC) düşülür — en kötü ihtimalle hatırlatma birkaç
      // saat kayar, hiç çalışmamasından iyidir.
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  /// Bildirim gösterme izni ister (Android 13+, iOS). İzin verilip
  /// verilmediğini döner; platformun izin istemeye ihtiyacı yoksa (ör. eski
  /// Android) true kabul edilir.
  Future<bool> requestPermission() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final iosImpl = _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

    var granted = true;
    if (androidImpl != null) {
      granted = await androidImpl.requestNotificationsPermission() ?? true;
    }
    if (iosImpl != null) {
      final iosGranted = await iosImpl.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      granted = granted && (iosGranted ?? true);
    }
    return granted;
  }

  int _notificationIdFor(String reminderId) => scheduling.notificationIdFor(reminderId);

  /// Tüm hatırlatmaları iptal edip, etkin olanları yeniden kurar. Hatırlatma
  /// listesi her değiştiğinde ve uygulama her açılışında çağrılır (ör.
  /// telefon yeniden başlatıldıktan sonra kaybolan zamanlayıcıları
  /// onarmak için).
  Future<void> rescheduleAll(
    List<Reminder> reminders, {
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.cancelAll();
    for (final reminder in reminders.where((r) => r.enabled)) {
      await _schedule(reminder, title: title, body: body);
    }
  }

  Future<void> _schedule(
    Reminder reminder, {
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    final next = scheduling.nextFireTime(reminder, now);
    final scheduled = tz.TZDateTime(
      tz.local,
      next.year,
      next.month,
      next.day,
      next.hour,
      next.minute,
    );

    await _plugin.zonedSchedule(
      _notificationIdFor(reminder.id),
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// "O gün hiç zikir çekmediysen" hatırlatması — kullanıcının kendi
  /// eklediği (günlük TEKRARLI) hatırlatmaların aksine bu TEK SEFERLİK bir
  /// bildirim: her gün [DhikrRepository._syncInactivityReminder] tarafından
  /// yeniden hesaplanıp kuruluyor. Kullanıcı o gün bir zikir çekerse çağıran
  /// taraf bunu iptal edip ertesi güne kaydırıyor; hiç çekmezse bildirim
  /// zaten planlandığı gibi (olduğu gibi) gösteriliyor. Bu yüzden burada
  /// `matchDateTimeComponents` KULLANILMIYOR — o, OS'un kendi başına her gün
  /// koşulsuz tekrarlamasına yol açar, ki tam önlemeye çalıştığımız şey bu.
  Future<void> scheduleInactivityReminder(
    DateTime target, {
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.zonedSchedule(
      _inactivityNotificationId,
      title,
      body,
      tz.TZDateTime.from(target, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelInactivityReminder() async {
    await init();
    await _plugin.cancel(_inactivityNotificationId);
  }
}
