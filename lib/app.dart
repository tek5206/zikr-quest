import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/app_language.dart';
import 'screens/auth/auth_gate.dart';
import 'state/locale_provider.dart';
import 'state/reminders_provider.dart';
import 'state/theme_mode_provider.dart';
import 'theme/app_theme.dart';

class ZikrQuestApp extends ConsumerWidget {
  const ZikrQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    // Sadece bir kez okunması (provider'ı canlı tutup kayıtlı hatırlatmaları
    // her açılışta yeniden kurması) için — ekranda bir şey göstermiyor.
    ref.watch(remindersProvider);
    return MaterialApp(
      title: 'Zikr Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      // Only the app's own [S] string dictionary is actually translated;
      // these delegates/locales just give Flutter's built-in widgets
      // (date pickers, text selection menus, ...) the right language and
      // let it switch text direction to RTL automatically for Arabic.
      locale: language.locale,
      supportedLocales: AppLanguage.values.map((l) => l.locale),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AuthGate(),
    );
  }
}
