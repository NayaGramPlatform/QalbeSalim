import 'dart:math' as math;
import 'package:flutter/material.dart';

class QalbePalette {
  static const deepSapphire = Color(0xFF062C30);
  static const sapphire = Color(0xFF0A4D68);
  static const royalBlue = Color(0xFF0B6E75);
  static const skyBlue = Color(0xFF0284C7);
  static const cyan = Color(0xFF0891B2);
  static const brightCyan = Color(0xFF2DD4BF);
  static const emerald = Color(0xFF059669);
  static const deepEmerald = Color(0xFF047857);
  static const violet = Color(0xFF6D28D9);
  static const brightViolet = Color(0xFF8B5CF6);
  static const gold = Color(0xFFD97706);
  static const softGold = Color(0xFFF59E0B);

  static const lightBg = Color(0xFFF2F7F6);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFDCE8E6);
  static const lightInk = Color(0xFF0D2129);
  static const lightMuted = Color(0xFF56707A);

  static const darkBg = Color(0xFF061117);
  static const darkCard = Color(0xFF0E1E28);
  static const darkBorder = Color(0xFF1B3646);
  static const darkInk = Color(0xFFF3FAF9);
  static const darkMuted = Color(0xFF93B3BF);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF053B3F), Color(0xFF0A5C6B), Color(0xFF094067)],
  );

  static const sapphireGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A4D68), Color(0xFF088395)],
  );

  static const primaryBtnGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF059669), Color(0xFF0891B2)],
  );

  static const violetBtnGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5B21B6), Color(0xFF0B6E75)],
  );

  static const shieldBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF04141C), Color(0xFF072B36), Color(0xFF064446)],
  );
}

String toBnDigits(Object value) {
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  final s = value.toString();
  final buf = StringBuffer();
  for (final ch in s.split('')) {
    final code = ch.codeUnitAt(0);
    if (code >= 48 && code <= 57) {
      buf.write(bn[code - 48]);
    } else {
      buf.write(ch);
    }
  }
  return buf.toString();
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

  String get formatted12hBn {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '${toBnDigits(h12)}:${toBnDigits(mm)}';
  }

  String get formatted24h {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}

/// 100% Offline Astronomical Prayer Time Engine (Karachi / Hanafi standard for Bangladesh)
List<PrayerWaqt> computeDailyPrayers(
  DateTime date, {
  double lat = 23.8103,
  double lon = 90.4125,
  double tz = 6.0,
}) {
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

  final double solarNoon = 12.0 + tz - (lon / 15.0) - (eqTime / 60.0);

  double hourAngleForAlt(double altDeg) {
    final double latR = d2r(lat);
    final double num = math.sin(d2r(altDeg)) - math.sin(latR) * math.sin(decl);
    final double den = math.cos(latR) * math.cos(decl);
    final double cosH = (num / den).clamp(-1.0, 1.0);
    return r2d(math.acos(cosH)) / 15.0;
  }

  // Hanafi Asr shadow factor = 2
  final double asrAlt = r2d(math.atan(1.0 / (2.0 + math.tan((d2r(lat) - decl).abs()))));

  final double fajrH = solarNoon - hourAngleForAlt(-18.0);
  final double dhuhrH = solarNoon + (2.0 / 60.0);
  final double asrH = solarNoon + hourAngleForAlt(asrAlt);
  final double maghribH = solarNoon + hourAngleForAlt(-0.833) + (2.0 / 60.0);
  final double ishaH = solarNoon + hourAngleForAlt(-18.0);

  PrayerWaqt toWaqt(String key, String nameBn, double hFloat) {
    final normalized = (hFloat + 24.0) % 24.0;
    final totalMin = (normalized * 60.0).round() % 1440;
    return PrayerWaqt(
      key: key,
      nameBn: nameBn,
      hour: totalMin ~/ 60,
      minute: totalMin % 60,
    );
  }

  return [
    toWaqt('fajr', 'ফজর', fajrH),
    toWaqt('dhuhr', 'যোহর', dhuhrH),
    toWaqt('asr', 'আসর', asrH),
    toWaqt('maghrib', 'মাগরিব', maghribH),
    toWaqt('isha', 'এশা', ishaH),
  ];
}

class NextPrayerInfo {
  final String nameBn;
  final String timeStr;
  final Duration remaining;
  const NextPrayerInfo({
    required this.nameBn,
    required this.timeStr,
    required this.remaining,
  });
}

NextPrayerInfo computeNextPrayer(DateTime now) {
  final schedule = computeDailyPrayers(now);
  for (final item in schedule) {
    final target = DateTime(now.year, now.month, now.day, item.hour, item.minute);
    if (target.isAfter(now)) {
      return NextPrayerInfo(
        nameBn: item.nameBn,
        timeStr: item.formatted12hBn,
        remaining: target.difference(now),
      );
    }
  }
  final tomorrow = now.add(const Duration(days: 1));
  final tomorrowFajrWaqt = computeDailyPrayers(tomorrow).first;
  final tomorrowFajr = DateTime(
    tomorrow.year,
    tomorrow.month,
    tomorrow.day,
    tomorrowFajrWaqt.hour,
    tomorrowFajrWaqt.minute,
  );
  return NextPrayerInfo(
    nameBn: tomorrowFajrWaqt.nameBn,
    timeStr: tomorrowFajrWaqt.formatted12hBn,
    remaining: tomorrowFajr.difference(now),
  );
}

BoxDecoration qalbeCardDecoration(bool isDark, {Color? accentBorder}) {
  return BoxDecoration(
    color: isDark ? QalbePalette.darkCard : QalbePalette.lightCard,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: accentBorder ?? (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
      width: 1.0,
    ),
    boxShadow: [
      BoxShadow(
        color: isDark
            ? Colors.black.withValues(alpha: 0.30)
            : const Color(0xFF0A4D68).withValues(alpha: 0.055),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  );
}

ThemeData buildQalbeLightTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: QalbePalette.lightBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: QalbePalette.emerald,
      primary: QalbePalette.royalBlue,
      secondary: QalbePalette.emerald,
      tertiary: QalbePalette.gold,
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
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
  );
}

ThemeData buildQalbeDarkTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: QalbePalette.darkBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: QalbePalette.brightCyan,
      primary: QalbePalette.brightCyan,
      secondary: QalbePalette.emerald,
      tertiary: QalbePalette.softGold,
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
      surfaceTintColor: Colors.transparent,
      elevation: 0,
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
  return TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    letterSpacing: letterSpacing,
    fontFamilyFallback: const ['Noto Sans Bengali', 'Roboto', 'sans-serif'],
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
    fontFamilyFallback: const ['Noto Naskh Arabic', 'Droid Arabic Naskh', 'serif'],
  );
}

/// 100% Offline Tabular Islamic (Hijri) Calendar Date in Bengali
String computeHijriDateBn(DateTime date) {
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
  int day = date.day;
  int month = date.month;
  int year = date.year;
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
  final String mName = monthsBn[(hMonth - 1).clamp(0, 11)];
  return '${toBnDigits(hDay)} $mName ${toBnDigits(hYear)} হিজরি';
}
