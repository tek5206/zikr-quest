import '../models/dhikr.dart';
import '../models/divine_name.dart';
import 'app_language.dart';

/// Translated *content* (as opposed to static interface chrome, which lives
/// in [S]/strings.dart): the meaning of each built-in dhikr, and the short
/// meaning of each of the 99 Names.
///
/// The Arabic script itself (`dhikr.arabic` / `name.arabic`) never changes —
/// only this descriptive text does, and only where a translation exists;
/// anything not yet translated for a language falls back to the original
/// English so the UI never shows an empty string.
class ContentTranslations {
  ContentTranslations._();

  static String dhikrMeaning(Dhikr dhikr, AppLanguage lang) {
    if (lang == AppLanguage.en) return dhikr.meaning;
    return _dhikrMeaning[dhikr.id]?[lang.code] ?? dhikr.meaning;
  }

  static String nameMeaning(DivineName name, AppLanguage lang) {
    if (lang == AppLanguage.en) return name.meaning;
    if (lang == AppLanguage.tr) {
      return _nameMeaningTr[name.number] ?? name.meaning;
    }
    return name.meaning;
  }

  static const Map<String, Map<String, String>> _dhikrMeaning = {
    'estagfirullah': {
      'tr': "Allah'tan bağışlanma dilerim",
      'ar': 'أطلب المغفرة من الله',
      'es': 'Busco el perdón de Allah',
      'bn': 'আমি আল্লাহর কাছে ক্ষমা চাই',
      'hi': 'मैं अल्लाह से क्षमा माँगता हूँ',
    },
    'subhanallah': {
      'tr': 'Allah her türlü eksiklikten uzaktır',
      'ar': 'الله منزّه عن كل نقص',
      'es': 'Glorificado sea Allah',
      'bn': 'আল্লাহ সকল ত্রুটি থেকে পবিত্র',
      'hi': 'अल्लाह हर कमी से पाक है',
    },
    'elhamdulillah': {
      'tr': "Hamd, Allah'a mahsustur",
      'ar': 'الحمد والثناء لله',
      'es': 'Toda alabanza es para Allah',
      'bn': 'সকল প্রশংসা আল্লাহর জন্য',
      'hi': 'सारी प्रशंसा अल्लाह के लिए है',
    },
    'allahuekber': {
      'tr': 'Allah en büyüktür',
      'ar': 'الله أكبر من كل شيء',
      'es': 'Allah es el más grande',
      'bn': 'আল্লাহ সর্বশ্রেষ্ঠ',
      'hi': 'अल्लाह सबसे महान है',
    },
    'salavat': {
      'tr': 'Peygamberimize salât ve selam olsun',
      'ar': 'اللهم صلِّ وسلّم على نبينا',
      'es': 'Que las bendiciones y la paz sean sobre nuestro Profeta',
      'bn': 'আমাদের নবীর প্রতি দরূদ ও সালাম',
      'hi': 'हमारे नबी पर दरूद और सलाम हो',
    },
    'lailaheillallah': {
      'tr': "Allah'tan başka ilah yoktur",
      'ar': 'لا معبود بحق إلا الله',
      'es': 'No hay más dios que Allah',
      'bn': 'আল্লাহ ছাড়া কোনো উপাস্য নেই',
      'hi': 'अल्लाह के सिवा कोई पूज्य नहीं',
    },
    'lahavlevelakuvvete': {
      'tr': "Güç ve kuvvet ancak Allah'tandır",
      'ar': 'لا حول ولا قوة إلا بالله',
      'es': 'No hay poder ni fuerza sino en Allah',
      'bn': 'আল্লাহ ছাড়া কোনো শক্তি ও ক্ষমতা নেই',
      'hi': 'अल्लाह के सिवा कोई शक्ति और सामर्थ्य नहीं',
    },
    'subhanallahivebihamdihi': {
      'tr': "Allah'ı hamd ile tesbih ederim",
      'ar': 'تنزيه لله مع حمده',
      'es': 'Glorificado sea Allah, y alabado sea Él',
      'bn': 'আল্লাহর প্রশংসাসহ পবিত্রতা ঘোষণা করি',
      'hi': 'अल्लाह की पवित्रता उसकी प्रशंसा सहित बयान करता हूँ',
    },
    'ayatalkarima': {
      'tr': 'Senden başka ilah yoktur, Sen yücesin; şüphesiz ben zalimlerden oldum',
      'ar': 'لا إله إلا أنت، سبحانك، إني كنت من الظالمين',
      'es': 'No hay más dios que Tú; Gloria a Ti. En verdad, he sido de los injustos',
      'bn': 'তুমি ছাড়া কোনো উপাস্য নেই; তুমি পবিত্র; নিশ্চয় আমি জালিমদের অন্তর্ভুক্ত ছিলাম',
      'hi': 'तेरे सिवा कोई पूज्य नहीं; तू पवित्र है; निःसंदेह मैं ज़ालिमों में से था',
    },
    'yabakientelbaki': {
      'tr': 'Ey Bâki olan, baki kalan ancak Sensin',
      'ar': 'يا باقي، أنت الباقي الذي لا يفنى',
      'es': 'Oh Eterno, eres Tú quien permanece para siempre',
      'bn': 'হে চিরস্থায়ী, তুমিই চিরস্থায়ী',
      'hi': 'हे सदा रहने वाले, तू ही सदा रहने वाला है',
    },
    'innalillahi': {
      'tr': "Biz Allah'a aitiz ve şüphesiz O'na döneceğiz",
      'ar': 'إنا لله وإنا إليه راجعون',
      'es': 'En verdad pertenecemos a Allah y a Él hemos de volver',
      'bn': 'নিশ্চয় আমরা আল্লাহর জন্য এবং তাঁরই কাছে আমরা ফিরে যাব',
      'hi': 'निःसंदेह हम अल्लाह के हैं और उसी की ओर लौटने वाले हैं',
    },
    'rabbiinnilima': {
      'tr': 'Rabbim! Bana indireceğin her hayra muhtacım',
      'ar': 'رب، إني لما أنزلت إليّ من خير فقير',
      'es': 'Señor mío, necesito cualquier bien que me envíes',
      'bn': 'হে আমার রব, তুমি যা মঙ্গল পাঠাও আমি তার মুখাপেক্ষী',
      'hi': 'मेरे रब! जो भलाई तू मुझ पर उतारे मैं उसका मुहताज हूँ',
    },
    'innafetahna': {
      'tr': 'Şüphesiz Biz sana apaçık bir fetih verdik',
      'ar': 'إنا فتحنا لك فتحاً مبيناً',
      'es': 'En verdad, te hemos concedido una clara victoria',
      'bn': 'নিশ্চয় আমরা তোমাকে স্পষ্ট বিজয় দান করেছি',
      'hi': 'निःसंदेह हमने तुझे स्पष्ट विजय प्रदान की',
    },
    'yazelcelalivelikramselamun': {
      'tr': "Ey Celal ve İkram sahibi — Rahîm olan Rab'den bir söz olarak selam",
      'ar': 'يا ذا الجلال والإكرام، سلام من رب رحيم',
      'es': 'Oh Poseedor de Majestad y Honor — paz, una palabra de un Señor Misericordioso',
      'bn': 'হে মহিমা ও সম্মানের অধিকারী — দয়াময় রবের পক্ষ থেকে সালাম',
      'hi': 'हे महिमा और सम्मान वाले — दयावान रब की ओर से सलाम',
    },
    'yarahmanirrahim': {
      'tr': 'Ey Rahman, ey Rahim, ey Celal ve İkram sahibi, ey Latif, ey Allah',
      'ar': 'يا رحمن يا رحيم يا ذا الجلال والإكرام يا لطيف يا الله',
      'es': 'Oh Compasivo, oh Misericordioso, oh Poseedor de Majestad y Honor, oh Sutil, oh Allah',
      'bn': 'হে পরম দয়ালু, হে পরম করুণাময়, হে মহিমা ও সম্মানের অধিকারী, হে সূক্ষ্মদর্শী, হে আল্লাহ',
      'hi': 'हे अत्यंत करुणामय, हे अत्यंत दयावान, हे महिमा और सम्मान वाले, हे सूक्ष्मदर्शी, हे अल्लाह',
    },
    'estagfirullahvalideyn': {
      'tr':
          "Allah'tan bağışlanma dilerim. Allahım! Beni, anne babamı ve mümin erkek ve kadınları bağışla",
      'ar': 'أستغفر الله، اللهم اغفر لي ولوالديّ وللمؤمنين والمؤمنات',
      'es':
          'Busco el perdón de Allah. Oh Allah, perdóname a mí, a mis padres y a los creyentes y creyentes',
      'bn':
          'আমি আল্লাহর কাছে ক্ষমা চাই। হে আল্লাহ, আমাকে, আমার পিতামাতাকে এবং মুমিন নর-নারীদের ক্ষমা কর',
      'hi':
          'मैं अल्लाह से क्षमा माँगता हूँ। हे अल्लाह, मुझे, मेरे माता-पिता और ईमान वाले पुरुषों और स्त्रियों को क्षमा कर',
    },
    'selamunkavlen': {
      'tr': "Rahîm olan Rab'den bir söz olarak selam",
      'ar': 'سلام، كلمة من رب رحيم',
      'es': 'Paz, una palabra de un Señor Misericordioso',
      'bn': 'সালাম, দয়াময় রবের পক্ষ থেকে একটি বাণী',
      'hi': 'सलाम, दयावान रब की ओर से एक वचन',
    },
  };

  /// Classical Turkish meanings for the 99 Names, keyed by [DivineName.number].
  /// (Other non-English languages fall back to the English meaning for now.)
  static const Map<int, String> _nameMeaningTr = {
    1: 'Eşi ve benzeri olmayan tek gerçek İlah',
    2: 'Dünyada herkese merhamet eden, çok esirgeyen',
    3: 'Ahirette müminlere has rahmet eden',
    4: 'Mülkün gerçek sahibi, Hükümdar',
    5: 'Her türlü eksiklikten uzak, tertemiz',
    6: 'Selametin kaynağı, her kusurdan salim',
    7: 'Güven ve iman veren',
    8: 'Gözetip koruyan',
    9: 'Mutlak güç ve izzet sahibi',
    10: 'Dilediğini yaptıran, eksikleri gideren',
    11: 'Büyüklükte eşsiz olan',
    12: 'Yaratan',
    13: 'Kusursuzca var eden',
    14: 'Her varlığa kendine özgü şekil veren',
    15: 'Çokça bağışlayan',
    16: 'Her şeye galip gelen',
    17: 'Karşılıksız bol bol bağışlayan',
    18: 'Rızık veren',
    19: 'Hayır kapılarını açan, hükmeden',
    20: 'Her şeyi bilen',
    21: 'Rızkı daraltan, ruhları alan',
    22: 'Rızkı genişleten',
    23: 'Alçaltan',
    24: 'Yükselten',
    25: 'İzzet veren',
    26: 'Zillete düşüren',
    27: 'Her şeyi işiten',
    28: 'Her şeyi gören',
    29: 'Hakkıyla hükmeden',
    30: 'Son derece adaletli',
    31: 'Çok lütufkâr, ince işleri bilen',
    32: 'Her şeyden haberdar olan',
    33: 'Yumuşak davranan, hilim sahibi',
    34: 'Büyüklüğü sınırsız olan',
    35: 'Çok bağışlayan',
    36: 'Az amele çok karşılık veren',
    37: 'Yüceler yücesi',
    38: 'Büyüklükte eşi olmayan',
    39: 'Koruyup gözeten',
    40: 'Rızkı yaratıp ulaştıran',
    41: 'Hesabı gören, herkese yeten',
    42: 'Celal ve azamet sahibi',
    43: 'Çok cömert',
    44: 'Her an gözetleyen',
    45: 'Duaları kabul eden',
    46: 'İlmi ve rahmeti her şeyi kuşatan',
    47: 'Her işi hikmetli olan',
    48: 'Çok seven ve sevilen',
    49: 'Şanı ve şerefi pek yüce olan',
    50: 'Ölüleri dirilten',
    51: 'Her şeye şahit olan',
    52: 'Mutlak gerçek, varlığı hak olan',
    53: 'Kendisine güvenilen vekil',
    54: 'Sonsuz güç sahibi',
    55: 'Çok sağlam, metin',
    56: 'Dost ve yardımcı',
    57: 'Övgüye layık',
    58: "Her şeyin sayısını tek tek bilen",
    59: 'İlk defa yaratan',
    60: 'Tekrar yaratacak, diriltecek olan',
    61: 'Can veren',
    62: 'Öldüren',
    63: 'Diri, ezelî ve ebedî hayat sahibi',
    64: 'Her şeyi ayakta tutan',
    65: 'Dilediğini bulan, hiçbir şeye muhtaç olmayan',
    66: 'Kerem ve şanı pek yüce olan',
    67: 'Tek, eşsiz',
    68: 'Hiçbir şeye muhtaç olmayan, herkesin muhtaç olduğu',
    69: 'Her şeye gücü yeten',
    70: 'Dilediği gibi tasarruf eden güç sahibi',
    71: 'Dilediğini öne alan',
    72: 'Dilediğini geri bırakan',
    73: 'İlk, başlangıcı olmayan',
    74: 'Son, sonu olmayan',
    75: 'Varlığı apaçık görülen',
    76: 'Gizli olan, akılların kavrayamadığı',
    77: 'İşleri yöneten dost',
    78: 'Çok yüce, her şeyin üstünde',
    79: 'İyiliği bol olan',
    80: 'Tevbeleri çokça kabul eden',
    81: 'Zalimlerden intikam alan',
    82: 'Çok affedici',
    83: 'Çok şefkatli',
    84: 'Mülkün gerçek sahibi',
    85: 'Celal ve ikram sahibi',
    86: 'Adaletle hükmeden',
    87: 'Toplayan, bir araya getiren',
    88: 'Hiçbir şeye muhtaç olmayan zengin',
    89: 'Dilediğini zengin eden',
    90: 'Engelleyen, zarardan koruyan',
    91: 'Hikmetiyle zarar da verebilen',
    92: 'Fayda veren',
    93: 'Nur, aydınlığın kaynağı',
    94: 'Doğru yola ileten',
    95: 'Eşsiz biçimde, örneksiz yaratan',
    96: 'Varlığının sonu olmayan, ebedî',
    97: 'Her şeyin asıl varisi',
    98: 'Doğru yolu gösteren, irşad eden',
    99: 'Çok sabırlı',
  };
}
