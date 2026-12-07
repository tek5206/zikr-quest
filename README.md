# Zikr Quest

Zikir çekerken oyunlaştırılmış, sayaçlı bir mobil uygulama (iOS + Android, Flutter).

## Mevcut Durum (v0.1 — çekirdek iskelet)

- [x] Proje yapısı, state yönetimi (Riverpod), yerel veri katmanı (Hive)
- [x] Zikir seçim ekranı (`HomeScreen`)
- [x] Sayaç ekranı (`CounterScreen`) — dokunma, hedef seçimi, ilerleme çemberi
- [x] Basit tamamlanma geri bildirimi (haptik + bottom sheet)
- [x] Günlük seri (streak) takibi
- [ ] Lottie animasyonu + özel sesler (bkz. görev listesi)
- [ ] Rozetler ve bildirimler
- [ ] UI/UX polish (son aşama)

Detaylı teknoloji seçimi ve 12 haftalık yol haritası için proje planı dokümanına bakın.

## Önemli not — platform klasörleri (android/, ios/)

Bu repo şu an sadece **Dart kaynak kodunu** (`lib/`, `pubspec.yaml`) içeriyor.
`android/` ve `ios/` klasörleri bilerek dahil edilmedi, çünkü bunlar
`flutter create` komutu tarafından otomatik üretilir ve genelde elle
düzenlenmez. Projeyi ilk kez çalıştırmadan önce, bu klasörü klonladıktan
sonra **bir kere** şunu çalıştırman yeterli:

```bash
flutter create . --org com.enes.zikrquest
flutter pub get
```

Bu komut `lib/` ve `pubspec.yaml` dosyalarına dokunmaz, sadece eksik olan
`android/`, `ios/` (ve istersen `macos/`, `web/`) klasörlerini oluşturur.

## Geliştirme

```bash
flutter pub get
flutter run
```

## Mimari

- **State**: Riverpod (`lib/state/providers.dart`)
- **Kalıcılık**: Hive, 3 kutu — `zq_progress` (toplam sayaçlar), `zq_daily`
  (günlük sayaçlar), `zq_meta` (seri ve ayarlar) — `lib/data/dhikr_repository.dart`
- **Zikir kataloğu**: sabit liste, `lib/models/dhikr.dart` — yeni zikir eklemek
  için tek satır yeterli
- **Ekranlar**: `lib/screens/`
- **Paylaşılan widget'lar**: `lib/widgets/`
