import '../models/app_badge.dart';
import 'app_language.dart';

/// Translated `title` / `description` text for the 9 built-in badges.
/// English (the value already stored on [AppBadge]) is the fallback for
/// every language.
class BadgeTranslations {
  static String title(AppBadge badge, AppLanguage lang) {
    if (lang == AppLanguage.en) return badge.title;
    return _title[badge.id]?[lang.code] ?? badge.title;
  }

  static String description(AppBadge badge, AppLanguage lang) {
    if (lang == AppLanguage.en) return badge.description;
    return _description[badge.id]?[lang.code] ?? badge.description;
  }

  static const Map<String, Map<String, String>> _title = {
    'first_100': {
      'tr': 'İlk Adım',
      'de': 'Erster Schritt',
      'ar': 'الخطوة الأولى',
      'es': 'Primer Paso',
      'bn': 'প্রথম পদক্ষেপ',
      'hi': 'पहला कदम',
    },
    'total_1000': {
      'tr': 'Adanmış',
      'de': 'Hingebungsvoll',
      'ar': 'مثابر',
      'es': 'Dedicado',
      'bn': 'নিবেদিত',
      'hi': 'समर्पित',
    },
    'total_10000': {
      'tr': 'Sadık',
      'de': 'Treu',
      'ar': 'مخلص',
      'es': 'Devoto',
      'bn': 'অনুরক্ত',
      'hi': 'भक्त',
    },
    'streak_7': {
      'tr': '7 Günlük Seri',
      'de': '7-Tage-Serie',
      'ar': 'تتابع 7 أيام',
      'es': 'Racha de 7 Días',
      'bn': '৭ দিনের ধারা',
      'hi': '7-दिन की लकीर',
    },
    'streak_30': {
      'tr': '30 Günlük Seri',
      'de': '30-Tage-Serie',
      'ar': 'تتابع 30 يومًا',
      'es': 'Racha de 30 Días',
      'bn': '৩০ দিনের ধারা',
      'hi': '30-दिन की लकीर',
    },
    'daily_target': {
      'tr': 'Günlük Hedef',
      'de': 'Tagesziel',
      'ar': 'الهدف اليومي',
      'es': 'Meta Diaria',
      'bn': 'দৈনিক লক্ষ্য',
      'hi': 'दैनिक लक्ष्य',
    },
    'weekly_target': {
      'tr': 'Haftalık Hedef',
      'de': 'Wochenziel',
      'ar': 'الهدف الأسبوعي',
      'es': 'Meta Semanal',
      'bn': 'সাপ্তাহিক লক্ষ্য',
      'hi': 'साप्ताहिक लक्ष्य',
    },
    'monthly_target': {
      'tr': 'Aylık Hedef',
      'de': 'Monatsziel',
      'ar': 'الهدف الشهري',
      'es': 'Meta Mensual',
      'bn': 'মাসিক লক্ষ্য',
      'hi': 'मासिक लक्ष्य',
    },
    'names_completionist': {
      'tr': "Esmâ-i Hüsnâ",
      'de': 'Die schönsten Namen',
      'ar': 'الأسماء الحسنى',
      'es': 'Los Nombres Más Hermosos',
      'bn': 'সর্বোত্তম নামসমূহ',
      'hi': 'सबसे सुंदर नाम',
    },
  };

  static const Map<String, Map<String, String>> _description = {
    'first_100': {
      'tr': 'Toplamda 100 zikir çek',
      'de': 'Rezitiere insgesamt 100 Mal Zikr',
      'ar': 'اذكر الله 100 مرة إجمالاً',
      'es': 'Recita dhikr 100 veces en total',
      'bn': 'মোট ১০০ বার যিকর করুন',
      'hi': 'कुल मिलाकर 100 बार ज़िक्र करें',
    },
    'total_1000': {
      'tr': 'Toplamda 1.000 zikir çek',
      'de': 'Rezitiere insgesamt 1.000 Mal Zikr',
      'ar': 'اذكر الله 1000 مرة إجمالاً',
      'es': 'Recita dhikr 1.000 veces en total',
      'bn': 'মোট ১,০০০ বার যিকর করুন',
      'hi': 'कुल मिलाकर 1,000 बार ज़िक्र करें',
    },
    'total_10000': {
      'tr': 'Toplamda 10.000 zikir çek',
      'de': 'Rezitiere insgesamt 10.000 Mal Zikr',
      'ar': 'اذكر الله 10000 مرة إجمالاً',
      'es': 'Recita dhikr 10.000 veces en total',
      'bn': 'মোট ১০,০০০ বার যিকর করুন',
      'hi': 'कुल मिलाकर 10,000 बार ज़िक्र करें',
    },
    'streak_7': {
      'tr': '7 gün üst üste zikir çek',
      'de': 'Rezitiere 7 Tage in Folge Zikr',
      'ar': 'اذكر الله 7 أيام متتالية',
      'es': 'Recita dhikr 7 días seguidos',
      'bn': 'টানা ৭ দিন যিকর করুন',
      'hi': 'लगातार 7 दिन ज़िक्र करें',
    },
    'streak_30': {
      'tr': '30 gün üst üste zikir çek',
      'de': 'Rezitiere 30 Tage in Folge Zikr',
      'ar': 'اذكر الله 30 يومًا متتاليًا',
      'es': 'Recita dhikr 30 días seguidos',
      'bn': 'টানা ৩০ দিন যিকর করুন',
      'hi': 'लगातार 30 दिन ज़िक्र करें',
    },
    'daily_target': {
      'tr': 'Günlük hedefini tamamla',
      'de': 'Erreiche dein Tagesziel',
      'ar': 'أكمل هدفك اليومي',
      'es': 'Completa tu meta diaria',
      'bn': 'আপনার দৈনিক লক্ষ্য সম্পূর্ণ করুন',
      'hi': 'अपना दैनिक लक्ष्य पूरा करें',
    },
    'weekly_target': {
      'tr': 'Haftalık hedefini tamamla',
      'de': 'Erreiche dein Wochenziel',
      'ar': 'أكمل هدفك الأسبوعي',
      'es': 'Completa tu meta semanal',
      'bn': 'আপনার সাপ্তাহিক লক্ষ্য সম্পূর্ণ করুন',
      'hi': 'अपना साप्ताहिक लक्ष्य पूरा करें',
    },
    'monthly_target': {
      'tr': 'Aylık hedefini tamamla',
      'de': 'Erreiche dein Monatsziel',
      'ar': 'أكمل هدفك الشهري',
      'es': 'Completa tu meta mensual',
      'bn': 'আপনার মাসিক লক্ষ্য সম্পূর্ণ করুন',
      'hi': 'अपना मासिक लक्ष्य पूरा करें',
    },
    'names_completionist': {
      'tr': "99 İsmin her birini tam sayısınca zikret",
      'de': 'Rezitiere jeden der 99 Namen bis zu seiner vollen Zahl',
      'ar': 'اذكر كل اسم من الأسماء الحسنى التسعة والتسعين بعدده الكامل',
      'es': 'Recita cada uno de los 99 Nombres hasta su cuenta completa',
      'bn': '৯৯টি নামের প্রতিটি তার পূর্ণ সংখ্যা পর্যন্ত আবৃত্তি করুন',
      'hi': '99 नामों में से हर एक को उसकी पूरी गिनती तक पढ़ें',
    },
  };
}
