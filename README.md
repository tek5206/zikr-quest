<p align="center">
  <img src="assets/icons/app_logo.png" width="120" alt="Daily Evrad logo" />
</p>

<h1 align="center">Daily Evrad</h1>

<p align="center">
  <b>Zikir, Esma-ül Hüsna ve dua uygulaması</b> — sayaç, seri, rozet, bulut
  senkronu ve arkadaşlarla liderlik tablosuyla.<br/>
  Flutter · iOS + Android · 6 dil
</p>

<p align="center">
  <img alt="CI" src="https://github.com/tek5206/zikr-quest/actions/workflows/ci.yml/badge.svg" />
  <img alt="Platform" src="https://img.shields.io/badge/platform-iOS%20%7C%20Android-informational" />
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" />
  <img alt="Languages" src="https://img.shields.io/badge/languages-6-FFBB39" />
  <img alt="Ads" src="https://img.shields.io/badge/ads-none-success" />
</p>

---

## İçindekiler

- [Uygulama hakkında](#uygulama-hakkında)
- [Özellikler](#özellikler)
- [Rakiplere karşı konumlandırma](#rakiplere-karşı-konumlandırma)
- [Mimari](#mimari)
- [Proje yapısı](#proje-yapısı)
- [Veri ve gizlilik](#veri-ve-gizlilik)
- [Testler ve CI](#testler-ve-ci)
- [Geliştirme](#geliştirme)
- [Mevcut eksikler / bilinen sınırlamalar](#mevcut-eksikler--bilinen-sınırlamalar)

## Uygulama hakkında

Daily Evrad, günlük zikir pratiğini sürdürmeyi kolaylaştıran, oyunlaştırılmış
bir sayaç uygulaması. Tek işlevli bir "tesbih sayacı" olmanın ötesinde:
Allah'ın 99 ismi (anlam + klasik ebced değeriyle), peygamber özelinde dualar,
hedefler, rozetler, seri takibi, görsel tesbih özelleştirmesi, isteğe bağlı
hesap/bulut senkronu ve arkadaşlarla haftalık bir liderlik tablosu bir arada.
Giriş zorunlu değil — uygulama açılışta sessizce bir misafir oturumu açar,
her şey hesapsız da çalışır; hesap oluşturmak yalnızca cihazlar arası
senkron için isteğe bağlı bir yükseltmedir.

## Özellikler

### Çekirdek sayaç ve içerik
- **Zikirler** — 44 yerleşik zikir, arama ve "ne için?" konu filtresiyle;
  dokunarak sayma, hedef seçimi, ilerleme çemberi, haptik + ses geri
  bildirimi, **otomatik sayma** (kendi kendine sayan "auto/stop" özelliği,
  **0.25x/0.5x/1x/1.5x hız seçenekli**) ve sayaç ekranındaki "···" menüsünden
  Ayarlar'a gitmeden ses/haptik/boncuk deseni değiştirme.
- **Özel zikir/vird oluşturma** — kullanıcı kendi zikrini (Arapça metin,
  okunuş, anlam, varsayılan hedef) ekleyip yerleşik zikirlerle aynı katalogda
  kullanabiliyor; silinebiliyor.
- **Esma-ül Hüsna (99 Esma)** — her ismin **klasik ebced (abjad) değeri**
  çekim hedefi olarak kullanılıyor; arama, konu filtresi, anlamı seslendiren
  text-to-speech.
- **Dualar** — 14 tematik kategori + 13 peygamberin (Âdem'den İsa'ya)
  dualarını topladığı ayrı bir sayfa; her dua Arapça metin + okunuş + anlam +
  kaynak ile, sesli okuma destekli.
- **Favoriler** — zikir, Esma ve dua favorileri tek listede.

### Kişiselleştirme
- **Boncuk deseni** — tespihin 33 boncuğuna bir ülke bayrağı veya cami
  fotoğrafı (Ayasofya, Sultanahmet, Süleymaniye + 13 ülke bayrağı)
  "giydirilebiliyor"; seçim kalıcı olarak saklanıyor.
- **Açık/koyu tema**, dil seçimi (arayüz anında değişiyor, Arapça'da RTL).
- **Ana ekran widget'ı** (Android tamamlandı, iOS Flutter tarafı hazır) —
  bugünkü toplam ve güncel seri; dokununca son sayılan zikrin sayaç ekranı
  açılıyor.

### İlerleme ve motivasyon
- **Hedefler** — günlük/haftalık/aylık zikir hedefleri, buluta senkron.
- **Rozetler** — 9 rozet (toplam sayım eşikleri, 7/30 günlük seri, hedef
  tamamlama, 99 Esma'nın tamamını bitirme).
- **Ana ekran özeti** — bugünkü ve toplam zikrin dağılımı iki 33'lük tesbihte,
  son çekilen zikir hedefe göre dolan tesbihle, en çok çekilen son 7 günün çubuklarıyla;
  her zikir hepsinde aynı renkte (`lib/widgets/dhikr_summary.dart`).
- **İstatistikler** — günlük/haftalık/aylık çubuk grafikler, güncel/en uzun
  seri, en çok çekilen zikirlerin sıralaması.
- **Paylaşılabilir başarı kartı** — bir rozet veya hedef tamamlandığında,
  markalı bir kart PNG'ye çevrilip native paylaşım sayfasına (WhatsApp,
  Instagram vb.) açılıyor.
- **İstatistik PDF raporu** *(premium)* — detaylı bir PDF çıktısı
  oluşturup native paylaşım/kaydetme sayfasına açıyor.

### Namaz vakitleri ve Hicri takvim
- **Ana ekran kartı** — sıradaki vakte kalan süre, günün altı vakti, Hicri
  tarih; karttan namaz takibine ve namaz sonrası tesbihata (33/33/34) geçiş.
- **Ülkeye göre otomatik yöntem**, istenirse 22 yöntemden elle seçim. Arayüz
  Türkçeyse Batı Avrupa ve Kuzey Amerika'da varsayılan Diyanet.
- **Konum izni yok** — şehir, uygulamayla gelen 34 bin yerleşimlik listeden
  seçilir; seçilene kadar cihazın saat diliminden tahmin edilir.
- **Düzeltmeler** — ikindi mezhebi, vakit başına ±30 dk, Hicri tarih ±2 gün.
- **Bilinen sınır**: 45° enlemin kuzeyinde Diyanet'in yaz imsak ve yatsısı
  tahmindir (resmi tablolardan en çok 8 dk saptı) ve kartta "yaklaşık" diye
  işaretlenir. Birebir vakit için Diyanet'in resmi servisi gerekir.

### Hesap, bulut ve sosyal
- **Hesap & bulut senkronu — giriş zorunlu değil.** Açılışta anonim bir
  misafir oturumu kurulur; Ayarlar'dan bu oturum verisi kaybolmadan
  e-posta/şifre, Google veya Apple hesabına **yükseltilebilir**. Google ile
  girişte ad otomatik gelir; **Apple ile girişte de ad artık gerçekten
  yakalanıp kaydediliyor** (Apple bunu yalnızca ilk yetkilendirmede verir).
- **Arkadaşlar ve haftalık liderlik tablosu** — paylaşılabilir bir arkadaşlık
  kodu ile ekleme; herkese açık ama sadece sahibi tarafından yazılabilen
  küçük bir özet doküman (görünen ad + istatistikler, e-posta/hedef gibi
  hassas veri yok) üzerinden çalışıyor.
- **Hesabı Sil** — Ayarlar'dan, hesabın ve bulut verisinin (sayımlar,
  rozetler, arkadaş/liderlik kaydı, giriş bağlantısı) kalıcı olarak
  silinmesini sağlayan tam bir akış; Google/Apple ile girişte gerekirse
  sessizce yeniden kimlik doğrulayıp tekrar deniyor.
- **"Destekle" (Support) — tek seferlik satın alma** *(abonelik değil)* —
  premium boncuk desenlerini ve PDF istatistik raporunu açıyor; App Store /
  Play Store üzerinden işleniyor, uygulama hiçbir ödeme bilgisi görmüyor.

### Platform ve altyapı
- **Hatırlatmalar** — istenilen sayıda saat için günlük tekrarlanan yerel
  bildirimler.
- **6 dil**: İngilizce, Türkçe, Arapça, İspanyolca, Bengalce, Hintçe —
  arayüz + içerik çevirileriyle birlikte.
- **Gizlilik Politikası, Kullanım Şartları ve İletişim** sayfaları
  (`docs/`, GitHub Pages üzerinden yayında) ve bunlara Ayarlar → Hakkında /
  Gizlilik'ten doğrudan erişim.
- Yerel veri tamamen offline (Hive); internet yalnızca giriş ve
  hedef/rozet/profil senkronu ile satın alma doğrulaması için gerekli.
- **Reklam yok, zorunlu abonelik yok** — tek gelir kalemi isteğe bağlı
  tek seferlik "Destekle" satın alması.

## Rakiplere karşı konumlandırma

Kategori iki tip rakiple dolu: *"hepsi bir arada" dev uygulamalar* (namaz
vakti + ezan + Kur'an + kıble + zikir sayacı bir arada) ve *basit/niş tesbih
sayaçları* (sayaç + birkaç hazır zikir + basit istatistik). Daily Evrad'da
**namaz vakitleri** var ama uygulamanın merkezi değil: kart, zikre ve namaz
takibine götüren bir kapı. **Kıble ve ezan sesi yok.** Asıl fark şu alanlarda:

| Alan | Çoğu rakip | Daily Evrad |
|---|---|---|
| 99 Esma | Liste halinde, statik | Her isim için **ebced değeri = çekim hedefi**, arama, TTS |
| Dualar | Genel kategori listesi | 14 tema + **13 peygambere özel** ayrı bölüm, kaynaklı |
| Sosyal | Yok | Arkadaş kodu + **haftalık liderlik tablosu** (gerçek, Firestore destekli) |
| Dil desteği | Genelde 1–2 dil | **6 dil**, tam içerik çevirisiyle |
| Monetizasyon | Reklam ve/veya abonelik | **Reklam yok**, tek seferlik gönüllü "Destekle" |
| Otomatik sayma | Nadir | Hız seçenekli (0.25x–1.5x) otomatik sayma |
| Kişiselleştirme | Birkaç tema | 13 ülke bayrağı + 3 cami görseliyle boncuk deseni |

Detaylı rakip taraması ve önceliklendirilmiş boşluk analizi için proje
dokümanlarına bakın (`rakip-pazar-taramasi-detayli.md`,
`rakip-analizi-eksik-ozellikler.md`).

## Mimari

- **State yönetimi**: Riverpod — `lib/state/providers.dart` (zikir deposu),
  `auth_providers.dart` (giriş durumu), `profile_providers.dart`
  (hedefler/rozetler/profil), `stats_providers.dart`, `favorites_provider.dart`,
  `bead_skin_provider.dart`, `purchase_provider.dart`, `locale_provider.dart`,
  `theme_mode_provider.dart`.
- **Yerel kalıcılık**: Hive, 3 kutu — `zq_progress` (zikir başına toplam
  sayaç), `zq_daily` (gün bazlı sayaç), `zq_meta` (seri, ayarlar, favoriler,
  dil, tema, hatırlatmalar) — `lib/data/dhikr_repository.dart`.
- **Bulut senkronu**: Firestore, `lib/data/firestore_repository.dart` —
  `users/{uid}` (e-posta, görünen ad, hedefler), `users/{uid}/badges/{id}`,
  `users/{uid}/friends/{uid}` ve herkese açık özet `profiles/{uid}`
  (liderlik tablosu/arkadaş bulma); erişim kuralları `firestore.rules`.
- **Kimlik doğrulama**: `lib/auth/auth_repository.dart` — açılışta anonim
  misafir oturumu (`ensureSignedIn`), Settings'ten e-posta/şifre, Google ya
  da Apple'a yükseltme (`linkWithCredential`), hesap silme
  (`deleteAccount`, gerekirse sessiz Google/Apple yeniden kimlik doğrulama).
- **Satın alma**: `lib/services/purchase_service.dart` — `in_app_purchase`
  paketi üzerinden tek bir "Destekle" ürünü (non-consumable/managed),
  restore desteğiyle.
- **Namaz vakitleri**: `lib/services/prayer_time_calculator.dart` (saf Dart,
  `adhan_dart` üzerine ülke/yöntem tablosu ve Diyanet yüksek enlem tahmini),
  `lib/utils/hijri_calendar.dart` (Umm al-Qura tablosu),
  `lib/data/city_directory.dart` (`assets/geo/`, `tool/build_geo_assets.py`
  ile üretilir), `lib/state/prayer_times_providers.dart`.
- **Bildirimler**: `lib/services/notification_service.dart` —
  `flutter_local_notifications` + `timezone`/`flutter_timezone`, tamamen
  cihaz üzerinde, sunucu yok.
- **Analitik ve çökme raporlama**: `lib/services/analytics_service.dart` —
  Firebase Analytics (anonim kullanım olayları: zikir tamamlama, rozet
  kazanma, giriş yöntemi, satın alma) + Firebase Crashlytics (`main.dart`'ta
  `FlutterError.onError` + `runZonedGuarded` ile bağlı, sadece debug-dışı
  derlemelerde aktif).
- **Lokalizasyon**: kendi sözlük sistemi — arayüz metinleri
  `lib/l10n/strings.dart` (`S.t`), içerik çevirileri `content_translations.dart`,
  `dua_translations.dart`, `badge_translations.dart`; desteklenen diller
  `app_language.dart`.
- **Zikir/Esma/Dua kataloğu**: sabit listeler — `lib/models/dhikr.dart` (44
  zikir), `lib/models/divine_name.dart` (99 Esma + ebced değerleri),
  `lib/models/dua.dart` (27 dua kategorisi).
- **Ekranlar**: `lib/screens/` — kök gezinme `main_shell.dart` (Zikirler /
  99 Esma / Dualar / Ayarlar sekmeleri), giriş akışı `screens/auth/`.
- **Tema**: `lib/theme/app_theme.dart` (lacivert + altın marka paleti, açık/koyu).

## Proje yapısı

```
lib/
├── auth/            # Firebase Auth katmanı (giriş, yükseltme, hesap silme)
├── constants/        # Sabitler (hukuki sayfa linkleri)
├── data/            # Hive + Firestore repository'leri, zikir/konu verisi
├── l10n/            # 6 dilde arayüz + içerik çevirileri
├── models/          # Zikir, Esma, Dua, Rozet, Boncuk, Hedef, Profil
├── screens/         # Her ekran (sayaç, esma, dua, ayarlar, auth/*)
├── services/        # Bildirim, ses, haptik, satın alma, PDF rapor
├── state/           # Riverpod provider'ları
├── theme/           # Marka teması
├── utils/           # Hicri takvim, küçük yardımcılar
└── widgets/         # Paylaşılan widget'lar (ilerleme halkası, logo, kartlar)

docs/                # Gizlilik Politikası / Kullanım Şartları / İletişim
                      # (GitHub Pages ile yayında)
test/                # Dart/widget testleri
```

## Veri ve gizlilik

- Hesapsız kullanımda hiçbir veri cihazdan çıkmaz.
- Namaz vakti şehri ve ayarları cihazda tutulur; buluta yalnızca kullanıcı
  elle yedek alırsa, diğer ayarlarla birlikte gider.
- Hesap açıldığında yalnızca e-posta, görünen ad, hedefler ve kazanılan
  rozet kimlikleri buluta senkronize edilir.
- Liderlik tablosu/arkadaş özelliği yalnızca görünen ad + istatistikleri
  herkese açık tutar; e-posta veya hedefler asla paylaşılmaz.
- Reklam SDK'sı yok; kamera/mikrofon/konum/kişiler erişimi istenmiyor.
  Firebase Analytics + Crashlytics anonim kullanım/çökme verisi topluyor
  (reklam kimliği toplanmıyor, kişisel veriyle eşleştirilmiyor).
- Tam metinler: [Gizlilik Politikası](https://tek5206.github.io/zikr-quest/privacy-policy.html) ·
  [Kullanım Şartları](https://tek5206.github.io/zikr-quest/terms-of-use.html) ·
  [İletişim](https://tek5206.github.io/zikr-quest/contact.html)

## Testler ve CI

`test/` altında Firebase/Hive gerektirmeyen, salt Dart/widget testleri var:

- `dhikr_catalog_test.dart` — yerleşik zikir kataloğunda veri hatalarını
  yakalar (tekrarlanan id, boş alan vb.).
- `counter_state_test.dart` — sayaç ekranının ilerleme/tamamlanma mantığı.
- `widget_test.dart` — temel widget render testi.
- `prayer_time_calculator_test.dart` — Diyanet'in yayımladığı tablolardan 32
  gün (17 şehir) ve 22 yöntemin yıl boyu sıralaması.
- `hijri_calendar_test.dart`, `city_directory_test.dart` — Hicri tarihler,
  şehir araması, saat dilimleri.
- `home_dashboard_test.dart` — ana ekranın sırası, zikir grafikleri, gün
  değişimi.
- `prayer_times_card_test.dart` — namaz vakti kartı; 7 dilde dar ekran ve
  büyük yazıyla taşma kontrolü.

`flutter test` ile lokal çalıştırılabilir. `.github/workflows/ci.yml`,
`main`'e her push/PR'da `flutter pub get` → `flutter analyze` →
`flutter test` çalıştırıyor (format kontrolü yalnızca bilgilendirme
amaçlı, CI'ı kırmıyor).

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
