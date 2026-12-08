import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import 'providers.dart';

/// Currently selected UI language, persisted via [DhikrRepository]'s meta
/// box so it survives app restarts.
class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier(this._ref) : super(AppLanguage.en) {
    final saved = _ref.read(dhikrRepositoryProvider).languageCode;
    if (saved != null) {
      state = AppLanguage.fromCode(saved);
    }
  }

  final Ref _ref;

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    await _ref.read(dhikrRepositoryProvider).setLanguageCode(language.code);
  }
}

final languageProvider =
    StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  return LanguageNotifier(ref);
});
