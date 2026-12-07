# Arka plan videoları

Her zikir sayaç ekranında tam ekran, sessiz, döngülü bir video arka plan
oynatılır. Bu klasöre aşağıdaki **dikey (9:16), MP4** video dosyalarını
ekleyip commit+push ettiğinde otomatik olarak devreye girerler (dosya yoksa
uygulama çökmez, o zikre özel bir gradient renge düşer):

| Dosya adı                 | Zikir            | Önerilen tema                     |
|----------------------------|------------------|------------------------------------|
| `estagfirullah.mp4`        | Estağfirullah    | Gece, yıldızlar, sakin karanlık   |
| `subhanallah.mp4`          | Sübhanallah      | Gökyüzü, bulutlar, yükseklik      |
| `elhamdulillah.mp4`        | Elhamdülillah    | Gündoğumu, altın ışık             |
| `allahuekber.mp4`          | Allahu Ekber     | Dağlar, geniş ufuk                |
| `salavat.mp4`              | Salavat          | Cami silueti, minare, yeşil ışık  |
| `lailaheillallah.mp4`      | La ilahe illallah| Derin deniz/ufuk çizgisi          |

## Nereden video bulunur (telifsiz)

- https://www.pexels.com/videos/ (ücretsiz, atıf gerekmez)
- https://pixabay.com/videos/
- Arama önerileri: "night sky stars loop", "clouds timelapse vertical",
  "sunrise golden light", "mountain horizon", "mosque silhouette green",
  "ocean horizon calm"

İdeal: 10–20 saniyelik, sorunsuz döngülenen (loop), 9:16 dikey, H.264 MP4,
dosya başına ~5–15 MB (performans için optimize/sıkıştırılmış).

## Ekleme adımları

1. İndirdiğin dosyaları bu klasöre tam olarak yukarıdaki isimlerle koy.
2. Proje kökünde:
   ```
   git add assets/videos/*.mp4
   git commit -m "Zikir arka plan videoları eklendi"
   git push
   ```
3. `flutter pub get` sonrası uygulamayı yeniden başlat.
