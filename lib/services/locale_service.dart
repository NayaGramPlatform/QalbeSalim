import 'package:flutter/foundation.dart';
import 'native_bridge.dart';

class QalbeLocaleService {
  static const String _prefKey = 'qalbe_lang_code';
  static final ValueNotifier<String> langNotifier = ValueNotifier<String>('bn');

  static String get lang => langNotifier.value;

  static Future<void> init() async {
    final p = await QalbeNativeBridge.getPrefs();
    final saved = p.getString(_prefKey) ?? 'bn';
    if (saved == 'bn' || saved == 'en' || saved == 'ar') {
      langNotifier.value = saved;
    }
  }

  static Future<void> setLang(String code) async {
    if (code != 'bn' && code != 'en' && code != 'ar') return;
    langNotifier.value = code;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setString(_prefKey, code);
  }

  static String get langLabel {
    switch (lang) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      default:
        return 'বাংলা';
    }
  }

  static String t(String key) {
    final map = _strings[key];
    if (map == null) return key;
    return map[lang] ?? map['bn'] ?? key;
  }

  static const Map<String, Map<String, String>> _strings = {
    'app_title': {
      'bn': 'ক্বালবে সালীম',
      'en': 'Qalbe Salim',
      'ar': 'قلب سليم',
    },
    'tagline': {
      'bn': 'Knowledge • Faith • Technology',
      'en': 'Knowledge • Faith • Technology',
      'ar': 'العلم • الإيمان • التقنية',
    },
    'greeting': {
      'bn': 'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ',
      'en': 'Assalamu Alaikum wa Rahmatullah',
      'ar': 'السلام عليكم ورحمة الله وبركاته',
    },
    'nav_home': {'bn': 'হোম', 'en': 'Home', 'ar': 'الرئيسية'},
    'nav_quran': {'bn': 'কোরআন', 'en': 'Quran', 'ar': 'القرآن'},
    'nav_prayer': {'bn': 'নামাজ', 'en': 'Prayer', 'ar': 'الصلاة'},
    'nav_learn': {'bn': 'শিক্ষা', 'en': 'Learn', 'ar': 'تعلّم'},
    'nav_profile': {'bn': 'প্রোফাইল', 'en': 'Profile', 'ar': 'ملفي'},
    'next_prayer': {
      'bn': 'পরবর্তী ওয়াক্ত · ঢাকা (হানাফি)',
      'en': 'Next Prayer · Dhaka (Hanafi)',
      'ar': 'الصلاة القادمة · دكا (حنفي)',
    },
    'remaining': {'bn': 'বাকি সময়', 'en': 'Remaining', 'ar': 'المتبقي'},
    'ramadan_mode': {'bn': 'রমজান ও ক্যালেন্ডার', 'en': 'Ramadan & Calendar', 'ar': 'رمضان والتقويم'},
    'qibla_compass': {'bn': 'ক্বিবলা কম্পাস', 'en': 'Qibla Compass', 'ar': 'بوصلة القبلة'},
    'islamic_quiz': {'bn': 'ইসলামিক কুইজ', 'en': 'Islamic Quiz', 'ar': 'مسابقة إسلامية'},
    'bookmarks': {'bn': 'বুকমার্কস', 'en': 'Bookmarks', 'ar': 'المحفوظات'},
    'notifications': {'bn': 'নোটিফিকেশন', 'en': 'Reminders', 'ar': 'التنبيهات'},
    'features_title': {'bn': 'সকল ইসলামিক সেবা', 'en': 'Islamic Platform Hub', 'ar': 'الخدمات الإسلامية'},
    'muslim_day_title': {'bn': 'আজকের মুসলিম ডে আমল', 'en': 'Muslim Day Daily Tracker', 'ar': 'أعمال يوم المسلم'},
    'quran_of_day': {'bn': 'আজকের কোরআন আয়াত', 'en': 'Quran of the Day', 'ar': 'آية اليوم'},
    'hadith_of_day': {'bn': 'আজকের সহীহ হাদিস', 'en': 'Hadith of the Day', 'ar': 'حديث اليوم'},
    'dua_of_day': {'bn': 'আজকের মাসনূন দোয়া', 'en': 'Daily Dua', 'ar': 'دعاء اليوم'},
    'settings_title': {'bn': 'ভাষা, থিম ও প্রাইভেসি সেটিংস', 'en': 'Language, Theme & Privacy', 'ar': 'اللغة والمظهر والخصوصية'},
  };
}
