import '../l10n/app_language.dart';
import '../l10n/strings.dart';

/// A category grouping related duas (supplications).
enum DuaCategory {
  trust,
  prophets,
  health,
  provision,
  family,
  stress,
  success,
}

extension DuaCategoryLabel on DuaCategory {
  /// Localized label for the current UI language.
  String localizedLabel(AppLanguage lang) {
    const keys = {
      DuaCategory.trust: 'cat_trust',
      DuaCategory.prophets: 'cat_prophets',
      DuaCategory.health: 'cat_health',
      DuaCategory.provision: 'cat_provision',
      DuaCategory.family: 'cat_family',
      DuaCategory.stress: 'cat_stress',
      DuaCategory.success: 'cat_success',
    };
    return S.t(lang, keys[this]!);
  }

  String get label {
    switch (this) {
      case DuaCategory.trust:
        return 'Trust & Surrender';
      case DuaCategory.prophets:
        return "Prophets' Duas";
      case DuaCategory.health:
        return 'Pain, Health & Well-being';
      case DuaCategory.provision:
        return 'Provision (Rizq) & Barakah';
      case DuaCategory.family:
        return 'Marriage & Family';
      case DuaCategory.stress:
        return 'Stress, Anxiety & Sadness';
      case DuaCategory.success:
        return 'Exams, Knowledge & Success';
    }
  }

  String get emoji {
    switch (this) {
      case DuaCategory.trust:
        return '🤲';
      case DuaCategory.prophets:
        return '📜';
      case DuaCategory.health:
        return '💚';
      case DuaCategory.provision:
        return '🌾';
      case DuaCategory.family:
        return '👨‍👩‍👧';
      case DuaCategory.stress:
        return '🕊️';
      case DuaCategory.success:
        return '📖';
    }
  }
}

/// One dua (supplication): its Arabic text, transliteration, meaning, where
/// it comes from (Quran verse, hadith collection, or which prophet said
/// it), and an optional practical note (when/how many times to recite it).
class Dua {
  final String id;
  final DuaCategory category;
  final String arabic;
  final String transliteration;
  final String meaning;
  final String source;
  final String? note;

  const Dua({
    required this.id,
    required this.category,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.source,
    this.note,
  });
}

const List<Dua> duas = [
  // --- Trust & Surrender ---
  Dua(
    id: 'hasbunallah',
    category: DuaCategory.trust,
    arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    transliteration: "Hasbunallahu wa ni'mal wakeel",
    meaning: 'Allah is sufficient for us, and He is the best Disposer of affairs.',
    source: 'Quran, Surah Al-Imran 3:173',
  ),
  Dua(
    id: 'la_hawla',
    category: DuaCategory.trust,
    arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ',
    transliteration: "La hawla wa la quwwata illa billahil 'Aliyyil 'Azim",
    meaning: 'There is no power and no strength except with Allah, the Most High, the Most Great.',
    source: "Hadith, Sahih al-Bukhari & Sahih Muslim — known as the Hawqala",
    note: 'A central phrase of dhikr expressing tawakkul (trust) in Allah.',
  ),
  Dua(
    id: 'tafwid',
    category: DuaCategory.trust,
    arabic: 'وَأُفَوِّضُ أَمْرِي إِلَى اللَّهِ إِنَّ اللَّهَ بَصِيرٌ بِالْعِبَادِ',
    transliteration: 'Wa ufawwidu amri ilallah, innallaha basirun bil-ibad',
    meaning: 'I entrust my affair to Allah; indeed, Allah is Seeing of His servants.',
    source: 'Quran, Surah Ghafir 40:44',
  ),
  Dua(
    id: 'ya_hayyu_ya_qayyum',
    category: DuaCategory.trust,
    arabic: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
    transliteration: "Ya Hayyu ya Qayyum, bi-rahmatika astagheethu, aslih li sha'ni kullahu wa la takilni ila nafsi tarfata 'ayn",
    meaning: "O Ever-Living, O Sustainer of all, by Your mercy I seek help. Set right all of my affairs, and do not leave me to myself even for the blink of an eye.",
    source: "Hadith, Sunan an-Nasa'i",
  ),
  Dua(
    id: 'thabat',
    category: DuaCategory.trust,
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الثَّبَاتَ فِي الْأَمْرِ، وَالْعَزِيمَةَ عَلَى الرُّشْدِ',
    transliteration: "Allahumma inni as'alukath-thabata fil-amri wal-'azimata 'alar-rushd",
    meaning: 'O Allah, I ask You for steadfastness in my affairs, and resolve upon right guidance.',
    source: 'Hadith, Jami\' at-Tirmidhi',
  ),

  // --- Prophets' Duas ---
  Dua(
    id: 'adam_dua',
    category: DuaCategory.prophets,
    arabic: 'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
    transliteration: 'Rabbana zalamna anfusana wa in lam taghfir lana wa tarhamna lanakunanna minal-khasirin',
    meaning: 'Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers.',
    source: 'Quran, Surah Al-A\'raf 7:23',
    note: 'The repentance of Prophet Adam (peace be upon him).',
  ),
  Dua(
    id: 'nuh_dua',
    category: DuaCategory.prophets,
    arabic: 'رَبِّ إِنِّي أَعُوذُ بِكَ أَنْ أَسْأَلَكَ مَا لَيْسَ لِي بِهِ عِلْمٌ وَإِلَّا تَغْفِرْ لِي وَتَرْحَمْنِي أَكُنْ مِنَ الْخَاسِرِينَ',
    transliteration: 'Rabbi inni a\'udhu bika an as\'alaka ma laysa li bihi \'ilmun, wa illa taghfir li wa tarhamni akun minal-khasirin',
    meaning: 'My Lord, I seek refuge in You from asking that of which I have no knowledge. And unless You forgive me and have mercy upon me, I will be among the losers.',
    source: 'Quran, Surah Hud 11:47',
    note: 'The dua of Prophet Nuh (peace be upon him).',
  ),
  Dua(
    id: 'ibrahim_dua',
    category: DuaCategory.prophets,
    arabic: 'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ',
    transliteration: "Rabbij'alni muqimas-salati wa min dhurriyyati, rabbana wa taqabbal du'a",
    meaning: 'My Lord, make me an establisher of prayer, and [many] from my descendants. Our Lord, accept my supplication.',
    source: 'Quran, Surah Ibrahim 14:40',
    note: 'The dua of Prophet Ibrahim (peace be upon him).',
  ),
  Dua(
    id: 'yusuf_dua',
    category: DuaCategory.prophets,
    arabic: 'فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ أَنْتَ وَلِيِّي فِي الدُّنْيَا وَالْآخِرَةِ تَوَفَّنِي مُسْلِمًا وَأَلْحِقْنِي بِالصَّالِحِينَ',
    transliteration: "Fatiras-samawati wal-ard, anta waliyyi fid-dunya wal-akhirah, tawaffani musliman wa alhiqni bis-salihin",
    meaning: 'Originator of the heavens and earth, You are my protector in this world and the Hereafter. Cause me to die as a Muslim and join me with the righteous.',
    source: 'Quran, Surah Yusuf 12:101',
    note: 'The dua of Prophet Yusuf (peace be upon him).',
  ),
  Dua(
    id: 'ayyub_dua',
    category: DuaCategory.prophets,
    arabic: 'أَنِّي مَسَّنِيَ الضُّرُّ وَأَنْتَ أَرْحَمُ الرَّاحِمِينَ',
    transliteration: "Anni massaniyad-durru wa anta arhamur-rahimin",
    meaning: 'Indeed, adversity has touched me, and You are the Most Merciful of the merciful.',
    source: 'Quran, Surah Al-Anbiya 21:83',
    note: 'The dua of Prophet Ayyub (Job, peace be upon him), recited through a long illness.',
  ),
  Dua(
    id: 'sulaiman_dua',
    category: DuaCategory.prophets,
    arabic: 'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ وَأَدْخِلْنِي بِرَحْمَتِكَ فِي عِبَادِكَ الصَّالِحِينَ',
    transliteration: "Rabbi awzi'ni an ashkura ni'mataka allati an'amta 'alayya wa 'ala walidayya wa an a'mala salihan tardahu wa adkhilni birahmatika fi 'ibadikas-salihin",
    meaning: 'My Lord, enable me to be grateful for Your favor which You bestowed upon me and upon my parents, and to do righteousness that You approve, and admit me by Your mercy among Your righteous servants.',
    source: 'Quran, Surah An-Naml 27:19',
    note: 'The dua of Prophet Sulaiman (Solomon, peace be upon him).',
  ),

  // --- Pain, Health & Well-being ---
  Dua(
    id: 'physical_pain',
    category: DuaCategory.health,
    arabic: 'أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ',
    transliteration: "A'udhu billahi wa qudratihi min sharri ma ajidu wa uhadhir",
    meaning: 'I seek refuge in Allah and in His power from the evil of what I find and of what I am wary of.',
    source: 'Hadith, Sahih Muslim',
    note: "Place your right hand on the site of the pain, say 'Bismillah' three times, then recite this seven times.",
  ),
  Dua(
    id: 'healing',
    category: DuaCategory.health,
    arabic: 'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَاسَ، اشْفِهِ وَأَنْتَ الشَّافِي، لاَ شِفَاءَ إِلاَّ شِفَاؤُكَ، شِفَاءً لاَ يُغَادِرُ سَقَمًا',
    transliteration: "Allahumma Rabban-nasi, adhhibil-ba'sa, ishfihi wa antash-Shafi, la shifa'a illa shifa'uka, shifa'an la yughadiru saqaman",
    meaning: 'O Allah, Lord of mankind, remove the difficulty and bring about healing, for You are the Healer. There is no healing except Your healing, a healing that leaves no illness behind.',
    source: 'Hadith, Sahih al-Bukhari',
    note: 'Recited for the sick, seeking Allah as the ultimate Healer.',
  ),
  Dua(
    id: 'full_health',
    category: DuaCategory.health,
    arabic: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لاَ إِلَهَ إِلاَّ أَنْتَ',
    transliteration: "Allahumma 'afini fi badani, Allahumma 'afini fi sam'i, Allahumma 'afini fi basari, la ilaha illa anta",
    meaning: 'O Allah, grant me health in my body. O Allah, grant me health in my hearing. O Allah, grant me health in my sight. There is no deity worthy of worship except You.',
    source: 'Hadith, Sunan Abi Dawud',
    note: 'Recommended to recite three times, morning and evening.',
  ),

  // --- Provision (Rizq) & Barakah ---
  Dua(
    id: 'beneficial_knowledge',
    category: DuaCategory.provision,
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
    transliteration: "Allahumma inni as'aluka 'ilman nafi'an, wa rizqan tayyiban, wa 'amalan mutaqabbalan",
    meaning: 'O Allah, I ask You for beneficial knowledge, good provision, and acceptable deeds.',
    source: 'Hadith, Sunan Ibn Majah',
    note: 'Recited after the Fajr (dawn) prayer.',
  ),
  Dua(
    id: 'barakah_debt',
    category: DuaCategory.provision,
    arabic: 'اللَّهُمَّ اكْفِنِي بِحَلاَلِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
    transliteration: "Allahumma-kfini bihalalika 'an haramika, wa aghnini bifadlika 'amman siwaka",
    meaning: 'O Allah, suffice me with what You have made lawful instead of what You have forbidden, and make me independent of all others besides You.',
    source: "Hadith, Jami' at-Tirmidhi",
    note: 'Sought for relief from debt and for blessing in one\'s provision.',
  ),
  Dua(
    id: 'musa_in_need',
    category: DuaCategory.provision,
    arabic: 'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
    transliteration: 'Rabbi inni lima anzalta ilayya min khayrin faqir',
    meaning: 'My Lord, indeed I am in need of whatever good You would send down to me.',
    source: 'Quran, Surah Al-Qasas 28:24',
    note: 'The dua of Prophet Musa (Moses, peace be upon him) as a fugitive and stranger in Madyan.',
  ),

  // --- Marriage & Family ---
  Dua(
    id: 'righteous_family',
    category: DuaCategory.family,
    arabic: 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
    transliteration: "Rabbana hab lana min azwajina wa dhurriyyatina qurrata a'yunin waj'alna lil-muttaqina imama",
    meaning: 'Our Lord, grant us from among our spouses and offspring comfort to our eyes, and make us an example for the righteous.',
    source: 'Quran, Surah Al-Furqan 25:74',
  ),
  Dua(
    id: 'zakariya_dua',
    category: DuaCategory.family,
    arabic: 'رَبِّ لَا تَذَرْنِي فَرْدًا وَأَنْتَ خَيْرُ الْوَارِثِينَ',
    transliteration: "Rabbi la tadharni fardan wa anta khayrul-warithin",
    meaning: 'My Lord, do not leave me alone, while You are the best of inheritors.',
    source: 'Quran, Surah Al-Anbiya 21:89',
    note: 'The dua of Prophet Zakariya (peace be upon him), asking for an heir.',
  ),

  // --- Stress, Anxiety & Sadness ---
  Dua(
    id: 'anxiety_debt',
    category: DuaCategory.stress,
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
    transliteration: "Allahumma inni a'udhu bika minal-hammi wal-hazan, wal-'ajzi wal-kasal, wal-bukhli wal-jubn, wa dala'id-dayni wa ghalabatir-rijal",
    meaning: 'O Allah, I take refuge in You from anxiety and sorrow, weakness and laziness, miserliness and cowardice, the burden of debts, and from being overpowered by others.',
    source: 'Hadith, Sahih al-Bukhari',
  ),
  Dua(
    id: 'ayat_karima',
    category: DuaCategory.stress,
    arabic: 'لَا إِلَٰهَ إِلَّآ أَنتَ سُبْحَٰنَكَ إِنِّى كُنتُ مِنَ ٱلظَّٰلِمِينَ',
    transliteration: 'La ilaha illa anta subhanaka inni kuntu minaz-zalimin',
    meaning: 'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.',
    source: 'Quran, Surah Al-Anbiya 21:87',
    note: "Known as Ayat al-Karima — the dua of Prophet Yunus (Jonah, peace be upon him) from inside the whale, recited for relief from deep distress and grief.",
  ),
  Dua(
    id: 'quran_spring_of_heart',
    category: DuaCategory.stress,
    arabic: 'اللَّهُمَّ إِنِّي عَبْدُكَ ابْنُ عَبْدِكَ ابْنُ أَمَتِكَ... أَنْ تَجْعَلَ الْقُرْآنَ رَبِيعَ قَلْبِي، وَنُورَ صَدْرِي، وَجَلاَءَ حُزْنِي، وَذَهَابَ هَمِّي',
    transliteration: "Allahumma inni 'abduka ibnu 'abdika ibnu amatika... an taj'alal-Qur'ana rabi'a qalbi, wa nura sadri, wa jala'a huzni, wa dhahaba hammi",
    meaning: "O Allah, I am Your servant, son of Your servant, son of Your maidservant... [I ask You] to make the Quran the spring of my heart, the light of my chest, the banisher of my sadness, and the reliever of my distress.",
    source: 'Hadith, Musnad Ahmad',
  ),

  // --- Exams, Knowledge & Success ---
  Dua(
    id: 'ease_difficulty',
    category: DuaCategory.success,
    arabic: 'اللَّهُمَّ لاَ سَهْلَ إِلاَّ مَا جَعَلْتَهُ سَهْلاً، وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلاً',
    transliteration: "Allahumma la sahla illa ma ja'altahu sahlan, wa anta taj'alul-hazna idha shi'ta sahlan",
    meaning: 'O Allah, there is no ease except in that which You have made easy, and You make the difficult, if You wish, easy.',
    source: 'Hadith, Sahih Ibn Hibban',
    note: 'Recited before a difficult task, test, or exam.',
  ),
  Dua(
    id: 'musa_speech',
    category: DuaCategory.success,
    arabic: 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي يَفْقَهُوا قَوْلِي',
    transliteration: "Rabbish-rah li sadri, wa yassir li amri, wahlul 'uqdatan min lisani, yafqahu qawli",
    meaning: 'My Lord, expand for me my chest, ease for me my task, and untie the knot from my tongue that they may understand my speech.',
    source: 'Quran, Surah Ta-Ha 20:25-28',
    note: 'The dua of Prophet Musa (Moses, peace be upon him) before confronting Pharaoh — recited for confidence and clarity in speech.',
  ),
  Dua(
    id: 'increase_knowledge',
    category: DuaCategory.success,
    arabic: 'رَبِّ زِدْنِي عِلْمًا',
    transliteration: "Rabbi zidni 'ilma",
    meaning: 'My Lord, increase me in knowledge.',
    source: 'Quran, Surah Ta-Ha 20:114',
  ),
  Dua(
    id: 'success_both_worlds',
    category: DuaCategory.success,
    arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    transliteration: "Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina 'adhaban-nar",
    meaning: 'Our Lord, give us in this world that which is good and in the Hereafter that which is good, and protect us from the punishment of the Fire.',
    source: 'Quran, Surah Al-Baqarah 2:201',
    note: 'The dua most frequently recited by Prophet Muhammad ﷺ.',
  ),
];

List<Dua> duasFor(DuaCategory category) =>
    duas.where((d) => d.category == category).toList();
