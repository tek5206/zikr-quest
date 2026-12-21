import 'app_language.dart';

/// Verses on the virtue of dhikr, shown on the Home dashboard's ayah card
/// (which scrolls within its own fixed-height area, since this list has
/// grown well past what fits on screen at once).
///
/// The Turkish wording is exactly what was given — kept verbatim, including
/// its own truncation on the third verse, and including two verses (Zümer,
/// 22 and Ankebût, 45) that were given twice, each time as a different
/// rendering of the same ayah — both kept as separate entries rather than
/// merged. The other locales are this app's own rendering of each verse's
/// meaning (not copied from any single named published translation), except
/// Arabic, which shows the actual Qur'anic text itself rather than a
/// translation of the Turkish back into Arabic.
class AyahVerse {
  final Map<String, String> text;
  final Map<String, String> citation;

  const AyahVerse({required this.text, required this.citation});

  String localizedText(AppLanguage lang) =>
      text[lang.code] ?? text['en'] ?? text.values.first;

  String localizedCitation(AppLanguage lang) =>
      citation[lang.code] ?? citation['en'] ?? citation.values.first;
}

const List<AyahVerse> ayahVerses = [
  AyahVerse(
    text: {
      'tr': "İman edenlerin kalpleri ancak Allah'ın zikriyle mutmain olur.",
      'en': 'Verily, it is in the remembrance of Allah that hearts find rest.',
      'de': 'Wahrlich, im Gedenken Gottes finden die Herzen Ruhe.',
      'ar': 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      'es': 'En verdad, es con el recuerdo de Dios que los corazones hallan sosiego.',
      'bn': 'নিশ্চয়ই আল্লাহর স্মরণেই অন্তর প্রশান্তি লাভ করে।',
      'hi': 'निःसंदेह, अल्लाह के ज़िक्र से ही दिलों को सुकून मिलता है।',
    },
    citation: {
      'tr': "Ra'd, 28",
      'en': "Ar-Ra'd, 28",
      'de': 'Ar-Ra\'d, 28',
      'ar': 'الرعد، 28',
      'es': "Ar-Ra'd, 28",
      'bn': "Ar-Ra'd, 28",
      'hi': "Ar-Ra'd, 28",
    },
  ),
  AyahVerse(
    text: {
      'tr': 'Beni zikrediniz, anınız ki ben de sizi anayım. Bana şükredin ve küfre sapmayın.',
      'en': 'So remember Me; I will remember you. And be grateful to Me and do not deny Me.',
      'de': 'So gedenkt Meiner, Ich werde euer gedenken; seid Mir dankbar und seid nicht undankbar.',
      'ar': 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
      'es':
          'Así pues, recordadme, que Yo os recordaré; sed agradecidos conmigo y no seáis desagradecidos.',
      'bn':
          'অতএব তোমরা আমাকে স্মরণ করো, আমিও তোমাদের স্মরণ করব; আমার প্রতি কৃতজ্ঞ হও এবং অকৃতজ্ঞ হয়ো না।',
      'hi': 'सो तुम मुझे याद करो, मैं तुम्हें याद रखूँगा; मेरा शुक्र अदा करो और नाशुक्री न करो।',
    },
    citation: {
      'tr': 'Bakara, 152',
      'en': 'Al-Baqarah, 152',
      'de': 'Al-Baqarah, 152',
      'ar': 'البقرة، 152',
      'es': 'Al-Baqarah, 152',
      'bn': 'Al-Baqarah, 152',
      'hi': 'Al-Baqarah, 152',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Allah'ı nefsinde, içinde huşû ve korku ile an, gece gündüz açık gizli onu zikret...",
      'en':
          'And remember your Lord within yourself in humility and in fear, without raising your voice, in the mornings and the evenings, and do not be among the heedless.',
      'de': 'Und gedenke deines Herrn in deinem Inneren, in Demut und Furcht, ohne die Stimme zu erheben, morgens und abends, und sei nicht unter den Unachtsamen.',
      'ar':
          'وَاذْكُر رَّبَّكَ فِي نَفْسِكَ تَضَرُّعًا وَخِيفَةً وَدُونَ الْجَهْرِ مِنَ الْقَوْلِ بِالْغُدُوِّ وَالْآصَالِ وَلَا تَكُن مِّنَ الْغَافِلِينَ',
      'es':
          'Y recuerda a tu Señor en tu interior, con humildad y temor, sin alzar la voz, por la mañana y por la tarde, y no seas de los desatentos.',
      'bn':
          'আর তুমি তোমার প্রভুকে অন্তরে স্মরণ কর বিনয় ও ভয়ের সাথে, নিচু স্বরে, সকালে ও সন্ধ্যায়, এবং গাফিলদের অন্তর্ভুক্ত হয়ো না।',
      'hi':
          'और अपने रब को अपने दिल में, विनम्रता और भय के साथ, धीमी आवाज़ में, सुबह और शाम याद करो, और ग़ाफ़िलों में से न बनो।',
    },
    citation: {
      'tr': "A'râf, 205",
      'en': "Al-A'raf, 205",
      'de': 'Al-A\'raf, 205',
      'ar': 'الأعراف، 205',
      'es': "Al-A'raf, 205",
      'bn': "Al-A'raf, 205",
      'hi': "Al-A'raf, 205",
    },
  ),
  AyahVerse(
    text: {
      'tr': "Allah'ı çok zikret ve gece gündüz onu tesbih et.",
      'en': 'Remember your Lord much, and glorify Him in the evening and the morning.',
      'de': 'Gedenke deines Herrn oft und preise Ihn abends und morgens.',
      'ar': 'وَاذْكُر رَّبَّكَ كَثِيرًا وَسَبِّحْ بِالْعَشِيِّ وَالْإِبْكَارِ',
      'es': 'Recuerda mucho a tu Señor y glorifícalo al atardecer y al amanecer.',
      'bn': 'তোমার প্রভুকে অধিক স্মরণ করো এবং সকাল-সন্ধ্যায় তাঁর পবিত্রতা ঘোষণা করো।',
      'hi': 'अपने रब को ख़ूब याद करो और सुबह-शाम उसकी तस्बीह करो।',
    },
    citation: {
      'tr': 'Âl-i İmrân, 41',
      'en': 'Aal-e-Imran, 41',
      'de': 'Aal-e-Imran, 41',
      'ar': 'آل عمران، 41',
      'es': 'Al-i Imran, 41',
      'bn': 'Al-i Imran, 41',
      'hi': 'Al-i Imran, 41',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Kalpleri, Allah'ı zikretmek husûsunda katılaşmış olanlara yazıklar olsun; işte bunlar apaçık dalâlettedirler.",
      'en':
          'So woe to those whose hearts are hardened against the remembrance of Allah — they are clearly astray.',
      'de': 'So wehe denen, deren Herzen gegen das Gedenken Gottes verhärtet sind — sie befinden sich in offenkundigem Irrtum.',
      'ar': 'فَوَيْلٌ لِّلْقَاسِيَةِ قُلُوبُهُم مِّن ذِكْرِ اللَّهِ ۚ أُولَٰئِكَ فِي ضَلَالٍ مُّبِينٍ',
      'es':
          '¡Ay de aquellos cuyos corazones se han endurecido ante el recuerdo de Dios! Ésos están en un extravío evidente.',
      'bn':
          'অতএব যাদের অন্তর আল্লাহর স্মরণের ব্যাপারে কঠোর হয়ে গেছে, তাদের জন্য দুর্ভোগ; তারা স্পষ্ট বিভ্রান্তিতে রয়েছে।',
      'hi':
          'तो उन लोगों के लिए विनाश है जिनके दिल अल्लाह की याद से सख़्त हो गए हैं; वे खुली गुमराही में हैं।',
    },
    citation: {
      'tr': 'ez-Zümer, 22',
      'en': 'Az-Zumar, 22',
      'de': 'Az-Zumar, 22',
      'ar': 'الزمر، 22',
      'es': 'Az-Zumar, 22',
      'bn': 'Az-Zumar, 22',
      'hi': 'Az-Zumar, 22',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          'Namaz kılınız, muhakkak ki namaz, insanları kötülüklerden ve inkara sapmaktan korur. Allah\'ı anmak en büyük ibâdettir.',
      'en':
          'Establish prayer; indeed, prayer restrains from immorality and wrongdoing. And the remembrance of Allah is greater.',
      'de': 'Verrichte das Gebet; wahrlich, das Gebet hält von Schändlichem und Bösem ab. Und das Gedenken Gottes ist das Größte.',
      'ar': 'وَأَقِمِ الصَّلَاةَ ۖ إِنَّ الصَّلَاةَ تَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنكَرِ ۗ وَلَذِكْرُ اللَّهِ أَكْبَرُ',
      'es':
          'Realiza la oración; en verdad, la oración aparta de lo indecente y lo reprobable. Y el recuerdo de Dios es aún mayor.',
      'bn':
          'আর নামাজ কায়েম করো, নিশ্চয়ই নামাজ অশ্লীলতা ও মন্দ কাজ থেকে বিরত রাখে; আর আল্লাহর স্মরণ সর্বশ্রেষ্ঠ।',
      'hi':
          'नमाज़ क़ायम करो; निःसंदेह नमाज़ बेहयाई और बुराई से रोकती है, और अल्लाह का ज़िक्र सबसे बड़ी चीज़ है।',
    },
    citation: {
      'tr': 'Ankebût, 45',
      'en': 'Al-Ankabut, 45',
      'de': 'Al-Ankabut, 45',
      'ar': 'العنكبوت، 45',
      'es': 'Al-Ankabut, 45',
      'bn': 'Al-Ankabut, 45',
      'hi': 'Al-Ankabut, 45',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Allah'ın azabından korkarak, Rabbının rahmetini umarak gecenin (ilerleyen) saatlerinde secdeye kapananlar, ayakta durur hâlde tâat ve ibâdet eden kimseler, Allah'ın rahmet ve mağfiretine nâil olurlar.",
      'en':
          'Is one who is devoutly obedient during periods of the night, prostrating and standing, fearing the Hereafter and hoping for the mercy of his Lord, [like one who does not]?',
      'de': 'Ist etwa der, der in den Stunden der Nacht andächtig ist, niederfallend und stehend, das Jenseits fürchtend und auf die Barmherzigkeit seines Herrn hoffend, [wie der, der es nicht tut]?',
      'ar': 'أَمَّنْ هُوَ قَانِتٌ آنَاءَ اللَّيْلِ سَاجِدًا وَقَائِمًا يَحْذَرُ الْآخِرَةَ وَيَرْجُو رَحْمَةَ رَبِّهِ',
      'es':
          '¿Acaso quien se postra y permanece de pie devotamente durante las horas de la noche, temiendo la otra vida y esperando la misericordia de su Señor, es igual a quien no lo hace?',
      'bn':
          'যে ব্যক্তি রাতের বেলায় সিজদারত ও দণ্ডায়মান অবস্থায় অনুগত থাকে, আখিরাতকে ভয় করে এবং তার প্রভুর রহমত কামনা করে, (সে কি তার মতো যে তা করে না)?',
      'hi':
          'क्या वह व्यक्ति जो रात की घड़ियों में सजदा करते हुए और खड़े होकर आज्ञाकारी है, आख़िरत से डरता है और अपने रब की दया की उम्मीद रखता है, (उस जैसा है जो ऐसा नहीं करता)?',
    },
    citation: {
      'tr': 'Zümer, 9',
      'en': 'Az-Zumar, 9',
      'de': 'Az-Zumar, 9',
      'ar': 'الزمر، 9',
      'es': 'Az-Zumar, 9',
      'bn': 'Az-Zumar, 9',
      'hi': 'Az-Zumar, 9',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Onlar, ayakta iken, otururken, yan yatarken Allah'ı zikrederler ve göklerin ve yerin yaratılışı konusunda düşünürler. (Ve derler ki:) \"Rabbimiz, Sen bunu boşuna yaratmadın. Sen pek Yücesin, bizi ateşin azabından koru.\"",
      'en':
          'Those who remember Allah while standing, sitting, or lying on their sides and reflect upon the creation of the heavens and the earth: "Our Lord, You did not create this aimlessly; exalted are You, so protect us from the punishment of the Fire."',
      'de': 'Diejenigen, die Gottes im Stehen, Sitzen und auf ihrer Seite liegend gedenken und über die Erschaffung der Himmel und der Erde nachdenken: "Unser Herr, Du hast dies nicht umsonst erschaffen; gepriesen seist Du, so bewahre uns vor der Strafe des Feuers."',
      'ar':
          'الَّذِينَ يَذْكُرُونَ اللَّهَ قِيَامًا وَقُعُودًا وَعَلَىٰ جُنُوبِهِمْ وَيَتَفَكَّرُونَ فِي خَلْقِ السَّمَاوَاتِ وَالْأَرْضِ رَبَّنَا مَا خَلَقْتَ هَٰذَا بَاطِلًا سُبْحَانَكَ فَقِنَا عَذَابَ النَّارِ',
      'es':
          'Quienes recuerdan a Dios de pie, sentados y recostados, y reflexionan sobre la creación de los cielos y la tierra: "¡Señor nuestro! No has creado esto en vano. ¡Gloria a Ti! Protégenos del castigo del Fuego."',
      'bn':
          'যারা দাঁড়িয়ে, বসে ও কাত হয়ে আল্লাহকে স্মরণ করে এবং আকাশমণ্ডলী ও পৃথিবীর সৃষ্টি নিয়ে চিন্তা করে, (বলে) "হে আমাদের প্রভু! তুমি এসব অনর্থক সৃষ্টি করোনি; তুমি পবিত্র, আমাদের আগুনের শাস্তি থেকে রক্ষা করো।"',
      'hi':
          'जो खड़े, बैठे और करवट लेटे हुए अल्लाह को याद करते हैं और आकाशों व धरती की रचना पर चिंतन करते हैं: "ऐ हमारे रब! तूने यह व्यर्थ नहीं बनाया; तू पाक है, हमें आग के अज़ाब से बचा।"',
    },
    citation: {
      'tr': 'Âl-i İmrân, 191',
      'en': 'Aal-e-Imran, 191',
      'de': 'Aal-e-Imran, 191',
      'ar': 'آل عمران، 191',
      'es': 'Al-i Imran, 191',
      'bn': 'Al-i Imran, 191',
      'hi': 'Al-i Imran, 191',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Namazı bitirdiğinizde, Allah'ı ayaktayken, otururken ve yan yatarken zikredin. Artık 'güvenliğe kavuşursanız' namazı dosdoğru kılın. Çünkü namaz, mü'minler üzerinde vakitleri belirlenmiş bir farzdır.",
      'en':
          'When you have completed the prayer, remember Allah standing, sitting, and lying on your sides. And when you are secure, establish prayer; indeed, prayer has been decreed upon the believers at specified times.',
      'de': 'Wenn ihr das Gebet beendet habt, gedenkt Gottes im Stehen, Sitzen und auf eurer Seite liegend. Und wenn ihr in Sicherheit seid, verrichtet das Gebet; denn das Gebet ist den Gläubigen zu festgesetzten Zeiten vorgeschrieben.',
      'ar':
          'فَإِذَا قَضَيْتُمُ الصَّلَاةَ فَاذْكُرُوا اللَّهَ قِيَامًا وَقُعُودًا وَعَلَىٰ جُنُوبِكُمْ ۚ فَإِذَا اطْمَأْنَنتُمْ فَأَقِيمُوا الصَّلَاةَ ۚ إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا',
      'es':
          'Cuando hayáis terminado la oración, recordad a Dios de pie, sentados y recostados. Y cuando estéis en seguridad, cumplid la oración; la oración es, para los creyentes, un deber con tiempos fijados.',
      'bn':
          'যখন তোমরা নামাজ শেষ করবে, তখন দাঁড়িয়ে, বসে ও কাত হয়ে আল্লাহকে স্মরণ করো। আর যখন নিরাপদ হও তখন নামাজ কায়েম করো; নিশ্চয়ই নামাজ মুমিনদের উপর নির্দিষ্ট সময়ে ফরজ করা হয়েছে।',
      'hi':
          'जब तुम नमाज़ पूरी कर लो तो खड़े, बैठे और करवट लेटे हुए अल्लाह को याद करो। और जब सुरक्षित हो जाओ तो नमाज़ क़ायम करो; निःसंदेह नमाज़ ईमान वालों पर नियत समय पर फ़र्ज़ है।',
    },
    citation: {
      'tr': 'Nisâ, 103',
      'en': 'An-Nisa, 103',
      'de': 'An-Nisa, 103',
      'ar': 'النساء، 103',
      'es': 'An-Nisa, 103',
      'bn': 'An-Nisa, 103',
      'hi': 'An-Nisa, 103',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Ey iman edenler, bir toplulukla karşı karşıya geldiğiniz zaman, dayanıklılık gösterin ve Allah'ı çokça zikredin. Ki kurtuluş (felah) bulasınız.",
      'en':
          'O you who believe, when you encounter a company [of the enemy], stand firm and remember Allah much, that you may be successful.',
      'de': 'O ihr, die ihr glaubt, wenn ihr auf eine Schar trefft, so steht fest und gedenkt Gottes oft, auf dass ihr Erfolg habt.',
      'ar': 'يَا أَيُّهَا الَّذِينَ آمَنُوا إِذَا لَقِيتُمْ فِئَةً فَاثْبُتُوا وَاذْكُرُوا اللَّهَ كَثِيرًا لَّعَلَّكُمْ تُفْلِحُونَ',
      'es':
          '¡Oh, los que creéis! Cuando os enfrentéis a una tropa, manteneos firmes y recordad mucho a Dios, para que triunféis.',
      'bn':
          'হে ঈমানদারগণ! যখন তোমরা কোনো দলের মুখোমুখি হও, তখন অবিচল থাকো এবং আল্লাহকে অধিক স্মরণ করো, যাতে তোমরা সফল হতে পারো।',
      'hi':
          'ऐ ईमान वालो! जब तुम किसी जत्थे से मुठभेड़ करो तो डटे रहो और अल्लाह को ख़ूब याद करो, ताकि तुम कामयाब हो जाओ।',
    },
    citation: {
      'tr': 'Enfâl, 45',
      'en': 'Al-Anfal, 45',
      'de': 'Al-Anfal, 45',
      'ar': 'الأنفال، 45',
      'es': 'Al-Anfal, 45',
      'bn': 'Al-Anfal, 45',
      'hi': 'Al-Anfal, 45',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Andolsun, sizin için, Allah'ı ve ahiret gününü umanlar ve Allah'ı çokça zikredenler için Allah'ın Resûlü'nde güzel bir örnek vardır.",
      'en':
          'There has certainly been for you in the Messenger of Allah an excellent example for whoever hopes in Allah and the Last Day and remembers Allah often.',
      'de': 'Wahrlich, im Gesandten Gottes habt ihr ein schönes Vorbild für jeden, der auf Gott und den Jüngsten Tag hofft und Gottes oft gedenkt.',
      'ar':
          'لَّقَدْ كَانَ لَكُمْ فِي رَسُولِ اللَّهِ أُسْوَةٌ حَسَنَةٌ لِّمَن كَانَ يَرْجُو اللَّهَ وَالْيَوْمَ الْآخِرَ وَذَكَرَ اللَّهَ كَثِيرًا',
      'es':
          'Ciertamente, tenéis en el Mensajero de Dios un bello ejemplo para quien espera en Dios y el Último Día y recuerda mucho a Dios.',
      'bn':
          'নিশ্চয়ই তোমাদের জন্য আল্লাহর রাসূলের মধ্যে রয়েছে উত্তম আদর্শ, তার জন্য যে আল্লাহ ও শেষ দিনের আশা রাখে এবং আল্লাহকে অধিক স্মরণ করে।',
      'hi':
          'निश्चय ही तुम्हारे लिए अल्लाह के रसूल में एक उत्तम नमूना है, उसके लिए जो अल्लाह और आख़िरत के दिन की उम्मीद रखता है और अल्लाह को अधिक याद करता है।',
    },
    citation: {
      'tr': 'Ahzâb, 21',
      'en': 'Al-Ahzab, 21',
      'de': 'Al-Ahzab, 21',
      'ar': 'الأحزاب، 21',
      'es': 'Al-Ahzab, 21',
      'bn': 'Al-Ahzab, 21',
      'hi': 'Al-Ahzab, 21',
    },
  ),
  AyahVerse(
    text: {
      'tr': "Ey iman edenler, Allah'ı çokça zikredin.",
      'en': 'O you who believe, remember Allah with much remembrance.',
      'de': 'O ihr, die ihr glaubt, gedenkt Gottes in reichlichem Gedenken.',
      'ar': 'يَا أَيُّهَا الَّذِينَ آمَنُوا اذْكُرُوا اللَّهَ ذِكْرًا كَثِيرًا',
      'es': '¡Oh, los que creéis! Recordad mucho a Dios.',
      'bn': 'হে ঈমানদারগণ! আল্লাহকে অধিক পরিমাণে স্মরণ করো।',
      'hi': 'ऐ ईमान वालो! अल्लाह को बहुत ज़्यादा याद करो।',
    },
    citation: {
      'tr': 'Ahzâb, 41',
      'en': 'Al-Ahzab, 41',
      'de': 'Al-Ahzab, 41',
      'ar': 'الأحزاب، 41',
      'es': 'Al-Ahzab, 41',
      'bn': 'Al-Ahzab, 41',
      'hi': 'Al-Ahzab, 41',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Andolsun Biz Kur'an'ı zikr (öğüt alıp düşünmek) için kolaylaştırdık. Fakat öğüt alıp-düşünen var mı?",
      'en': 'And We have certainly made the Qur\'an easy for remembrance, so is there any who will remember?',
      'de': 'Und Wir haben den Koran wahrlich leicht gemacht zur Ermahnung; gibt es also einen, der sich ermahnen lässt?',
      'ar': 'وَلَقَدْ يَسَّرْنَا الْقُرْآنَ لِلذِّكْرِ فَهَلْ مِن مُّدَّكِرٍ',
      'es': 'Y en verdad, hemos hecho fácil el Corán para el recuerdo; ¿hay alguien que recapacite?',
      'bn': 'আর আমি কুরআনকে উপদেশ গ্রহণের জন্য সহজ করে দিয়েছি; তবে কি কোনো উপদেশ গ্রহণকারী আছে?',
      'hi': 'और निःसंदेह हमने क़ुरआन को नसीहत के लिए आसान बना दिया है, तो क्या कोई नसीहत हासिल करने वाला है?',
    },
    citation: {
      'tr': 'Kamer, 32',
      'en': 'Al-Qamar, 32',
      'de': 'Al-Qamar, 32',
      'ar': 'القمر، 32',
      'es': 'Al-Qamar, 32',
      'bn': 'Al-Qamar, 32',
      'hi': 'Al-Qamar, 32',
    },
  ),
  AyahVerse(
    text: {
      'tr': "Rabbinin ismini zikret ve herşeyden kendini çekerek yalnızca O'na yönel.",
      'en': 'And remember the name of your Lord and devote yourself to Him with [complete] devotion.',
      'de': 'Und gedenke des Namens deines Herrn und widme dich Ihm in völliger Hingabe.',
      'ar': 'وَاذْكُرِ اسْمَ رَبِّكَ وَتَبَتَّلْ إِلَيْهِ تَبْتِيلًا',
      'es': 'Y recuerda el nombre de tu Señor, y dedícate a Él por completo.',
      'bn': 'আর তোমার প্রভুর নাম স্মরণ করো এবং তাঁর দিকেই একনিষ্ঠভাবে মনোনিবেশ করো।',
      'hi': 'और अपने रब का नाम याद करो और पूरी तरह उसी की ओर रुख़ करो।',
    },
    citation: {
      'tr': 'Müzzemmil, 8',
      'en': 'Al-Muzzammil, 8',
      'de': 'Al-Muzzammil, 8',
      'ar': 'المزمل، 8',
      'es': 'Al-Muzzammil, 8',
      'bn': 'Al-Muzzammil, 8',
      'hi': 'Al-Muzzammil, 8',
    },
  ),
  AyahVerse(
    text: {
      'tr': 'Ve sabah, akşam Rabbinin adını zikret.',
      'en': 'And remember the name of your Lord morning and evening.',
      'de': 'Und gedenke des Namens deines Herrn morgens und abends.',
      'ar': 'وَاذْكُرِ اسْمَ رَبِّكَ بُكْرَةً وَأَصِيلًا',
      'es': 'Y recuerda el nombre de tu Señor por la mañana y por la tarde.',
      'bn': 'আর সকাল-সন্ধ্যায় তোমার প্রভুর নাম স্মরণ করো।',
      'hi': 'और सुबह-शाम अपने रब का नाम याद करो।',
    },
    citation: {
      'tr': 'İnsan, 25',
      'en': 'Al-Insan, 25',
      'de': 'Al-Insan, 25',
      'ar': 'الإنسان، 25',
      'es': 'Al-Insan, 25',
      'bn': 'Al-Insan, 25',
      'hi': 'Al-Insan, 25',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Ey îmân edenler! Sakın mallarınız ve evlâtlarınız, sizi Allâh'ı zikretmekten alıkoymasın! Kim böyle yaparsa, işte onlar hüsrâna uğrayanların ta kendileridir.",
      'en':
          'O you who believe, let not your wealth and your children divert you from the remembrance of Allah. And whoever does that — it is those who are the losers.',
      'de': 'O ihr, die ihr glaubt, lasst nicht euren Besitz und eure Kinder euch vom Gedenken Gottes ablenken. Und wer das tut — das sind die Verlierer.',
      'ar':
          'يَا أَيُّهَا الَّذِينَ آمَنُوا لَا تُلْهِكُمْ أَمْوَالُكُمْ وَلَا أَوْلَادُكُمْ عَن ذِكْرِ اللَّهِ ۚ وَمَن يَفْعَلْ ذَٰلِكَ فَأُولَٰئِكَ هُمُ الْخَاسِرُونَ',
      'es':
          '¡Oh, los que creéis! Que ni vuestros bienes ni vuestros hijos os distraigan del recuerdo de Dios. Quien lo haga, esos son los perdedores.',
      'bn':
          'হে ঈমানদারগণ! তোমাদের ধন-সম্পদ ও সন্তান-সন্ততি যেন তোমাদেরকে আল্লাহর স্মরণ থেকে বিরত না রাখে। যে এমন করে, তারাই ক্ষতিগ্রস্ত।',
      'hi':
          'ऐ ईमान वालो! तुम्हारा धन और तुम्हारी संतानें तुम्हें अल्लाह की याद से ग़ाफ़िल न कर दें। और जो ऐसा करे, वही घाटे में रहने वाले हैं।',
    },
    citation: {
      'tr': 'Münâfikûn, 9',
      'en': 'Al-Munafiqun, 9',
      'de': 'Al-Munafiqun, 9',
      'ar': 'المنافقون، 9',
      'es': 'Al-Munafiqun, 9',
      'bn': 'Al-Munafiqun, 9',
      'hi': 'Al-Munafiqun, 9',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Öyle erler vardır ki, onları ne ticaret ne de alışveriş Allâh'ı zikretmekten, namaz kılmaktan ve zekât vermekten alıkoyamaz. Onlar, kalplerin ve gözlerin (dehşetten) allak bullak olduğu bir günden (kıyâmetten) korkarlar.",
      'en':
          'Men whom neither commerce nor sale distracts from the remembrance of Allah and establishment of prayer and giving of zakah; they fear a Day in which hearts and eyes will [fearfully] turn about.',
      'de': 'Männer, die weder Handel noch Kauf vom Gedenken Gottes, von der Verrichtung des Gebets und der Entrichtung der Zakat ablenken; sie fürchten einen Tag, an dem die Herzen und Blicke sich wenden werden.',
      'ar':
          'رِجَالٌ لَّا تُلْهِيهِمْ تِجَارَةٌ وَلَا بَيْعٌ عَن ذِكْرِ اللَّهِ وَإِقَامِ الصَّلَاةِ وَإِيتَاءِ الزَّكَاةِ يَخَافُونَ يَوْمًا تَتَقَلَّبُ فِيهِ الْقُلُوبُ وَالْأَبْصَارُ',
      'es':
          'Hombres a quienes ni el comercio ni la compraventa distraen del recuerdo de Dios, de cumplir la oración y de dar la limosna; temen un día en que los corazones y las miradas se trastornarán.',
      'bn':
          'এমন সব পুরুষ, যাদেরকে ব্যবসা-বাণিজ্য আল্লাহর স্মরণ, নামাজ কায়েম ও যাকাত প্রদান থেকে বিরত রাখে না; তারা সেই দিনকে ভয় করে যেদিন হৃদয় ও দৃষ্টি উল্টেপাল্টে যাবে।',
      'hi':
          'ऐसे पुरुष जिन्हें व्यापार और लेन-देन अल्लाह की याद, नमाज़ क़ायम करने और ज़कात देने से ग़ाफ़िल नहीं करता; वे उस दिन से डरते हैं जिस दिन दिल और निगाहें उलट-पलट होंगी।',
    },
    citation: {
      'tr': 'Nûr, 37',
      'en': 'An-Nur, 37',
      'de': 'An-Nur, 37',
      'ar': 'النور، 37',
      'es': 'An-Nur, 37',
      'bn': 'An-Nur, 37',
      'hi': 'An-Nur, 37',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "Allah, kimin göğsünü İslam'a açmışsa, artık o, Rabbinden bir nur üzerinedir, (öyle) değil mi? Fakat Allah'ın zikrinden (yana) kalpleri katılaşmış olanların vay haline. İşte onlar, apaçık bir sapıklık içindedirler.",
      'en':
          'So is one whose breast Allah has expanded for Islam, so he is upon a light from his Lord? Then woe to those whose hearts are hardened to the remembrance of Allah — it is they who are in manifest error.',
      'de': 'Ist denn der, dem Gott die Brust für den Islam geweitet hat, sodass er sich auf einem Licht von seinem Herrn befindet, [dem gleich, der es nicht ist]? Wehe aber denen, deren Herzen gegen das Gedenken Gottes verhärtet sind — sie befinden sich in offenkundigem Irrtum.',
      'ar':
          'أَفَمَن شَرَحَ اللَّهُ صَدْرَهُ لِلْإِسْلَامِ فَهُوَ عَلَىٰ نُورٍ مِّن رَّبِّهِ ۚ فَوَيْلٌ لِّلْقَاسِيَةِ قُلُوبُهُم مِّن ذِكْرِ اللَّهِ ۚ أُولَٰئِكَ فِي ضَلَالٍ مُّبِينٍ',
      'es':
          '¿Acaso quien Dios ha abierto su pecho al Islam y está así sobre una luz de su Señor? ¡Ay de aquellos cuyos corazones se han endurecido ante el recuerdo de Dios! Ésos están en un extravío evidente.',
      'bn':
          'আল্লাহ যার বক্ষ ইসলামের জন্য প্রশস্ত করে দিয়েছেন, সে তো তার প্রভুর পক্ষ থেকে আলোর উপর রয়েছে? অতএব যাদের অন্তর আল্লাহর স্মরণের ব্যাপারে কঠোর হয়ে গেছে, তাদের দুর্ভোগ; তারা স্পষ্ট বিভ্রান্তিতে রয়েছে।',
      'hi':
          'क्या वह व्यक्ति जिसका सीना अल्लाह ने इस्लाम के लिए खोल दिया है और वह अपने रब की ओर से एक नूर पर है? तो उन लोगों के लिए विनाश है जिनके दिल अल्लाह की याद से सख़्त हो गए हैं; वे खुली गुमराही में हैं।',
    },
    citation: {
      'tr': 'ez-Zümer, 22',
      'en': 'Az-Zumar, 22',
      'de': 'Az-Zumar, 22',
      'ar': 'الزمر، 22',
      'es': 'Az-Zumar, 22',
      'bn': 'Az-Zumar, 22',
      'hi': 'Az-Zumar, 22',
    },
  ),
  AyahVerse(
    text: {
      'tr':
          "(Rasûlüm!) Sana vahyedilen Kitab'ı oku ve namazı kıl! Muhakkak ki namaz, hayâsızlıktan ve kötülükten alıkoyar. Allâh'ı zikretmek, şüphesiz en büyük iştir. Allah yaptıklarınızı bilir.",
      'en':
          'Recite what has been revealed to you of the Book and establish prayer; indeed, prayer restrains from immorality and wrongdoing. And the remembrance of Allah is greater. And Allah knows what you do.',
      'de': '(O Gesandter!) Verlies, was dir vom Buch offenbart wurde, und verrichte das Gebet; wahrlich, das Gebet hält von Schändlichem und Bösem ab. Und das Gedenken Gottes ist das Größte. Und Gott weiß, was ihr tut.',
      'ar':
          'اتْلُ مَا أُوحِيَ إِلَيْكَ مِنَ الْكِتَابِ وَأَقِمِ الصَّلَاةَ ۖ إِنَّ الصَّلَاةَ تَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنكَرِ ۗ وَلَذِكْرُ اللَّهِ أَكْبَرُ ۗ وَاللَّهُ يَعْلَمُ مَا تَصْنَعُونَ',
      'es':
          '(¡Oh, Mensajero!) Recita lo que te ha sido revelado del Libro y cumple la oración; en verdad, la oración aparta de lo indecente y lo reprobable. Y el recuerdo de Dios es aún mayor. Y Dios sabe lo que hacéis.',
      'bn':
          '(হে রাসূল!) তোমার প্রতি যে কিতাব ওহী করা হয়েছে তা পাঠ করো এবং নামাজ কায়েম করো; নিশ্চয়ই নামাজ অশ্লীলতা ও মন্দ কাজ থেকে বিরত রাখে। আর আল্লাহর স্মরণ সর্বশ্রেষ্ঠ। আর আল্লাহ জানেন তোমরা যা করো।',
      'hi':
          '(ऐ रसूल!) जो किताब तुम्हारी ओर वह्य की गई है उसे पढ़ो और नमाज़ क़ायम करो; निःसंदेह नमाज़ बेहयाई और बुराई से रोकती है। और अल्लाह का ज़िक्र सबसे बड़ी चीज़ है। और अल्लाह जानता है जो तुम करते हो।',
    },
    citation: {
      'tr': 'Ankebût, 45',
      'en': 'Al-Ankabut, 45',
      'de': 'Al-Ankabut, 45',
      'ar': 'العنكبوت، 45',
      'es': 'Al-Ankabut, 45',
      'bn': 'Al-Ankabut, 45',
      'hi': 'Al-Ankabut, 45',
    },
  ),
];
