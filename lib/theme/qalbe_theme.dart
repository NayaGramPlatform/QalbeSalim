import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';

class QalbePalette {
  // Brand Signature: Cyan, Blue, Green & Purple on Clean White / Midnight Sapphire
  static const deepSapphire = Color(0xFF0A2E4D);
  static const sapphire = Color(0xFF0B4F7C);
  static const royalBlue = Color(0xFF0284C7);
  static const skyBlue = Color(0xFF0EA5E9);
  static const cyan = Color(0xFF0891B2);
  static const brightCyan = Color(0xFF22D3EE);
  static const emerald = Color(0xFF059669);
  static const deepEmerald = Color(0xFF047857);
  static const violet = Color(0xFF7C3AED);
  static const brightViolet = Color(0xFFA78BFA);
  static const gold = Color(0xFFD97706);
  static const softGold = Color(0xFFF59E0B);

  static const lightBg = Color(0xFFF5F9FC);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE0ECF4);
  static const lightInk = Color(0xFF0D2136);
  static const lightMuted = Color(0xFF566E82);

  static const darkBg = Color(0xFF06111B);
  static const darkCard = Color(0xFF0D1E2E);
  static const darkBorder = Color(0xFF1B364E);
  static const darkInk = Color(0xFFF1F7FC);
  static const darkMuted = Color(0xFF94B2C9);

  // Signature vibrant Royal Blue -> Ocean Blue -> Sky-Cyan gradient (matching reference card)
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
  );

  // Crisp luminous Sapphire -> Sky-Cyan gradient
  static const sapphireGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B57D0), Color(0xFF0099DB)],
  );

  // Primary Button: Royal Blue -> Bright Sky-Cyan gradient
  static const primaryBtnGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B5ED7), Color(0xFF00A3E0)],
  );

  // Royal Violet -> Sky Blue accent gradient
  static const violetBtnGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6D28D9), Color(0xFF0284C7)],
  );

  // Ocean Blue -> Emerald tranquil accent gradient
  static const emeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0284C7), Color(0xFF059669)],
  );

  static const shieldBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A2A66), Color(0xFF0D47A1), Color(0xFF0284C7)],
  );
}

BoxDecoration qalbeCardDecoration(bool isDark, {Color? accentBorder}) {
  return BoxDecoration(
    color: isDark ? QalbePalette.darkCard : QalbePalette.lightCard,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: accentBorder ?? (isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
      width: 1.0,
    ),
    boxShadow: isDark
        ? const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ]
        : const [
            BoxShadow(
              color: Color(0x0E0A2E4D),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x080A2E4D),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
  );
}

String toBnDigits(Object value) {
  return QalbeLocaleService.formatDigits(value);
}

/// Exact 24-hour chronological serial (00:00 AM -> 23:59 PM):
/// 00:00-01:29 মধ্যরাত -> 01:30-03:59 শেষ রাত (তাহাজ্জুদ) -> 04:00-05:59 ভোর
/// -> 06:00-09:59 সকাল -> 10:00-11:59 বেলা -> 12:00-15:29 দুপুর
/// -> 15:30-17:09 বিকাল -> 17:10-18:29 সন্ধ্যা -> 18:30-22:29 রাত -> 22:30-23:59 গভীর রাত
String qalbeTimePeriodBn(int hour, [int minute = 0]) {
  final total = ((hour * 60 + minute) % 1440 + 1440) % 1440;
  if (total < 90) return 'মধ্যরাত';                   // 12:00 AM - 01:29 AM
  if (total < 240) return 'শেষ রাত';                  // 01:30 AM - 03:59 AM
  if (total < 360) return 'ভোর';                      // 04:00 AM - 05:59 AM
  if (total < 600) return 'সকাল';                     // 06:00 AM - 09:59 AM
  if (total < 720) return 'বেলা';                     // 10:00 AM - 11:59 AM
  if (total < 930) return 'দুপুর';                    // 12:00 PM - 03:29 PM
  if (total < 1030) return 'বিকাল';                   // 03:30 PM - 05:09 PM
  if (total < 1110) return 'সন্ধ্যা';                 // 05:10 PM - 06:29 PM
  if (total < 1350) return 'রাত';                     // 06:30 PM - 10:29 PM
  return 'গভীর রাত';                                  // 10:30 PM - 11:59 PM
}

String qalbeTimePeriodDetailBn(int hour, [int minute = 0]) {
  final total = ((hour * 60 + minute) % 1440 + 1440) % 1440;
  if (total >= 90 && total < 240) return 'শেষ রাত · তাহাজ্জুদ';
  return qalbeTimePeriodBn(hour, minute);
}

String qalbeTimePeriodLocalized(int hour, [int minute = 0]) {
  if (QalbeLocaleService.isBengali) return qalbeTimePeriodDetailBn(hour, minute);
  final total = ((hour * 60 + minute) % 1440 + 1440) % 1440;
  if (total < 90) return 'Midnight';
  if (total < 240) return 'Last Third · Tahajjud';
  if (total < 360) return 'Dawn';
  if (total < 600) return 'Morning';
  if (total < 720) return 'Forenoon';
  if (total < 930) return 'Midday';
  if (total < 1030) return 'Afternoon';
  if (total < 1110) return 'Evening';
  if (total < 1350) return 'Night';
  return 'Late Night';
}

class PrayerWaqt {
  final String key;
  final String nameBn;
  final int hour;
  final int minute;

  const PrayerWaqt({
    required this.key,
    required this.nameBn,
    required this.hour,
    required this.minute,
  });

  String get localizedName => QalbeLocaleService.prayerName(key);

  String get amPm => hour >= 12 ? 'PM' : 'AM';

  String get periodBn => qalbeTimePeriodBn(hour, minute);

  String get formatted12hBn {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '${toBnDigits(h12)}:${toBnDigits(mm)}';
  }

  String get formatted12hAmPm {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return QalbeLocaleService.isBengali
        ? '${toBnDigits(h12)}:${toBnDigits(mm)} $amPm'
        : '$h12:$mm $amPm';
  }

  String get formatted12hPeriodBn {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return QalbeLocaleService.isBengali
        ? '$periodBn ${toBnDigits(h12)}:${toBnDigits(mm)} $amPm'
        : '$h12:$mm $amPm';
  }

  String get formatted12hEn {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $amPm';
  }

  String get formatted24h {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}

class SunDaySchedule {
  final PrayerWaqt sehriEnd;
  final PrayerWaqt fajr;
  final PrayerWaqt sunrise;
  final PrayerWaqt ishraqStart;
  final PrayerWaqt dhuhr;
  final PrayerWaqt asr;
  final PrayerWaqt maghrib; // Iftar time
  final PrayerWaqt isha;
  final PrayerWaqt islamicMidnight;
  final PrayerWaqt tahajjudStart;

  const SunDaySchedule({
    required this.sehriEnd,
    required this.fajr,
    required this.sunrise,
    required this.ishraqStart,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.islamicMidnight,
    required this.tahajjudStart,
  });

  List<PrayerWaqt> get fiveWaqts => [fajr, dhuhr, asr, maghrib, isha];
}

/// 100% Offline Global Astronomical Prayer & Ramadan Schedule
/// Dynamically respects selected world city, IANA UTC timezone, Calculation Method & Hanafi/Shafi Asr Madhhab.
SunDaySchedule computeFullDaySchedule(
  DateTime date, {
  double? lat,
  double? lon,
  double? tz,
  PrayerCalcMethod? method,
  bool? hanafiAsr,
}) {
  final double useLat = lat ?? GlobalPrayerService.currentCity.lat;
  final double useLon = lon ?? GlobalPrayerService.currentCity.lon;
  final double useTz = tz ?? GlobalPrayerService.effectiveTzHours;
  final PrayerMethodSpec spec = kPrayerMethodSpecs[method ?? GlobalPrayerService.method]!;
  final bool useHanafi = hanafiAsr ?? GlobalPrayerService.hanafiAsr;

  double d2r(double d) => d * math.pi / 180.0;
  double r2d(double r) => r * 180.0 / math.pi;

  final int dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
  final double gamma = 2.0 * math.pi / 365.0 * (dayOfYear - 1);
  final double eqTime = 229.18 *
      (0.000075 +
          0.001868 * math.cos(gamma) -
          0.032077 * math.sin(gamma) -
          0.014615 * math.cos(2 * gamma) -
          0.040849 * math.sin(2 * gamma));
  final double decl = 0.006918 -
      0.399912 * math.cos(gamma) +
      0.070257 * math.sin(gamma) -
      0.006758 * math.cos(2 * gamma) +
      0.000907 * math.sin(2 * gamma) -
      0.002697 * math.cos(3 * gamma) +
      0.00148 * math.sin(3 * gamma);

  final double solarNoon = 12.0 + useTz - (useLon / 15.0) - (eqTime / 60.0);

  double hourAngleForAlt(double altDeg) {
    final double latR = d2r(useLat);
    final double num = math.sin(d2r(altDeg)) - math.sin(latR) * math.sin(decl);
    final double den = math.cos(latR) * math.cos(decl);
    final double cosH = (num / den).clamp(-1.0, 1.0);
    return r2d(math.acos(cosH)) / 15.0;
  }

  final double shadowFactor = useHanafi ? 2.0 : 1.0;
  final double asrAlt = r2d(math.atan(1.0 / (shadowFactor + math.tan((d2r(useLat) - decl).abs()))));
  final double fajrH = solarNoon - hourAngleForAlt(-spec.fajrAngle);
  final double sehriH = fajrH - (6.0 / 60.0); // Standard 6-min precautionary margin before Fajr
  final double sunriseH = solarNoon - hourAngleForAlt(-0.833);
  final double dhuhrH = solarNoon + (2.0 / 60.0);
  final double asrH = solarNoon + hourAngleForAlt(asrAlt);
  final double maghribH = solarNoon + hourAngleForAlt(-0.833) + (2.0 / 60.0);
  final double ishaH = spec.ishaMinutesAfterMaghrib > 0
      ? maghribH + (spec.ishaMinutesAfterMaghrib / 60.0)
      : solarNoon + hourAngleForAlt(-spec.ishaAngle);

  PrayerWaqt toWaqt(String key, String nameBn, double hFloat) {
    final normalized = (hFloat + 24.0) % 24.0;
    final baseMin = (normalized * 60.0).round();
    final adj = GlobalPrayerService.offsetMinutesFor(key);
    final totalMin = ((baseMin + adj) % 1440 + 1440) % 1440;
    return PrayerWaqt(
      key: key,
      nameBn: nameBn,
      hour: totalMin ~/ 60,
      minute: totalMin % 60,
    );
  }

  final double rawNightH = (fajrH + 24.0) - maghribH;
  final double nightHours = (rawNightH > 2.0 && rawNightH < 20.0) ? rawNightH : 9.5;
  final double midnightH = maghribH + (nightHours * 0.5);
  final double tahajjudH = maghribH + (nightHours * (2.0 / 3.0));
  final double ishraqH = sunriseH + (15.0 / 60.0);

  return SunDaySchedule(
    sehriEnd: toWaqt('sehri', 'সাহরি শেষ', sehriH),
    fajr: toWaqt('fajr', 'ফজর', fajrH),
    sunrise: toWaqt('sunrise', 'সূর্যোদয়', sunriseH),
    ishraqStart: toWaqt('ishraq', 'ইশরাক / চাশত', ishraqH),
    dhuhr: toWaqt('dhuhr', 'যোহর', dhuhrH),
    asr: toWaqt('asr', 'আসর', asrH),
    maghrib: toWaqt('maghrib', 'মাগরিব', maghribH),
    isha: toWaqt('isha', 'এশা', ishaH),
    islamicMidnight: toWaqt('midnight', 'শরয়ী মধ্যরাত', midnightH),
    tahajjudStart: toWaqt('tahajjud', 'তাহাজ্জুদ শুরু', tahajjudH),
  );
}

List<PrayerWaqt> computeDailyPrayers(
  DateTime date, {
  double? lat,
  double? lon,
  double? tz,
}) {
  return computeFullDaySchedule(date, lat: lat, lon: lon, tz: tz).fiveWaqts;
}

class NextPrayerInfo {
  final String key;
  final String nameBn;
  final String timeStr;
  final Duration remaining;

  const NextPrayerInfo({
    this.key = '',
    required this.nameBn,
    required this.timeStr,
    required this.remaining,
  });

  String get localizedName => key.isNotEmpty ? QalbeLocaleService.prayerName(key) : nameBn;
}

NextPrayerInfo computeNextPrayer(DateTime now) {
  final localNow = GlobalPrayerService.cityNow(now);
  final schedule = computeDailyPrayers(localNow);
  for (final item in schedule) {
    final target = DateTime(localNow.year, localNow.month, localNow.day, item.hour, item.minute);
    if (target.isAfter(localNow)) {
      return NextPrayerInfo(
        key: item.key,
        nameBn: item.localizedName,
        timeStr: item.formatted12hPeriodBn,
        remaining: target.difference(localNow),
      );
    }
  }
  final tomorrow = localNow.add(const Duration(days: 1));
  final tomorrowFajrWaqt = computeDailyPrayers(tomorrow).first;
  final tomorrowFajr = DateTime(
    tomorrow.year,
    tomorrow.month,
    tomorrow.day,
    tomorrowFajrWaqt.hour,
    tomorrowFajrWaqt.minute,
  );
  return NextPrayerInfo(
    key: tomorrowFajrWaqt.key,
    nameBn: tomorrowFajrWaqt.localizedName,
    timeStr: tomorrowFajrWaqt.formatted12hPeriodBn,
    remaining: tomorrowFajr.difference(localNow),
  );
}


/// Platform-wide Appearance, Accessibility & Reading Sync Preferences
class QalbePlatformPrefs {
  static final ValueNotifier<int> notifier = ValueNotifier<int>(0);
  static String accentKey = 'blue'; // 'blue' | 'emerald' | 'violet'
  static bool highContrast = false;
  static bool reduceMotion = false;
  static bool autoScrollAyah = true;

  static Future<void> init() async {
    try {
      final p = await QalbeNativeBridge.getPrefs();
      accentKey = p.getString('qalbe_accent_theme') ?? 'blue';
      highContrast = p.getBool('qalbe_a11y_high_contrast') ?? false;
      reduceMotion = p.getBool('qalbe_a11y_reduce_motion') ?? false;
      autoScrollAyah = p.getBool('qalbe_audio_auto_scroll') ?? true;
      notifier.value++;
    } catch (_) {}
  }

  static Color get primaryAccent {
    switch (accentKey) {
      case 'emerald':
        return QalbePalette.emerald;
      case 'violet':
        return QalbePalette.violet;
      default:
        return QalbePalette.royalBlue;
    }
  }

  static LinearGradient get activeHeroGradient {
    switch (accentKey) {
      case 'emerald':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF059669), Color(0xFF10B981), Color(0xFF06B6D4)],
        );
      case 'violet':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF0EA5E9), Color(0xFF7C3AED)],
        );
      default:
        return QalbePalette.heroGradient;
    }
  }

  static Future<void> setAccent(String key) async {
    accentKey = key;
    notifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString('qalbe_accent_theme', key);
    } catch (_) {}
  }

  static Future<void> setHighContrast(bool v) async {
    highContrast = v;
    notifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_a11y_high_contrast', v);
    } catch (_) {}
  }

  static Future<void> setReduceMotion(bool v) async {
    reduceMotion = v;
    notifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_a11y_reduce_motion', v);
    } catch (_) {}
  }

  static Future<void> setAutoScrollAyah(bool v) async {
    autoScrollAyah = v;
    notifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_audio_auto_scroll', v);
    } catch (_) {}
  }
}

ThemeData buildQalbeLightTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: QalbePalette.lightBg,
    canvasColor: QalbePalette.lightBg,
    cardColor: QalbePalette.lightCard,
    colorScheme: ColorScheme.fromSeed(
      seedColor: QalbePlatformPrefs.primaryAccent,
      primary: QalbePlatformPrefs.primaryAccent,
      secondary: QalbePalette.emerald,
      tertiary: QalbePalette.violet,
      surface: QalbePalette.lightCard,
      brightness: Brightness.light,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: QalbePalette.lightInk,
      displayColor: QalbePalette.lightInk,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: QalbePalette.lightCard,
      foregroundColor: Color(0xFF0D47A1),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFF0D47A1),
        fontSize: 17.5,
        fontWeight: FontWeight.w800,
      ),
      iconTheme: IconThemeData(color: Color(0xFF0D47A1)),
    ),
  );
}

ThemeData buildQalbeDarkTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: QalbePalette.darkBg,
    canvasColor: QalbePalette.darkBg,
    cardColor: QalbePalette.darkCard,
    colorScheme: ColorScheme.fromSeed(
      seedColor: QalbePalette.brightCyan,
      primary: QalbePalette.brightCyan,
      secondary: QalbePalette.emerald,
      tertiary: QalbePalette.brightViolet,
      surface: QalbePalette.darkCard,
      brightness: Brightness.dark,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: QalbePalette.darkInk,
      displayColor: QalbePalette.darkInk,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: QalbePalette.darkCard,
      foregroundColor: Color(0xFF7DD3FC),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFF7DD3FC),
        fontSize: 17.5,
        fontWeight: FontWeight.w800,
      ),
      iconTheme: IconThemeData(color: Color(0xFF7DD3FC)),
    ),
  );
}

/// 100% Offline Bengali / Display TextStyle (zero network font fetching)
TextStyle qalbeBnStyle({
  Color? color,
  double? fontSize,
  FontWeight? fontWeight,
  double? height,
  double? letterSpacing,
}) {
  final isBn = QalbeLocaleService.isBengali;
  final effectiveHeight = height ?? (isBn ? 1.38 : 1.28);
  final effectiveWeight = QalbePlatformPrefs.highContrast && fontWeight == null
      ? FontWeight.w600
      : fontWeight;
  return TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: effectiveWeight,
    height: effectiveHeight,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: isBn ? (letterSpacing ?? 0.0) : letterSpacing,
    fontFamilyFallback: const [
      'Noto Sans Bengali',
      'Hind Siliguri',
      'Kohinoor Bangla',
      'Inter',
      'Roboto',
      'sans-serif',
    ],
  );
}

/// 100% Offline Quranic Arabic TextStyle (zero network font fetching)
TextStyle qalbeArabicStyle({
  Color? color,
  double? fontSize,
  FontWeight? fontWeight,
  double? height,
}) {
  return TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w500,
    height: height ?? 2.0,
    fontFamily: 'serif',
    fontFamilyFallback: const ['Amiri', 'Noto Naskh Arabic', 'Droid Arabic Naskh', 'serif'],
  );
}

/// 100% Offline Tabular Islamic (Hijri) Calendar Date in Bengali
class HijriParts {
  final int day;
  final int month;
  final int year;
  final String monthBn;
  final String monthEn;
  const HijriParts({
    required this.day,
    required this.month,
    required this.year,
    required this.monthBn,
    required this.monthEn,
  });
}

HijriParts computeHijriParts(DateTime date, {int? dayOffset}) {
  final adjustedDate = date.add(Duration(days: dayOffset ?? GlobalPrayerService.hijriDayOffset));
  const monthsBn = [
    'মুহাররম', 'সফর', 'রবিউল আউয়াল', 'রবিউস সানি',
    'জুমাদাল উলা', 'জুমাদাস সানি', 'রজব', 'শাবান',
    'রমজান', 'শাওয়াল', 'জিলকদ', 'জিলহজ',
  ];
  const monthsEn = [
    'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
    'Jumada al-Ula', 'Jumada al-Thani', 'Rajab', 'Shaban',
    'Ramadan', 'Shawwal', 'Dhul Qadah', 'Dhul Hijjah',
  ];
  int day = adjustedDate.day;
  int month = adjustedDate.month;
  int year = adjustedDate.year;
  if (month < 3) {
    year -= 1;
    month += 12;
  }
  final int a = year ~/ 100;
  final int b = 2 - a + (a ~/ 4);
  final int jd = (365.25 * (year + 4716)).floor() +
      (30.6001 * (month + 1)).floor() +
      day +
      b -
      1524;
  int l = jd - 1948440 + 10632;
  final int n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final int j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final int hMonth = ((24 * l) ~/ 709).clamp(1, 12);
  final int hDay = l - (709 * hMonth) ~/ 24;
  final int hYear = 30 * n + j - 30;
  final idx = (hMonth - 1).clamp(0, 11);
  return HijriParts(
    day: hDay,
    month: hMonth,
    year: hYear,
    monthBn: monthsBn[idx],
    monthEn: monthsEn[idx],
  );
}

/// Revised Bangladesh Bangla Calendar (Boishakh-Bhadra = 31 days, Ashwin-Chaitra = 30 days, Falgun = 31 in leap years)
class BanglaDateParts {
  final int day;
  final int monthIndex;
  final int year;
  final String monthBn;
  final String seasonBn;
  const BanglaDateParts({
    required this.day,
    required this.monthIndex,
    required this.year,
    required this.monthBn,
    required this.seasonBn,
  });
  String get formattedBn => '${toBnDigits(day)} $monthBn ${toBnDigits(year)}';
}

BanglaDateParts computeBanglaDate(DateTime date) {
  const monthsBn = [
    'বৈশাখ', 'জ্যৈষ্ঠ', 'আষাঢ়', 'শ্রাবণ', 'ভাদ্র', 'আশ্বিন',
    'কার্তিক', 'অগ্রহায়ণ', 'পৌষ', 'মাঘ', 'ফাল্গুন', 'চৈত্র',
  ];
  const seasonsBn = [
    'গ্রীষ্মকাল', 'গ্রীষ্মকাল', 'বর্ষাকাল', 'বর্ষাকাল', 'শরৎকাল', 'শরৎকাল',
    'হেমন্তকাল', 'হেমন্তকাল', 'শীতকাল', 'শীতকাল', 'বসন্তকাল', 'বসন্তকাল',
  ];
  final d = DateTime(date.year, date.month, date.day);
  final startsBeforePohela = d.isBefore(DateTime(d.year, 4, 14));
  final bYear = startsBeforePohela ? d.year - 594 : d.year - 593;
  final pohela = DateTime(startsBeforePohela ? d.year - 1 : d.year, 4, 14);
  int diff = d.difference(pohela).inDays;
  final int nextGregYear = (startsBeforePohela ? d.year : d.year + 1);
  final bool isLeap = (nextGregYear % 4 == 0 && nextGregYear % 100 != 0) || (nextGregYear % 400 == 0);
  final lengths = [31, 31, 31, 31, 31, 30, 30, 30, 30, 30, isLeap ? 31 : 30, 30];
  int mIdx = 0;
  for (int i = 0; i < 12; i++) {
    if (diff < lengths[i]) {
      mIdx = i;
      break;
    }
    diff -= lengths[i];
  }
  return BanglaDateParts(
    day: diff + 1,
    monthIndex: mIdx,
    year: bYear,
    monthBn: monthsBn[mIdx],
    seasonBn: seasonsBn[mIdx],
  );
}

String computeHijriDateBn(DateTime date, {int? dayOffset}) {
  final adjustedDate = date.add(Duration(days: dayOffset ?? GlobalPrayerService.hijriDayOffset));
  const monthsBn = [
    'মুহাররম',
    'সফর',
    'রবিউল আউয়াল',
    'রবিউস সানি',
    'জুমাদাল উলা',
    'জুমাদাস সানি',
    'রজব',
    'শাবান',
    'রমজান',
    'শাওয়াল',
    'জিলকদ',
    'জিলহজ',
  ];
  int day = adjustedDate.day;
  int month = adjustedDate.month;
  int year = adjustedDate.year;
  if (month < 3) {
    year -= 1;
    month += 12;
  }
  final int a = year ~/ 100;
  final int b = 2 - a + (a ~/ 4);
  final int jd = (365.25 * (year + 4716)).floor() +
      (30.6001 * (month + 1)).floor() +
      day +
      b -
      1524;
  int l = jd - 1948440 + 10632;
  final int n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final int j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final int hMonth = (24 * l) ~/ 709;
  final int hDay = l - (709 * hMonth) ~/ 24;
  final int hYear = 30 * n + j - 30;
  const monthsEn = [
    'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
    'Jumada al-Ula', 'Jumada al-Thani', 'Rajab', 'Shaban',
    'Ramadan', 'Shawwal', 'Dhul Qadah', 'Dhul Hijjah',
  ];
  const monthsAr = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الثاني',
    'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان',
    'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
  ];
  final idx = (hMonth - 1).clamp(0, 11);
  if (QalbeLocaleService.isBengali) {
    return '${toBnDigits(hDay)} ${monthsBn[idx]} ${toBnDigits(hYear)} হিজরি';
  }
  if (QalbeLocaleService.current == 'ar') {
    return '${toBnDigits(hDay)} ${monthsAr[idx]} ${toBnDigits(hYear)} هـ';
  }
  return '${toBnDigits(hDay)} ${monthsEn[idx]} ${toBnDigits(hYear)} AH';
}
