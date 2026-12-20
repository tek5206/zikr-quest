import 'app_language.dart';

/// A short, fixed set of verses on the virtue of dhikr, shown once on the
/// Home dashboard as a quiet reminder of why the rest of the app exists.
///
/// The Turkish wording is exactly what was given — kept verbatim, including
/// its own truncation on the third verse. The other locales are this app's
/// own rendering of each verse's meaning (not copied from any single named
/// published translation), except Arabic, which shows the actual Qur'anic
/// text itself rather than a translation of the Turkish back into Arabic.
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
      'ar': 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      'es': 'En verdad, es con el recuerdo de Dios que los corazones hallan sosiego.',
      'bn': 'নিশ্চয়ই আল্লাহর স্মরণেই অন্তর প্রশান্তি লাভ করে।',
      'hi': 'निःसंदेह, अल्लाह के ज़िक्र से ही दिलों को सुकून मिलता है।',
    },
    citation: {
      'tr': "Ra'd, 28",
      'en': "Ar-Ra'd, 28",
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
      'ar': 'الأعراف، 205',
      'es': "Al-A'raf, 205",
      'bn': "Al-A'raf, 205",
      'hi': "Al-A'raf, 205",
    },
  ),
];
