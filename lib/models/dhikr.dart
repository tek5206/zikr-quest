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
    transliteration: 'Estağfirullah',
    meaning: 'I seek forgiveness from Allah',
    targetPresets: [33, 100, 1000],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'subhanallah',
    arabic: 'سُبْحَانَ اللّٰهِ',
    transliteration: 'Sübhanallah',
    meaning: 'Glory be to Allah',
    targetPresets: [33, 99, 100],
    defaultTarget: 33,
  ),
  Dhikr(
    id: 'elhamdulillah',
    arabic: 'اَلْحَمْدُ لِلّٰهِ',
    transliteration: 'Elhamdülillah',
    meaning: 'All praise is due to Allah',
    targetPresets: [33, 99, 100],
    defaultTarget: 33,
  ),
  Dhikr(
    id: 'allahuekber',
    arabic: 'اَللّٰهُ أَكْبَرُ',
    transliteration: 'Allahu Ekber',
    meaning: 'Allah is the greatest',
    targetPresets: [34, 99, 100],
    defaultTarget: 34,
  ),
  Dhikr(
    id: 'salavat',
    arabic: 'اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ',
    transliteration: 'Salavat',
    meaning: 'Blessings and peace upon our Prophet',
    targetPresets: [100, 300, 1000],
    defaultTarget: 100,
  ),
  Dhikr(
    id: 'lailaheillallah',
    arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
    transliteration: 'La ilahe illallah',
    meaning: 'There is no god but Allah',
    targetPresets: [100, 300, 1000],
    defaultTarget: 100,
  ),
];

Dhikr dhikrById(String id) =>
    builtInDhikrs.firstWhere((d) => d.id == id, orElse: () => builtInDhikrs.first);
