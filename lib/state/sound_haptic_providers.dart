import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Dokunuş/tamamlanma ses efektlerinin açık mı kapalı mı olduğu — Hive'daki
/// [DhikrRepository.soundEnabled] değerinden okunur, Ayarlar ekranındaki
/// anahtarla değiştirilir ve kalıcı olarak kaydedilir.
class SoundEnabledNotifier extends StateNotifier<bool> {
  final Ref _ref;

  SoundEnabledNotifier(this._ref) : super(_ref.read(dhikrRepositoryProvider).soundEnabled);

  Future<void> setEnabled(bool value) async {
    state = value;
    await _ref.read(dhikrRepositoryProvider).setSoundEnabled(value);
  }
}

final soundEnabledProvider = StateNotifierProvider<SoundEnabledNotifier, bool>((ref) {
  return SoundEnabledNotifier(ref);
});

/// Dokunuş/tamamlanma titreşiminin açık mı kapalı mı olduğu — aynı şekilde
/// Hive'daki [DhikrRepository.hapticEnabled] değerinden okunur ve kalıcı
/// olarak kaydedilir.
class HapticEnabledNotifier extends StateNotifier<bool> {
  final Ref _ref;

  HapticEnabledNotifier(this._ref) : super(_ref.read(dhikrRepositoryProvider).hapticEnabled);

  Future<void> setEnabled(bool value) async {
    state = value;
    await _ref.read(dhikrRepositoryProvider).setHapticEnabled(value);
  }
}

final hapticEnabledProvider = StateNotifierProvider<HapticEnabledNotifier, bool>((ref) {
  return HapticEnabledNotifier(ref);
});
