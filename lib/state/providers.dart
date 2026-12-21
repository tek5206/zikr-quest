import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dhikr_repository.dart';
import '../models/dhikr.dart';

/// Tek bir repository örneği — main.dart içinde init() edildikten sonra
/// override edilir (bkz. main.dart).
final dhikrRepositoryProvider = Provider<DhikrRepository>((ref) {
  throw UnimplementedError('main.dart içinde override edilmeli');
});

/// MainShell'in alt gezinme çubuğunda şu an hangi sekmenin seçili olduğu
/// (0 Home, 1 Zikirler, 2 Esma, 3 Dualar, 4 Nafile — bkz. main_shell.dart).
///
/// Sekmeler bir IndexedStack içinde tutulduğu için hiçbir sekmenin State'i
/// gerçekten dispose edilmiyor — ekrandan ayrılıp geri dönünce arama kutusu
/// metni, seçili filtre ya da açık bırakılan bir açılır/kapanır bölüm
/// (ör. NafileScreen'in kaynak detayları) olduğu gibi kalıyor. Bu, o tür
/// geçici arayüz durumunu tutan ekranların (bkz. HomeScreen, NamesScreen,
/// NafileScreen) `ref.listen` ile "ben artık görünür değilim" anını
/// yakalayıp kendilerini varsayılana sıfırlaması için var — kullanıcının
/// girdiği gerçek veriyi (zikir sayıları, işaretlenen namazlar vb.) değil,
/// yalnızca o ekrana özgü geçici arayüz durumunu.
final mainShellTabIndexProvider = StateProvider<int>((ref) => 0);

/// Kullanıcının kendi oluşturduğu zikirler — [DhikrRepository] üzerinden
/// kalıcı, hafızada bir [List] olarak tutulur ki eklenince/silinince her
/// yerde (ana liste, arama, "zikri değiştir" sayfası) anında güncellensin.
class CustomDhikrsNotifier extends StateNotifier<List<Dhikr>> {
  CustomDhikrsNotifier(this._ref)
      : super(_ref.read(dhikrRepositoryProvider).customDhikrs);

  final Ref _ref;

  Future<Dhikr> add({
    required String transliteration,
    required String meaning,
    String arabic = '',
    required int defaultTarget,
  }) async {
    final repo = _ref.read(dhikrRepositoryProvider);
    final dhikr = await repo.addCustomDhikr(
      transliteration: transliteration,
      meaning: meaning,
      arabic: arabic,
      defaultTarget: defaultTarget,
    );
    state = repo.customDhikrs;
    return dhikr;
  }

  Future<void> delete(String id) async {
    final repo = _ref.read(dhikrRepositoryProvider);
    await repo.deleteCustomDhikr(id);
    state = repo.customDhikrs;
  }
}

final customDhikrsProvider =
    StateNotifierProvider<CustomDhikrsNotifier, List<Dhikr>>((ref) {
  return CustomDhikrsNotifier(ref);
});

/// Katalogdaki zikir listesi: yerleşik zikirler + kullanıcının eklediği
/// özel zikirler.
final dhikrListProvider = Provider<List<Dhikr>>((ref) {
  final custom = ref.watch(customDhikrsProvider);
  return [...builtInDhikrs, ...custom];
});

/// Güncel seri bilgisini okumak için (ekran her tamamlanmada invalidate edilir).
final streakProvider = Provider<({int current, int longest})>((ref) {
  final repo = ref.watch(dhikrRepositoryProvider);
  return (current: repo.currentStreak, longest: repo.longestStreak);
});

/// Sayaç ekranının o anki durumu: hangi zikir, hedef kaç, şu an kaça gelindi.
class CounterState {
  final Dhikr dhikr;
  final int target;
  final int count;
  final bool justCompleted;

  const CounterState({
    required this.dhikr,
    required this.target,
    required this.count,
    this.justCompleted = false,
  });

  bool get isComplete => count >= target;
  double get progress => target == 0 ? 0 : (count / target).clamp(0, 1);

  CounterState copyWith({int? count, int? target, bool? justCompleted}) =>
      CounterState(
        dhikr: dhikr,
        target: target ?? this.target,
        count: count ?? this.count,
        justCompleted: justCompleted ?? false,
      );
}

class CounterNotifier extends StateNotifier<CounterState> {
  final DhikrRepository _repo;

  CounterNotifier(this._repo, Dhikr dhikr, int target)
      : super(CounterState(dhikr: dhikr, target: target, count: 0));

  /// Kullanıcı ekrana her dokunduğunda çağrılır.
  Future<void> tap() async {
    if (state.isComplete) return; // tamamlandıktan sonra tıklama sayılmaz
    final newCount = state.count + 1;
    await _repo.increment(state.dhikr.id);
    final completedNow = newCount >= state.target;
    state = state.copyWith(count: newCount, justCompleted: completedNow);
  }

  Future<void> changeTarget(int newTarget) async {
    await _repo.setCustomTarget(state.dhikr.id, newTarget);
    state = CounterState(dhikr: state.dhikr, target: newTarget, count: state.count);
  }

  /// Manually corrects the count (e.g. the user tapped one too many times
  /// by mistake). Adjusts the persisted total/today's count by the
  /// difference, without re-triggering the completion sheet or a badge.
  Future<void> setCount(int newCount) async {
    final clamped = newCount < 0 ? 0 : newCount;
    final delta = clamped - state.count;
    if (delta == 0) return;
    await _repo.adjustCount(state.dhikr.id, delta);
    state = state.copyWith(count: clamped, justCompleted: false);
  }

  void reset() {
    state = CounterState(dhikr: state.dhikr, target: state.target, count: 0);
  }

  /// justCompleted bayrağını tüketir (animasyon bir kere tetiklensin diye).
  void acknowledgeCompletion() {
    if (state.justCompleted) {
      state = state.copyWith(justCompleted: false);
    }
  }
}

final counterProvider =
    StateNotifierProvider.autoDispose.family<CounterNotifier, CounterState, Dhikr>(
  (ref, dhikr) {
    final repo = ref.watch(dhikrRepositoryProvider);
    // Start from whatever target the user last picked via "Değiştir" for
    // this dhikr, if any — otherwise the dhikr's own built-in default.
    final target = repo.customTargetFor(dhikr.id) ?? dhikr.defaultTarget;
    return CounterNotifier(repo, dhikr, target);
  },
);
