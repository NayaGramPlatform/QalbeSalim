import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:qalbe_salim/services/locale_service.dart';
import 'package:qalbe_salim/services/azan_manager_service.dart';
import 'package:qalbe_salim/services/global_prayer_service.dart';
import 'package:qalbe_salim/services/reminder_manager_service.dart';
import 'package:qalbe_salim/theme/qalbe_theme.dart';

import 'package:qalbe_salim/data/azan_library.dart';
import 'package:qalbe_salim/services/quran_audio_service.dart';
import 'package:qalbe_salim/services/tajweed_engine.dart';
import 'package:qalbe_salim/theme/qalbe_theme.dart';

void main() {
  final bengaliRegex = RegExp(r'[\u0980-\u09FF]');

  setUpAll(() {
    final jsonFile = File('assets/i18n/translations.json');
    expect(jsonFile.existsSync(), isTrue, reason: 'translations.json must exist');
    QalbeLocaleService.loadFromJsonString(jsonFile.readAsStringSync());
  });

  group('Global 28-Language Localization & Zero-Leftover QA', () {
    test('Supports at least 25 languages with 0 missing keys across all locales', () {
      expect(QalbeLocaleService.supportedLanguages.length, greaterThanOrEqualTo(25));
      expect(QalbeLocaleService.supportedLanguages.length, equals(28));
      expect(QalbeLocaleService.missingKeysReport(), isEmpty);
    });

    test('Switching to non-Bengali languages produces ZERO Bengali UI leftovers', () {
      const nonBengaliSamples = [
        'en', 'ar', 'ur', 'uz', 'hi', 'tr', 'id', 'ms', 'fa', 'fr', 'de', 'es', 'ru', 'zh', 'ja', 'ko',
      ];
      const criticalKeys = [
        'app_title', 'nav_home', 'nav_quran', 'nav_prayer', 'nav_learn', 'nav_profile',
        'quran_114_title', 'quran_audio_title', 'tasbih_title', 'language_title',
        'prayer_fajr', 'prayer_dhuhr', 'prayer_asr', 'prayer_maghrib', 'prayer_isha',
        'audio_err_no_internet', 'audio_err_playback', 'reminder_detail_title', 'back_exit_hint',
      ];

      for (final code in nonBengaliSamples) {
        QalbeLocaleService.langNotifier.value = code;
        expect(QalbeLocaleService.isBengali, isFalse);

        for (final key in criticalKeys) {
          final val = QalbeLocaleService.t(key);
          expect(val.trim().isNotEmpty, isTrue, reason: '$code:$key should not be empty');
          expect(
            bengaliRegex.hasMatch(val),
            isFalse,
            reason: 'Bengali leftover found in $code:$key -> $val',
          );
        }

        // Verify Hijri date & tr() helper have zero Bengali leaks
        final hijri = computeHijriDateBn(DateTime(2026, 12, 12));
        expect(bengaliRegex.hasMatch(hijri), isFalse, reason: 'Hijri leaked Bengali in $code: $hijri');
        expect(QalbeLocaleService.tr('বাংলা', 'English'), equals('English'));
      }
    });

    test('RTL layout flags and numeral scripts are accurate', () {
      QalbeLocaleService.langNotifier.value = 'ar';
      expect(QalbeLocaleService.isRtl, isTrue);
      expect(QalbeLocaleService.formatDigits('123'), equals('١٢٣'));

      QalbeLocaleService.langNotifier.value = 'ur';
      expect(QalbeLocaleService.isRtl, isTrue);

      QalbeLocaleService.langNotifier.value = 'fa';
      expect(QalbeLocaleService.isRtl, isTrue);
      expect(QalbeLocaleService.formatDigits('123'), equals('۱۲۳'));

      QalbeLocaleService.langNotifier.value = 'bn_BD';
      expect(QalbeLocaleService.isRtl, isFalse);
      expect(QalbeLocaleService.isBengali, isTrue);
      expect(QalbeLocaleService.formatDigits('123'), equals('১২৩'));

      QalbeLocaleService.langNotifier.value = 'uz';
      expect(QalbeLocaleService.isRtl, isFalse);
      expect(QalbeLocaleService.formatDigits('123'), equals('123'));
      expect(QalbeLocaleService.t('nav_home'), equals('Bosh sahifa'));
    });
  });

  group('Universal Quran Audio Service QA', () {
    test('Verified reciters catalog & relative +-10s seek clamping work accurately', () {
      expect(kVerifiedReciters.length, equals(6));
      expect(QuranAudioService.computeClampedSeekMs(5000, -10000, 60000), equals(0));
      expect(QuranAudioService.computeClampedSeekMs(15000, -10000, 60000), equals(5000));
      expect(QuranAudioService.computeClampedSeekMs(55000, 10000, 60000), equals(60000));
      expect(QuranAudioService.computeClampedSeekMs(20000, 10000, 60000), equals(30000));
    });

    test('Audio duration formatting and error messages respect active language', () {
      QalbeLocaleService.langNotifier.value = 'en';
      expect(QuranAudioService.formatDurationMs(65000), equals('01:05'));
      expect(bengaliRegex.hasMatch(QuranAudioService.errorMessageBn('NO_INTERNET')), isFalse);

      QalbeLocaleService.langNotifier.value = 'bn_BD';
      expect(QuranAudioService.formatDurationMs(65000), equals('০১:০৫'));
    });
  });

  group('Part 5 Platform Settings, Azan Library & Flags QA', () {
    test('All 28 languages have official flag emojis and zero Bengali leaks in Part 5 keys', () {
      for (final meta in QalbeLocaleService.supportedLanguages) {
        expect(meta.flag.trim().isNotEmpty, isTrue, reason: '${meta.code} missing flag');
      }
      const part5Keys = [
        'settings_center_title',
        'azan_library_title',
        'privacy_center_title',
        'widget_title',
        'lang_showing_six',
        'rem_center_title',
      ];
      for (final code in ['en', 'ar', 'ur', 'uz', 'hi', 'tr', 'id']) {
        QalbeLocaleService.langNotifier.value = code;
        for (final k in part5Keys) {
          final v = QalbeLocaleService.t(k);
          expect(v.trim().isNotEmpty, isTrue);
          expect(bengaliRegex.hasMatch(v), isFalse, reason: 'Bengali leak in $code:$k -> $v');
        }
      }
    });

    test('Authentic Muezzin Azan Library has 10 verified HTTPS recordings', () {
      expect(kAuthenticAzanLibrary.length, greaterThanOrEqualTo(10));
      final ids = <String>{};
      for (final a in kAuthenticAzanLibrary) {
        expect(ids.add(a.id), isTrue, reason: 'Duplicate azan id ${a.id}');
        expect(a.audioUrl.startsWith('https://'), isTrue);
        expect(a.audioUrl.endsWith('.mp3'), isTrue);
        expect(a.sourceCredit.isNotEmpty, isTrue);
      }
    });

    test('Tajweed rule legend adapts cleanly between Bengali and English', () {
      QalbeLocaleService.langNotifier.value = 'en';
      for (final r in kTajweedLegend) {
        expect(bengaliRegex.hasMatch(r.displayName), isFalse);
        expect(bengaliRegex.hasMatch(r.displayRule), isFalse);
      }
      QalbeLocaleService.langNotifier.value = 'bn_BD';
      for (final r in kTajweedLegend) {
        expect(bengaliRegex.hasMatch(r.displayName), isTrue);
      }
    });
  });

  group('Part 6 Dedicated Adhan Hub, Smart Prayer & Reminder QA', () {
    test('Hanafi Asr is strictly later than Shafi/Standard Asr for Dhaka', () {
      final date = DateTime(2026, 6, 15);
      final hanafi = computeFullDaySchedule(date, lat: 23.8103, lon: 90.4125, tz: 6.0, hanafiAsr: true);
      final shafii = computeFullDaySchedule(date, lat: 23.8103, lon: 90.4125, tz: 6.0, hanafiAsr: false);
      final hanafiMin = hanafi.asr.hour * 60 + hanafi.asr.minute;
      final shafiiMin = shafii.asr.hour * 60 + shafii.asr.minute;
      expect(hanafiMin, greaterThan(shafiiMin + 30));
    });

    test('Haversine nearest-city coordinate detection maps Makkah & Dhaka accurately', () {
      final dhaka = GlobalPrayerService.nearestCityForCoordinates(23.81, 90.41);
      final makkah = GlobalPrayerService.nearestCityForCoordinates(21.42, 39.82);
      expect(dhaka.id, equals('bd_dhaka'));
      expect(makkah.id, equals('sa_makkah'));
    });

    test('Adhan alert modes and audio duration formatting are valid', () {
      expect(AzanManagerService.alertModes, containsAll(['full_azan', 'short_azan', 'silent', 'vibration']));
      expect(AzanManagerService.formatDuration(125000), equals('02:05'));
      expect(AzanManagerService.formatDuration(0), equals('00:00'));
    });

    test('CustomReminder JSON round-trip & upcoming Islamic Days work offline', () {
      const orig = CustomReminder(
        id: 3005,
        title: 'Surah Al-Kahf',
        note: 'Friday morning',
        hour: 10,
        minute: 15,
        enabled: true,
        dayOfWeek: 6,
      );
      final parsed = CustomReminder.fromJson(orig.toJson());
      expect(parsed.id, equals(3005));
      expect(parsed.title, equals('Surah Al-Kahf'));
      expect(parsed.dayOfWeek, equals(6));

      final days = ReminderManagerService.upcomingIslamicDays(DateTime(2026, 12, 13));
      expect(days.length, equals(7));
      for (int i = 1; i < days.length; i++) {
        expect(days[i].daysRemaining, greaterThanOrEqualTo(days[i - 1].daysRemaining));
      }
    });

    test('Part 6 UI keys exist with zero Bengali leakage in non-Bengali locales', () {
      const keys = [
        'adhan_hub_title',
        'adhan_tab_voices',
        'adhan_tab_prayers',
        'adhan_tab_alerts',
        'adhan_mode_full',
        'adhan_mode_short',
        'adhan_mode_silent',
        'adhan_mode_vibrate',
        'adhan_reliability_title',
        'rem_cat_jumuah',
        'rem_cat_islamic_days',
        'rem_add_custom',
      ];
      for (final code in ['en', 'ar', 'ur', 'tr', 'id', 'hi', 'fr']) {
        QalbeLocaleService.langNotifier.value = code;
        for (final k in keys) {
          final v = QalbeLocaleService.t(k);
          expect(v.trim().isNotEmpty, isTrue);
          expect(bengaliRegex.hasMatch(v), isFalse, reason: 'Bengali leak in $code:$k -> $v');
        }
      }
    });
  });
}
