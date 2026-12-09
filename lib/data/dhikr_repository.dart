import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/dhikr.dart';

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

  late final Box<int> progressBox;
  late final Box<int> dailyBox;
  late final Box _metaBox;

  static final _dayFormat = DateFormat('yyyy-MM-dd');

  Future<void> init() async {
    await Hive.initFlutter();
    progressBox = await Hive.openBox<int>(_progressBoxName);
    dailyBox = await Hive.openBox<int>(_dailyBoxName);
    _metaBox = await Hive.openBox(_metaBoxName);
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
    await _touchStreak();
    return newTotal;
  }

  Future<void> resetToday(String dhikrId) async {
    await dailyBox.put(_todayKey(dhikrId), 0);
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
  }

  // ---- Toplu istatistikler (tüm zikirler birleşik, hedef/rozet takibi için) ----

  /// Şimdiye kadar çekilen TÜM zikirlerin toplamı (tüm zikir türleri dahil).
  int get totalAllTime {
    var sum = 0;
    for (final d in builtInDhikrs) {
      sum += totalFor(d.id);
    }
    return sum;
  }

  /// Verilen [date] gününde (tüm zikir türleri birleşik) çekilen toplam.
  int totalForAllOn(DateTime date) {
    final key = _dayFormat.format(date);
    var sum = 0;
    for (final d in builtInDhikrs) {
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

  /// İçinde bulunulan takvim ayının bugüne kadarki toplamı.
  int get monthTotalAll {
    final now = DateTime.now();
    var sum = 0;
    for (var day = 1; day <= now.day; day++) {
      sum += totalForAllOn(DateTime(now.year, now.month, day));
    }
    return sum;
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

  Future<void> setLanguageCode(String code) => _metaBox.put('languageCode', code);

  // ---- Görünüm (theme mode) ----

  /// Persisted theme mode preference: 'system', 'light' or 'dark'.
  /// Null means "not chosen yet" (app falls back to the device setting).
  String? get themeModeCode => _metaBox.get('themeMode') as String?;

  Future<void> setThemeModeCode(String code) => _metaBox.put('themeMode', code);
}
