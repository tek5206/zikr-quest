import 'package:flutter/material.dart' show IconData, Icons;

import '../l10n/app_language.dart';
import '../l10n/strings.dart';

/// A category grouping related duas (supplications). Thematic categories
/// group duas by what they are recited for; the prophet categories (Adam
/// through Isa) hold duas the Quran or hadith explicitly attributes to that
/// named prophet, kept separate so each prophet's duas can be browsed on
/// their own, rather than lumped into one combined "Prophets" bucket.
enum DuaCategory {
  trust,
  forgiveness,
  protection,
  gratitude,
  health,
  provision,
  family,
  stress,
  success,
  guidance,
  peace,
  afterlife,
  loveOfAllah,
  rabbana,
  adam,
  nuh,
  ibrahim,
  yusuf,
  ayyub,
  sulaiman,
  zakariya,
  musa,
  yunus,
  lut,
  shuayb,
  yaqub,
  isa,
}

extension DuaCategoryLabel on DuaCategory {
  /// Localized label for the current UI language.
  String localizedLabel(AppLanguage lang) {
    const keys = {
      DuaCategory.trust: 'cat_trust',
      DuaCategory.forgiveness: 'cat_forgiveness',
      DuaCategory.protection: 'cat_protection',
      DuaCategory.gratitude: 'cat_gratitude',
      DuaCategory.health: 'cat_health',
      DuaCategory.provision: 'cat_provision',
      DuaCategory.family: 'cat_family',
      DuaCategory.stress: 'cat_stress',
      DuaCategory.success: 'cat_success',
      DuaCategory.guidance: 'cat_guidance',
      DuaCategory.peace: 'cat_peace',
      DuaCategory.afterlife: 'cat_afterlife',
      DuaCategory.loveOfAllah: 'cat_loveOfAllah',
      DuaCategory.rabbana: 'cat_rabbana',
      DuaCategory.adam: 'cat_adam',
      DuaCategory.nuh: 'cat_nuh',
      DuaCategory.ibrahim: 'cat_ibrahim',
      DuaCategory.yusuf: 'cat_yusuf',
      DuaCategory.ayyub: 'cat_ayyub',
      DuaCategory.sulaiman: 'cat_sulaiman',
      DuaCategory.zakariya: 'cat_zakariya',
      DuaCategory.musa: 'cat_musa',
      DuaCategory.yunus: 'cat_yunus',
      DuaCategory.lut: 'cat_lut',
      DuaCategory.shuayb: 'cat_shuayb',
      DuaCategory.yaqub: 'cat_yaqub',
      DuaCategory.isa: 'cat_isa',
    };
    return S.t(lang, keys[this]!);
  }

  String get label {
    switch (this) {
      case DuaCategory.trust:
        return 'Trust & Surrender';
      case DuaCategory.forgiveness:
        return 'Forgiveness & Repentance';
      case DuaCategory.protection:
        return 'Protection & Refuge';
      case DuaCategory.gratitude:
        return 'Gratitude';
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
      case DuaCategory.guidance:
        return 'Guidance & Steadfastness';
      case DuaCategory.peace:
        return 'Peace & Mercy';
      case DuaCategory.afterlife:
        return 'The Hereafter';
      case DuaCategory.loveOfAllah:
        return 'Love of Allah';
      case DuaCategory.rabbana:
        return "Qur'anic Rabbana Duas";
      case DuaCategory.adam:
        return "Prophet Adam's Dua";
      case DuaCategory.nuh:
        return "Prophet Nuh's Duas";
      case DuaCategory.ibrahim:
        return "Prophet Ibrahim's Duas";
      case DuaCategory.yusuf:
        return "Prophet Yusuf's Dua";
      case DuaCategory.ayyub:
        return "Prophet Ayyub's Dua";
      case DuaCategory.sulaiman:
        return "Prophet Sulaiman's Duas";
      case DuaCategory.zakariya:
        return "Prophet Zakariya's Duas";
      case DuaCategory.musa:
        return "Prophet Musa's Duas";
      case DuaCategory.yunus:
        return "Prophet Yunus's Dua";
      case DuaCategory.lut:
        return "Prophet Lut's Duas";
      case DuaCategory.shuayb:
        return "Prophet Shu'ayb's Duas";
      case DuaCategory.yaqub:
        return "Prophet Ya'qub's Duas";
      case DuaCategory.isa:
        return "Prophet Isa's Dua";
    }
  }

  String get emoji {
    switch (this) {
      case DuaCategory.trust:
        return '🤲';
      case DuaCategory.forgiveness:
        return '🤍';
      case DuaCategory.protection:
        return '🛡️';
      case DuaCategory.gratitude:
        return '🌻';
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
      case DuaCategory.guidance:
        return '🧭';
      case DuaCategory.peace:
        return '🕯️';
      case DuaCategory.afterlife:
        return '🌙';
      case DuaCategory.loveOfAllah:
        return '❤️';
      case DuaCategory.rabbana:
        return '📿';
      case DuaCategory.adam:
        return '🌱';
      case DuaCategory.nuh:
        return '🚢';
      case DuaCategory.ibrahim:
        return '🔥';
      case DuaCategory.yusuf:
        return '🌟';
      case DuaCategory.ayyub:
        return '🩹';
      case DuaCategory.sulaiman:
        return '👑';
      case DuaCategory.zakariya:
        return '🙏';
      case DuaCategory.musa:
        return '🌊';
      case DuaCategory.yunus:
        return '🐋';
      case DuaCategory.lut:
        return '🏙️';
      case DuaCategory.shuayb:
        return '⚖️';
      case DuaCategory.yaqub:
        return '👁️';
      case DuaCategory.isa:
        return '🍽️';
    }
  }

  /// A single, semantically-fitting Material icon for this category — used
  /// in place of [emoji] on the category list screens. A grid of 27
  /// differently-styled, differently-colored emoji (some quite literal,
  /// like a bandage for Ayyub or a whale for Yunus) read as an
  /// unpolished/placeholder choice; one consistent outlined-icon-in-a-
  /// tinted-circle language, matching the rest of the app's settings and
  /// badge rows, reads as deliberately designed instead.
  IconData get icon {
    switch (this) {
      case DuaCategory.trust:
        return Icons.handshake_outlined;
      case DuaCategory.forgiveness:
        return Icons.restart_alt_outlined;
      case DuaCategory.protection:
        return Icons.shield_outlined;
      case DuaCategory.gratitude:
        return Icons.spa_outlined;
      case DuaCategory.health:
        return Icons.health_and_safety_outlined;
      case DuaCategory.provision:
        return Icons.eco_outlined;
      case DuaCategory.family:
        return Icons.family_restroom_outlined;
      case DuaCategory.stress:
        return Icons.air_outlined;
      case DuaCategory.success:
        return Icons.menu_book_outlined;
      case DuaCategory.guidance:
        return Icons.explore_outlined;
      case DuaCategory.peace:
        return Icons.self_improvement_outlined;
      case DuaCategory.afterlife:
        return Icons.nights_stay_outlined;
      case DuaCategory.loveOfAllah:
        return Icons.favorite_outline;
      case DuaCategory.rabbana:
        return Icons.auto_awesome_outlined;
      case DuaCategory.adam:
        return Icons.park_outlined;
      case DuaCategory.nuh:
        return Icons.sailing_outlined;
      case DuaCategory.ibrahim:
        return Icons.local_fire_department_outlined;
      case DuaCategory.yusuf:
        return Icons.star_outline;
      case DuaCategory.ayyub:
        return Icons.healing_outlined;
      case DuaCategory.sulaiman:
        return Icons.workspace_premium_outlined;
      case DuaCategory.zakariya:
        return Icons.front_hand_outlined;
      case DuaCategory.musa:
        return Icons.waves_outlined;
      case DuaCategory.yunus:
        return Icons.anchor_outlined;
      case DuaCategory.lut:
        return Icons.location_city_outlined;
      case DuaCategory.shuayb:
        return Icons.balance_outlined;
      case DuaCategory.yaqub:
        return Icons.visibility_outlined;
      case DuaCategory.isa:
        return Icons.restaurant_outlined;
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
  Dua(
    id: 'subjected_for_us',
    category: DuaCategory.trust,
    arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ',
    transliteration: "Subhanalladhi sakhkhara lana hadha wa ma kunna lahu muqrinin",
    meaning: 'Glory be to Him who subjected this to us, though we could not have controlled it ourselves.',
    source: 'Quran, Surah Az-Zukhruf 43:13-14',
    note: 'The traveller\'s dua, said upon mounting or boarding any vehicle for a journey.',
  ),

  // --- Forgiveness & Repentance ---
  Dua(
    id: 'hidden_shirk',
    category: DuaCategory.forgiveness,
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أُشْرِكَ بِكَ وَأَنَا أَعْلَمُ، وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُ',
    transliteration: "Allahumma inni a'udhu bika an ushrika bika wa ana a'lam, wa astaghfiruka lima la a'lam",
    meaning: 'O Allah, I seek refuge in You from associating partners with You knowingly, and I seek Your forgiveness for what I do not know.',
    source: "Hadith, Musnad Ahmad",
    note: 'Guards against hidden shirk — the subtle forms of showing off or relying on other than Allah that can slip in unnoticed.',
  ),
  Dua(
    id: 'forgive_all_sins',
    category: DuaCategory.forgiveness,
    arabic: 'اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ، دِقَّهُ وَجِلَّهُ، وَأَوَّلَهُ وَآخِرَهُ',
    transliteration: "Allahummaghfir li dhanbi kullahu, diqqahu wa jillahu, wa awwalahu wa akhirahu",
    meaning: 'O Allah, forgive me all of my sins — the small and the great, the first and the last.',
    source: 'Hadith, Sahih Muslim',
  ),

  // --- Protection & Refuge ---
  Dua(
    id: 'refuge_four_evils',
    category: DuaCategory.protection,
    arabic: 'رَبِّ أَعُوذُ بِكَ مِنْ هَمَزَاتِ الشَّيَاطِينِ وَأَعُوذُ بِكَ رَبِّ أَنْ يَحْضُرُونِ',
    transliteration: "Rabbi a'udhu bika min hamazatish-shayatin wa a'udhu bika rabbi an yahdurun",
    meaning: 'My Lord, I seek refuge in You from the promptings of devils, and I seek refuge in You, my Lord, from their being present with me.',
    source: 'Quran, Surah Al-Mu\'minun 23:97-98',
  ),
  Dua(
    id: 'four_refuges',
    category: DuaCategory.protection,
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عِلْمٍ لَا يَنْفَعُ، وَمِنْ قَلْبٍ لَا يَخْشَعُ، وَمِنْ نَفْسٍ لَا تَشْبَعُ، وَمِنْ دَعْوَةٍ لَا يُسْتَجَابُ لَهَا',
    transliteration: "Allahumma inni a'udhu bika min 'ilmin la yanfa', wa min qalbin la yakhsha', wa min nafsin la tashba', wa min da'watin la yustajabu laha",
    meaning: 'O Allah, I seek refuge in You from knowledge that brings no benefit, a heart that does not humble itself, a soul that is never satisfied, and a supplication that goes unanswered.',
    source: 'Hadith, Sahih Muslim',
    note: 'Known as the dua against the "four things" the Prophet ﷺ sought refuge from.',
  ),
  Dua(
    id: 'cover_faults',
    category: DuaCategory.protection,
    arabic: 'اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي',
    transliteration: "Allahummastur 'awrati wa amin raw'ati",
    meaning: 'O Allah, cover my faults and calm my fears.',
    source: 'Hadith, Sunan Abi Dawud',
  ),
  Dua(
    id: 'refuge_disbelief_poverty',
    category: DuaCategory.protection,
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ',
    transliteration: "Allahumma inni a'udhu bika minal-kufri wal-faqr",
    meaning: 'O Allah, I seek refuge in You from disbelief and poverty.',
    source: 'Hadith, Sunan Abi Dawud',
  ),

  // --- Gratitude ---
  Dua(
    id: 'morning_gratitude',
    category: DuaCategory.gratitude,
    arabic: 'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
    transliteration: "Allahumma ma asbaha bi min ni'matin aw bi-ahadin min khalqika faminka wahdaka la sharika lak, falakal-hamdu wa lakash-shukr",
    meaning: 'O Allah, whatever blessing has reached me or any of Your creation this morning is from You alone, without partner; to You belongs all praise and to You all thanks.',
    source: 'Hadith, Sunan Abi Dawud',
    note: 'Said to complete that day\'s thankfulness when recited in the morning (swap "asbaha" for "amsa" to say it in the evening).',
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
  Dua(
    id: 'pardon_and_wellbeing',
    category: DuaCategory.health,
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
    transliteration: "Allahumma inni as'alukal-'afwa wal-'afiyata fid-dunya wal-akhirah",
    meaning: 'O Allah, I ask You for pardon and well-being in this world and the Hereafter.',
    source: 'Hadith, Sunan Ibn Majah',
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
    id: 'ask_from_bounty',
    category: DuaCategory.provision,
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    transliteration: "Allahumma inni as'aluka min fadlik",
    meaning: 'O Allah, I ask You from Your bounty.',
    source: 'Hadith, Sahih Muslim',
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

  // --- Guidance & Steadfastness ---
  Dua(
    id: 'turner_of_hearts',
    category: DuaCategory.guidance,
    arabic: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَىٰ دِينِكَ',
    transliteration: "Ya Muqallibal-qulubi thabbit qalbi 'ala dinik",
    meaning: 'O Turner of hearts, keep my heart firm upon Your religion.',
    source: "Hadith, Jami' at-Tirmidhi",
    note: 'One of the Prophet\'s ﷺ own most frequent duas.',
  ),
  Dua(
    id: 'huda_tuqa',
    category: DuaCategory.guidance,
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَىٰ وَالتُّقَىٰ وَالْعَفَافَ وَالْغِنَىٰ',
    transliteration: "Allahumma inni as'alukal-huda wat-tuqa wal-'afafa wal-ghina",
    meaning: 'O Allah, I ask You for guidance, piety, restraint, and sufficiency.',
    source: 'Hadith, Sahih Muslim',
  ),
  Dua(
    id: 'guide_and_keep_straight',
    category: DuaCategory.guidance,
    arabic: 'اللَّهُمَّ اهْدِنِي وَسَدِّدْنِي',
    transliteration: "Allahummahdini wa saddidni",
    meaning: 'O Allah, guide me and keep me straight.',
    source: 'Hadith, Sahih Muslim',
  ),
  Dua(
    id: 'inspire_right_judgment',
    category: DuaCategory.guidance,
    arabic: 'اللَّهُمَّ أَلْهِمْنِي رُشْدِي وَأَعِذْنِي مِنْ شَرِّ نَفْسِي',
    transliteration: "Allahumma alhimni rushdi wa a'idhni min sharri nafsi",
    meaning: 'O Allah, inspire me with right judgment and protect me from the evil of my own self.',
    source: "Hadith, Jami' at-Tirmidhi",
  ),

  // --- Peace & Mercy ---
  Dua(
    id: 'rely_on_mercy',
    category: DuaCategory.peace,
    arabic: 'اللَّهُمَّ رَحْمَتَكَ أَرْجُو فَلَا تَكِلْنِي إِلَىٰ نَفْسِي طَرْفَةَ عَيْنٍ',
    transliteration: "Allahumma rahmataka arju fala takilni ila nafsi tarfata 'ayn",
    meaning: 'O Allah, it is Your mercy I hope for, so do not leave me to myself for even the blink of an eye.',
    source: 'Hadith, Sunan Abi Dawud',
  ),
  Dua(
    id: 'set_right_affairs',
    category: DuaCategory.peace,
    arabic: 'اللَّهُمَّ أَصْلِحْ لِي شَأْنِي كُلَّهُ، لَا إِلَٰهَ إِلَّا أَنْتَ',
    transliteration: "Allahumma aslih li sha'ni kullahu, la ilaha illa anta",
    meaning: 'O Allah, set right all of my affairs; there is no god except You.',
    source: 'Hadith, Sunan Abi Dawud',
  ),
  Dua(
    id: 'light_in_heart',
    category: DuaCategory.peace,
    arabic: 'اللَّهُمَّ اجْعَلْ فِي قَلْبِي نُورًا',
    transliteration: "Allahummaj'al fi qalbi nura",
    meaning: 'O Allah, place light in my heart.',
    source: 'Hadith, Sahih al-Bukhari & Sahih Muslim',
    note: 'Part of a longer dua for light asked in every part of oneself — heart, sight, hearing, and all around.',
  ),
  Dua(
    id: 'doors_of_mercy',
    category: DuaCategory.peace,
    arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    transliteration: "Allahummaftah li abwaba rahmatik",
    meaning: 'O Allah, open for me the doors of Your mercy.',
    source: 'Hadith, Sahih Muslim',
    note: 'Recited on entering the mosque.',
  ),

  // --- The Hereafter ---
  Dua(
    id: 'paradise_refuge_fire',
    category: DuaCategory.afterlife,
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَأَعُوذُ بِكَ مِنَ النَّارِ',
    transliteration: "Allahumma inni as'alukal-jannata wa a'udhu bika minan-nar",
    meaning: 'O Allah, I ask You for Paradise and seek refuge in You from the Fire.',
    source: 'Hadith, Sunan Abi Dawud',
  ),

  // --- Love of Allah ---
  Dua(
    id: 'love_of_allah',
    category: DuaCategory.loveOfAllah,
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ حُبَّكَ وَحُبَّ مَنْ يُحِبُّكَ',
    transliteration: "Allahumma inni as'aluka hubbaka wa hubba man yuhibbuk",
    meaning: 'O Allah, I ask You for Your love and the love of those who love You.',
    source: "Hadith, Jami' at-Tirmidhi",
  ),

  // --- Qur'anic Rabbana Duas ---
  Dua(
    id: 'hearts_not_deviate',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً',
    transliteration: "Rabbana la tuzigh qulubana ba'da idh hadaytana wa hab lana min ladunka rahmah",
    meaning: 'Our Lord, do not let our hearts deviate after You have guided us, and grant us mercy from Yourself.',
    source: 'Quran, Surah Al-Imran 3:8',
  ),
  Dua(
    id: 'mercy_and_guidance',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
    transliteration: "Rabbana atina min ladunka rahmatan wa hayyi' lana min amrina rashada",
    meaning: 'Our Lord, grant us mercy from Yourself and prepare for us right guidance in our affair.',
    source: 'Quran, Surah Al-Kahf 18:10',
  ),
  Dua(
    id: 'avert_hellfire',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا اصْرِفْ عَنَّا عَذَابَ جَهَنَّمَ ۖ إِنَّ عَذَابَهَا كَانَ غَرَامًا',
    transliteration: "Rabbanasrif 'anna 'adhaba jahannama inna 'adhabaha kana gharama",
    meaning: 'Our Lord, avert from us the punishment of Hell; its punishment is indeed a clinging, lasting torment.',
    source: 'Quran, Surah Al-Furqan 25:65',
  ),
  Dua(
    id: 'forgive_us_and_brothers',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا اغْفِرْ لَنَا وَلِإِخْوَانِنَا الَّذِينَ سَبَقُونَا بِالْإِيمَانِ وَلَا تَجْعَلْ فِي قُلُوبِنَا غِلًّا لِلَّذِينَ آمَنُوا',
    transliteration: "Rabbanaghfir lana wa li-ikhwaninalladhina sabaquna bil-iman, wa la taj'al fi qulubina ghillan lilladhina amanu",
    meaning: 'Our Lord, forgive us and our brothers and sisters who preceded us in faith, and do not place in our hearts any resentment toward those who believe.',
    source: 'Quran, Surah Al-Hashr 59:10',
  ),
  Dua(
    id: 'perfect_our_light',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا أَتْمِمْ لَنَا نُورَنَا وَاغْفِرْ لَنَا إِنَّكَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
    transliteration: "Rabbana atmim lana nurana waghfir lana innaka 'ala kulli shay'in qadir",
    meaning: 'Our Lord, perfect our light for us and forgive us; indeed You are able to do all things.',
    source: 'Quran, Surah At-Tahrim 66:8',
  ),
  Dua(
    id: 'patience_firm_feet',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا أَفْرِغْ عَلَيْنَا صَبْرًا وَثَبِّتْ أَقْدَامَنَا',
    transliteration: "Rabbana afrigh 'alayna sabran wa thabbit aqdamana",
    meaning: 'Our Lord, pour patience upon us and make our feet firm.',
    source: 'Quran, Surah Al-Baqarah 2:250',
    note: 'Said by Talut\'s small army before facing Jalut (Goliath).',
  ),
  Dua(
    id: 'patience_die_muslim',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا أَفْرِغْ عَلَيْنَا صَبْرًا وَتَوَفَّنَا مُسْلِمِينَ',
    transliteration: "Rabbana afrigh 'alayna sabran wa tawaffana muslimin",
    meaning: 'Our Lord, pour patience upon us and let us die in submission to You.',
    source: 'Quran, Surah Al-A\'raf 7:126',
    note: 'Said by the magicians of Pharaoh upon believing in Musa\'s Lord, facing his threat of execution.',
  ),
  Dua(
    id: 'forgetfulness_forgiveness',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا... وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا أَنْتَ مَوْلَانَا',
    transliteration: "Rabbana la tu'akhidhna in nasina aw akhta'na... wa'fu 'anna waghfir lana warhamna anta mawlana",
    meaning: 'Our Lord, do not hold us accountable if we forget or err... pardon us, forgive us, and have mercy on us; You are our Protector.',
    source: 'Quran, Surah Al-Baqarah 2:286',
  ),
  Dua(
    id: 'not_without_purpose',
    category: DuaCategory.rabbana,
    arabic: 'رَبَّنَا مَا خَلَقْتَ هَٰذَا بَاطِلًا سُبْحَانَكَ فَقِنَا عَذَابَ النَّارِ',
    transliteration: "Rabbana ma khalaqta hadha batilan subhanaka faqina 'adhaban-nar",
    meaning: 'Our Lord, You did not create this without purpose; glory be to You, so protect us from the punishment of the Fire.',
    source: "Quran, Surah Al-Imran 3:191",
  ),

  // --- Prophet Adam's Dua ---
  Dua(
    id: 'adam_dua',
    category: DuaCategory.adam,
    arabic: 'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
    transliteration: 'Rabbana zalamna anfusana wa in lam taghfir lana wa tarhamna lanakunanna minal-khasirin',
    meaning: 'Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers.',
    source: 'Quran, Surah Al-A\'raf 7:23',
    note: 'The repentance of Prophet Adam (peace be upon him).',
  ),

  // --- Prophet Nuh's Duas ---
  Dua(
    id: 'nuh_dua',
    category: DuaCategory.nuh,
    arabic: 'رَبِّ إِنِّي أَعُوذُ بِكَ أَنْ أَسْأَلَكَ مَا لَيْسَ لِي بِهِ عِلْمٌ وَإِلَّا تَغْفِرْ لِي وَتَرْحَمْنِي أَكُنْ مِنَ الْخَاسِرِينَ',
    transliteration: 'Rabbi inni a\'udhu bika an as\'alaka ma laysa li bihi \'ilmun, wa illa taghfir li wa tarhamni akun minal-khasirin',
    meaning: 'My Lord, I seek refuge in You from asking that of which I have no knowledge. And unless You forgive me and have mercy upon me, I will be among the losers.',
    source: 'Quran, Surah Hud 11:47',
    note: 'The dua of Prophet Nuh (peace be upon him).',
  ),
  Dua(
    id: 'nuh_landing',
    category: DuaCategory.nuh,
    arabic: 'رَبِّ أَنْزِلْنِي مُنْزَلًا مُبَارَكًا وَأَنْتَ خَيْرُ الْمُنْزِلِينَ',
    transliteration: "Rabbi anzilni munzalan mubarakan wa anta khayrul-munzilin",
    meaning: 'My Lord, land me at a blessed landing place, and You are the best of those who bring to land.',
    source: 'Quran, Surah Al-Mu\'minun 23:29',
    note: 'The dua of Prophet Nuh (peace be upon him) after the Ark came to rest.',
  ),
  Dua(
    id: 'nuh_forgive_household',
    category: DuaCategory.nuh,
    arabic: 'رَبِّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِمَنْ دَخَلَ بَيْتِيَ مُؤْمِنًا',
    transliteration: "Rabbighfir li wa liwalidayya wa liman dakhala baytiya mu'minan",
    meaning: 'My Lord, forgive me, my parents, and whoever enters my home as a believer.',
    source: 'Quran, Surah Nuh 71:28',
    note: 'The dua of Prophet Nuh (peace be upon him) for his household and every believer.',
  ),

  // --- Prophet Ibrahim's Duas ---
  Dua(
    id: 'ibrahim_dua',
    category: DuaCategory.ibrahim,
    arabic: 'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ',
    transliteration: "Rabbij'alni muqimas-salati wa min dhurriyyati, rabbana wa taqabbal du'a",
    meaning: 'My Lord, make me an establisher of prayer, and [many] from my descendants. Our Lord, accept my supplication.',
    source: 'Quran, Surah Ibrahim 14:40',
    note: 'The dua of Prophet Ibrahim (peace be upon him).',
  ),
  Dua(
    id: 'ibrahim_forgive_parents',
    category: DuaCategory.ibrahim,
    arabic: 'رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
    transliteration: "Rabbanaghfir li wa liwalidayya wa lil-mu'minina yawma yaqumul-hisab",
    meaning: 'Our Lord, forgive me, my parents, and the believers on the Day the account is established.',
    source: 'Quran, Surah Ibrahim 14:41',
    note: 'The dua of Prophet Ibrahim (peace be upon him).',
  ),
  Dua(
    id: 'ibrahim_righteous',
    category: DuaCategory.ibrahim,
    arabic: 'رَبِّ هَبْ لِي مِنَ الصَّالِحِينَ',
    transliteration: "Rabbi hab li minas-salihin",
    meaning: 'My Lord, grant me one among the righteous.',
    source: 'Quran, Surah As-Saffat 37:100',
    note: 'The dua of Prophet Ibrahim (peace be upon him), asking for a righteous child.',
  ),
  Dua(
    id: 'ibrahim_wisdom',
    category: DuaCategory.ibrahim,
    arabic: 'رَبِّ هَبْ لِي حُكْمًا وَأَلْحِقْنِي بِالصَّالِحِينَ',
    transliteration: "Rabbi hab li hukman wa alhiqni bis-salihin",
    meaning: 'My Lord, grant me wisdom and join me with the righteous.',
    source: 'Quran, Surah Ash-Shu\'ara 26:83',
    note: 'The dua of Prophet Ibrahim (peace be upon him).',
  ),
  Dua(
    id: 'ibrahim_accept',
    category: DuaCategory.ibrahim,
    arabic: 'رَبَّنَا تَقَبَّلْ مِنَّا إِنَّكَ أَنْتَ السَّمِيعُ الْعَلِيمُ',
    transliteration: "Rabbana taqabbal minna innaka antas-sami'ul-'alim",
    meaning: 'Our Lord, accept this from us. Indeed You are the All-Hearing, the All-Knowing.',
    source: 'Quran, Surah Al-Baqarah 2:127',
    note: 'The dua of Prophet Ibrahim and Prophet Isma\'il (peace be upon them) while raising the foundations of the Ka\'ba.',
  ),
  Dua(
    id: 'ibrahim_reliance',
    category: DuaCategory.ibrahim,
    arabic: 'رَبَّنَا عَلَيْكَ تَوَكَّلْنَا وَإِلَيْكَ أَنَبْنَا وَإِلَيْكَ الْمَصِيرُ',
    transliteration: "Rabbana 'alayka tawakkalna wa ilayka anabna wa ilaykal-masir",
    meaning: 'Our Lord, upon You we rely, to You we turn, and to You is the final return.',
    source: 'Quran, Surah Al-Mumtahanah 60:4',
    note: 'The dua of Prophet Ibrahim (peace be upon him) and those with him.',
  ),
  Dua(
    id: 'ibrahim_safe_city',
    category: DuaCategory.ibrahim,
    arabic: 'رَبِّ اجْعَلْ هَٰذَا الْبَلَدَ آمِنًا وَاجْنُبْنِي وَبَنِيَّ أَنْ نَعْبُدَ الْأَصْنَامَ',
    transliteration: "Rabbij'al hadhal-balada aminan wajnubni wa baniyya an na'budal-asnam",
    meaning: 'My Lord, make this land secure, and keep me and my sons away from worshipping idols.',
    source: 'Quran, Surah Ibrahim 14:35',
    note: 'The dua of Prophet Ibrahim (peace be upon him) for Makkah.',
  ),
  Dua(
    id: 'ibrahim_truthful_tongue',
    category: DuaCategory.ibrahim,
    arabic: 'وَاجْعَلْ لِي لِسَانَ صِدْقٍ فِي الْآخِرِينَ',
    transliteration: "Waj'al li lisana sidqin fil-akhirin",
    meaning: 'And grant me a truthful reputation among later generations.',
    source: 'Quran, Surah Ash-Shu\'ara 26:84',
    note: 'The dua of Prophet Ibrahim (peace be upon him).',
  ),
  Dua(
    id: 'ibrahim_no_disgrace',
    category: DuaCategory.ibrahim,
    arabic: 'وَلَا تُخْزِنِي يَوْمَ يُبْعَثُونَ',
    transliteration: "Wa la tukhzini yawma yub'athun",
    meaning: 'And do not disgrace me on the Day they are resurrected.',
    source: 'Quran, Surah Ash-Shu\'ara 26:87',
    note: 'The dua of Prophet Ibrahim (peace be upon him).',
  ),
  Dua(
    id: 'ibrahim_submit',
    category: DuaCategory.ibrahim,
    arabic: 'رَبَّنَا وَاجْعَلْنَا مُسْلِمَيْنِ لَكَ وَمِنْ ذُرِّيَّتِنَا أُمَّةً مُسْلِمَةً لَكَ',
    transliteration: "Rabbana waj'alna muslimayni laka wa min dhurriyyatina ummatan muslimatan lak",
    meaning: 'Our Lord, make us both submit to You, and from our descendants a community submitting to You.',
    source: 'Quran, Surah Al-Baqarah 2:128',
    note: 'The dua of Prophet Ibrahim and Prophet Isma\'il (peace be upon them).',
  ),
  Dua(
    id: 'ibrahim_turned_face',
    category: DuaCategory.ibrahim,
    arabic: 'إِنِّي وَجَّهْتُ وَجْهِيَ لِلَّذِي فَطَرَ السَّمَاوَاتِ وَالْأَرْضَ حَنِيفًا وَمَا أَنَا مِنَ الْمُشْرِكِينَ',
    transliteration: "Inni wajjahtu wajhiya lilladhi fataras-samawati wal-arda hanifan wa ma ana minal-mushrikin",
    meaning: 'Indeed, I have turned my face toward Him who created the heavens and the earth, inclining toward truth, and I am not of those who associate others with Allah.',
    source: 'Quran, Surah Al-An\'am 6:79',
    note: 'The declaration of Prophet Ibrahim (peace be upon him).',
  ),

  // --- Prophet Yusuf's Dua ---
  Dua(
    id: 'yusuf_dua',
    category: DuaCategory.yusuf,
    arabic: 'فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ أَنْتَ وَلِيِّي فِي الدُّنْيَا وَالْآخِرَةِ تَوَفَّنِي مُسْلِمًا وَأَلْحِقْنِي بِالصَّالِحِينَ',
    transliteration: "Fatiras-samawati wal-ard, anta waliyyi fid-dunya wal-akhirah, tawaffani musliman wa alhiqni bis-salihin",
    meaning: 'Originator of the heavens and earth, You are my protector in this world and the Hereafter. Cause me to die as a Muslim and join me with the righteous.',
    source: 'Quran, Surah Yusuf 12:101',
    note: 'The dua of Prophet Yusuf (peace be upon him).',
  ),

  // --- Prophet Ayyub's Dua ---
  Dua(
    id: 'ayyub_dua',
    category: DuaCategory.ayyub,
    arabic: 'أَنِّي مَسَّنِيَ الضُّرُّ وَأَنْتَ أَرْحَمُ الرَّاحِمِينَ',
    transliteration: "Anni massaniyad-durru wa anta arhamur-rahimin",
    meaning: 'Indeed, adversity has touched me, and You are the Most Merciful of the merciful.',
    source: 'Quran, Surah Al-Anbiya 21:83',
    note: 'The dua of Prophet Ayyub (Job, peace be upon him), recited through a long illness.',
  ),

  // --- Prophet Sulaiman's Duas ---
  Dua(
    id: 'sulaiman_dua',
    category: DuaCategory.sulaiman,
    arabic: 'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ وَأَدْخِلْنِي بِرَحْمَتِكَ فِي عِبَادِكَ الصَّالِحِينَ',
    transliteration: "Rabbi awzi'ni an ashkura ni'mataka allati an'amta 'alayya wa 'ala walidayya wa an a'mala salihan tardahu wa adkhilni birahmatika fi 'ibadikas-salihin",
    meaning: 'My Lord, enable me to be grateful for Your favor which You bestowed upon me and upon my parents, and to do righteousness that You approve, and admit me by Your mercy among Your righteous servants.',
    source: 'Quran, Surah An-Naml 27:19',
    note: 'The dua of Prophet Sulaiman (Solomon, peace be upon him).',
  ),
  Dua(
    id: 'sulaiman_kingdom',
    category: DuaCategory.sulaiman,
    arabic: 'رَبِّ اغْفِرْ لِي وَهَبْ لِي مُلْكًا لَا يَنْبَغِي لِأَحَدٍ مِنْ بَعْدِي إِنَّكَ أَنْتَ الْوَهَّابُ',
    transliteration: "Rabbighfir li wa hab li mulkan la yanbaghi li-ahadin min ba'di innaka antal-wahhab",
    meaning: 'My Lord, forgive me and grant me a kingdom such as will not belong to anyone after me. Indeed, You are the Bestower.',
    source: 'Quran, Surah Sad 38:35',
    note: 'The dua of Prophet Sulaiman (peace be upon him).',
  ),

  // --- Prophet Zakariya's Duas ---
  Dua(
    id: 'zakariya_dua',
    category: DuaCategory.zakariya,
    arabic: 'رَبِّ لَا تَذَرْنِي فَرْدًا وَأَنْتَ خَيْرُ الْوَارِثِينَ',
    transliteration: "Rabbi la tadharni fardan wa anta khayrul-warithin",
    meaning: 'My Lord, do not leave me alone, while You are the best of inheritors.',
    source: 'Quran, Surah Al-Anbiya 21:89',
    note: 'The dua of Prophet Zakariya (peace be upon him), asking for an heir.',
  ),
  Dua(
    id: 'zakariya_offspring',
    category: DuaCategory.zakariya,
    arabic: 'رَبِّ هَبْ لِي مِنْ لَدُنْكَ ذُرِّيَّةً طَيِّبَةً إِنَّكَ سَمِيعُ الدُّعَاءِ',
    transliteration: "Rabbi hab li min ladunka dhurriyyatan tayyibatan innaka sami'ud-du'a'",
    meaning: 'My Lord, grant me from Yourself good offspring. Indeed, You are the Hearer of supplication.',
    source: 'Quran, Surah Al-Imran 3:38',
    note: 'The dua of Prophet Zakariya (peace be upon him).',
  ),

  // --- Prophet Musa's Duas ---
  Dua(
    id: 'musa_speech',
    category: DuaCategory.musa,
    arabic: 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي يَفْقَهُوا قَوْلِي',
    transliteration: "Rabbish-rah li sadri, wa yassir li amri, wahlul 'uqdatan min lisani, yafqahu qawli",
    meaning: 'My Lord, expand for me my chest, ease for me my task, and untie the knot from my tongue that they may understand my speech.',
    source: 'Quran, Surah Ta-Ha 20:25-28',
    note: 'The dua of Prophet Musa (Moses, peace be upon him) before confronting Pharaoh — recited for confidence and clarity in speech.',
  ),
  Dua(
    id: 'musa_in_need',
    category: DuaCategory.musa,
    arabic: 'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
    transliteration: 'Rabbi inni lima anzalta ilayya min khayrin faqir',
    meaning: 'My Lord, indeed I am in need of whatever good You would send down to me.',
    source: 'Quran, Surah Al-Qasas 28:24',
    note: 'The dua of Prophet Musa (Moses, peace be upon him) as a fugitive and stranger in Madyan.',
  ),
  Dua(
    id: 'musa_wronged',
    category: DuaCategory.musa,
    arabic: 'رَبِّ إِنِّي ظَلَمْتُ نَفْسِي فَاغْفِرْ لِي',
    transliteration: "Rabbi inni zalamtu nafsi faghfir li",
    meaning: 'My Lord, indeed I have wronged myself, so forgive me.',
    source: 'Quran, Surah Al-Qasas 28:16',
    note: 'The dua of Prophet Musa (peace be upon him) after accidentally killing a man.',
  ),
  Dua(
    id: 'musa_save',
    category: DuaCategory.musa,
    arabic: 'رَبِّ نَجِّنِي مِنَ الْقَوْمِ الظَّالِمِينَ',
    transliteration: "Rabbi najjini minal-qawmiz-zalimin",
    meaning: 'My Lord, save me from the wrongdoing people.',
    source: 'Quran, Surah Al-Qasas 28:21',
    note: 'The dua of Prophet Musa (peace be upon him) as he fled Egypt.',
  ),
  Dua(
    id: 'musa_guide',
    category: DuaCategory.musa,
    arabic: 'عَسَىٰ رَبِّي أَنْ يَهْدِيَنِي سَوَاءَ السَّبِيلِ',
    transliteration: "'Asa rabbi an yahdiyani sawa'as-sabil",
    meaning: 'Perhaps my Lord will guide me to the right way.',
    source: 'Quran, Surah Al-Qasas 28:22',
    note: 'The hope of Prophet Musa (peace be upon him) on the road to Madyan.',
  ),
  Dua(
    id: 'musa_protector',
    category: DuaCategory.musa,
    arabic: 'أَنْتَ وَلِيُّنَا فَاغْفِرْ لَنَا وَارْحَمْنَا وَأَنْتَ خَيْرُ الْغَافِرِينَ',
    transliteration: "Anta waliyyuna faghfir lana warhamna wa anta khayrul-ghafirin",
    meaning: 'You are our Protector, so forgive us and have mercy on us; You are the best of those who forgive.',
    source: 'Quran, Surah Al-A\'raf 7:155',
    note: 'The dua of Prophet Musa (peace be upon him) on behalf of his people.',
  ),
  Dua(
    id: 'musa_write_good',
    category: DuaCategory.musa,
    arabic: 'وَاكْتُبْ لَنَا فِي هَٰذِهِ الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ إِنَّا هُدْنَا إِلَيْكَ',
    transliteration: "Waktub lana fi hadhihid-dunya hasanatan wa fil-akhirati inna hudna ilayk",
    meaning: 'And ordain for us in this world [that which is] good, and in the Hereafter as well. Indeed, we have turned back to You.',
    source: 'Quran, Surah Al-A\'raf 7:156',
    note: 'The dua of Prophet Musa (peace be upon him).',
  ),
  Dua(
    id: 'musa_with_me',
    category: DuaCategory.musa,
    arabic: 'إِنَّ مَعِيَ رَبِّي سَيَهْدِينِ',
    transliteration: "Inna ma'iya rabbi sayahdin",
    meaning: 'Indeed, my Lord is with me; He will guide me.',
    source: 'Quran, Surah Ash-Shu\'ara 26:62',
    note: 'The reassurance of Prophet Musa (peace be upon him) to his people at the shore of the sea, with Pharaoh\'s army behind them.',
  ),

  // --- Prophet Yunus's Dua ---
  Dua(
    id: 'ayat_karima',
    category: DuaCategory.yunus,
    arabic: 'لَا إِلَٰهَ إِلَّآ أَنتَ سُبْحَٰنَكَ إِنِّى كُنتُ مِنَ ٱلظَّٰلِمِينَ',
    transliteration: 'La ilaha illa anta subhanaka inni kuntu minaz-zalimin',
    meaning: 'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.',
    source: 'Quran, Surah Al-Anbiya 21:87',
    note: "Known as Ayat al-Karima — the dua of Prophet Yunus (Jonah, peace be upon him) from inside the whale, recited for relief from deep distress and grief.",
  ),

  // --- Prophet Lut's Duas ---
  Dua(
    id: 'lut_save_family',
    category: DuaCategory.lut,
    arabic: 'رَبِّ نَجِّنِي وَأَهْلِي مِمَّا يَعْمَلُونَ',
    transliteration: "Rabbi najjini wa ahli mimma ya'malun",
    meaning: 'My Lord, save me and my family from what they do.',
    source: 'Quran, Surah Ash-Shu\'ara 26:169',
    note: 'The dua of Prophet Lut (Lot, peace be upon him) amidst his people\'s wrongdoing.',
  ),
  Dua(
    id: 'lut_help',
    category: DuaCategory.lut,
    arabic: 'رَبِّ انْصُرْنِي عَلَى الْقَوْمِ الْمُفْسِدِينَ',
    transliteration: "Rabbinsurni 'alal-qawmil-mufsidin",
    meaning: 'My Lord, help me against the corrupting people.',
    source: 'Quran, Surah Al-\'Ankabut 29:30',
    note: 'The dua of Prophet Lut (peace be upon him).',
  ),

  // --- Prophet Shu'ayb's Duas ---
  Dua(
    id: 'shuayb_judge',
    category: DuaCategory.shuayb,
    arabic: 'رَبَّنَا افْتَحْ بَيْنَنَا وَبَيْنَ قَوْمِنَا بِالْحَقِّ وَأَنْتَ خَيْرُ الْفَاتِحِينَ',
    transliteration: "Rabbanaf-tah baynana wa bayna qawmina bil-haqqi wa anta khayrul-fatihin",
    meaning: 'Our Lord, decide between us and our people in truth, and You are the best of those who decide.',
    source: 'Quran, Surah Al-A\'raf 7:89',
    note: 'The dua of Prophet Shu\'ayb (peace be upon him) and the believers with him.',
  ),
  Dua(
    id: 'shuayb_success',
    category: DuaCategory.shuayb,
    arabic: 'وَمَا تَوْفِيقِي إِلَّا بِاللَّهِ ۚ عَلَيْهِ تَوَكَّلْتُ وَإِلَيْهِ أُنِيبُ',
    transliteration: "Wa ma tawfiqi illa billah, 'alayhi tawakkaltu wa ilayhi unib",
    meaning: 'My success is not but through Allah. In Him I have relied, and to Him I return.',
    source: 'Quran, Surah Hud 11:88',
    note: 'The declaration of Prophet Shu\'ayb (peace be upon him) to his people.',
  ),

  // --- Prophet Ya'qub's Duas ---
  Dua(
    id: 'yaqub_complaint',
    category: DuaCategory.yaqub,
    arabic: 'اللَّهُ الْمُسْتَعَانُ عَلَىٰ مَا تَصِفُونَ',
    transliteration: "Allahul-musta'anu 'ala ma tasifun",
    meaning: 'Allah is the One sought for help against what you describe.',
    source: 'Quran, Surah Yusuf 12:18',
    note: 'The response of Prophet Ya\'qub (Jacob, peace be upon him) upon hearing of his son Yusuf.',
  ),
  Dua(
    id: 'yaqub_grief',
    category: DuaCategory.yaqub,
    arabic: 'إِنَّمَا أَشْكُو بَثِّي وَحُزْنِي إِلَى اللَّهِ',
    transliteration: "Innama ashku baththi wa huzni ilallah",
    meaning: 'I only complain of my suffering and my grief to Allah.',
    source: 'Quran, Surah Yusuf 12:86',
    note: 'Said by Prophet Ya\'qub (peace be upon him), grieving for his son Yusuf for many years.',
  ),

  // --- Prophet Isa's Dua ---
  Dua(
    id: 'isa_table',
    category: DuaCategory.isa,
    arabic: 'رَبَّنَا أَنْزِلْ عَلَيْنَا مَائِدَةً مِنَ السَّمَاءِ تَكُونُ لَنَا عِيدًا',
    transliteration: "Rabbana anzil 'alayna ma'idatan minas-sama'i takunu lana 'idan",
    meaning: 'Our Lord, send down to us a table [spread with food] from heaven to be a festival for us.',
    source: 'Quran, Surah Al-Ma\'idah 5:114',
    note: 'The request of the disciples to Prophet Isa (Jesus, peace be upon him), who then made this dua on their behalf.',
  ),
];

List<Dua> duasFor(DuaCategory category) =>
    duas.where((d) => d.category == category).toList();
