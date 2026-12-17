import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'native_bridge.dart';

class QalbeLanguageMeta {
  final String code;
  final String nativeName;
  final String englishName;
  final bool isRtl;
  final String digits; // 'bn' | 'ar' | 'fa' | 'en'
  final String bcp47;
  final String flag;

  const QalbeLanguageMeta({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.isRtl,
    required this.digits,
    required this.bcp47,
    this.flag = '🌐',
  });

  static const Map<String, String> _defaultFlags = {
    'bn_BD': '🇧🇩', 'bn_IN': '🇮🇳', 'en': '🇺🇸', 'ar': '🇸🇦', 'ur': '🇵🇰',
    'uz': '🇺🇿', 'hi': '🇮🇳', 'tr': '🇹🇷', 'id': '🇮🇩', 'ms': '🇲🇾',
    'fa': '🇮🇷', 'fr': '🇫🇷', 'de': '🇩🇪', 'es': '🇪🇸', 'ru': '🇷🇺',
    'zh': '🇨🇳', 'pt': '🇧🇷', 'it': '🇮🇹', 'nl': '🇳🇱', 'pl': '🇵🇱',
    'sw': '🇰🇪', 'ha': '🇳🇬', 'so': '🇸🇴', 'bs': '🇧🇦', 'sq': '🇦🇱',
    'az': '🇦🇿', 'ja': '🇯🇵', 'ko': '🇰🇷',
  };

  factory QalbeLanguageMeta.fromJson(Map<String, dynamic> j) {
    final code = j['code']?.toString() ?? 'en';
    final rawFlag = j['flag']?.toString() ?? '';
    return QalbeLanguageMeta(
      code: code,
      nativeName: j['native']?.toString() ?? 'English',
      englishName: j['english']?.toString() ?? 'English',
      isRtl: j['rtl'] == true,
      digits: j['digits']?.toString() ?? 'en',
      bcp47: j['bcp47']?.toString() ?? 'en',
      flag: rawFlag.isNotEmpty ? rawFlag : (_defaultFlags[code] ?? '🌐'),
    );
  }
}

/// Centralized 28-Language Localization & Zero-Leftover Engine for Qalbe Salim.
/// Loads all 28 languages from `assets/i18n/translations.json` with instant
/// runtime switching, RTL/LTR Directionality, locale-aware digit/date formatting,
/// Android 13+ Per-App Locale sync, and missing-key tracking.
class QalbeLocaleService {
  static const String _prefKey = 'qalbe_lang_code';

  static final ValueNotifier<String> langNotifier = ValueNotifier<String>('bn_BD');

  static List<QalbeLanguageMeta> _languages = const [
    QalbeLanguageMeta(code: 'bn_BD', nativeName: 'বাংলা (বাংলাদেশ)', englishName: 'Bengali (Bangladesh)', isRtl: false, digits: 'bn', bcp47: 'bn-BD'),
    QalbeLanguageMeta(code: 'bn_IN', nativeName: 'বাংলা (ভারত)', englishName: 'Bengali (India)', isRtl: false, digits: 'bn', bcp47: 'bn-IN'),
    QalbeLanguageMeta(code: 'en', nativeName: 'English (US / UK)', englishName: 'English', isRtl: false, digits: 'en', bcp47: 'en'),
    QalbeLanguageMeta(code: 'ar', nativeName: 'العربية', englishName: 'Arabic', isRtl: true, digits: 'ar', bcp47: 'ar'),
    QalbeLanguageMeta(code: 'ur', nativeName: 'اردو', englishName: 'Urdu', isRtl: true, digits: 'en', bcp47: 'ur'),
    QalbeLanguageMeta(code: 'uz', nativeName: 'Oʻzbekcha (اُزبیک)', englishName: 'Uzbek', isRtl: false, digits: 'en', bcp47: 'uz'),
  ];

  static Map<String, Map<String, String>> _strings = {};
  static bool _loaded = false;
  static final Set<String> _missingKeysLog = <String>{};

  static List<QalbeLanguageMeta> get supportedLanguages => List.unmodifiable(_languages);
  static String get current => langNotifier.value;
  static bool get isLoaded => _loaded;
  static bool get isBengali => current == 'bn_BD' || current == 'bn_IN' || current == 'bn';
  static bool get isRtl => currentMeta.isRtl;
  static Set<String> get missingKeys => Set.unmodifiable(_missingKeysLog);

  static QalbeLanguageMeta get activeMeta => currentMeta;

  static QalbeLanguageMeta get currentMeta {
    final code = _normalizeCode(langNotifier.value);
    for (final m in _languages) {
      if (m.code == code) return m;
    }
    return _languages.first;
  }

  static String _normalizeCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'bn_BD';
    final c = raw.trim();
    if (c == 'bn') return 'bn_BD';
    return c;
  }

  static Future<void> init() async {
    if (!_loaded) {
      try {
        final rawJson = await rootBundle.loadString('assets/i18n/translations.json');
        loadFromJsonString(rawJson);
      } catch (_) {}
    }
    try {
      final p = await QalbeNativeBridge.getPrefs();
      final saved = _normalizeCode(p.getString(_prefKey));
      if (_languages.any((l) => l.code == saved)) {
        langNotifier.value = saved;
      } else {
        langNotifier.value = 'bn_BD';
      }
    } catch (_) {}
  }

  /// Synchronous loader used both by `init()` and automated Flutter unit tests.
  static void loadFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final langsRaw = decoded['languages'] as List<dynamic>? ?? const [];
    if (langsRaw.isNotEmpty) {
      _languages = langsRaw
          .whereType<Map<String, dynamic>>()
          .map(QalbeLanguageMeta.fromJson)
          .toList(growable: false);
    }
    final stringsRaw = decoded['strings'] as Map<String, dynamic>? ?? const {};
    final parsed = <String, Map<String, String>>{};
    for (final entry in stringsRaw.entries) {
      final inner = entry.value;
      if (inner is Map) {
        parsed[entry.key] = inner.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    }
    _strings = parsed;
    _loaded = true;
  }

  static Future<void> setLang(String code) async {
    final normalized = _normalizeCode(code);
    if (!_languages.any((l) => l.code == normalized)) return;
    langNotifier.value = normalized;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString(_prefKey, normalized);
      await QalbeNativeBridge.setAppLocale(currentMeta.bcp47);
    } catch (_) {}
  }

  /// Primary translation lookup with guaranteed non-Bengali fallback for non-Bengali languages.
  static String t(String key, {String? fallback}) {
    final code = _normalizeCode(langNotifier.value);
    final activeMap = _strings[code];
    final val = activeMap?[key];
    if (val != null && val.isNotEmpty) return val;

    if (!isBengali) {
      final enVal = _strings['en']?[key];
      if (enVal != null && enVal.isNotEmpty) {
        _missingKeysLog.add('$code:$key');
        return enVal;
      }
    }
    final bnVal = _strings['bn_BD']?[key];
    if (bnVal != null && bnVal.isNotEmpty) {
      return isBengali ? bnVal : (_emergencyEn[key] ?? fallback ?? key);
    }
    if (isBengali && _emergencyBn.containsKey(key)) {
      return _emergencyBn[key]!;
    }
    if (!isBengali && _emergencyEn.containsKey(key)) {
      return _emergencyEn[key]!;
    }
    _missingKeysLog.add('$code:$key');
    return fallback ?? key;
  }

  /// Zero-Leftover inline helper for screens with Bengali/English bilingual copy.
  /// Returns Bengali ONLY when active language is Bengali (bn_BD or bn_IN).
  static String tr(String bn, String en) => isBengali ? bn : en;

  /// Locale-aware prayer name lookup from waqt key ('fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'sunrise', 'sehri', 'iftar').
  static String prayerName(String key) {
    switch (key.toLowerCase()) {
      case 'fajr':
        return t('prayer_fajr');
      case 'sunrise':
        return t('prayer_sunrise');
      case 'dhuhr':
        return t('prayer_dhuhr');
      case 'asr':
        return t('prayer_asr');
      case 'maghrib':
        return t('prayer_maghrib');
      case 'isha':
        return t('prayer_isha');
      case 'sehri':
      case 'suhoor':
      case 'sahri':
        return t('prayer_sahri');
      case 'iftar':
        return t('prayer_iftar');
      case 'tahajjud':
        return tr('তাহাজ্জুদ (শেষ প্রহর)', 'Tahajjud (Last Third)');
      case 'midnight':
        return tr('শরয়ী মধ্যরাত', 'Islamic Midnight');
      case 'ishraq':
        return tr('ইশরাক / দুহা', 'Ishraq / Duha');
      default:
        return key;
    }
  }

  /// Formats ASCII digits (`0-9`) into the active locale's numeral script:
  /// - Bengali (`bn_BD`, `bn_IN`): ০-৯
  /// - Arabic (`ar`): ٠-٩
  /// - Persian (`fa`): ۰-۹
  /// - All others (`en`, `ur`, `uz`, `tr`, `id`, etc.): 0-9
  static String formatDigits(Object value) {
    final s = value.toString();
    final mode = currentMeta.digits;
    if (mode == 'en') return s;
    const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    final table = mode == 'bn' ? bn : (mode == 'ar' ? ar : fa);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final code = s.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buf.write(table[code - 48]);
      } else {
        buf.writeCharCode(code);
      }
    }
    return buf.toString();
  }

  /// Locale-aware Date & Time formatter (used in Reminder Details, Notifications & Dashboard).
  static String formatDateTime(DateTime dt) {
    const monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const monthsBn = ['জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', 'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে'];
    const monthsAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final isPm = dt.hour >= 12;
    final mIdx = (dt.month - 1).clamp(0, 11);

    if (isBengali) {
      final suffix = isPm ? 'PM' : 'AM';
      return '${formatDigits(dt.day)} ${monthsBn[mIdx]} ${formatDigits(dt.year)} · ${formatDigits(h12)}:${formatDigits(mm)} $suffix';
    }
    if (current == 'ar') {
      final suffix = isPm ? 'م' : 'ص';
      return '${formatDigits(dt.day)} ${monthsAr[mIdx]} ${formatDigits(dt.year)} · ${formatDigits(h12)}:${formatDigits(mm)} $suffix';
    }
    final suffix = isPm ? 'PM' : 'AM';
    return '${formatDigits(dt.day)} ${monthsEn[mIdx]} ${formatDigits(dt.year)} · ${formatDigits(h12)}:${formatDigits(mm)} $suffix';
  }

  /// Diagnostic QA check: returns map of languageCode -> list of missing keys compared to `en`.
  static Map<String, List<String>> missingKeysReport() {
    final baseKeys = _strings['en']?.keys.toSet() ?? const <String>{};
    final report = <String, List<String>>{};
    for (final lang in _languages) {
      final m = _strings[lang.code] ?? const <String, String>{};
      final missing = baseKeys.where((k) => (m[k] ?? '').trim().isEmpty).toList();
      if (missing.isNotEmpty) {
        report[lang.code] = missing;
      }
    }
    return report;
  }

  static const Map<String, String> _emergencyBn = {
    'app_title': 'ক্বালবে সালীম',
    'tagline': 'জ্ঞান • ঈমান • প্রযুক্তি',
    'greeting': 'আসসালামু আলাইকুম ওয়া রহমাতুল্লাহ',
    'nav_home': 'হোম',
    'nav_quran': 'কোরআন',
    'nav_prayer': 'নামাজ',
    'nav_learn': 'শিক্ষা',
    'nav_profile': 'প্রোফাইল',
  };

  static const Map<String, String> _emergencyEn = {
    'app_title': 'Qalbe Salim',
    'tagline': 'Knowledge • Faith • Technology',
    'greeting': 'Assalamu Alaikum wa Rahmatullah',
    'nav_home': 'Home',
    'nav_quran': 'Quran',
    'nav_prayer': 'Prayer',
    'nav_learn': 'Learn',
    'nav_profile': 'Profile',
  };
}
