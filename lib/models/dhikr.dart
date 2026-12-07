/// Basit, sabit (built-in) bir zikir tanımı.
///
/// Bilerek Hive'a serileştirilen bir sınıf DEĞİL: sadece uygulama içinde
/// gösterilecek statik bir katalog. Kullanıcı ilerlemesi [DhikrRepository]
/// içinde ham Map/primitive olarak tutulur, böylece Hive adapter code-gen
/// (build_runner) çalıştırmaya gerek kalmaz.
class Dhikr {
  final String id;
  final String arabic;
  final String transliteration;
  final String meaningTr;
  final List<int> targetPresets;
  final int defaultTarget;

  /// assets/videos/ altındaki döngülenecek arka plan videosunun dosya adı
  /// (örn. "estagfirullah.mp4"). Dosya henüz eklenmediyse CounterScreen
  /// otomatik olarak düz renkli bir arka plana düşer (crash olmaz).
  final String videoAsset;

  const Dhikr({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.meaningTr,
    required this.targetPresets,
    required this.defaultTarget,
    required this.videoAsset,
  });
}

/// Uygulamanın başlangıç zikir kataloğu.
/// Yeni bir zikir eklemek için sadece bu listeye bir satır eklemek yeterli.
const List<Dhikr> builtInDhikrs = [
  Dhikr(
    id: 'estagfirullah',
    arabic: 'أَسْتَغْفِرُ اللّٰهَ',
    transliteration: 'Estağfirullah',
    meaningTr: 'Allah\'tan bağışlanma dilerim',
    targetPresets: [33, 100, 1000],
    defaultTarget: 100,
    videoAsset: 'estagfirullah.mp4',
  ),
  Dhikr(
    id: 'subhanallah',
    arabic: 'سُبْحَانَ اللّٰهِ',
    transliteration: 'Sübhanallah',
    meaningTr: 'Allah her türlü eksiklikten münezzehtir',
    targetPresets: [33, 99, 100],
    defaultTarget: 33,
    videoAsset: 'subhanallah.mp4',
  ),
  Dhikr(
    id: 'elhamdulillah',
    arabic: 'اَلْحَمْدُ لِلّٰهِ',
    transliteration: 'Elhamdülillah',
    meaningTr: 'Hamd (övgü) Allah\'a mahsustur',
    targetPresets: [33, 99, 100],
    defaultTarget: 33,
    videoAsset: 'elhamdulillah.mp4',
  ),
  Dhikr(
    id: 'allahuekber',
    arabic: 'اَللّٰهُ أَكْبَرُ',
    transliteration: 'Allahu Ekber',
    meaningTr: 'Allah en büyüktür',
    targetPresets: [34, 99, 100],
    defaultTarget: 34,
    videoAsset: 'allahuekber.mp4',
  ),
  Dhikr(
    id: 'salavat',
    arabic: 'اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ',
    transliteration: 'Salavat',
    meaningTr: 'Peygamberimize salat ve selam',
    targetPresets: [100, 300, 1000],
    defaultTarget: 100,
    videoAsset: 'salavat.mp4',
  ),
  Dhikr(
    id: 'lailaheillallah',
    arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
    transliteration: 'La ilahe illallah',
    meaningTr: 'Allah\'tan başka ilah yoktur',
    targetPresets: [100, 300, 1000],
    defaultTarget: 100,
    videoAsset: 'lailaheillallah.mp4',
  ),
];

Dhikr dhikrById(String id) =>
    builtInDhikrs.firstWhere((d) => d.id == id, orElse: () => builtInDhikrs.first);
