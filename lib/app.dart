import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'l10n/app_language.dart';
import 'models/dhikr.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/counter_screen.dart';
import 'state/locale_provider.dart';
import 'state/providers.dart';
import 'state/reminders_provider.dart';
import 'state/theme_mode_provider.dart';
import 'theme/app_theme.dart';

/// Ana ekran widget'ına dokunulduğunda, henüz hiçbir ekranın
/// BuildContext'ine bağlı olmadan sayaç ekranına geçebilmek için global
/// navigator anahtarı (bkz. [_ZikrQuestAppState._openFromHomeWidget]).
final navigatorKey = GlobalKey<NavigatorState>();

class ZikrQuestApp extends ConsumerStatefulWidget {
  const ZikrQuestApp({super.key});

  @override
  ConsumerState<ZikrQuestApp> createState() => _ZikrQuestAppState();
}

class _ZikrQuestAppState extends ConsumerState<ZikrQuestApp> {
  StreamSubscription<Uri?>? _widgetClickSub;

  @override
  void initState() {
    super.initState();
    // Uygulama widget'a dokunularak soğuk başlatıldıysa (cold start):
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_openFromHomeWidget);
    // Uygulama zaten açıkken widget'a dokunulduysa (warm start):
    _widgetClickSub = HomeWidget.widgetClicked.listen(_openFromHomeWidget);
  }

  void _openFromHomeWidget(Uri? uri) {
    // GEÇİCİ DEBUG: iOS'ta widget dokunmasının neden sayaç ekranına
    // gitmediğini teşhis etmek için. Sorun çözülünce kaldırılacak.
    debugPrint('[widget-tap] uri=$uri host=${uri?.host}');
    if (uri == null || uri.host != 'widget') return;
    // İlk frame'in (ve AuthGate'in) yerleşmesini bekle ki push, uygulamanın
    // kendi açılış navigasyonuyla yarışmasın.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final repo = ref.read(dhikrRepositoryProvider);
      final lastId = repo.lastActiveDhikrId;
      debugPrint('[widget-tap] lastActiveDhikrId=$lastId');
      if (lastId == null) return;
      Dhikr? match;
      for (final d in ref.read(dhikrListProvider)) {
        if (d.id == lastId) {
          match = d;
          break;
        }
      }
      debugPrint('[widget-tap] match=${match?.id}');
      if (match == null) return;
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => CounterScreen(dhikr: match!)),
      );
    });
  }

  @override
  void dispose() {
    _widgetClickSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    // Sadece bir kez okunması (provider'ı canlı tutup kayıtlı hatırlatmaları
    // her açılışta yeniden kurması) için — ekranda bir şey göstermiyor.
    ref.watch(remindersProvider);
    return MaterialApp(
      navigatorKey: navigatorKey,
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
