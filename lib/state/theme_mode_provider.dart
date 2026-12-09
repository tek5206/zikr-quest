import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Currently selected app theme mode (system / light / dark), persisted via
/// [DhikrRepository]'s meta box so it survives app restarts.
class AppThemeModeNotifier extends StateNotifier<ThemeMode> {
  AppThemeModeNotifier(this._ref) : super(ThemeMode.light) {
    final saved = _ref.read(dhikrRepositoryProvider).themeModeCode;
    if (saved != null) {
      state = _fromCode(saved);
    }
  }

  final Ref _ref;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _ref.read(dhikrRepositoryProvider).setThemeModeCode(_toCode(mode));
  }

  static ThemeMode _fromCode(String code) {
    switch (code) {
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.light;
    }
  }

  static String _toCode(ThemeMode mode) {
    return mode == ThemeMode.dark ? 'dark' : 'light';
  }
}

final appThemeModeProvider =
    StateNotifierProvider<AppThemeModeNotifier, ThemeMode>((ref) {
  return AppThemeModeNotifier(ref);
});
