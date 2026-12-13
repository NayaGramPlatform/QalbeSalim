import 'package:flutter/material.dart';
import 'locale_service.dart';
import 'native_bridge.dart';

class TajweedRuleLegend {
  final String nameBn;
  final String nameEn;
  final String nameAr;
  final String ruleBn;
  final String ruleEn;
  final Color lightColor;
  final Color darkColor;

  const TajweedRuleLegend({
    required this.nameBn,
    required this.nameEn,
    required this.nameAr,
    required this.ruleBn,
    required this.ruleEn,
    required this.lightColor,
    required this.darkColor,
  });

  String get displayName => QalbeLocaleService.isBengali ? nameBn : nameEn;
  String get displayRule => QalbeLocaleService.isBengali ? ruleBn : ruleEn;
}

const List<TajweedRuleLegend> kTajweedLegend = [
  TajweedRuleLegend(
    nameBn: 'গুন্নাহ (নূন/মীম মুশাদ্দাদ)',
    nameEn: 'Ghunnah (Nasalization)',
    nameAr: 'غُنَّة',
    ruleBn: 'নূন (نّ) বা মীম (مّ)-এ তাশদীদ থাকলে নাকের বাঁশি থেকে ১ আলিফ গুন্নাহ করে পড়তে হয়।',
    ruleEn: 'When Noon (نّ) or Meem (مّ) carries a Shaddah, hold a gentle nasal resonance for two counts.',
    lightColor: Color(0xFF059669),
    darkColor: Color(0xFF34D399),
  ),
  TajweedRuleLegend(
    nameBn: 'কলকলাহ (প্রতিধ্বনি)',
    nameEn: 'Qalqalah (Echo Bounce)',
    nameAr: 'قَلْقَلَة',
    ruleBn: 'ق ط ب ج د এই ৫ হরফে জযম (সুকূন) থাকলে হালকা ধাক্কা দিয়ে স্পষ্ট উচ্চারণ করতে হয়।',
    ruleEn: 'Apply a crisp echoing release when ق ط ب ج د carry a Sukoon or when pausing on them.',
    lightColor: Color(0xFF0284C7),
    darkColor: Color(0xFF38BDF8),
  ),
  TajweedRuleLegend(
    nameBn: 'মাদ্দ (দীর্ঘ টান)',
    nameEn: 'Madd (Elongation)',
    nameAr: 'مَدّ',
    ruleBn: 'মাদ্দ চিহ্ন (آ / ٰ / ٓ) থাকলে নির্ধারিত ৩-৪ আলিফ দীর্ঘ করে তেলাওয়াত করতে হয়।',
    ruleEn: 'Elongate the vowel smoothly for 2–6 counts where Madd elongation marks (آ / ٰ / ٓ) appear.',
    lightColor: Color(0xFF7C3AED),
    darkColor: Color(0xFFC084FC),
  ),
  TajweedRuleLegend(
    nameBn: 'ইখফা / ইদগাম / তানবীন',
    nameEn: 'Ikhfa / Idgham / Tanween',
    nameAr: 'إخفاء وتنوين',
    ruleBn: 'নূন সাকিন (نْ), মীম সাকিন (مْ) বা তানবীনে (ً ٍ ٌ) নিয়ম অনুযায়ী গুন্নাহ ও মিলিয়ে পড়া।',
    ruleEn: 'Merge or softly conceal Noon Sakinah (نْ), Meem Sakinah (مْ), or Tanween according to the following letter.',
    lightColor: Color(0xFFD97706),
    darkColor: Color(0xFFFBBF24),
  ),
  TajweedRuleLegend(
    nameBn: 'লফজে জালালাহ (আল্লাহ)',
    nameEn: 'Lafz al-Jalalah (Allah)',
    nameAr: 'لفظ الجلالة',
    ruleBn: 'মহান আল্লাহর নাম (اللَّه) যথাযথ তা‘যীম ও মাখরাজের সাথে উচ্চারণ করা।',
    ruleEn: 'Pronounce the Majestic Name of Allah (اللَّه) with full Tafkheem (heavy) after Fathah/Dammah or light after Kasrah.',
    lightColor: Color(0xFF0891B2),
    darkColor: Color(0xFF22D3EE),
  ),
];

class QalbeReadingPrefs {
  static final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  static double arabicSize = 25.0;
  static double bodySize = 14.0;
  static double lineSpacing = 1.65;
  static bool tajweedEnabled = true;
  static bool readingMode = false;

  static int lastSurahNumber = 1;
  static int lastAyahNumber = 1;
  static String lastSurahNameBn = 'সূরা আল-ফাতিহা';

  static Future<void> init() async {
    final p = await QalbeNativeBridge.getPrefs();
    arabicSize = (p.getDouble('qalbe_pref_ar_size') ?? 25.0).clamp(18.0, 36.0);
    bodySize = (p.getDouble('qalbe_pref_body_size') ?? 14.0).clamp(12.0, 19.0);
    lineSpacing = (p.getDouble('qalbe_pref_line_space') ?? 1.65).clamp(1.35, 2.15);
    tajweedEnabled = p.getBool('qalbe_pref_tajweed') ?? true;
    readingMode = p.getBool('qalbe_pref_reading_mode') ?? false;
    lastSurahNumber = p.getInt('qalbe_last_surah_num') ?? 1;
    lastAyahNumber = p.getInt('qalbe_last_ayah_num') ?? 1;
    lastSurahNameBn = p.getString('qalbe_last_surah_name') ?? 'সূরা আল-ফাতিহা';
    notifier.value++;
  }

  static Future<void> setArabicSize(double v) async {
    arabicSize = v.clamp(18.0, 36.0);
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setDouble('qalbe_pref_ar_size', arabicSize);
  }

  static Future<void> setBodySize(double v) async {
    bodySize = v.clamp(12.0, 19.0);
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setDouble('qalbe_pref_body_size', bodySize);
  }

  static Future<void> setLineSpacing(double v) async {
    lineSpacing = v.clamp(1.35, 2.15);
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setDouble('qalbe_pref_line_space', lineSpacing);
  }

  static Future<void> setTajweed(bool enabled) async {
    tajweedEnabled = enabled;
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_pref_tajweed', enabled);
  }

  static Future<void> setReadingMode(bool enabled) async {
    readingMode = enabled;
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_pref_reading_mode', enabled);
  }

  static Future<void> saveLastReading(int surahNum, String surahNameBn, int ayahNum) async {
    lastSurahNumber = surahNum;
    lastSurahNameBn = surahNameBn;
    lastAyahNumber = ayahNum;
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setInt('qalbe_last_surah_num', surahNum);
    await p.setInt('qalbe_last_ayah_num', ayahNum);
    await p.setString('qalbe_last_surah_name', surahNameBn);
  }
}

/// Offline Arabic Tajweed Colorizer (preserves RTL shaping & renders clean color-coded spans)
TextSpan buildTajweedTextSpan({
  required String arabic,
  required TextStyle baseStyle,
  required bool enabled,
  required bool isDark,
}) {
  if (!enabled) {
    return TextSpan(text: arabic, style: baseStyle);
  }

  final ghunnahColor = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
  final qalqalahColor = isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
  final maddColor = isDark ? const Color(0xFFC084FC) : const Color(0xFF7C3AED);
  final tanweenColor = isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
  final allahColor = isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2);

  // Split by whitespace so Arabic word joining/ligatures stay 100% intact per word
  final tokens = arabic.split(' ');
  final spans = <InlineSpan>[];

  for (int i = 0; i < tokens.length; i++) {
    final w = tokens[i];
    final suffix = i == tokens.length - 1 ? '' : ' ';

    if (w.contains('اللَّه') || w.contains('لِلَّهِ') || w.contains('بِاللَّهِ')) {
      spans.add(TextSpan(text: '$w$suffix', style: baseStyle.copyWith(color: allahColor)));
      continue;
    }

    // Check Tajweed patterns inside the word cleanly (word-level preserves exact Arabic cursive ligatures on Android)
    final hasMadd = w.contains('\u0653') || w.contains('\u0670') || w.contains('\u0622');
    final hasGhunnah = w.contains('نّ') || w.contains('مّ') || w.contains('نَّ') || w.contains('مَّ') || w.contains('نِّ') || w.contains('مِّ');
    final hasQalqalah = RegExp(r'[قطبجد]\u0652').hasMatch(w);
    final hasTanweenOrSakin = w.contains('\u064B') ||
        w.contains('\u064C') ||
        w.contains('\u064D') ||
        w.contains('ن\u0652') ||
        w.contains('م\u0652');

    Color? color;
    if (hasGhunnah) {
      color = ghunnahColor;
    } else if (hasMadd) {
      color = maddColor;
    } else if (hasQalqalah) {
      color = qalqalahColor;
    } else if (hasTanweenOrSakin) {
      color = tanweenColor;
    }

    spans.add(TextSpan(
      text: '$w$suffix',
      style: color == null ? baseStyle : baseStyle.copyWith(color: color),
    ));
  }

  return TextSpan(style: baseStyle, children: spans);
}
