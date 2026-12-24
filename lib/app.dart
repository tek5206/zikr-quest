import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'l10n/app_language.dart';
import 'models/dhikr.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/counter_screen.dart';
import 'services/analytics_service.dart';
import 'services/purchase_service.dart';
import 'state/bead_skin_provider.dart';
import 'state/locale_provider.dart';
import 'state/providers.dart';
import 'state/purchase_provider.dart';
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

class _ZikrQuestAppState extends ConsumerState<ZikrQuestApp> with WidgetsBindingObserver {
  StreamSubscription<Uri?>? _widgetClickSub;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Uygulama widget'a dokunularak soğuk başlatıldıysa (cold start):
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_openFromHomeWidget);
    // Uygulama zaten açıkken widget'a dokunulduysa (warm start):
    _widgetClickSub = HomeWidget.widgetClicked.listen(_openFromHomeWidget);

    // Premium satın alımı (Aylık/Yıllık abonelik ya da Ömür Boyu): bu akış,
    // satın alma hangi ekrandan başlatılmış olursa olsun (ya da hiç
    // başlatılmamışsa — bir önceki kurulumdan geri yüklenen ya da arka
    // planda sessizce yenilenen bir abonelik için de) uygulama açıkken her
    // zaman dinlenir, tek bir yerden.
    _purchaseSub = ref.read(purchaseServiceProvider).purchaseStream.listen(
          _handlePurchaseUpdates,
          onError: (_) {},
        );
    // Her açılışta sessizce "geri yükle" dene — kullanıcı aynı Apple/Google
    // hesabıyla başka bir cihazda ya da yeniden kurulumda satın almışsa,
    // bir düğmeye basmasına gerek kalmadan premium tekrar açılsın diye.
    // Mağaza şu an erişilemez olabilir (ör. simülatörde sandbox hesabı
    // yoksa) — bu durumda sessizce yut, kullanıcı Ayarlar'dan elle de
    // deneyebilir (bkz. SupportScreen._restore).
    ref.read(purchaseServiceProvider).restore().catchError((_) {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Bir aboneliğin süresi, uygulama arka plandayken (bir yenileme olayı
    // hiç gelmeden) sessizce dolabilir — her ön plana dönüşte istemci
    // tarafı son kullanma tarihini yeniden kontrol et, bkz.
    // PremiumUnlockNotifier.refresh.
    if (state == AppLifecycleState.resumed) {
      ref.read(premiumStateProvider.notifier).refresh();
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    final purchaseService = ref.read(purchaseServiceProvider);
    for (final purchase in purchases) {
      final plan = _planForProductId(purchase.productID);
      if (plan != null &&
          (purchase.status == PurchaseStatus.purchased ||
              purchase.status == PurchaseStatus.restored)) {
        // Not: doğrulama burada istemci tarafında yapılıyor (sunucu tarafı
        // makbuz doğrulaması yok) — bu, ücretli içerik kilidi açan değil,
        // geliştiriciyi "destekleme" amaçlı, hepsi aynı kilidi açan üç
        // farklı planlık (Aylık/Yıllık/Ömür Boyu) ürün için kabul
        // edilebilir bir basitleştirme; yüksek değerli bir ürün eklenirse
        // bu noktaya sunucu tarafı doğrulama eklenmeli.
        await ref.read(premiumStateProvider.notifier).activate(plan);
        // Only a genuinely new purchase, never the silent restore that runs
        // on every app start — otherwise this event would fire again for an
        // existing supporter each time they open the app.
        if (purchase.status == PurchaseStatus.purchased) {
          unawaited(AnalyticsService.supportPurchaseCompleted());
        }
      }
      await purchaseService.completePurchase(purchase);
    }
  }

  PremiumPlan? _planForProductId(String id) {
    for (final p in PremiumPlan.values) {
      if (p.productId == id) return p;
    }
    return null;
  }

  void _openFromHomeWidget(Uri? uri) {
    if (uri == null || uri.host != 'widget') return;
    // İlk frame'in (ve AuthGate'in) yerleşmesini bekle ki push, uygulamanın
    // kendi açılış navigasyonuyla yarışmasın.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final repo = ref.read(dhikrRepositoryProvider);
      final lastId = repo.lastActiveDhikrId;
      if (lastId == null) return;
      Dhikr? match;
      for (final d in ref.read(dhikrListProvider)) {
        if (d.id == lastId) {
          match = d;
          break;
        }
      }
      if (match == null) return;
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => CounterScreen(dhikr: match!)),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _widgetClickSub?.cancel();
    _purchaseSub?.cancel();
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
      navigatorObservers: [AnalyticsService.observer],
      title: 'Daily Evrad',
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
