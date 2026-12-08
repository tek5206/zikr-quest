import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';

/// A globe icon for the AppBar: tapping it drops down the list of the 6
/// supported languages so the user can switch without going to the
/// Profile tab. Shown on every top-level screen for quick access.
class LanguageMenuButton extends ConsumerWidget {
  /// Icon tint — pass white when the AppBar sits on a dark background.
  final Color? iconColor;

  const LanguageMenuButton({super.key, this.iconColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return PopupMenuButton<AppLanguage>(
      tooltip: S.t(lang, 'chooseLanguage'),
      icon: Icon(Icons.language, color: iconColor),
      onSelected: (value) => ref.read(languageProvider.notifier).setLanguage(value),
      itemBuilder: (context) => AppLanguage.values.map((l) {
        final selected = l == lang;
        return PopupMenuItem<AppLanguage>(
          value: l,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${l.nativeName} (${l.englishName})',
                  style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.normal),
                ),
              ),
              if (selected) const Icon(Icons.check, size: 18),
            ],
          ),
        );
      }).toList(),
    );
  }
}
