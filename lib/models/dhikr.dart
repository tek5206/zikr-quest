/// A simple, fixed (built-in) dhikr definition.
///
/// Intentionally NOT a class serialized into Hive: just a static catalog
/// shown inside the app. The user's progress is kept in [DhikrRepository]
/// as raw Map/primitive data, so no Hive adapter code-gen (build_runner)
/// is needed.
class Dhikr {
  final String id;
  final String arabic;
  final String transliteration;
  final String meaning;
  final List<int> targetPresets;
  final int defaultTarget;

  /// Optional 1-2 sentence explanation, shown below the meaning on the
  /// counter screen (used by the 99 Names, not the built-in dhikrs).
  final String? description;

  /// Optional traditional "niyet" (intention) for reciting this dhikr —
  /// shown below the description on the counter screen (used by the 99
  /// Names, not the built-in dhikrs).
  final String? intention;

  const Dhikr({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.targetPresets,
    required this.defaultTarget,
    this.description,
    this.intention,
  });
}

/// The app's starting dhikr catalog.
/// Adding a new dhikr only requires one more entry in this list.
const List<Dhikr> builtInDhikrs = [
  Dhikr(
    id: 'estagfirullah',
    arabic: 'أَسْتَغْفِرُ اللّٰهَ',
    transliteration: 'Astaghfirullah',
    meaning: 'I seek forgiveness from Allah',
    targetPresets: [33, 100, 1000],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'subhanallah',
    arabic: 'سُبْحَانَ اللّٰهِ',
    transliteration: 'Subhanallah',
    meaning: 'Glory be to Allah',
    targetPresets: [33, 99, 100],
    defaultTarget: 33,
  ),
  Dhikr(
    id: 'elhamdulillah',
    arabic: 'اَلْحَمْدُ لِلّٰهِ',
    transliteration: 'Alhamdulillah',
    meaning: 'All praise is due to Allah',
    targetPresets: [33, 99, 100],
    defaultTarget: 33,
  ),
  Dhikr(
    id: 'allahuekber',
    arabic: 'اَللّٰهُ أَكْبَرُ',
    transliteration: 'Allahu Akbar',
    meaning: 'Allah is the greatest',
    targetPresets: [34, 99, 100],
    defaultTarget: 34,
  ),
  Dhikr(
    id: 'salavat',
    arabic: 'اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ',
    transliteration: 'Allahumma salli ala Muhammadin wa aali Muhammad',
    meaning: 'Blessings and peace upon our Prophet',
    targetPresets: [100, 300, 1000],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'lailaheillallah',
    arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
    transliteration: 'La ilaha illallah',
    meaning: 'There is no god but Allah',
    targetPresets: [100, 300, 1000],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'lahavlevelakuvvete',
    arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ',
    transliteration: 'La hawla wala quwwata illa billah',
    meaning: 'There is no power and no strength except with Allah',
    description: 'A phrase the Prophet ﷺ called "a treasure from the treasures of Paradise" — a complete handing-over of one\'s affairs to Allah.',
    targetPresets: [33, 100, 1000],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'subhanallahivebihamdihi',
    arabic: 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ',
    transliteration: 'Subhanallahi wa bihamdihi',
    meaning: 'Glory be to Allah, and praise be to Him',
    description: 'A phrase light on the tongue but heavy on the scales; said to wipe away sins like foam on the sea, however many they are.',
    targetPresets: [33, 100, 1000],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'ayatalkarima',
    arabic: 'لَا إِلٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    transliteration: 'La ilaha illa anta subhanaka inni kuntu minaz zalimin',
    meaning: 'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers',
    description: 'Known as Ayat al-Karima — the dua Prophet Yunus (Jonah) called out from inside the whale (Quran 21:87), recited for relief from distress and grief.',
    targetPresets: [40, 100, 313],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'yabakientelbaki',
    arabic: 'يَا بَاقِي أَنْتَ الْبَاقِي',
    transliteration: 'Ya Baki entel Baki',
    meaning: 'O Everlasting One, it is You who are Everlasting',
    description: 'Calls on Al-Baqi, the Name meaning the One whose existence never ends, while all else passes away — recited to find peace with life\'s impermanence.',
    targetPresets: [33, 100, 500],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'innalillahi',
    arabic: 'إِنَّا لِلّٰهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ',
    transliteration: 'Inna lillahi wa inna ilayhi raji\'un',
    meaning: 'Indeed we belong to Allah, and indeed to Him we will return',
    description: 'Quran 2:156 — recited on hearing of a death or any hardship, as an act of patience and submission to Allah\'s decree.',
    targetPresets: [1, 3, 33],
    defaultTarget: 3,
  ),
  Dhikr(
    id: 'rabbiinnilima',
    arabic: 'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
    transliteration: 'Rabbi inni lima anzalta ilayya min khair faqir',
    meaning: 'My Lord, indeed I am, for whatever good You send down to me, in need',
    description: 'The dua of Prophet Musa (Moses) as a stranger and in need (Quran 28:24) — recited when seeking Allah\'s help and provision in hardship.',
    targetPresets: [3, 7, 40],
    defaultTarget: 7,
  ),
  Dhikr(
    id: 'innafetahna',
    arabic: 'إِنَّا فَتَحْنَا لَكَ فَتْحًا مُبِينًا',
    transliteration: 'Inna fatahna laka fathan mubina',
    meaning: 'Indeed, We have given you a clear victory',
    description: 'The opening verse of Surah Al-Fath (Quran 48:1) — recited for ease, a breakthrough, and the opening of a way forward in a difficult matter.',
    targetPresets: [1, 7, 41],
    defaultTarget: 7,
  ),
  Dhikr(
    id: 'yazelcelalivelikramselamun',
    arabic: 'يَا ذَا الْجَلَالِ وَالْإِكْرَامِ سَلَامٌ قَوْلًا مِنْ رَبٍّ رَحِيمٍ',
    transliteration: 'Y\u0101 Dhal-Jal\u0101li wal-Ikr\u0101m, Sal\u0101mun qawlan mir-Rabbir-Ra\u1e25\u012bm',
    meaning: 'O Possessor of Majesty and Honour — peace, a word from a Merciful Lord',
    description: 'Combines a Name the Prophet ﷺ told his companions to keep calling on (Tirmidhi) with the greeting of peace from Quran 36:58.',
    targetPresets: [33, 100, 500],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'yarahmanirrahim',
    arabic: 'يَا رَحْمٰنُ يَا رَحِيمُ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ يَا لَطِيفُ يَا اللّٰهُ',
    transliteration: 'Ya Ar-Rahmanir-Rahim, Ya Dhal-Jalali wal-Ikram, Ya Latif, Ya Allah',
    meaning: 'O Most Compassionate, O Most Merciful, O Possessor of Majesty and Honour, O Most Subtle, O Allah',
    description: 'A chain of Allah\'s beautiful Names, called upon together for His mercy, His grandeur, and His gentle, hidden kindness.',
    targetPresets: [33, 100, 500],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'estagfirullahvalideyn',
    arabic: 'أَسْتَغْفِرُ اللّٰهَ اللّٰهُمَّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ وَالْمُؤْمِنَاتِ',
    transliteration: 'Astaghfirullah, Allahummaghfir li wa li-walidayya wa lil-mu\'minina wal-mu\'minat',
    meaning: 'I seek forgiveness from Allah. O Allah, forgive me, my parents, and the believing men and women',
    description: 'A traditional dua of forgiveness, often recited after prayer, extending one\'s own repentance to one\'s parents and the whole believing community.',
    targetPresets: [1, 3, 33],
    defaultTarget: 3,
  ),
  Dhikr(
    id: 'selamunkavlen',
    arabic: 'سَلَامٌ قَوْلًا مِنْ رَبٍّ رَحِيمٍ',
    transliteration: 'Salamun qawlan min rabbin rahim',
    meaning: 'Peace, a word from a Merciful Lord',
    description: 'Quran 36:58 — the greeting the people of Paradise receive from Allah Himself; recited for peace of heart and as a Quranic greeting of salam.',
    targetPresets: [7, 40, 100],
    defaultTarget: 40,
  ),
];

Dhikr dhikrById(String id) =>
    builtInDhikrs.firstWhere((d) => d.id == id, orElse: () => builtInDhikrs.first);
