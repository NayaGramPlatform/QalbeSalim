import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'dart:convert';
import 'package:qalbe_salim/data/ramadan_2027_data.dart';
import 'package:qalbe_salim/data/ramadan_science_data.dart';
import 'package:qalbe_salim/data/salah_knowledge_data.dart';
import 'package:qalbe_salim/data/source_registry.dart';

void main() {
  group('Ramadan 2027 Special Experience', () {
    test('contains 3 educational stages covering days 1-30 with disclaimer', () {
      expect(kRamadan2027Stages.length, 3);
      expect(kRamadan2027Stages[0].startDay, 1);
      expect(kRamadan2027Stages[0].endDay, 10);
      expect(kRamadan2027Stages[1].startDay, 11);
      expect(kRamadan2027Stages[1].endDay, 20);
      expect(kRamadan2027Stages[2].startDay, 21);
      expect(kRamadan2027Stages[2].endDay, 30);

      expect(kRamadanThreeStagesDisclaimerBn, contains('শিক্ষামূলক'));
      expect(kRamadanThreeStagesDisclaimerEn.toLowerCase(), contains('educational'));
      expect(kRamadanThreeStagesDisclaimerEn.toLowerCase(), contains('not'));

      final amalIds = <String>{};
      for (final stage in kRamadan2027Stages) {
        expect(stage.verse.reference.isNotEmpty, isTrue);
        expect(stage.hadiths.isNotEmpty, isTrue);
        expect(stage.duas.isNotEmpty, isTrue);
        expect(stage.dailyAmals.length, greaterThanOrEqualTo(3));
        for (final a in stage.dailyAmals) {
          expect(amalIds.add(a.id), isTrue, reason: 'Duplicate amal id: ${a.id}');
        }
      }
      expect(totalRamadan2027AmalCount, amalIds.length);
      expect(kLaylatulQadrGuide.length, greaterThanOrEqualTo(4));
    });

    test('moon-sighting offset dynamically shifts estimated Ramadan 2027 start', () {
      final base = estimateRamadan2027Start(moonOffsetDays: 0);
      final plus1 = estimateRamadan2027Start(moonOffsetDays: 1);
      final minus1 = estimateRamadan2027Start(moonOffsetDays: -1);
      expect(base.year, 2027);
      expect(base.month, 2);
      expect(plus1, isNot(equals(base)));
      expect(minus1, isNot(equals(base)));
    });
  });

  group('Complete Salah Knowledge Center', () {
    test('has 16 sequentially numbered unique lessons', () {
      expect(kSalahCourseLessons.length, 16);
      final ids = <String>{};
      for (int i = 0; i < kSalahCourseLessons.length; i++) {
        final lesson = kSalahCourseLessons[i];
        expect(lesson.number, i + 1);
        expect(ids.add(lesson.id), isTrue);
        expect(lesson.keyPointsBn.isNotEmpty, isTrue);
        expect(lesson.evidenceRef.isNotEmpty, isTrue);
      }
    });

    test('Masala library supports live search and balanced madhhab notes', () {
      expect(kSalahMasalaLibrary.length, greaterThanOrEqualTo(10));
      for (final m in kSalahMasalaLibrary) {
        expect(m.shortAnswerBn.isNotEmpty, isTrue);
        expect(m.madhhabBalanceBn.isNotEmpty, isTrue);
        expect(m.evidenceRef.isNotEmpty, isTrue);
      }
      final witrResults = searchSalahMasala('বিতর');
      expect(witrResults.isNotEmpty, isTrue);
      final chairResults = searchSalahMasala('chair');
      expect(chairResults.isNotEmpty, isTrue);
      expect(salahMasalaCategories.length, greaterThanOrEqualTo(4));
    });

    test('Salah Science explicitly distinguishes research from Tafsir', () {
      expect(kSalahScienceItems.length, greaterThanOrEqualTo(5));
      expect(kSalahScienceDisclaimerBn, contains('তাফসীর'));
      expect(kSalahScienceDisclaimerEn.toLowerCase(), contains('not quranic tafsir'));
    });
  });

  group('Open Source Attribution & Audio Focus Fix', () {
    test('Source registry includes QuranEnc, HadeethEnc, and IslamHouse', () {
      expect(getSourceById('src_quranenc'), isNotNull);
      expect(getSourceById('src_hadeethenc'), isNotNull);
      expect(getSourceById('src_islamhouse'), isNotNull);
      expect(resolveQalbeSource(null, 'QuranEnc.com')?.id, 'src_quranenc');
      expect(resolveQalbeSource(null, 'HadeethEnc.com')?.id, 'src_hadeethenc');
      expect(resolveQalbeSource(null, 'IslamHouse.com')?.id, 'src_islamhouse');
    });

    test('QuranAudioEngine uses AUDIO_CONTENT_TYPE_MUSIC so notifications duck instead of pausing', () {
      final f = File('android/app/src/main/java/org/nayagram/qalbesalim/QuranAudioEngine.java');
      expect(f.existsSync(), isTrue);
      final content = f.readAsStringSync();
      expect(content.contains('C.AUDIO_CONTENT_TYPE_MUSIC'), isTrue);
      expect(content.contains('C.AUDIO_CONTENT_TYPE_SPEECH'), isFalse);
    });
  });

  group('Ramadan & Science Documentary Section', () {
    test('contains 4 structured chapters with non-empty previews and bodies', () {
      expect(kRamadanScienceChapters.length, 4);
      final ids = <String>{};
      for (int i = 0; i < kRamadanScienceChapters.length; i++) {
        final ch = kRamadanScienceChapters[i];
        expect(ch.number, i + 1);
        expect(ids.add(ch.id), isTrue);
        expect(ch.previewBn.isNotEmpty, isTrue);
        expect(ch.bodyBn.isNotEmpty, isTrue);
        expect(ch.previewEn.isNotEmpty, isTrue);
        expect(ch.bodyEn.isNotEmpty, isTrue);
        expect(ch.readMinutes, greaterThan(0));
      }
    });

    test('all 28 languages contain Ramadan & Science UI and Read More keys', () {
      final raw = File('assets/i18n/translations.json').readAsStringSync();
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final strings = data['strings'] as Map<String, dynamic>;
      expect(strings.length, 28);
      const requiredKeys = [
        'ramadan_science_tab',
        'ramadan_science_title',
        'ramadan_science_subtitle',
        'ramadan_science_read_more',
        'ramadan_science_read_less',
        'ramadan_science_ch1_title',
        'ramadan_science_ch2_title',
        'ramadan_science_ch3_title',
        'ramadan_science_ch4_title',
      ];
      for (final entry in strings.entries) {
        final map = entry.value as Map<String, dynamic>;
        for (final k in requiredKeys) {
          expect(
            (map[k] ?? '').toString().trim().isNotEmpty,
            isTrue,
            reason: 'Missing $k in ${entry.key}',
          );
        }
      }
    });
  });
}
