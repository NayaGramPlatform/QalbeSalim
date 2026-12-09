import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QalbePalette {
  static const sapphire = Color(0xFF0B3A75);
  static const royalBlue = Color(0xFF0B5ED7);
  static const cyan = Color(0xFF0891B2);
  static const emerald = Color(0xFF059669);
  static const violet = Color(0xFF6D28D9);

  static const lightBg = Color(0xFFF2F7FC);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFDCE8F5);
  static const lightInk = Color(0xFF0C213A);
  static const lightMuted = Color(0xFF526D89);

  static const darkBg = Color(0xFF071326);
  static const darkCard = Color(0xFF0D1F38);
  static const darkBorder = Color(0xFF1B3559);
  static const darkInk = Color(0xFFF4F8FC);
  static const darkMuted = Color(0xFF9AB5D2);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B3A75), Color(0xFF09636E), Color(0xFF0A7B56)],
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
    textTheme: GoogleFonts.hindSiliguriTextTheme(base.textTheme).apply(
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
      tertiary: QalbePalette.violet,
      surface: QalbePalette.darkCard,
      brightness: Brightness.dark,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.hindSiliguriTextTheme(base.textTheme).apply(
      bodyColor: QalbePalette.darkInk,
      displayColor: QalbePalette.darkInk,
    ),
  );
}
