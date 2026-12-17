# Daily Evrad

Zikir çekerken oyunlaştırılmış, sayaçlı bir mobil uygulama (iOS + Android,
Flutter). Hesap girişi, bulut senkronu, 99 Esma, dualar, hedefler ve
rozetlerle genişletilmiş hâli — artık tek ekranlık bir sayaç değil.

## Özellikler

- **Zikirler** (`HomeScreen` → `CounterScreen`) — 44 yerleşik zikir
  (`lib/models/dhikr.dart`), arama ve "ne için?" konu filtresiyle; sayaç
  ekranında dokunarak sayma, hedef seçimi, ilerleme çemberi ve
  tamamlanınca haptik geri bildirim.
- **Özel zikir/vird oluşturma** (`CustomDhikrScreen`, ana listedeki "+"
  simgesi) — kullanıcı kendi zikrini (opsiyonel Arapça metin, isim/okunuş,
  anlam ve varsayılan hedef) ekleyebiliyor; `custom_` önekli bir id ile
  Hive'a (`zq_meta`, `customDhikrs`) kaydediliyor ve yerleşik zikirlerle
  aynı katalogda (`dhikrListProvider`) görünüyor — arama, favoriler,
  istatistikler, "zikri değiştir" sayfası ve toplam/seri sayımlarının
  hepsine otomatik dahil. Kendi eklediği bir zikri, kartındaki çöp kutusu
  simgesinden (onay istenerek) kaydıyla birlikte silebiliyor.
- **Esma-ül Hüsna (99 Esma)** (`NamesScreen`) — Allah'ın 99 ismi, her
  birinin klasik **ebced (abjad)** değeri o ismin çekim hedefi olarak
  kullanılıyor; arama, konu filtresi ve anlam/açıklamayı seslendiren
  text-to-speech (`flutter_tts`).
- **Dualar** (`DuasScreen` → `DuaCategoryScreen`) — 14 tematik kategori
  (güven, af, korunma, şükür, sağlık, rızık, aile, sıkıntı, başarı,
  hidayet, huzur, ahiret, Allah sevgisi, Rabbena duaları) ve 13 peygamberin
  (Âdem'den İsa'ya) duaları, tek bir "Peygamberlerin Duaları" kartı altında
  toplanmış ayrı bir alt sayfada (`ProphetsDuasScreen`). Her dua Arapça
  metin, okunuş, anlam ve kaynağıyla birlikte, sesli okuma destekli.
- **Favoriler** (`FavoritesScreen`) — zikir, Esma ve dua favorileri tek
  listede.
- **Boncuk deseni özelleştirme** (Ayarlar → "Boncuk deseni",
  `BeadSkinScreen`) — sayaç ekranındaki tespihin 33 boncuğuna, klasik
  camsı boncuk yerine bir ülke bayrağı veya cami fotoğrafı (Ayasofya,
  Sultanahmet, Süleymaniye + 13 ülke bayrağı) "giydirilebiliyor"
  (`lib/models/bead_skin.dart`, `lib/state/bead_skin_provider.dart`);
  seçim Hive'a kalıcı kaydediliyor ve `ProgressRing` içindeki
  `_TasbihPainter` her boncuğu seçili görselle (yanmamışsa soldurarak,
  yanmışsa altın bir halkayla) çiziyor.
- **Ana ekran widget'ı** — bugünkü toplam zikir sayısı ve güncel seriyi
  gösteren bir Home Screen widget (`home_widget` paketi); veri her sayımda
  `DhikrRepository._syncHomeWidget` ile senkronize ediliyor, widget'a
  dokununca uygulama en son sayılan zikrin sayaç ekranında açılıyor
  (`lib/app.dart`'taki `HomeWidget.widgetClicked` dinleyicisi).
  - **Android**: tamamlandı ve gerçek cihaz/emülatörde doğrulandı
    (`ZikrHomeWidgetProvider.kt`, `res/layout/zikr_home_widget.xml`).
  - **iOS**: Flutter tarafı hazır (App Group kurulumu, `zikrquest://widget`
    URL şeması), ama Widget Extension Xcode hedefi henüz manuel olarak
    oluşturulmadı — bkz. `ios/ZikrHomeWidgetExtension/ZikrHomeWidget.swift`
    içindeki adım adım kurulum notları ve referans Swift kodu.
- **Hedefler** (`GoalsScreen`) — günlük/haftalık/aylık zikir hedefleri,
  Firestore'a senkronize (`lib/models/goal_targets.dart`).
- **Rozetler** (`BadgesScreen`) — 9 rozet: toplam 100/1.000/10.000 zikir,
  7/30 günlük seri, günlük/haftalık/aylık hedefi tamamlama ve 99 Esma'nın
  tamamını ebced değerine ulaştırma (`lib/models/app_badge.dart`);
  kazanılan rozetler Firestore'a yazılıyor.
- **Paylaşılabilir başarı kartı** — bir rozet kazanıldığında (snackbar'daki
  "Paylaş" aksiyonu ya da rozetler ızgarasından kazanılmış bir rozete
  dokunarak her zaman) veya bir zikir hedefi tamamlandığında, markalı,
  görsel bir "başarı kartı" (`AchievementShareCard`) önizlemesi açılıyor;
  "Paylaş" butonu bunu yüksek çözünürlüklü bir PNG'ye çevirip (`RepaintBoundary
  .toImage`) native paylaşım sayfasına (`share_plus`) gönderiyor —
  WhatsApp/Instagram/vs. üzerinden organik büyüme için.
- **Arkadaşlar ve haftalık liderlik tablosu** (`SocialScreen`) — her
  kullanıcının (misafir dahil) kendi uid'sinden türeyen, kopyalanıp
  paylaşılabilen bir "arkadaşlık kodu" var; biri bu kodu yapıştırıp
  aratınca bulunup tek yönlü eklenebiliyor (onay akışı yok, mevcut
  altyapıya en ucuz uyan tasarım). Her kullanıcı kendi görünen adını ve
  güncel istatistiklerini (bu haftaki/ toplam zikir, seri) herkese açık
  ama yalnızca sahibi tarafından yazılabilen küçük bir `profiles/{uid}`
  dokümanına birkaç doğal anda (açılış, hedef tamamlama, liderlik tablosu
  açılışı) senkronize ediyor (`FirestoreRepository.syncPublicProfile`);
  liderlik tablosu kendini + arkadaşlarını bu haftaki zikir sayısına göre
  sıralıyor. `firestore.rules`'a `profiles/{uid}` (herkese açık okuma,
  sadece sahibi yazabilir) ve `users/{uid}/friends/{friendUid}` eklendi —
  **bu güncellenmiş kuralların Firebase konsolünde (Firestore Database →
  Rules) yayınlanması gerekiyor**, yoksa arkadaş ekleme/liderlik tablosu
  izin hatası verir.
- **İstatistikler** (`StatsScreen`) — `fl_chart` ile günlük/haftalık/aylık
  çubuk grafikler, güncel/en uzun seri, aktif gün sayısı ve en çok çekilen
  zikirlerin sıralaması.
- **Hesap & bulut senkronu — giriş zorunlu değil.** Uygulama açılışta
  sessizce anonim bir **misafir** oturumu oluşturur (`AuthRepository
  .ensureSignedIn`); sayaç, hedefler, rozetler ve bulut senkronu hiçbir
  hesap olmadan da çalışır. Settings'ten "Hesap oluştur" ile bu misafir
  oturum, verisini kaybetmeden e-posta/şifre, Google ya da Apple hesabına
  **yükseltilebilir** (`AuthRepository.upgradeWithEmail/upgradeWithGoogle
  /upgradeWithApple`, `linkWithCredential` ile); e-posta başka bir hesaba
  kayıtlıysa otomatik olarak o hesaba normal girişe düşülüyor. `AuthGate`
  artık bir giriş duvarı değil, sadece bu misafir oturumunu kurup doğrudan
  `MainShell`'e geçiyor. Hedefler, rozetler ve profil (görünen ad)
  Firestore'da `users/{uid}` altında tutuluyor (misafirler için de, aynı
  uid ile), erişim `firestore.rules` ile sadece ilgili kullanıcıya
  kısıtlanmış. **Not:** Firebase konsolunda Authentication →
  Sign-in method altında **Anonymous** sağlayıcısının etkinleştirilmiş
  olması gerekiyor, yoksa `ensureSignedIn()` hata verir.
- **Hatırlatmalar** (`RemindersScreen`) — kullanıcı istediği kadar saat
  ekleyip silebiliyor; her saat için ayrı, günlük tekrarlanan yerel bir
  bildirim kuruluyor (`NotificationService`, `flutter_local_notifications`
  + `timezone`/`flutter_timezone`). Saatler Hive'da (`zq_meta`) tutuluyor,
  uygulama her açılışta (telefon yeniden başlatıldıktan sonra dahil)
  bunları yeniden kuruyor; `inexactAllowWhileIdle` kullanıldığı için
  Android'in "tam alarm" iznine ihtiyaç yok.
- **Ayarlar** — dil seçimi, açık/koyu tema anahtarı, ses efektleri ve
  titreşim geri bildirimi için ayrı anahtarlar, profil düzenleme
  (`ProfileEditScreen`), gizlilik notu (`PrivacyScreen`), hakkında
  (`AboutScreen`); misafir kullanıcıya "Hesap oluştur" satırı, gerçek
  hesaplı kullanıcıya "Çıkış yap" satırı gösteriliyor.
- **Ses efektleri ve titreşim** — dokunuşta kısa bir "tık" sesi, hedef
  tamamlandığında yükselen üç notalı bir cinleme (`SoundService`,
  `audioplayers`, `assets/sounds/tap.wav`+`complete.wav`) ve dokunuşta
  sistemin hafif haptic geri bildirimi, tamamlanmada ise `vibration`
  paketiyle çift vuruşlu özel bir desen (`HapticService`); her ikisi de
  Ayarlar'daki anahtarla açılıp kapatılabiliyor ve tercih Hive'da
  (`zq_meta`, `soundEnabled`/`hapticEnabled`) kalıcı olarak tutuluyor.
- **6 dil**: İngilizce, Türkçe, Arapça, İspanyolca, Bengalce, Hintçe
  (`lib/l10n/app_language.dart`); Arapça seçildiğinde arayüz otomatik RTL'e
  geçiyor. Zikir/Esma'nın Arapça yazısı dil seçiminden etkilenmiyor, sadece
  arayüz metni ve (çevrilmişse) anlam/açıklama değişiyor.
- Yerel veri tamamen offline (Hive); internet sadece giriş ve
  hedef/rozet/profil senkronu için gerekli.

## Mevcut eksikler / bilinmesi gerekenler

- **Lottie animasyonu tamamen kaldırıldı** — sayaç ekranı artık her zikre
  özel düz bir gradient arka plan kullanıyor; `lottie` paketi ve
  `assets/lottie/` klasörü repoda duruyor ama kullanılmıyor.
- **Tema sadece açık/koyu** — `ThemeMode.system` enum'da var ama ayarlar
  ekranında yalnızca açık/koyu arasında geçiş yapan tek bir anahtar var.

## Testler ve CI

`test/` altında Firebase/Hive gerektirmeyen, salt Dart/widget testleri var:

- `dhikr_catalog_test.dart` — yerleşik zikir kataloğunda tekrarlanan id,
  boş alan vb. veri hatalarını yakalar.
- `counter_state_test.dart` — sayaç ekranının ilerleme/tamamlanma mantığı
  (`CounterState`).
- `widget_test.dart` — `TopicTagChips` widget'ının temel render testi
  (önceki hali `flutter create` şablonundan kalma, derlenmeyen varsayılan
  sayaç testiydi).

`flutter test` ile lokal çalıştırılabilir. `.github/workflows/ci.yml`,
`main`'e her push/PR'da `flutter pub get` → `flutter analyze` →
`flutter test` çalıştırıyor (format kontrolü sadece bilgilendirme amaçlı,
mevcut kod hiç `dart format`'tan geçmediği için CI'ı kırmıyor).

## Geliştirme

```bash
flutter pub get
flutter run
```

`android/`, `ios/`, `macos/`, `web/`, `windows/`, `linux/` platform
klasörleri ve Firebase yapılandırma dosyaları (`google-services.json`,
`GoogleService-Info.plist`, `lib/firebase_options.dart`, `firebase.json`,
`firestore.rules`) depoya dahil — ayrıca `flutter create` çalıştırmaya
gerek yok.

## Mimari

- **State**: Riverpod — `lib/state/providers.dart` (zikir deposu),
  `auth_providers.dart` (giriş durumu), `profile_providers.dart`
  (hedefler/rozetler/profil), `stats_providers.dart`, `favorites_provider.dart`,
  `locale_provider.dart`, `theme_mode_provider.dart`.
- **Yerel kalıcılık**: Hive, 3 kutu — `zq_progress` (zikir başına toplam
  sayaç), `zq_daily` (gün bazlı sayaç), `zq_meta` (seri, ayarlar, favoriler,
  dil, tema) — `lib/data/dhikr_repository.dart`.
- **Bulut senkronu**: Firestore, `lib/data/firestore_repository.dart` —
  `users/{uid}` (e-posta, görünen ad, hedefler) ve
  `users/{uid}/badges/{badgeId}` (kazanılan rozetler); erişim kuralları
  `firestore.rules` içinde.
- **Kimlik doğrulama**: `lib/auth/auth_repository.dart` — açılışta anonim
  misafir oturumu (`ensureSignedIn`), Settings'ten e-posta/şifre, Google ya
  da Apple'a yükseltme (`upgradeWith*`, `linkWithCredential`); `AuthGate`
  artık her zaman doğrudan `MainShell`'e geçiyor, `LoginScreen` sadece
  Settings'ten açılan ayrı bir hesap ekranı.
- **Lokalizasyon**: Flutter'ın `.arb` tabanlı i18n'i değil, kendi sözlük
  sistemi — arayüz metinleri için `lib/l10n/strings.dart` (`S.t`), içerik
  çevirileri için `content_translations.dart` (zikir/Esma), `dua_translations.dart`
  ve `badge_translations.dart`; desteklenen diller `app_language.dart`.
- **Zikir/Esma/Dua kataloğu**: sabit listeler — `lib/models/dhikr.dart` (44
  zikir), `lib/models/divine_name.dart` (99 Esma + ebced değerleri),
  `lib/models/dua.dart` (27 dua kategorisi); konu etiketleri
  `lib/data/dhikr_topics.dart`.
- **Ekranlar**: `lib/screens/` — kök gezinme `main_shell.dart` (Zikirler /
  99 Esma / Dualar / Ayarlar sekmeleri), giriş akışı `screens/auth/`.
- **Paylaşılan widget'lar**: `lib/widgets/` (ilerleme çemberi, konu
  filtre çubuğu, konu etiket çipleri).
- **Tema**: `lib/theme/app_theme.dart`.
