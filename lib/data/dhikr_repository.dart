import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/divine_name.dart';
import '../models/prayer_settings.dart';
import '../models/reminder.dart';
import '../services/notification_service.dart';

/// Tüm kalıcı veriyi tek bir yerden yöneten basit depo.
///
/// Hive kullanılıyor çünkü: tamamen offline, kurulumu kolay, build_runner
/// code-gen gerektirmeden (adapter yazmadan) ham Map tutabiliyoruz.
/// Üç kutu (box) var:
///  - progressBox: her zikir için TOPLAM sayaç ("estagfirullah" -> 4521)
///  - dailyBox: gün bazlı sayaç ("estagfirullah_2026-12-07" -> 120)
///  - metaBox: seri (streak) ve ayarlar ("currentStreak", "lastActiveDate", ...)
class DhikrRepository {
  static const _progressBoxName = 'zq_progress';
  static const _dailyBoxName = 'zq_daily';
  static const _metaBoxName = 'zq_meta';
  static const _prayerBoxName = 'zq_prayer_tracking';

  late final Box<int> progressBox;
  late final Box<int> dailyBox;
  late final Box _metaBox;
  late final Box<bool> _prayerBox;

  static final _dayFormat = DateFormat('yyyy-MM-dd');

  /// iOS tarafında ana uygulama ile widget extension'ının aynı verileri
  /// paylaşabilmesi için kullandığı App Group kimliği. Bu kimlik Xcode'da
  /// hem Runner hem de widget extension hedefinin "Signing & Capabilities"
  /// sekmesinde App Groups özelliğine BİREBİR AYNI şekilde eklenmeli
  /// (bkz. README'deki iOS kurulum adımları). Android'de karşılığı yok,
  /// setAppGroupId çağrısı o platformda zaten no-op.
  static const _iosAppGroupId = 'group.com.enes.zikrquest.zikrQuest.widget';

  Future<void> init() async {
    await Hive.initFlutter();
    progressBox = await Hive.openBox<int>(_progressBoxName);
    dailyBox = await Hive.openBox<int>(_dailyBoxName);
    _metaBox = await Hive.openBox(_metaBoxName);
    _prayerBox = await Hive.openBox<bool>(_prayerBoxName);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // try/catch + timeout: widget extension hedefi henüz doğru
      // kurulmamışsa (App Group eksik/yanlış ya da native taraf plugin'i
      // kayıt etmemişse) bu native çağrı hiç yanıt vermeyip await'i
      // sonsuza kadar bekletebilir — bu da ilk frame'in hiç çizilmemesine
      // (uygulamanın açılış ekranında donmasına) yol açar. Bir zaman
      // aşımıyla bu riski ortadan kaldırıyoruz; uygulamanın geri kalanı
      // widget verisi senkronize olmasa bile normal çalışmaya devam eder.
      try {
        await HomeWidget.setAppGroupId(_iosAppGroupId)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    // Uygulama her açıldığında ana ekran widget'ını da güncel veriyle
    // senkronize et (ör. widget telefona yeni eklendiğinde veya gece
    // yarısını geçip "bugün" sıfırlandığında doğru değeri göstersin diye).
    await _syncHomeWidget();
    // Uygulama her açıldığında (ör. birkaç gündür hiç açılmamışsa da)
    // "hiç çekmediysen hatırlat" bildirimini güncel duruma göre yeniden
    // hesaplayıp kurar.
    await _syncInactivityReminder();
  }

  /// En son hangi zikrin sayıldığı — ana ekran widget'ına dokunulduğunda
  /// uygulamanın hangi sayaç ekranına açılacağını belirlemek için kullanılır.
  String? get lastActiveDhikrId => _metaBox.get('lastActiveDhikrId') as String?;

  /// Ana ekran widget'ının verisini (bugünkü toplam + güncel seri) native
  /// tarafa yazar ve widget'ı yeniden çizmesi için uyarır. Android'de ve
  /// (App Group + widget extension kurulduktan sonra) iOS'ta çalışır;
  /// başka platformlarda sessizce atlanır. Widget henüz eklenmemiş olsa
  /// bile home_widget çağrıları hata fırlatmaz, ama olası bir
  /// platform-kanalı sorunu (native taraf yanıt vermezse await sonsuza
  /// kadar bekleyip uygulamanın geri kalanını bloke edebilir) uygulamanın
  /// ana akışını bozmasın diye try/catch + zaman aşımıyla sarılıyor.
  Future<void> _syncHomeWidget() async {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    const timeout = Duration(seconds: 3);
    try {
      // Widget metinleri (ör. "BUGÜN" / "Toplam") native tarafta sabit
      // yazılmak yerine, uygulamanın o anki dil tercihine göre buradan
      // hazır-çevrilmiş string olarak gönderiliyor; böylece kullanıcı
      // uygulama içi dili değiştirdiğinde widget da bir sonraki
      // senkronizasyonda (uygulama açılışı veya yeni dokunuş) güncellenir.
      final lang = AppLanguage.fromCode(languageCode);
      await HomeWidget.saveWidgetData<String>('label_today', S.t(lang, 'today'))
          .timeout(timeout);
      await HomeWidget.saveWidgetData<String>('label_total', S.t(lang, 'total'))
          .timeout(timeout);
      await HomeWidget.saveWidgetData<String>('today_count', todayTotalAll.toString())
          .timeout(timeout);
      await HomeWidget.saveWidgetData<String>('total_count', totalAllTime.toString())
          .timeout(timeout);
      await HomeWidget.saveWidgetData<String>('current_streak', currentStreak.toString())
          .timeout(timeout);
      await HomeWidget.updateWidget(
        androidName: 'ZikrHomeWidgetProvider',
        iOSName: 'ZikrHomeWidget',
      ).timeout(timeout);
    } catch (_) {
      // Widget henüz eklenmemiş, platform kanalı hazır değil olabilir ya da
      // zaman aşımına uğradı; bu durumda sessizce yok sayıyoruz.
    }
  }

  // ---- "Hiç çekmediysen hatırlat" (inactivity reminder) ----
  //
  // Kullanıcının Ayarlar → Hatırlatmalar'dan ekleyip kaldırdığı sabit saatli
  // hatırlatmaların (bkz. [Reminder]/[NotificationService.rescheduleAll],
  // OS tarafında HER GÜN koşulsuz tekrarlanan bildirimler) aksine bu TEK bir
  // ayardır: varsayılan AÇIK, varsayılan saat 21:00. Mantığı basit ve
  // tamamen yerel/pilin dostu tutmak için OS'un "her gün tekrarla" özelliğini
  // KULLANMIYORUZ — onun yerine her zikir çekişte ve her uygulama
  // açılışında TEK SEFERLİK bir bildirimi yeniden hesaplayıp kuruyoruz:
  //   - Bugün zaten en az bir zikir çekildiyse → bildirime gerek yok,
  //     YARININ aynı saatine kurulur (yarın da unutursa diye).
  //   - Bugün hiç çekilmediyse ve seçilen saat henüz geçmediyse → bugünün
  //     o saatine kurulur; saat geçtiyse → yarının aynı saatine kurulur.
  // Böylece kullanıcı o gün zaten zikir çektiyse bildirim hiç görünmez
  // (sessizce ertelenir), çekmediyse tam planlandığı gibi gösterilir —
  // arka planda sürekli çalışan bir kontrol mekanizması gerekmeden.

  bool get inactivityReminderEnabled =>
      _metaBox.get('inactivityReminderEnabled', defaultValue: true) as bool;

  int get inactivityReminderHour =>
      _metaBox.get('inactivityReminderHour', defaultValue: 21) as int;

  int get inactivityReminderMinute =>
      _metaBox.get('inactivityReminderMinute', defaultValue: 0) as int;

  /// Açar/kapatır. Açarken bildirim izni istenir; izin verilmezse ayar
  /// değiştirilmez ve false döner (çağıran taraf kullanıcıyı bilgilendirsin
  /// diye) — [RemindersNotifier.addReminder] ile aynı desen.
  Future<bool> setInactivityReminderEnabled(bool enabled) async {
    if (enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return false;
    }
    await _metaBox.put('inactivityReminderEnabled', enabled);
    await _syncInactivityReminder();
    return true;
  }

  Future<void> setInactivityReminderTime(int hour, int minute) async {
    await _metaBox.put('inactivityReminderHour', hour);
    await _metaBox.put('inactivityReminderMinute', minute);
    await _syncInactivityReminder();
  }

  /// Kullanıcının kendi eklediği sabit hatırlatmalar değiştiğinde
  /// [NotificationService.rescheduleAll] tüm bildirimleri (bu dahil)
  /// `cancelAll()` ile sıfırlayıp yeniden kuruyor — bu yüzden
  /// [RemindersNotifier] her reschedule'dan sonra bunu da çağırmalı.
  Future<void> resyncInactivityReminder() => _syncInactivityReminder();

  Future<void> _syncInactivityReminder() async {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    if (!inactivityReminderEnabled) {
      try {
        await NotificationService.instance
            .cancelInactivityReminder()
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
      return;
    }
    try {
      final hour = inactivityReminderHour;
      final minute = inactivityReminderMinute;
      final now = DateTime.now();
      final DateTime target;
      if (todayTotalAll > 0) {
        // Bugün zaten çekilmiş — yarının aynı saatine kur.
        final tomorrow = now.add(const Duration(days: 1));
        target = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, hour, minute);
      } else {
        final todayAt = DateTime(now.year, now.month, now.day, hour, minute);
        if (todayAt.isAfter(now)) {
          target = todayAt;
        } else {
          final tomorrow = now.add(const Duration(days: 1));
          target = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, hour, minute);
        }
      }
      final lang = AppLanguage.fromCode(languageCode);
      await NotificationService.instance
          .scheduleInactivityReminder(
            target,
            title: S.t(lang, 'inactivityReminderTitle'),
            body: S.t(lang, 'inactivityReminderBody'),
          )
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // Bildirim izni yok, platform kanalı hazır değil ya da zaman aşımı —
      // sessizce yok say; bir sonraki senkronizasyonda tekrar denenecek.
    }
  }

  String _todayKey(String dhikrId) =>
      '${dhikrId}_${_dayFormat.format(DateTime.now())}';

  int totalFor(String dhikrId) => progressBox.get(dhikrId, defaultValue: 0)!;

  int todayFor(String dhikrId) => dailyBox.get(_todayKey(dhikrId), defaultValue: 0)!;

  /// Sayaca [amount] kadar ekler (varsayılan 1) ve seriyi günceller.
  /// Geri dönüş: güncel toplam sayı.
  Future<int> increment(String dhikrId, {int amount = 1}) async {
    final newTotal = totalFor(dhikrId) + amount;
    final newToday = todayFor(dhikrId) + amount;
    await progressBox.put(dhikrId, newTotal);
    await dailyBox.put(_todayKey(dhikrId), newToday);
    await _metaBox.put('lastActiveDhikrId', dhikrId);
    await _touchStreak();
    await _syncHomeWidget();
    // Bugün en az bir zikir çekildi; "hiç çekmediysen hatırlat" bildirimini
    // bu bilgiye göre yeniden hesapla (artık bugün için gerek kalmadı,
    // yarının aynı saatine kayar).
    await _syncInactivityReminder();
    return newTotal;
  }

  Future<void> resetToday(String dhikrId) async {
    await dailyBox.put(_todayKey(dhikrId), 0);
  }

  /// The counter-screen "Değiştir" target the user last picked for this
  /// dhikr (33/99/100/custom), persisted locally so it survives leaving
  /// and re-entering the counter — unlike [CounterState] itself, which is
  /// only in-memory and resets to [Dhikr.defaultTarget] on every fresh
  /// visit. Null if the user never changed it, in which case the counter
  /// falls back to the dhikr's own default. Separate from the cloud-synced
  /// per-dhikr *daily goal* (GoalTargets/targetsProvider) shown as a badge
  /// on the dhikr list — that's a different concept and needs sign-in;
  /// this one is purely local and works for guests too.
  int? customTargetFor(String dhikrId) =>
      _metaBox.get('customTarget_$dhikrId') as int?;

  Future<void> setCustomTarget(String dhikrId, int target) async {
    await _metaBox.put('customTarget_$dhikrId', target);
  }

  /// Applies [delta] (can be negative) to both the all-time total and
  /// today's count for [dhikrId], clamped so neither goes below zero.
  /// Used to manually correct a miscount (e.g. an accidental extra tap),
  /// without touching the streak.
  Future<void> adjustCount(String dhikrId, int delta) async {
    final newTotal = (totalFor(dhikrId) + delta).clamp(0, 1 << 31);
    final newToday = (todayFor(dhikrId) + delta).clamp(0, 1 << 31);
    await progressBox.put(dhikrId, newTotal);
    await dailyBox.put(_todayKey(dhikrId), newToday);
    await _syncHomeWidget();
  }

  // ---- Toplu istatistikler (tüm zikirler birleşik, hedef/rozet takibi için) ----

  /// Şimdiye kadar çekilen TÜM zikirlerin toplamı (tüm zikir türleri dahil).
  int get totalAllTime {
    var sum = 0;
    for (final d in allDhikrs) {
      sum += totalFor(d.id);
    }
    return sum;
  }

  /// Verilen [date] gününde (tüm zikir türleri birleşik) çekilen toplam.
  int totalForAllOn(DateTime date) {
    final key = _dayFormat.format(date);
    var sum = 0;
    for (final d in allDhikrs) {
      sum += dailyBox.get('${d.id}_$key', defaultValue: 0)!;
    }
    return sum;
  }

  int get todayTotalAll => totalForAllOn(DateTime.now());

  /// Son 7 gün (bugün dahil) toplamı.
  int get weekTotalAll {
    final now = DateTime.now();
    var sum = 0;
    for (var i = 0; i < 7; i++) {
      sum += totalForAllOn(now.subtract(Duration(days: i)));
    }
    return sum;
  }

  /// Ondan önceki 7 günün (8-14 gün önce) toplamı — haftalık değişim
  /// yüzdesini hesaplamak için kullanılır.
  int get previousWeekTotalAll {
    final now = DateTime.now();
    var sum = 0;
    for (var i = 7; i < 14; i++) {
      sum += totalForAllOn(now.subtract(Duration(days: i)));
    }
    return sum;
  }

  /// İçinde bulunulan takvim ayının bugüne kadarki toplamı.
  int get monthTotalAll {
    final now = DateTime.now();
    var sum = 0;
    for (var day = 1; day <= now.day; day++) {
      sum += totalForAllOn(DateTime(now.year, now.month, day));
    }
    return sum;
  }

  // ---- Analiz grafikleri için zaman serileri ----

  /// Son [days] günün (bugün dahil) her biri için (tüm zikirler birleşik)
  /// toplamı, en eskiden en yeniye sıralı (son eleman bugün).
  List<int> dailyTotalsSeries({int days = 7}) {
    final now = DateTime.now();
    return [
      for (var i = days - 1; i >= 0; i--) totalForAllOn(now.subtract(Duration(days: i))),
    ];
  }

  /// Son [weeks] adet 7 günlük dilimin her birinin toplamı, en eskiden en
  /// yeniye sıralı (son eleman, bugünle biten son 7 gün).
  List<int> weeklyTotalsSeries({int weeks = 8}) {
    final now = DateTime.now();
    final result = <int>[];
    for (var w = weeks - 1; w >= 0; w--) {
      var sum = 0;
      for (var d = 0; d < 7; d++) {
        sum += totalForAllOn(now.subtract(Duration(days: w * 7 + d)));
      }
      result.add(sum);
    }
    return result;
  }

  static int _daysInMonth(int year, int month) {
    final firstOfNextMonth =
        (month == 12) ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1);
    return firstOfNextMonth.subtract(const Duration(days: 1)).day;
  }

  /// Son [months] takvim ayının her birinin toplamı, en eskiden en yeniye
  /// sıralı (son eleman içinde bulunulan ay, bugüne kadar). Geçmiş aylar
  /// tam ay olarak, içinde bulunulan ay ise bugüne kadar sayılır.
  List<int> monthlyTotalsSeries({int months = 6}) {
    final now = DateTime.now();
    final result = <int>[];
    for (var m = months - 1; m >= 0; m--) {
      final target = DateTime(now.year, now.month - m, 1);
      final isCurrentMonth = target.year == now.year && target.month == now.month;
      final lastDay = isCurrentMonth ? now.day : _daysInMonth(target.year, target.month);
      var sum = 0;
      for (var day = 1; day <= lastDay; day++) {
        sum += totalForAllOn(DateTime(target.year, target.month, day));
      }
      result.add(sum);
    }
    return result;
  }

  /// En çok çekilen ilk [topN] zikir (null ise hepsi), toplam sayısına göre
  /// azalan sırada (hiç çekilmemiş olanlar listeye girmez).
  List<MapEntry<String, int>> topDhikrTotals({int? topN = 5}) {
    final entries = _countedDescending(totalFor);
    return topN == null ? entries : entries.take(topN).toList();
  }

  /// Bugün çekilen zikirler, sayısına göre azalan sırada.
  List<MapEntry<String, int>> todayDhikrTotals() => _countedDescending(todayFor);

  List<MapEntry<String, int>> _countedDescending(int Function(String id) countOf) => [
        for (final d in allDhikrs) MapEntry(d.id, countOf(d.id)),
      ].where((e) => e.value > 0).toList()
        ..sort((a, b) => b.value.compareTo(a.value));

  /// Tek bir zikrin son [days] gündeki (bugün dahil) sayıları, en eskiden en
  /// yeniye sıralı.
  List<int> dailySeriesFor(String dhikrId, {int days = 7}) {
    final now = DateTime.now();
    return [
      for (var i = days - 1; i >= 0; i--)
        dailyBox.get(
          '${dhikrId}_${_dayFormat.format(DateTime(now.year, now.month, now.day - i))}',
          defaultValue: 0,
        )!,
    ];
  }

  /// En az bir zikir çekilmiş olan farklı günlerin sayısı (tüm zaman).
  int get activeDaysCount {
    final activeDates = <String>{};
    for (final key in dailyBox.keys) {
      final k = key as String;
      final idx = k.lastIndexOf('_');
      if (idx == -1) continue;
      final value = dailyBox.get(k, defaultValue: 0)!;
      if (value > 0) activeDates.add(k.substring(idx + 1));
    }
    return activeDates.length;
  }

  // ---- Seri (streak) ----

  int get currentStreak => _metaBox.get('currentStreak', defaultValue: 0) as int;
  int get longestStreak => _metaBox.get('longestStreak', defaultValue: 0) as int;
  String? get lastActiveDate => _metaBox.get('lastActiveDate') as String?;

  Future<void> _touchStreak() async {
    final today = _dayFormat.format(DateTime.now());
    final last = lastActiveDate;
    if (last == today) return; // bugün zaten işlendi

    int newStreak;
    if (last == null) {
      newStreak = 1;
    } else {
      final yesterday =
          _dayFormat.format(DateTime.now().subtract(const Duration(days: 1)));
      newStreak = (last == yesterday) ? currentStreak + 1 : 1;
    }

    await _metaBox.put('currentStreak', newStreak);
    await _metaBox.put('lastActiveDate', today);
    if (newStreak > longestStreak) {
      await _metaBox.put('longestStreak', newStreak);
    }
  }

  // ---- Ayarlar ----

  bool get soundEnabled => _metaBox.get('soundEnabled', defaultValue: true) as bool;
  bool get hapticEnabled => _metaBox.get('hapticEnabled', defaultValue: true) as bool;

  Future<void> setSoundEnabled(bool value) => _metaBox.put('soundEnabled', value);
  Future<void> setHapticEnabled(bool value) => _metaBox.put('hapticEnabled', value);

  // ---- Özel (kullanıcı tanımlı) zikirler ----

  /// Kullanıcının kendi oluşturduğu zikirler — [builtInDhikrs]'e ek olarak
  /// katalogda görünürler. `id` her zaman `custom_` ile başlar, böylece
  /// yerleşik zikirlerle asla çakışmaz.
  List<Dhikr> get customDhikrs {
    final raw =
        (_metaBox.get('customDhikrs', defaultValue: const <Map>[]) as List).cast<Map>();
    return raw.map(_customDhikrFromMap).toList();
  }

  /// Yerleşik + kullanıcı tanımlı + Allah'ın 99 ismi — toplu istatistikler
  /// (toplam, günlük/haftalık/aylık seriler, en çok çekilenler) bu listeyi
  /// kullanır, böylece özel bir zikir ya da bir isim de tüm sayımlara dahil
  /// olur. 99 isim burada yoksa, sadece onlardan çekilen bir zikir toplam
  /// sayıya/"en çok çekilen" listesine hiç girmiyordu.
  List<Dhikr> get allDhikrs =>
      [...builtInDhikrs, ...customDhikrs, ...divineNames.map((n) => n.toDhikr())];

  static List<int> _presetsFor(int target) {
    final set = <int>{if (target > 0) target, 33, 100};
    final list = set.toList()..sort();
    return list.take(3).toList();
  }

  Map<String, dynamic> _customDhikrToMap(Dhikr d) => {
        'id': d.id,
        'arabic': d.arabic,
        'transliteration': d.transliteration,
        'meaning': d.meaning,
        'targetPresets': d.targetPresets,
        'defaultTarget': d.defaultTarget,
      };

  Dhikr _customDhikrFromMap(Map m) => Dhikr(
        // Unlike the fields below, degrades instead of throwing if a
        // future format ever wrote a custom-dhikr map without an id
        // (e.g. a corrupted/partial Hive write) rather than crashing the
        // whole dhikr list over one bad entry.
        id: (m['id'] as String?) ?? 'custom_unknown',
        arabic: (m['arabic'] as String?) ?? '',
        transliteration: (m['transliteration'] as String?) ?? '',
        meaning: (m['meaning'] as String?) ?? '',
        targetPresets: ((m['targetPresets'] as List?) ?? const [33, 100, 1000]).cast<int>(),
        defaultTarget: (m['defaultTarget'] as int?) ?? 33,
      );

  /// Yeni bir özel zikir ekler ve onu geri döndürür.
  Future<Dhikr> addCustomDhikr({
    required String transliteration,
    required String meaning,
    String arabic = '',
    required int defaultTarget,
  }) async {
    final id = 'custom_${DateTime.now().microsecondsSinceEpoch}';
    final dhikr = Dhikr(
      id: id,
      arabic: arabic.trim().isEmpty ? transliteration.trim() : arabic.trim(),
      transliteration: transliteration.trim(),
      meaning: meaning.trim(),
      targetPresets: _presetsFor(defaultTarget),
      defaultTarget: defaultTarget,
    );
    final current = customDhikrs.map(_customDhikrToMap).toList()
      ..add(_customDhikrToMap(dhikr));
    await _metaBox.put('customDhikrs', current);
    return dhikr;
  }

  /// Bir özel zikri; kaydını, bugünkü sayacını ve favori durumunu birlikte
  /// kaldırır. Yerleşik zikirler üzerinde çağrılması no-op'tur (listede
  /// bulunamaz).
  Future<void> deleteCustomDhikr(String id) async {
    final current = customDhikrs.where((d) => d.id != id).map(_customDhikrToMap).toList();
    await _metaBox.put('customDhikrs', current);

    await progressBox.delete(id);
    final dailyKeysToRemove =
        dailyBox.keys.map((k) => k as String).where((k) => k.startsWith('${id}_')).toList();
    for (final key in dailyKeysToRemove) {
      await dailyBox.delete(key);
    }
    if (isFavorite(id)) await toggleFavorite(id);
  }

  // ---- Favoriler (favorites) ----

  List<String> get favoriteDhikrIds =>
      (_metaBox.get('favoriteDhikrIds', defaultValue: const <String>[]) as List)
          .cast<String>();

  bool isFavorite(String dhikrId) => favoriteDhikrIds.contains(dhikrId);

  Future<void> toggleFavorite(String dhikrId) async {
    final current = favoriteDhikrIds.toList();
    if (current.contains(dhikrId)) {
      current.remove(dhikrId);
    } else {
      current.add(dhikrId);
    }
    await _metaBox.put('favoriteDhikrIds', current);
  }

  // ---- Dil (language) ----

  /// Persisted UI language code (e.g. 'en', 'tr', 'ar', 'es', 'bn', 'hi').
  /// Null means "not chosen yet" (app falls back to device locale / English).
  String? get languageCode => _metaBox.get('languageCode') as String?;

  Future<void> setLanguageCode(String code) async {
    await _metaBox.put('languageCode', code);
    // Widget metinleri ("BUGÜN"/"Toplam" vb.) dile göre gönderildiği için,
    // kullanıcı uygulama içi dili değiştirir değiştirmez widget'ı da hemen
    // senkronize et — bir sonraki zikir dokunuşunu beklemesin.
    await _syncHomeWidget();
    // "Hiç çekmediysen hatırlat" bildiriminin başlık/metni de dile göre
    // gönderildiği için, zaten kurulu olan bildirimi yeni dildeki
    // metinlerle yeniden planla.
    await _syncInactivityReminder();
  }

  // ---- Görünüm (theme mode) ----

  /// Persisted theme mode preference: 'system', 'light' or 'dark'.
  /// Null means "not chosen yet" (app falls back to the device setting).
  String? get themeModeCode => _metaBox.get('themeMode') as String?;

  Future<void> setThemeModeCode(String code) => _metaBox.put('themeMode', code);

  // ---- Tespih boncuğu deseni (bead skin) ----

  /// Persisted bead-skin choice (a [BeadSkin]'s stable `.code`) for the
  /// counter screen's tasbih ring — a country flag or mosque photo "worn"
  /// on every bead, or null for the original colored glass beads.
  String? get beadSkinCode => _metaBox.get('beadSkin') as String?;

  Future<void> setBeadSkinCode(String code) => _metaBox.put('beadSkin', code);

  /// Kullanıcı premium boncuk temalarını (bkz. [BeadSkinX.isPremium]) açan
  /// "Destekle" satın alımını yaptı mı — varsayılan false. Gerçek satın
  /// alma akışı (in_app_purchase) kurulduğunda, başarılı bir satın alma ya
  /// da "Satın alımları geri yükle" sonrasında bu true'ya çekilecek.
  bool get hasPremiumBeadSkins => _metaBox.get('hasPremiumBeadSkins', defaultValue: false) as bool;

  Future<void> setHasPremiumBeadSkins(bool value) => _metaBox.put('hasPremiumBeadSkins', value);

  /// Which premium plan (if any) is on file — 'none', 'monthly', 'annual'
  /// or 'lifetime' (see [PremiumPlan] in purchase_service.dart). Kept
  /// separate from the legacy [hasPremiumBeadSkins] flag so a supporter
  /// from before Monthly/Annual/Lifetime existed (who only ever has that
  /// flag set, with this left at its default) keeps their premium status
  /// with no migration needed — [PremiumUnlockNotifier] treats that
  /// specific combination as lifetime.
  String get premiumPlanCode => _metaBox.get('premiumPlanCode', defaultValue: 'none') as String;

  Future<void> setPremiumPlanCode(String code) => _metaBox.put('premiumPlanCode', code);

  /// For a Monthly/Annual plan only (null otherwise): the client-side
  /// estimated date the current subscription period runs out. This app has
  /// no server-side receipt verification (see purchase_service.dart), so
  /// it's a device-clock approximation set on every purchase/restore/
  /// renewal event, not a date read from the store itself.
  DateTime? get premiumExpiry {
    final millis = _metaBox.get('premiumExpiryMillis') as int?;
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setPremiumExpiry(DateTime? expiry) =>
      _metaBox.put('premiumExpiryMillis', expiry?.millisecondsSinceEpoch);

  // ---- Hatırlatmalar (reminders) ----

  /// Kullanıcının eklediği günlük hatırlatma saatleri, en erkenden en geç
  /// olana sıralı.
  List<Reminder> get reminders {
    final raw = (_metaBox.get('reminders', defaultValue: const <Map>[]) as List)
        .cast<Map>();
    final list = raw.map(Reminder.fromMap).toList()
      ..sort((a, b) => a.minuteOfDay.compareTo(b.minuteOfDay));
    return list;
  }

  Future<void> saveReminders(List<Reminder> reminders) =>
      _metaBox.put('reminders', reminders.map((r) => r.toMap()).toList());

  // ---- Namaz vakitleri (şehir, hesaplama yöntemi, düzeltmeler) ----

  /// Varsayılan ayarlar (hepsi "otomatik") kullanıcı bir şey değiştirene
  /// kadar geçerli; şehir de seçilene kadar null kalır ve cihazın saat
  /// diliminden tahmin edilir (bkz. prayer_times_providers.dart).
  PrayerSettings get prayerSettings {
    final raw = _metaBox.get('prayerSettings');
    return raw is Map ? PrayerSettings.fromMap(raw) : const PrayerSettings();
  }

  Future<void> savePrayerSettings(PrayerSettings settings) =>
      _metaBox.put('prayerSettings', settings.toMap());

  // ---- Namaz takibi (vakit + nafile) ----
  //
  // Sadece istisnalar saklanır, her şey varsayılan olarak "kılındı" kabul
  // edilir: bir vakit namazı ancak açıkça "kaçırdım" diye işaretlenirse
  // kayıt altına alınır (ve sonra "kaza kıldım" ile kapatılabilir). Nafile
  // namazlar tam tersi — varsayılan "kılınmadı", kullanıcı işaretlerse
  // kayıt edilir. Bu yüzden hem günlük hem de toplu arama (kaza hatırlatma
  // sayısı) için tek bir Box yeterli; sadece üç farklı anahtar öneki var.

  static String _dateKey(DateTime date) => _dayFormat.format(date);
  static String _missedKey(DateTime date, String vakitId) =>
      'missed_${_dateKey(date)}_$vakitId';
  static String _qadaKey(DateTime date, String vakitId) =>
      'qada_${_dateKey(date)}_$vakitId';
  static String _nafileKey(DateTime date, String nafileId) =>
      'nafiledone_${_dateKey(date)}_$nafileId';

  bool isPrayerMissed(DateTime date, String vakitId) =>
      _prayerBox.get(_missedKey(date, vakitId), defaultValue: false)!;

  Future<void> setPrayerMissed(DateTime date, String vakitId, bool missed) async {
    if (missed) {
      await _prayerBox.put(_missedKey(date, vakitId), true);
    } else {
      // Kılındı olarak işaretlemek, varsa kaza kaydını da temizler —
      // kaçırılmamış bir namazın kazası olmaz.
      await _prayerBox.delete(_missedKey(date, vakitId));
      await _prayerBox.delete(_qadaKey(date, vakitId));
    }
  }

  bool isQadaDone(DateTime date, String vakitId) =>
      _prayerBox.get(_qadaKey(date, vakitId), defaultValue: false)!;

  Future<void> setQadaDone(DateTime date, String vakitId, bool done) async {
    if (done) {
      await _prayerBox.put(_qadaKey(date, vakitId), true);
    } else {
      await _prayerBox.delete(_qadaKey(date, vakitId));
    }
  }

  bool isNafileDone(DateTime date, String nafileId) =>
      _prayerBox.get(_nafileKey(date, nafileId), defaultValue: false)!;

  Future<void> setNafileDone(DateTime date, String nafileId, bool done) async {
    if (done) {
      await _prayerBox.put(_nafileKey(date, nafileId), true);
    } else {
      await _prayerBox.delete(_nafileKey(date, nafileId));
    }
  }

  /// How many distinct nafile prayers were marked done on each of the last
  /// [days] days (today included), oldest first — last element is today.
  /// Feeds the Statistics screen's weekly nafile chart, mirroring
  /// [dailyTotalsSeries]'s own day-by-day shape.
  List<int> nafileDailyTotalsSeries({int days = 7}) {
    final now = DateTime.now();
    return [
      for (var i = days - 1; i >= 0; i--) _nafileDoneCountOn(now.subtract(Duration(days: i))),
    ];
  }

  /// Son [weeks] adet 7 günlük dilimin her birinde kaç nafile namazı
  /// kılındığının toplamı, en eskiden en yeniye sıralı — nafile'nin
  /// [weeklyTotalsSeries] karşılığı.
  List<int> nafileWeeklyTotalsSeries({int weeks = 8}) {
    final now = DateTime.now();
    final result = <int>[];
    for (var w = weeks - 1; w >= 0; w--) {
      var sum = 0;
      for (var d = 0; d < 7; d++) {
        sum += _nafileDoneCountOn(now.subtract(Duration(days: w * 7 + d)));
      }
      result.add(sum);
    }
    return result;
  }

  /// Son [months] takvim ayının her birinde kaç nafile namazı kılındığı,
  /// en eskiden en yeniye sıralı — nafile'nin [monthlyTotalsSeries]
  /// karşılığı.
  List<int> nafileMonthlyTotalsSeries({int months = 6}) {
    final now = DateTime.now();
    final result = <int>[];
    for (var m = months - 1; m >= 0; m--) {
      final target = DateTime(now.year, now.month - m, 1);
      final isCurrentMonth = target.year == now.year && target.month == now.month;
      final lastDay = isCurrentMonth ? now.day : _daysInMonth(target.year, target.month);
      var sum = 0;
      for (var day = 1; day <= lastDay; day++) {
        sum += _nafileDoneCountOn(DateTime(target.year, target.month, day));
      }
      result.add(sum);
    }
    return result;
  }

  int _nafileDoneCountOn(DateTime date) {
    final dateStr = _dateKey(date);
    var count = 0;
    for (final key in _prayerBox.keys) {
      final k = key as String;
      if (!k.startsWith('nafiledone_${dateStr}_')) continue;
      if (_prayerBox.get(k, defaultValue: false) == true) count++;
    }
    return count;
  }

  /// How many times each nafile prayer id was marked done within the last
  /// [days] days (today included), highest first — only ids prayed at
  /// least once. Feeds the Statistics screen's "most prayed this week"
  /// nafile breakdown, the nafile counterpart of [topDhikrTotals].
  List<MapEntry<String, int>> nafileWeeklyBreakdown({int days = 7}) {
    final now = DateTime.now();
    final cutoff = DateTime(now.year, now.month, now.day).subtract(Duration(days: days - 1));
    final totals = <String, int>{};
    for (final key in _prayerBox.keys) {
      final k = key as String;
      if (!k.startsWith('nafiledone_')) continue;
      if (_prayerBox.get(k, defaultValue: false) != true) continue;
      // "nafiledone_<date>_<nafileId>" — the date portion is always the
      // first 10 characters (fixed-width ISO date) right after the prefix,
      // same layout as the missed_/qada_ keys above.
      final suffix = k.substring('nafiledone_'.length);
      if (suffix.length < 11) continue;
      final date = DateTime.tryParse(suffix.substring(0, 10));
      if (date == null || date.isBefore(cutoff)) continue;
      final nafileId = suffix.substring(11);
      totals[nafileId] = (totals[nafileId] ?? 0) + 1;
    }
    final entries = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  /// Kaçırılmış ama henüz kazası kılınmamış vakit namazı sayısı (tüm
  /// zaman, tüm günler) — Ana ekrandaki kaza hatırlatma rozetinde
  /// kullanılır. `_prayerBox`'taki tüm `missed_` anahtarlarını tarar ve
  /// karşılığında kapatılmamış bir `qada_` kaydı olmayanları sayar.
  int get pendingQadaCount {
    var count = 0;
    for (final key in _prayerBox.keys) {
      final k = key as String;
      if (!k.startsWith('missed_')) continue;
      if (_prayerBox.get(k, defaultValue: false) != true) continue;
      final suffix = k.substring('missed_'.length); // "<date>_<vakitId>"
      if (_prayerBox.get('qada_$suffix', defaultValue: false) != true) {
        count++;
      }
    }
    return count;
  }

  /// Every still-outstanding kaza (missed, not yet made up) record — the
  /// detail list behind the home dashboard's kaza reminder banner. Each
  /// entry is the day it was missed plus which vakit prayer (`vakitPrayers`
  /// id) it was, newest first.
  List<({DateTime date, String vakitId})> get pendingQadaRecords {
    final out = <({DateTime date, String vakitId})>[];
    for (final key in _prayerBox.keys) {
      final k = key as String;
      if (!k.startsWith('missed_')) continue;
      if (_prayerBox.get(k, defaultValue: false) != true) continue;
      final suffix = k.substring('missed_'.length); // "<date>_<vakitId>"
      if (_prayerBox.get('qada_$suffix', defaultValue: false) == true) continue;
      // suffix is "yyyy-MM-dd_<vakitId>" — the date portion is always the
      // first 10 characters (fixed-width ISO date), so splitting on the
      // first underscore after it is safe even though vakit ids themselves
      // contain no underscores today.
      if (suffix.length < 11) continue;
      final dateStr = suffix.substring(0, 10);
      final vakitId = suffix.substring(11);
      final date = DateTime.tryParse(dateStr);
      if (date == null) continue;
      out.add((date: date, vakitId: vakitId));
    }
    out.sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  // ---- Cloud backup/restore ------------------------------------------------
  //
  // Everything this app keeps locally lives in these same 4 Hive boxes, and
  // every value in them is already a plain int/bool/String or a List of
  // Maps of those (dhikr counts, settings, custom dhikrs, favorites, bead
  // skin choice, reminders, custom per-dhikr targets, prayer-tracking
  // flags) — nothing here is a Dart object that needs its own encode/decode
  // step, so the whole local state round-trips through a single JSON-safe
  // Map, straight to/from one Firestore document field.
  //
  // This is a manual, explicit "snapshot" backup/restore (see
  // BackupScreen), not continuous two-way sync: restoring fully replaces
  // whatever is on this device rather than merging, which sidesteps the
  // much harder problem of reconciling two devices' histories.

  /// Everything in all 4 local boxes, ready to upload as one Firestore
  /// document field.
  Map<String, dynamic> exportAllDataForBackup() {
    return {
      'progress': progressBox.toMap().map((k, v) => MapEntry(k as String, v)),
      'daily': dailyBox.toMap().map((k, v) => MapEntry(k as String, v)),
      'meta': _metaBox.toMap().map((k, v) => MapEntry(k as String, v)),
      'prayer': _prayerBox.toMap().map((k, v) => MapEntry(k as String, v)),
    };
  }

  /// Replaces every local box's contents with what's in [data] (as
  /// produced by [exportAllDataForBackup], round-tripped through
  /// Firestore). Destructive and total on purpose — see note above.
  Future<void> restoreAllDataFromBackup(Map<String, dynamic> data) async {
    Map<String, dynamic> section(String key) =>
        Map<String, dynamic>.from(data[key] as Map? ?? const {});

    await progressBox.clear();
    await progressBox.putAll(section('progress').cast<String, int>());

    await dailyBox.clear();
    await dailyBox.putAll(section('daily').cast<String, int>());

    await _metaBox.clear();
    await _metaBox.putAll(section('meta'));

    await _prayerBox.clear();
    await _prayerBox.putAll(section('prayer').cast<String, bool>());

    await _syncHomeWidget();
  }
}
