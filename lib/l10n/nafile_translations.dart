import 'app_language.dart';

/// A single voluntary (nafile) prayer entry: name, how many rak'ahs, its
/// usual time window, and a short note on when/why it's prayed.
///
/// Content is fully written in Turkish and English. The other four app
/// locales (ar/es/bn/hi) currently fall back to the English text rather than
/// going blank — this screen is new and hasn't had the same translation pass
/// the rest of the app's content has, so this is a deliberate stopgap, not a
/// finished localization.
class NafilePrayer {
  final String id;
  final Map<String, String> name;
  final Map<String, String> rekat;
  final Map<String, String> bestTime;
  final Map<String, String> description;

  /// Reference citations shown in the card's "Sources" dropdown — collection
  /// + book/verse style citations (e.g. "Qur'an, An-Nisa 4:103", "Sahih
  /// Muslim, Book of Prayer"), not reproduced translated text, so there's
  /// nothing here to run into copyright with.
  final List<String> sources;

  const NafilePrayer({
    required this.id,
    required this.name,
    required this.rekat,
    required this.bestTime,
    required this.description,
    this.sources = const [],
  });

  String _pick(Map<String, String> m, AppLanguage lang) =>
      m[lang.code] ?? m['en'] ?? m.values.first;

  String localizedName(AppLanguage lang) => _pick(name, lang);
  String localizedRekat(AppLanguage lang) => _pick(rekat, lang);
  String localizedBestTime(AppLanguage lang) => _pick(bestTime, lang);
  String localizedDescription(AppLanguage lang) => _pick(description, lang);
}

const List<NafilePrayer> nafilePrayers = [
  NafilePrayer(
    id: 'duha',
    name: {'tr': 'Kuşluk (Duhâ) Namazı', 'en': 'Duha (Forenoon) Prayer'},
    rekat: {'tr': 'En az 2, genelde 4, isteyen 8–12 rekat', 'en': 'At least 2, usually 4, up to 8–12 rak\'ahs'},
    bestTime: {
      'tr': 'Güneş tam doğup yükseldikten sonra, öğleye kadar',
      'en': 'After sunrise has fully risen, until just before noon',
    },
    description: {
      'tr':
          'Güne nafile bir namazla başlamak için kılınır; rivayetlerde, vücudun her bir ekleminin bir sadakası olduğu ve Duhâ namazının bu sadaka yerine geçtiği anlatılır.',
      'en':
          'A way to start the day with an extra prayer; it is described in hadith as standing in for the daily "charity" owed by each joint of the body.',
    },
    sources: ['Sahih Müslim, 720', 'Sahih Buhari, el-Edebü\'l-Müfred'],
  ),
  NafilePrayer(
    id: 'tahajjud',
    name: {'tr': 'Teheccüd Namazı', 'en': 'Tahajjud (Night Vigil) Prayer'},
    rekat: {'tr': '2\'şer rekattan, genelde 8 rekat', 'en': 'In pairs of 2, usually 8 rak\'ahs'},
    bestTime: {
      'tr': 'Yatsıdan sonra uyuyup kalkarak, özellikle gecenin son üçte biri',
      'en': 'After sleeping and waking, ideally in the last third of the night',
    },
    description: {
      'tr':
          'Farz namazlardan sonra en faziletli nafile namaz olarak kabul edilir; vitir namazından önce kılınır.',
      'en':
          'Widely regarded as the most virtuous voluntary prayer after the obligatory ones; prayed before Witr.',
    },
    sources: ['Kur\'an, el-İsrâ 17:79', 'Sahih Müslim, Salâtü\'l-Müsâfirîn, 163'],
  ),
  NafilePrayer(
    id: 'evvabin',
    name: {'tr': 'Evvâbîn Namazı', 'en': 'Awwabin Prayer'},
    rekat: {'tr': '2\'şer rekattan 6 rekat', 'en': '6 rak\'ahs, in pairs of 2'},
    bestTime: {'tr': 'Akşam farzı ile yatsı arası', 'en': 'Between the Maghrib and Isha prayers'},
    description: {
      'tr':
          'Akşam namazının sünnetinden sonra kılınan, "çokça Allah\'a yönelenler" anlamına gelen bir nafile namazdır.',
      'en':
          'Prayed after Maghrib\'s sunnah, its name means "those who often turn back to God" — a quiet pause between the evening prayers.',
    },
    sources: ['Tirmizi, Namaz, 207'],
  ),
  NafilePrayer(
    id: 'tahiyyetulMescid',
    name: {'tr': 'Tahiyyetü\'l-Mescid', 'en': 'Tahiyyat al-Masjid (Mosque Greeting)'},
    rekat: {'tr': '2 rekat', 'en': '2 rak\'ahs'},
    bestTime: {'tr': 'Mescide girince, oturmadan önce', 'en': 'Right after entering a mosque, before sitting down'},
    description: {
      'tr': 'Bir mescide girildiğinde oturmadan önce kılınan kısa bir karşılama namazıdır.',
      'en': 'A short prayer offered as soon as you enter a mosque, before taking a seat.',
    },
    sources: ['Sahih Buhari, 444', 'Sahih Müslim, 714'],
  ),
  NafilePrayer(
    id: 'istihare',
    name: {'tr': 'İstihâre Namazı', 'en': 'Istikhara (Guidance) Prayer'},
    rekat: {'tr': '2 rekat', 'en': '2 rak\'ahs'},
    bestTime: {
      'tr': 'Herhangi bir vakitte kılınabilir, gece tercih edilir',
      'en': 'Can be prayed at any time; night is preferred',
    },
    description: {
      'tr':
          'Önemli bir karar öncesinde, hayırlısını Allah\'tan dilemek için kılınan ve ardından istihâre duasının okunduğu namazdır.',
      'en':
          'Prayed before an important decision, asking God to guide you to whichever outcome is best, followed by the istikhara supplication.',
    },
    sources: ['Sahih Buhari, 1162'],
  ),
  NafilePrayer(
    id: 'hacet',
    name: {'tr': 'Hâcet Namazı', 'en': 'Hajat (Need) Prayer'},
    rekat: {'tr': '2, 4 veya 12 rekat', 'en': '2, 4, or 12 rak\'ahs'},
    bestTime: {'tr': 'Gece, özellikle teheccüd vakti', 'en': 'At night, ideally during the Tahajjud hours'},
    description: {
      'tr': 'Bir ihtiyacın giderilmesi veya bir sıkıntıdan kurtulmak için dua niyetiyle kılınan bir nafile namazdır.',
      'en': 'Prayed when asking for a need to be met or a difficulty to be eased.',
    },
    sources: ['Tirmizi, Namaz, 479'],
  ),
  NafilePrayer(
    id: 'tesbih',
    name: {'tr': 'Tesbih Namazı', 'en': 'Tasbih (Glorification) Prayer'},
    rekat: {'tr': '4 rekat', 'en': '4 rak\'ahs'},
    bestTime: {
      'tr': 'Günün herhangi bir vaktinde; ömürde bir kez kılınması bile tavsiye edilir',
      'en': 'Any time of day; even praying it once in a lifetime is recommended',
    },
    description: {
      'tr':
          'Her rekatta belirli tesbih cümlelerinin tekrarlandığı, toplamda 300 tesbih içeren özel bir namazdır.',
      'en':
          'A prayer with a fixed glorification formula repeated in a set pattern across its 4 rak\'ahs, 300 times in total.',
    },
    sources: ['Ebu Davud, Namaz, 303', 'Tirmizi, Namaz, 350'],
  ),
  NafilePrayer(
    id: 'sukur',
    name: {'tr': 'Şükür Namazı', 'en': 'Shukr (Gratitude) Prayer'},
    rekat: {'tr': '2 rekat', 'en': '2 rak\'ahs'},
    bestTime: {
      'tr': 'Sevindirici bir haber veya nimete kavuşunca',
      'en': 'Right after receiving good news or a blessing',
    },
    description: {
      'tr': 'Allah\'a şükretmek niyetiyle, güzel bir haberin veya nimetin ardından kılınan bir nafile namazdır.',
      'en': 'Offered as an expression of gratitude after good news or a blessing.',
    },
    sources: ['Ebu Davud, Cihad, 169'],
  ),
];

/// The five obligatory (fard) daily prayers — shown above the voluntary
/// ones on the Prayers screen. No live clock/location-based timing here
/// (this app doesn't compute prayer times); the "best time" field is a
/// general description of each prayer's window, same as the nafile entries.
const List<NafilePrayer> vakitPrayers = [
  NafilePrayer(
    id: 'sabah',
    name: {'tr': 'Sabah Namazı', 'en': 'Fajr (Dawn) Prayer'},
    rekat: {'tr': '2 sünnet + 2 farz', 'en': '2 sunnah + 2 fard rak\'ahs'},
    bestTime: {'tr': 'Tan yerinin ağarmasından güneş doğana kadar', 'en': 'From dawn until sunrise'},
    description: {
      'tr': 'Günün ilk vakit namazı; sünneti farzından önce kılınır.',
      'en': 'The first of the five daily prayers; its sunnah is prayed before the fard.',
    },
    sources: ['Kur\'an, en-Nisâ 4:103', 'Tirmizi, Mevâkît, 1'],
  ),
  NafilePrayer(
    id: 'ogle',
    name: {'tr': 'Öğle Namazı', 'en': 'Dhuhr (Noon) Prayer'},
    rekat: {'tr': '4 sünnet + 4 farz + 2 sünnet', 'en': '4 sunnah + 4 fard + 2 sunnah rak\'ahs'},
    bestTime: {'tr': 'Güneş tepe noktasını geçtikten sonra', 'en': 'After the sun passes its zenith'},
    description: {
      'tr': 'Günün ikinci vakit namazı, öğle sıcağında kılınır.',
      'en': 'The second daily prayer, prayed around midday.',
    },
    sources: ['Kur\'an, en-Nisâ 4:103', 'Tirmizi, Mevâkît, 1'],
  ),
  NafilePrayer(
    id: 'ikindi',
    name: {'tr': 'İkindi Namazı', 'en': 'Asr (Afternoon) Prayer'},
    rekat: {'tr': '4 sünnet + 4 farz', 'en': '4 sunnah + 4 fard rak\'ahs'},
    bestTime: {'tr': 'Öğleden gün batımına doğru', 'en': 'In the mid-to-late afternoon, before sunset'},
    description: {
      'tr': 'Günün üçüncü vakit namazı; vaktinin kaçırılmaması özellikle vurgulanır.',
      'en': 'The third daily prayer; hadith places particular emphasis on not missing it.',
    },
    sources: ['Kur\'an, el-Bakara 2:238', 'Sahih Buhari, 552'],
  ),
  NafilePrayer(
    id: 'aksam',
    name: {'tr': 'Akşam Namazı', 'en': 'Maghrib (Sunset) Prayer'},
    rekat: {'tr': '3 farz + 2 sünnet', 'en': '3 fard + 2 sunnah rak\'ahs'},
    bestTime: {'tr': 'Güneş battıktan hemen sonra, vakti kısadır', 'en': 'Right after sunset; a short window'},
    description: {
      'tr': 'Günün dördüncü vakit namazı, gündüzden geceye geçişte kılınır.',
      'en': 'The fourth daily prayer, marking the transition from day to night.',
    },
    sources: ['Kur\'an, en-Nisâ 4:103', 'Tirmizi, Mevâkît, 1'],
  ),
  NafilePrayer(
    id: 'yatsi',
    name: {'tr': 'Yatsı Namazı', 'en': 'Isha (Night) Prayer'},
    rekat: {'tr': '4 sünnet + 4 farz + 2 sünnet + 3 vitir', 'en': '4 sunnah + 4 fard + 2 sunnah + 3 witr rak\'ahs'},
    bestTime: {'tr': 'Akşam karanlığı tamamen çökünce, gece yarısına kadar', 'en': 'Once night has fully fallen, until midnight'},
    description: {
      'tr': 'Günün son vakit namazı; vitir namazı da bu vakitten sonra kılınır.',
      'en': 'The last of the five daily prayers; Witr is prayed after it.',
    },
    sources: ['Kur\'an, en-Nisâ 4:103', 'Sahih Müslim, 751'],
  ),
];
