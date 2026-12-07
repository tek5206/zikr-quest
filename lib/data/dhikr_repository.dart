import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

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
}
