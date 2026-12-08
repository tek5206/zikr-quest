import '../models/dua.dart';
import 'app_language.dart';

/// Translated `meaning` / `source` / `note` text for the built-in duas.
/// The Arabic script (`dua.arabic`) and the Latin transliteration
/// (`dua.transliteration`) never change — only this descriptive text does,
/// and only where a translation exists; anything not yet translated for a
/// language falls back to the original English so the UI never shows an
/// empty string.
class DuaTranslations {
  DuaTranslations._();

  static String meaning(Dua dua, AppLanguage lang) {
    if (lang == AppLanguage.en) return dua.meaning;
    return _meaning[dua.id]?[lang.code] ?? dua.meaning;
  }

  static String source(Dua dua, AppLanguage lang) {
    if (lang == AppLanguage.en) return dua.source;
    return _source[dua.id]?[lang.code] ?? dua.source;
  }

  static String? note(Dua dua, AppLanguage lang) {
    if (dua.note == null) return null;
    if (lang == AppLanguage.en) return dua.note;
    return _note[dua.id]?[lang.code] ?? dua.note;
  }

  static const Map<String, Map<String, String>> _meaning = {
    'hasbunallah': {
      'tr': 'Allah bize yeter, O ne güzel vekildir.',
      'ar': 'حسبنا الله ونعم الوكيل.',
      'es': 'Allah nos basta, y Él es el mejor protector de los asuntos.',
      'bn': 'আল্লাহ আমাদের জন্য যথেষ্ট, এবং তিনিই উত্তম কর্মবিধায়ক।',
      'hi': 'अल्लाह हमारे लिए काफ़ी है, और वह सबसे अच्छा कार्यसाधक है।',
    },
    'la_hawla': {
      'tr': "Güç ve kuvvet ancak Yüce ve Büyük olan Allah'ıladır.",
      'ar': 'لا حول ولا قوة إلا بالله العلي العظيم.',
      'es': 'No hay poder ni fuerza sino con Allah, el Altísimo, el Grandioso.',
      'bn': 'কোনো শক্তি ও ক্ষমতা নেই আল্লাহ ব্যতীত, যিনি সর্বোচ্চ, মহান।',
      'hi': 'कोई शक्ति और सामर्थ्य नहीं है सिवाय अल्लाह के, जो सर्वोच्च और महान है।',
    },
    'tafwid': {
      'tr': "İşimi Allah'a havale ediyorum; şüphesiz Allah kullarını görendir.",
      'ar': 'وأفوض أمري إلى الله إن الله بصير بالعباد.',
      'es': 'Encomiendo mi asunto a Allah; en verdad, Allah ve a Sus siervos.',
      'bn': 'আমি আমার বিষয় আল্লাহর কাছে সমর্পণ করছি; নিশ্চয় আল্লাহ বান্দাদের সম্পর্কে সম্যক দ্রষ্টা।',
      'hi': 'मैं अपना मामला अल्लाह को सौंपता हूँ; निश्चय अल्लाह बंदों को देखने वाला है।',
    },
    'ya_hayyu_ya_qayyum': {
      'tr': 'Ey Hayy, ey Kayyûm! Rahmetinle yardım isterim. Bütün işlerimi düzelt ve beni göz açıp kapayıncaya kadar bile nefsimle baş başa bırakma.',
      'ar': 'يا حي يا قيوم، برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين.',
      'es': 'Oh Viviente, oh Sustentador de todo, por Tu misericordia busco ayuda. Corrige todos mis asuntos y no me dejes a mí mismo ni el parpadeo de un ojo.',
      'bn': 'হে চিরঞ্জীব, হে সর্বসত্তার ধারক! তোমার রহমতের মাধ্যমে আমি সাহায্য চাই। আমার সকল বিষয় ঠিক করে দাও এবং এক পলকের জন্যও আমাকে নিজের উপর ছেড়ে দিয়ো না।',
      'hi': 'ऐ चिरंजीवी, ऐ सबको सँभालने वाले! तेरी दया से मैं मदद माँगता हूँ। मेरे सारे मामले ठीक कर दे और मुझे पलक झपकने भर के लिए भी मेरे खुद पर न छोड़।',
    },
    'thabat': {
      'tr': "Allah'ım, senden işlerimde sebat etmeyi ve doğru yol üzerinde kararlılık istiyorum.",
      'ar': 'اللهم إني أسألك الثبات في الأمر والعزيمة على الرشد.',
      'es': 'Oh Allah, te pido firmeza en mis asuntos y determinación en la guía correcta.',
      'bn': 'হে আল্লাহ, আমি তোমার কাছে কাজে দৃঢ়তা এবং সঠিক পথে অটল সংকল্প প্রার্থনা করি।',
      'hi': 'ऐ अल्लाह, मैं तुझसे अपने कामों में स्थिरता और सही मार्गदर्शन पर दृढ़ संकल्प माँगता हूँ।',
    },
    'adam_dua': {
      'tr': 'Rabbimiz! Biz kendimize zulmettik. Eğer bizi bağışlamaz ve bize merhamet etmezsen mutlaka ziyana uğrayanlardan oluruz.',
      'ar': 'ربنا ظلمنا أنفسنا وإن لم تغفر لنا وترحمنا لنكونن من الخاسرين.',
      'es': 'Señor nuestro, nos hemos perjudicado a nosotros mismos, y si no nos perdonas y tienes misericordia de nosotros, estaremos ciertamente entre los perdedores.',
      'bn': 'হে আমাদের রব, আমরা নিজেদের প্রতি অন্যায় করেছি, আর যদি তুমি আমাদের ক্ষমা না কর এবং আমাদের প্রতি দয়া না কর, তবে আমরা অবশ্যই ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হব।',
      'hi': 'हे हमारे रब, हमने स्वयं पर अत्याचार किया, और यदि तू हमें क्षमा न करे और हम पर दया न करे, तो निश्चय हम घाटे में रहने वालों में से हो जाएँगे।',
    },
    'nuh_dua': {
      'tr': 'Rabbim! Bilgim olmayan şeyi senden istemekten sana sığınırım. Eğer beni bağışlamaz ve bana merhamet etmezsen ziyana uğrayanlardan olurum.',
      'ar': 'رب إني أعوذ بك أن أسألك ما ليس لي به علم، وإلا تغفر لي وترحمني أكن من الخاسرين.',
      'es': 'Mi Señor, me refugio en Ti de pedirte aquello de lo que no tengo conocimiento. Y a menos que me perdones y tengas misericordia de mí, estaré entre los perdedores.',
      'bn': 'হে আমার রব, আমি তোমার কাছে আশ্রয় চাই এমন কিছু চাওয়া থেকে যার জ্ঞান আমার নেই। আর যদি তুমি আমাকে ক্ষমা না কর এবং আমার প্রতি দয়া না কর, তবে আমি ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হব।',
      'hi': 'हे मेरे रब, मैं तुझसे उस चीज़ को माँगने से शरण चाहता हूँ जिसका मुझे ज्ञान नहीं। और यदि तू मुझे क्षमा न करे और मुझ पर दया न करे, तो मैं घाटे में रहने वालों में से हो जाऊँगा।',
    },
    'ibrahim_dua': {
      'tr': 'Rabbim! Beni namazı devamlı kılan biri eyle, soyumdan da böyle kimseler ver. Rabbimiz! Duamı kabul buyur.',
      'ar': 'رب اجعلني مقيم الصلاة ومن ذريتي ربنا وتقبل دعاء.',
      'es': 'Mi Señor, hazme un establecedor de la oración, y también de mi descendencia. Señor nuestro, acepta mi súplica.',
      'bn': 'হে আমার রব, আমাকে নামাজ কায়েমকারী বানাও এবং আমার বংশধরদের মধ্য থেকেও। হে আমাদের রব, আমার দোয়া কবুল কর।',
      'hi': 'हे मेरे रब, मुझे नमाज़ क़ायम करने वाला बना, और मेरी संतान में से भी। हे हमारे रब, मेरी दुआ क़ुबूल फ़रमा।',
    },
    'yusuf_dua': {
      'tr': 'Gökleri ve yeri yaratan! Dünyada da ahirette de benim velim sensin. Beni Müslüman olarak öldür ve beni salihler arasına kat.',
      'ar': 'فاطر السماوات والأرض أنت وليي في الدنيا والآخرة، توفني مسلمًا وألحقني بالصالحين.',
      'es': 'Originador de los cielos y la tierra, Tú eres mi protector en este mundo y en el Más Allá. Hazme morir musulmán y júntame con los justos.',
      'bn': 'হে আকাশমণ্ডলী ও পৃথিবীর স্রষ্টা, তুমিই দুনিয়া ও আখিরাতে আমার অভিভাবক। আমাকে মুসলিম অবস্থায় মৃত্যু দাও এবং সৎকর্মশীলদের সাথে যুক্ত কর।',
      'hi': 'हे आकाशों और धरती के उत्पन्न करने वाले, तू ही दुनिया और आख़िरत में मेरा संरक्षक है। मुझे मुसलमान की हैसियत से मृत्यु दे और मुझे नेक लोगों से मिला दे।',
    },
    'ayyub_dua': {
      'tr': 'Şüphesiz başıma bu dert geldi, sen merhametlilerin en merhametlisisin.',
      'ar': 'أني مسني الضر وأنت أرحم الراحمين.',
      'es': 'En verdad, la adversidad me ha tocado, y Tú eres el Más Misericordioso de los misericordiosos.',
      'bn': 'নিশ্চয় আমাকে কষ্ট স্পর্শ করেছে, আর তুমি দয়ালুদের মধ্যে সর্বাধিক দয়ালু।',
      'hi': 'निश्चय मुझे तकलीफ़ ने छुआ है, और तू दयावानों में सबसे अधिक दयावान है।',
    },
    'sulaiman_dua': {
      'tr': "Rabbim! Bana ve ana-babama verdiğin nimete şükretmemi ve razı olacağın salih ameller işlememi nasip et; beni rahmetinle salih kullarının arasına kat.",
      'ar': 'رب أوزعني أن أشكر نعمتك التي أنعمت علي وعلى والدي وأن أعمل صالحًا ترضاه وأدخلني برحمتك في عبادك الصالحين.',
      'es': 'Mi Señor, permíteme ser agradecido por Tu favor que has concedido a mí y a mis padres, y hacer el bien que Tú apruebas, y admíteme por Tu misericordia entre Tus siervos justos.',
      'bn': 'হে আমার রব, আমাকে তাওফিক দাও যেন আমি তোমার সেই অনুগ্রহের শুকরিয়া আদায় করি যা তুমি আমাকে ও আমার পিতামাতাকে দিয়েছ, এবং যেন আমি এমন সৎকাজ করি যা তুমি পছন্দ কর, আর তোমার রহমতে আমাকে তোমার সৎকর্মশীল বান্দাদের মধ্যে শামিল কর।',
      'hi': 'हे मेरे रब, मुझे तौफ़ीक़ दे कि मैं तेरे उस एहसान का शुक्र अदा करूँ जो तूने मुझ पर और मेरे माता-पिता पर किया है, और यह कि मैं ऐसा नेक काम करूँ जिसे तू पसंद करे, और अपनी दया से मुझे अपने नेक बंदों में शामिल कर।',
    },
    'physical_pain': {
      'tr': 'Hissettiğim ve çekindiğim şeyin kötülüğünden Allah\'a ve O\'nun kudretine sığınırım.',
      'ar': 'أعوذ بالله وقدرته من شر ما أجد وأحاذر.',
      'es': 'Me refugio en Allah y en Su poder del mal de lo que siento y de lo que temo.',
      'bn': 'আমি আল্লাহ ও তাঁর ক্ষমতার কাছে আশ্রয় চাই আমি যা অনুভব করছি এবং যা থেকে সতর্ক আছি তার অনিষ্ট থেকে।',
      'hi': 'मैं अल्लाह और उसकी शक्ति की शरण लेता हूँ उस चीज़ की बुराई से जो मैं महसूस करता हूँ और जिससे डरता हूँ।',
    },
    'healing': {
      'tr': "Allah'ım! İnsanların Rabbi! Sıkıntıyı gider, şifa ver; şifa verici ancak sensin. Senin şifandan başka şifa yoktur, öyle bir şifa ver ki hiçbir hastalık bırakmasın.",
      'ar': 'اللهم رب الناس أذهب الباس، اشفه وأنت الشافي، لا شفاء إلا شفاؤك، شفاءً لا يغادر سقمًا.',
      'es': 'Oh Allah, Señor de la humanidad, elimina la dificultad y trae la curación, pues Tú eres el Sanador. No hay curación sino Tu curación, una curación que no deja enfermedad atrás.',
      'bn': 'হে আল্লাহ, মানুষের রব, কষ্ট দূর কর এবং শিফা দাও, কেননা তুমিই শিফাদাতা। তোমার শিফা ছাড়া কোনো শিফা নেই, এমন শিফা দাও যা কোনো রোগ অবশিষ্ট না রাখে।',
      'hi': 'ऐ अल्लाह, लोगों के रब, तकलीफ़ दूर कर और शिफ़ा दे, क्योंकि तू ही शिफ़ा देने वाला है। तेरी शिफ़ा के सिवा कोई शिफ़ा नहीं, ऐसी शिफ़ा दे जो कोई बीमारी बाक़ी न छोड़े।',
    },
    'full_health': {
      'tr': "Allah'ım! Bedenime afiyet ver. Allah'ım! Kulağıma afiyet ver. Allah'ım! Gözüme afiyet ver. Senden başka ibadete layık ilah yoktur.",
      'ar': 'اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت.',
      'es': 'Oh Allah, concédeme salud en mi cuerpo. Oh Allah, concédeme salud en mi oído. Oh Allah, concédeme salud en mi vista. No hay deidad digna de adoración excepto Tú.',
      'bn': 'হে আল্লাহ, আমার শরীরে সুস্থতা দাও। হে আল্লাহ, আমার শ্রবণশক্তিতে সুস্থতা দাও। হে আল্লাহ, আমার দৃষ্টিশক্তিতে সুস্থতা দাও। তুমি ছাড়া উপাসনার যোগ্য কেউ নেই।',
      'hi': 'ऐ अल्लाह, मेरे शरीर में स्वास्थ्य दे। ऐ अल्लाह, मेरे कानों में स्वास्थ्य दे। ऐ अल्लाह, मेरी आँखों में स्वास्थ्य दे। तेरे सिवा कोई पूजा के योग्य नहीं।',
    },
    'beneficial_knowledge': {
      'tr': "Allah'ım! Senden faydalı ilim, temiz rızık ve kabul edilen amel istiyorum.",
      'ar': 'اللهم إني أسألك علمًا نافعًا ورزقًا طيبًا وعملًا متقبلًا.',
      'es': 'Oh Allah, te pido conocimiento beneficioso, buena provisión y obras aceptadas.',
      'bn': 'হে আল্লাহ, আমি তোমার কাছে উপকারী জ্ঞান, হালাল রিযিক এবং কবুলযোগ্য আমল প্রার্থনা করি।',
      'hi': 'ऐ अल्लाह, मैं तुझसे लाभदायक ज्ञान, पाक रिज़्क़ और क़ुबूल होने वाला अमल माँगता हूँ।',
    },
    'barakah_debt': {
      'tr': "Allah'ım! Helalinle beni haramından uzak tut, lütfunla beni senden başkasına muhtaç etme.",
      'ar': 'اللهم اكفني بحلالك عن حرامك، وأغنني بفضلك عمن سواك.',
      'es': 'Oh Allah, bástame con lo que has hecho lícito en lugar de lo que has prohibido, y hazme independiente de todos excepto de Ti.',
      'bn': 'হে আল্লাহ, তোমার হালাল দিয়ে আমাকে তোমার হারাম থেকে মুক্ত রাখো, এবং তোমার অনুগ্রহ দিয়ে আমাকে তুমি ছাড়া সবার থেকে অমুখাপেক্ষী কর।',
      'hi': 'ऐ अल्लाह, अपने हलाल से मुझे अपने हराम से बचा, और अपने फ़ज़्ल से मुझे तेरे सिवा सबसे बेनियाज़ कर दे।',
    },
    'musa_in_need': {
      'tr': 'Rabbim! Doğrusu bana indireceğin her hayra muhtacım.',
      'ar': 'رب إني لما أنزلت إلي من خير فقير.',
      'es': 'Mi Señor, en verdad tengo necesidad de cualquier bien que me envíes.',
      'bn': 'হে আমার রব, তুমি আমার প্রতি যে কল্যাণই নাযিল কর না কেন, আমি তার মুখাপেক্ষী।',
      'hi': 'हे मेरे रब, तू मुझ पर जो भी भलाई उतारे, मैं उसका ज़रूरतमंद हूँ।',
    },
    'righteous_family': {
      'tr': 'Rabbimiz! Bize eşlerimizden ve çocuklarımızdan gözümüzü aydınlatacak kimseler bağışla ve bizi takva sahiplerine önder kıl.',
      'ar': 'ربنا هب لنا من أزواجنا وذرياتنا قرة أعين واجعلنا للمتقين إمامًا.',
      'es': 'Señor nuestro, concédenos de entre nuestros cónyuges y descendencia consuelo para nuestros ojos, y haznos un ejemplo para los justos.',
      'bn': 'হে আমাদের রব, আমাদের স্ত্রী-সন্তানদের মধ্য থেকে আমাদের চোখের শীতলতা দান কর এবং আমাদের মুত্তাকীদের জন্য আদর্শ বানাও।',
      'hi': 'हे हमारे रब, हमें हमारी पत्नियों और संतानों में से आँखों की ठंडक प्रदान कर और हमें परहेज़गारों के लिए आदर्श बना।',
    },
    'zakariya_dua': {
      'tr': 'Rabbim! Beni tek başıma bırakma, sen varislerin en hayırlısısın.',
      'ar': 'رب لا تذرني فردًا وأنت خير الوارثين.',
      'es': 'Mi Señor, no me dejes solo, mientras que Tú eres el mejor de los herederos.',
      'bn': 'হে আমার রব, আমাকে একা রেখো না, আর তুমিই উত্তম উত্তরাধিকারী।',
      'hi': 'हे मेरे रब, मुझे अकेला न छोड़, और तू सबसे अच्छा वारिस है।',
    },
    'anxiety_debt': {
      'tr': "Allah'ım! Kederden ve üzüntüden, acizlikten ve tembellikten, cimrilikten ve korkaklıktan, borç yükünden ve insanların baskısından sana sığınırım.",
      'ar': 'اللهم إني أعوذ بك من الهم والحزن، والعجز والكسل، والبخل والجبن، وضلع الدين وغلبة الرجال.',
      'es': 'Oh Allah, me refugio en Ti de la ansiedad y la tristeza, la debilidad y la pereza, la avaricia y la cobardía, la carga de las deudas, y de ser dominado por otros.',
      'bn': 'হে আল্লাহ, আমি তোমার কাছে আশ্রয় চাই দুশ্চিন্তা ও দুঃখ থেকে, অক্ষমতা ও অলসতা থেকে, কৃপণতা ও ভীরুতা থেকে, ঋণের বোঝা থেকে এবং মানুষের আধিপত্য থেকে।',
      'hi': 'ऐ अल्लाह, मैं तेरी शरण चाहता हूँ चिंता और दुख से, कमज़ोरी और आलस्य से, कंजूसी और कायरता से, क़र्ज़ के बोझ से, और लोगों के दबदबे से।',
    },
    'ayat_karima': {
      'tr': 'Senden başka hiçbir ilah yoktur, sen her türlü eksiklikten uzaksın; gerçekten ben zalimlerden oldum.',
      'ar': 'لا إله إلا أنت سبحانك إني كنت من الظالمين.',
      'es': 'No hay deidad excepto Tú; exaltado seas. En verdad, he sido de los injustos.',
      'bn': 'তুমি ছাড়া কোনো উপাস্য নেই, তুমি পবিত্র; নিশ্চয় আমি জালিমদের অন্তর্ভুক্ত হয়েছি।',
      'hi': 'तेरे सिवा कोई पूज्य नहीं, तू पवित्र है; निश्चय मैं अत्याचारियों में से हो गया।',
    },
    'quran_spring_of_heart': {
      'tr': "Allah'ım! Ben senin kulunum, kulunun oğluyum, cariyenin oğluyum... Kur'an'ı kalbimin baharı, göğsümün nuru, üzüntümün gidericisi ve sıkıntımın savıcısı kıl.",
      'ar': 'اللهم إني عبدك ابن عبدك ابن أمتك... أن تجعل القرآن ربيع قلبي، ونور صدري، وجلاء حزني، وذهاب همي.',
      'es': 'Oh Allah, soy Tu siervo, hijo de Tu siervo, hijo de Tu sierva... [Te pido] que hagas del Corán la primavera de mi corazón, la luz de mi pecho, el disipador de mi tristeza, y el alivio de mi angustia.',
      'bn': 'হে আল্লাহ, আমি তোমার বান্দা, তোমার বান্দার পুত্র, তোমার দাসীর পুত্র... কুরআনকে আমার হৃদয়ের বসন্ত, আমার বুকের আলো, আমার দুঃখের অবসানকারী এবং আমার দুশ্চিন্তার দূরকারী বানাও।',
      'hi': 'ऐ अल्लाह, मैं तेरा बंदा हूँ, तेरे बंदे का बेटा, तेरी बांदी का बेटा... क़ुरआन को मेरे दिल का बसंत, मेरे सीने का नूर, मेरे दुख का अंत करने वाला और मेरी चिंता दूर करने वाला बना दे।',
    },
    'ease_difficulty': {
      'tr': "Allah'ım! Senin kolaylaştırdığından başka kolaylık yoktur; sen dilersen zoru kolay kılarsın.",
      'ar': 'اللهم لا سهل إلا ما جعلته سهلًا، وأنت تجعل الحزن إذا شئت سهلًا.',
      'es': 'Oh Allah, no hay facilidad excepto en lo que Tú has hecho fácil, y Tú haces fácil lo difícil, si lo deseas.',
      'bn': 'হে আল্লাহ, তুমি যা সহজ করেছ তা ছাড়া কোনো সহজ নেই, এবং তুমি চাইলে কঠিনকেও সহজ করে দাও।',
      'hi': 'ऐ अल्लाह, कोई आसानी नहीं सिवाय उसके जिसे तूने आसान किया, और तू चाहे तो कठिन को भी आसान कर देता है।',
    },
    'musa_speech': {
      'tr': 'Rabbim! Göğsümü genişlet, işimi kolaylaştır, dilimdeki düğümü çöz ki sözümü anlasınlar.',
      'ar': 'رب اشرح لي صدري، ويسر لي أمري، واحلل عقدة من لساني، يفقهوا قولي.',
      'es': 'Mi Señor, expándeme el pecho, facilítame mi tarea, y desata el nudo de mi lengua para que entiendan mi habla.',
      'bn': 'হে আমার রব, আমার বক্ষ উন্মুক্ত করে দাও, আমার কাজ সহজ করে দাও, এবং আমার জিহ্বার জড়তা দূর কর, যাতে তারা আমার কথা বুঝতে পারে।',
      'hi': 'हे मेरे रब, मेरा सीना खोल दे, मेरा काम आसान कर दे, और मेरी ज़बान की गिरह खोल दे ताकि वे मेरी बात समझ सकें।',
    },
    'increase_knowledge': {
      'tr': 'Rabbim! İlmimi artır.',
      'ar': 'رب زدني علمًا.',
      'es': 'Mi Señor, auméntame en conocimiento.',
      'bn': 'হে আমার রব, আমার জ্ঞান বৃদ্ধি কর।',
      'hi': 'हे मेरे रब, मेरे ज्ञान में वृद्धि कर।',
    },
    'success_both_worlds': {
      'tr': 'Rabbimiz! Bize dünyada iyilik, ahirette de iyilik ver ve bizi ateşin azabından koru.',
      'ar': 'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار.',
      'es': 'Señor nuestro, danos en este mundo lo que es bueno y en el Más Allá lo que es bueno, y protégenos del castigo del Fuego.',
      'bn': 'হে আমাদের রব, আমাদের দুনিয়াতে কল্যাণ দাও এবং আখিরাতেও কল্যাণ দাও, এবং আমাদের আগুনের শাস্তি থেকে রক্ষা কর।',
      'hi': 'हे हमारे रब, हमें दुनिया में भलाई दे और आख़िरत में भी भलाई दे, और हमें आग के अज़ाब से बचा।',
    },
  };

  static const Map<String, Map<String, String>> _source = {
    'hasbunallah': {
      'tr': "Kur'an, Âl-i İmrân Sûresi 3:173",
      'ar': 'القرآن، سورة آل عمران 3:173',
      'es': 'Corán, Surah Al-Imran 3:173',
      'bn': 'কুরআন, সূরা আলে ইমরান ৩:১৭৩',
      'hi': 'क़ुरआन, सूरह आले इमरान 3:173',
    },
    'la_hawla': {
      'tr': "Hadis, Sahih-i Buhârî ve Sahih-i Müslim — Havkale olarak bilinir",
      'ar': 'حديث، صحيح البخاري وصحيح مسلم — يُعرف بالحوقلة',
      'es': 'Hadiz, Sahih al-Bujari y Sahih Muslim — conocida como la Hawqala',
      'bn': 'হাদিস, সহীহ বুখারী ও সহীহ মুসলিম — হাওকালা নামে পরিচিত',
      'hi': 'हदीस, सहीह बुख़ारी और सहीह मुस्लिम — हौक़ला के नाम से जाना जाता है',
    },
    'tafwid': {
      'tr': 'Kur\'an, Gâfir Sûresi 40:44',
      'ar': 'القرآن، سورة غافر 40:44',
      'es': 'Corán, Surah Ghafir 40:44',
      'bn': 'কুরআন, সূরা গাফির ৪০:৪৪',
      'hi': 'क़ुरआन, सूरह ग़ाफ़िर 40:44',
    },
    'ya_hayyu_ya_qayyum': {
      'tr': 'Hadis, Sünen-i Nesâî',
      'ar': 'حديث، سنن النسائي',
      'es': "Hadiz, Sunan an-Nasa'i",
      'bn': 'হাদিস, সুনানে নাসাঈ',
      'hi': 'हदीस, सुनन अन-नसाई',
    },
    'thabat': {
      'tr': "Hadis, Câmiu't-Tirmizî",
      'ar': 'حديث، جامع الترمذي',
      'es': 'Hadiz, Yami at-Tirmidhi',
      'bn': 'হাদিস, জামে তিরমিযি',
      'hi': 'हदीस, जामे तिर्मिज़ी',
    },
    'adam_dua': {
      'tr': "Kur'an, A'râf Sûresi 7:23",
      'ar': 'القرآن، سورة الأعراف 7:23',
      'es': "Corán, Surah Al-A'raf 7:23",
      'bn': 'কুরআন, সূরা আল-আ\'রাফ ৭:২৩',
      'hi': 'क़ुरआन, सूरह अल-आराफ़ 7:23',
    },
    'nuh_dua': {
      'tr': 'Kur\'an, Hûd Sûresi 11:47',
      'ar': 'القرآن، سورة هود 11:47',
      'es': 'Corán, Surah Hud 11:47',
      'bn': 'কুরআন, সূরা হুদ ১১:৪৭',
      'hi': 'क़ुरआन, सूरह हूद 11:47',
    },
    'ibrahim_dua': {
      'tr': "Kur'an, İbrâhîm Sûresi 14:40",
      'ar': 'القرآن، سورة إبراهيم 14:40',
      'es': 'Corán, Surah Ibrahim 14:40',
      'bn': 'কুরআন, সূরা ইবরাহীম ১৪:৪০',
      'hi': 'क़ुरआन, सूरह इब्राहीम 14:40',
    },
    'yusuf_dua': {
      'tr': "Kur'an, Yûsuf Sûresi 12:101",
      'ar': 'القرآن، سورة يوسف 12:101',
      'es': 'Corán, Surah Yusuf 12:101',
      'bn': 'কুরআন, সূরা ইউসুফ ১২:১০১',
      'hi': 'क़ुरआन, सूरह यूसुफ़ 12:101',
    },
    'ayyub_dua': {
      'tr': 'Kur\'an, Enbiyâ Sûresi 21:83',
      'ar': 'القرآن، سورة الأنبياء 21:83',
      'es': 'Corán, Surah Al-Anbiya 21:83',
      'bn': 'কুরআন, সূরা আল-আম্বিয়া ২১:৮৩',
      'hi': 'क़ुरआन, सूरह अल-अंबिया 21:83',
    },
    'sulaiman_dua': {
      'tr': 'Kur\'an, Neml Sûresi 27:19',
      'ar': 'القرآن، سورة النمل 27:19',
      'es': 'Corán, Surah An-Naml 27:19',
      'bn': 'কুরআন, সূরা আন-নামল ২৭:১৯',
      'hi': 'क़ुरआन, सूरह अन-नम्ल 27:19',
    },
    'physical_pain': {
      'tr': 'Hadis, Sahih-i Müslim',
      'ar': 'حديث، صحيح مسلم',
      'es': 'Hadiz, Sahih Muslim',
      'bn': 'হাদিস, সহীহ মুসলিম',
      'hi': 'हदीस, सहीह मुस्लिम',
    },
    'healing': {
      'tr': 'Hadis, Sahih-i Buhârî',
      'ar': 'حديث، صحيح البخاري',
      'es': 'Hadiz, Sahih al-Bujari',
      'bn': 'হাদিস, সহীহ বুখারী',
      'hi': 'हदीस, सहीह बुख़ारी',
    },
    'full_health': {
      'tr': "Hadis, Sünen-i Ebî Dâvûd",
      'ar': 'حديث، سنن أبي داود',
      'es': 'Hadiz, Sunan Abi Dawud',
      'bn': 'হাদিস, সুনানে আবু দাউদ',
      'hi': 'हदीस, सुनन अबी दाऊद',
    },
    'beneficial_knowledge': {
      'tr': "Hadis, Sünen-i İbn Mâce",
      'ar': 'حديث، سنن ابن ماجه',
      'es': 'Hadiz, Sunan Ibn Majah',
      'bn': 'হাদিস, সুনানে ইবনে মাজাহ',
      'hi': 'हदीस, सुनन इब्न माजा',
    },
    'barakah_debt': {
      'tr': "Hadis, Câmiu't-Tirmizî",
      'ar': 'حديث، جامع الترمذي',
      'es': 'Hadiz, Yami at-Tirmidhi',
      'bn': 'হাদিস, জামে তিরমিযি',
      'hi': 'हदीस, जामे तिर्मिज़ी',
    },
    'musa_in_need': {
      'tr': 'Kur\'an, Kasas Sûresi 28:24',
      'ar': 'القرآن، سورة القصص 28:24',
      'es': 'Corán, Surah Al-Qasas 28:24',
      'bn': 'কুরআন, সূরা আল-ক্বাসাস ২৮:২৪',
      'hi': 'क़ुरआन, सूरह अल-क़सस 28:24',
    },
    'righteous_family': {
      'tr': 'Kur\'an, Furkân Sûresi 25:74',
      'ar': 'القرآن، سورة الفرقان 25:74',
      'es': 'Corán, Surah Al-Furqan 25:74',
      'bn': 'কুরআন, সূরা আল-ফুরকান ২৫:৭৪',
      'hi': 'क़ुरआन, सूरह अल-फ़ुरक़ान 25:74',
    },
    'zakariya_dua': {
      'tr': 'Kur\'an, Enbiyâ Sûresi 21:89',
      'ar': 'القرآن، سورة الأنبياء 21:89',
      'es': 'Corán, Surah Al-Anbiya 21:89',
      'bn': 'কুরআন, সূরা আল-আম্বিয়া ২১:৮৯',
      'hi': 'क़ुरआन, सूरह अल-अंबिया 21:89',
    },
    'anxiety_debt': {
      'tr': 'Hadis, Sahih-i Buhârî',
      'ar': 'حديث، صحيح البخاري',
      'es': 'Hadiz, Sahih al-Bujari',
      'bn': 'হাদিস, সহীহ বুখারী',
      'hi': 'हदीस, सहीह बुख़ारी',
    },
    'ayat_karima': {
      'tr': 'Kur\'an, Enbiyâ Sûresi 21:87',
      'ar': 'القرآن، سورة الأنبياء 21:87',
      'es': 'Corán, Surah Al-Anbiya 21:87',
      'bn': 'কুরআন, সূরা আল-আম্বিয়া ২১:৮৭',
      'hi': 'क़ुरआन, सूरह अल-अंबिया 21:87',
    },
    'quran_spring_of_heart': {
      'tr': 'Hadis, Müsned-i Ahmed',
      'ar': 'حديث، مسند أحمد',
      'es': 'Hadiz, Musnad Ahmad',
      'bn': 'হাদিস, মুসনাদে আহমাদ',
      'hi': 'हदीस, मुसनद अहमद',
    },
    'ease_difficulty': {
      'tr': "Hadis, Sahih-i İbn Hibbân",
      'ar': 'حديث، صحيح ابن حبان',
      'es': 'Hadiz, Sahih Ibn Hibban',
      'bn': 'হাদিস, সহীহ ইবনে হিব্বান',
      'hi': 'हदीस, सहीह इब्न हिब्बान',
    },
    'musa_speech': {
      'tr': 'Kur\'an, Tâhâ Sûresi 20:25-28',
      'ar': 'القرآن، سورة طه 20:25-28',
      'es': 'Corán, Surah Ta-Ha 20:25-28',
      'bn': 'কুরআন, সূরা ত্বহা ২০:২৫-২৮',
      'hi': 'क़ुरआन, सूरह ता-हा 20:25-28',
    },
    'increase_knowledge': {
      'tr': 'Kur\'an, Tâhâ Sûresi 20:114',
      'ar': 'القرآن، سورة طه 20:114',
      'es': 'Corán, Surah Ta-Ha 20:114',
      'bn': 'কুরআন, সূরা ত্বহা ২০:১১৪',
      'hi': 'क़ुरआन, सूरह ता-हा 20:114',
    },
    'success_both_worlds': {
      'tr': 'Kur\'an, Bakara Sûresi 2:201',
      'ar': 'القرآن، سورة البقرة 2:201',
      'es': 'Corán, Surah Al-Baqarah 2:201',
      'bn': 'কুরআন, সূরা আল-বাকারা ২:২০১',
      'hi': 'क़ुरआन, सूरह अल-बक़रा 2:201',
    },
  };

  static const Map<String, Map<String, String>> _note = {
    'la_hawla': {
      'tr': "Allah'a tevekkülü (güvenmeyi) ifade eden, zikrin temel sözlerinden biri.",
      'ar': 'من أهم عبارات الذكر التي تعبّر عن التوكل على الله.',
      'es': 'Una frase central del dhikr que expresa el tawakkul (confianza) en Allah.',
      'bn': 'আল্লাহর প্রতি তাওয়াক্কুল (নির্ভরতা) প্রকাশকারী যিকিরের একটি মূল বাক্য।',
      'hi': 'अल्लाह पर तवक्कुल (भरोसे) को व्यक्त करने वाला ज़िक्र का एक केंद्रीय वाक्य।',
    },
    'adam_dua': {
      'tr': 'Hz. Âdem\'in (aleyhisselam) tövbesi.',
      'ar': 'توبة آدم عليه السلام.',
      'es': 'El arrepentimiento del Profeta Adán (la paz sea con él).',
      'bn': 'নবী আদম (আলাইহিস সালাম)-এর তওবা।',
      'hi': 'नबी आदम (अलैहिस्सलाम) की तौबा।',
    },
    'nuh_dua': {
      'tr': 'Hz. Nûh\'un (aleyhisselam) duası.',
      'ar': 'دعاء نوح عليه السلام.',
      'es': 'La súplica del Profeta Nuh (la paz sea con él).',
      'bn': 'নবী নূহ (আলাইহিস সালাম)-এর দোয়া।',
      'hi': 'नबी नूह (अलैहिस्सलाम) की दुआ।',
    },
    'ibrahim_dua': {
      'tr': 'Hz. İbrahim\'in (aleyhisselam) duası.',
      'ar': 'دعاء إبراهيم عليه السلام.',
      'es': 'La súplica del Profeta Ibrahim (la paz sea con él).',
      'bn': 'নবী ইবরাহীম (আলাইহিস সালাম)-এর দোয়া।',
      'hi': 'नबी इब्राहीम (अलैहिस्सलाम) की दुआ।',
    },
    'yusuf_dua': {
      'tr': 'Hz. Yûsuf\'un (aleyhisselam) duası.',
      'ar': 'دعاء يوسف عليه السلام.',
      'es': 'La súplica del Profeta Yusuf (la paz sea con él).',
      'bn': 'নবী ইউসুফ (আলাইহিস সালাম)-এর দোয়া।',
      'hi': 'नबी यूसुफ़ (अलैहिस्सलाम) की दुआ।',
    },
    'ayyub_dua': {
      'tr': "Hz. Eyyûb'un (aleyhisselam), uzun süren hastalığı boyunca okuduğu duası.",
      'ar': 'دعاء أيوب عليه السلام الذي رُدِّد طوال مرضه الطويل.',
      'es': 'La súplica del Profeta Ayyub (Job, la paz sea con él), recitada durante una larga enfermedad.',
      'bn': 'নবী আইয়ুব (আলাইহিস সালাম)-এর দোয়া, দীর্ঘ অসুস্থতার সময় পঠিত।',
      'hi': 'नबी अय्यूब (अलैहिस्सलाम) की दुआ, जो लंबी बीमारी के दौरान पढ़ी जाती थी।',
    },
    'sulaiman_dua': {
      'tr': 'Hz. Süleyman\'ın (aleyhisselam) duası.',
      'ar': 'دعاء سليمان عليه السلام.',
      'es': 'La súplica del Profeta Sulaiman (Salomón, la paz sea con él).',
      'bn': 'নবী সুলাইমান (আলাইহিস সালাম)-এর দোয়া।',
      'hi': 'नबी सुलैमान (अलैहिस्सलाम) की दुआ।',
    },
    'physical_pain': {
      'tr': "Sağ elinizi ağrıyan yere koyup üç kez 'Bismillah' deyin, ardından bunu yedi kez okuyun.",
      'ar': 'ضع يدك اليمنى على موضع الألم وقل \'بسم الله\' ثلاث مرات، ثم اقرأ هذا الدعاء سبع مرات.',
      'es': "Coloca tu mano derecha sobre el lugar del dolor, di 'Bismillah' tres veces, luego recita esto siete veces.",
      'bn': 'ব্যথার স্থানে ডান হাত রেখে তিনবার \'বিসমিল্লাহ\' বলুন, এরপর এটি সাতবার পড়ুন।',
      'hi': "दर्द की जगह पर अपना दायाँ हाथ रखें, तीन बार 'बिस्मिल्लाह' कहें, फिर इसे सात बार पढ़ें।",
    },
    'healing': {
      'tr': 'Hasta için, şifa verenin yalnızca Allah olduğunu hatırlatarak okunur.',
      'ar': 'يُتلى للمريض طلبًا للشفاء من الله الشافي.',
      'es': 'Recitada por los enfermos, buscando a Allah como el Sanador supremo.',
      'bn': 'অসুস্থ ব্যক্তির জন্য পঠিত, আল্লাহকে পরম শিফাদাতা হিসেবে চাওয়া হয়।',
      'hi': 'बीमार व्यक्ति के लिए पढ़ी जाती है, अल्लाह को परम शिफ़ादाता मानते हुए।',
    },
    'full_health': {
      'tr': 'Sabah akşam üçer kez okunması tavsiye edilir.',
      'ar': 'يُستحب تكراره ثلاث مرات صباحًا ومساءً.',
      'es': 'Se recomienda recitarla tres veces, mañana y tarde.',
      'bn': 'সকাল-সন্ধ্যা তিনবার করে পড়া সুপারিশকৃত।',
      'hi': 'सुबह-शाम तीन-तीन बार पढ़ने की सिफ़ारिश की जाती है।',
    },
    'beneficial_knowledge': {
      'tr': 'Sabah namazının ardından okunur.',
      'ar': 'يُتلى بعد صلاة الفجر.',
      'es': 'Recitada después de la oración del Fajr (alba).',
      'bn': 'ফজরের নামাজের পর পঠিত হয়।',
      'hi': 'फ़ज्र की नमाज़ के बाद पढ़ी जाती है।',
    },
    'barakah_debt': {
      'tr': 'Borçtan kurtulmak ve rızıkta bereket için okunur.',
      'ar': 'يُطلب به التفريج عن الدَّين والبركة في الرزق.',
      'es': 'Se busca para el alivio de deudas y la bendición en la provisión.',
      'bn': 'ঋণ থেকে মুক্তি এবং রিযিকে বরকতের জন্য পঠিত।',
      'hi': 'क़र्ज़ से राहत और रिज़्क़ में बरकत के लिए पढ़ी जाती है।',
    },
    'musa_in_need': {
      'tr': "Hz. Musa'nın (aleyhisselam), Medyen'de kaçak ve gurbette iken ettiği dua.",
      'ar': 'دعاء موسى عليه السلام وهو هارب وغريب في مدين.',
      'es': 'La súplica del Profeta Musa (Moisés, la paz sea con él) como fugitivo y forastero en Madián.',
      'bn': 'নবী মূসা (আলাইহিস সালাম)-এর দোয়া, যখন তিনি মাদইয়ানে পলাতক ও পরবাসী ছিলেন।',
      'hi': 'नबी मूसा (अलैहिस्सलाम) की दुआ, जब वे मदयन में भगोड़े और परदेसी थे।',
    },
    'zakariya_dua': {
      'tr': 'Hz. Zekeriyya\'nın (aleyhisselam) bir varis istediği duası.',
      'ar': 'دعاء زكريا عليه السلام طلبًا لوارث.',
      'es': 'La súplica del Profeta Zakariya (la paz sea con él), pidiendo un heredero.',
      'bn': 'নবী যাকারিয়া (আলাইহিস সালাম)-এর দোয়া, একজন উত্তরাধিকারী প্রার্থনা করে।',
      'hi': 'नबी ज़करिया (अलैहिस्सलाम) की दुआ, एक वारिस माँगते हुए।',
    },
    'ayat_karima': {
      'tr': "Ayetü'l-Kerîme olarak bilinir — Hz. Yûnus'un (aleyhisselam) balığın karnındayken ettiği dua; derin sıkıntı ve üzüntüden kurtulmak için okunur.",
      'ar': 'تُعرف بآية الكريمة — دعاء يونس عليه السلام من بطن الحوت، يُتلى لتفريج الكرب الشديد والحزن.',
      'es': 'Conocida como Ayat al-Karima — la súplica del Profeta Yunus (Jonás, la paz sea con él) desde dentro de la ballena, recitada para alivio de la angustia y el dolor profundos.',
      'bn': 'আয়াতুল করিমা নামে পরিচিত — নবী ইউনুস (আলাইহিস সালাম)-এর দোয়া, মাছের পেট থেকে; গভীর দুঃখ-কষ্ট থেকে মুক্তির জন্য পঠিত।',
      'hi': 'आयतुल करीमा के नाम से जाना जाता है — नबी यूनुस (अलैहिस्सलाम) की दुआ, मछली के पेट से; गहरे दुख-कष्ट से राहत के लिए पढ़ी जाती है।',
    },
    'ease_difficulty': {
      'tr': 'Zor bir işten, sınavdan veya testten önce okunur.',
      'ar': 'يُتلى قبل مهمة صعبة أو اختبار.',
      'es': 'Recitada antes de una tarea difícil, prueba o examen.',
      'bn': 'কঠিন কাজ, পরীক্ষা বা টেস্টের আগে পঠিত হয়।',
      'hi': 'किसी कठिन काम, परीक्षा से पहले पढ़ी जाती है।',
    },
    'musa_speech': {
      'tr': "Hz. Musa'nın (aleyhisselam) Firavun'la karşılaşmadan önce ettiği dua — konuşmada özgüven ve açıklık için okunur.",
      'ar': 'دعاء موسى عليه السلام قبل مواجهة فرعون — يُتلى للثقة ووضوح الكلام.',
      'es': 'La súplica del Profeta Musa (Moisés, la paz sea con él) antes de confrontar al Faraón — recitada para confianza y claridad al hablar.',
      'bn': 'নবী মূসা (আলাইহিস সালাম)-এর দোয়া, ফিরআউনের মুখোমুখি হওয়ার আগে — কথায় আত্মবিশ্বাস ও স্পষ্টতার জন্য পঠিত।',
      'hi': 'नबी मूसा (अलैहिस्सलाम) की दुआ, फ़िरऔन का सामना करने से पहले — बोलने में आत्मविश्वास और स्पष्टता के लिए पढ़ी जाती है।',
    },
    'success_both_worlds': {
      'tr': 'Peygamberimizin ﷺ en sık okuduğu dua.',
      'ar': 'الدعاء الذي كان النبي ﷺ يكثر من قراءته.',
      'es': 'La súplica recitada con más frecuencia por el Profeta Muhammad ﷺ.',
      'bn': 'নবী মুহাম্মাদ ﷺ সবচেয়ে বেশি যে দোয়া পড়তেন।',
      'hi': 'नबी मुहम्मद ﷺ सबसे अधिक जो दुआ पढ़ते थे।',
    },
  };
}
