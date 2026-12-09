import 'package:flutter/material.dart';

class QalbePalette {
  static const deepSapphire = Color(0xFF06204A);
  static const sapphire = Color(0xFF0B3A75);
  static const royalBlue = Color(0xFF1D4ED8);
  static const skyBlue = Color(0xFF0284C7);
  static const cyan = Color(0xFF0891B2);
  static const brightCyan = Color(0xFF22D3EE);
  static const emerald = Color(0xFF059669);
  static const deepEmerald = Color(0xFF047857);
  static const violet = Color(0xFF6D28D9);
  static const brightViolet = Color(0xFF8B5CF6);

  static const lightBg = Color(0xFFEEF5FD);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFD0E3F7);
  static const lightInk = Color(0xFF081D38);
  static const lightMuted = Color(0xFF476586);

  static const darkBg = Color(0xFF040D1E);
  static const darkCard = Color(0xFF0A1A34);
  static const darkBorder = Color(0xFF1C3A66);
  static const darkInk = Color(0xFFF5F9FF);
  static const darkMuted = Color(0xFF9AB7D8);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF072352), Color(0xFF0B5182), Color(0xFF067E66)],
  );

  static const sapphireGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D4ED8), Color(0xFF0284C7)],
  );

  static const primaryBtnGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF059669), Color(0xFF0891B2)],
  );

  static const violetBtnGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6D28D9), Color(0xFF2563EB)],
  );

  static const shieldBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF05132B), Color(0xFF09234A), Color(0xFF063D49)],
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
  const schedule = [
    ('ফজর', 4, 45),
    ('যোহর', 13, 0),
    ('আসর', 16, 30),
    ('মাগরিব', 18, 15),
    ('এশা', 19, 45),
  ];
  for (final item in schedule) {
    final target = DateTime(now.year, now.month, now.day, item.$2, item.$3);
    if (target.isAfter(now)) {
      final hh = item.$2.toString().padLeft(2, '0');
      final mm = item.$3.toString().padLeft(2, '0');
      return NextPrayerInfo(
        nameBn: item.$1,
        timeStr: '$hh:$mm',
        remaining: target.difference(now),
      );
    }
  }
  final tomorrowFajr = DateTime(now.year, now.month, now.day + 1, 4, 45);
  return NextPrayerInfo(
    nameBn: 'ফজর',
    timeStr: '04:45',
    remaining: tomorrowFajr.difference(now),
  );
}

BoxDecoration qalbeCardDecoration(bool isDark, {Color? accentBorder}) {
  return BoxDecoration(
    color: isDark ? QalbePalette.darkCard : QalbePalette.lightCard,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(
      color: accentBorder ?? (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
      width: 1.2,
    ),
    boxShadow: [
      BoxShadow(
        color: isDark
            ? Colors.black.withValues(alpha: 0.42)
            : const Color(0xFF0B3A75).withValues(alpha: 0.08),
        blurRadius: 22,
        offset: const Offset(0, 10),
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
      seedColor: QalbePalette.royalBlue,
      primary: QalbePalette.royalBlue,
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
  );
}

ThemeData buildQalbeDarkTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: QalbePalette.darkBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: QalbePalette.cyan,
      primary: QalbePalette.cyan,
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
