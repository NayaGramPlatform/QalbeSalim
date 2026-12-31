import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qalbe_salim/data/qs_documentary_data.dart';

void main() {
  group('QS Documentary Data, Covers & 28-Language QA', () {
    test('contains Saba, Water, Civilization, and Ramadan Science series', () {
      expect(kQsDocumentaries.length, greaterThanOrEqualTo(5));
      final ids = kQsDocumentaries.map((s) => s.id).toList();
      expect(ids, contains('qs_doc_kahf'));
      expect(ids, contains('qs_doc_saba'));
      expect(ids, contains('qs_doc_water'));
      expect(ids, contains('qs_doc_civilization'));
      expect(ids, contains('qs_doc_ramadan_science'));

      final water = kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_water');
      expect(water.chapters.length, 6);
      expect(water.coverAssetPath, isNotNull);
      expect(File(water.coverAssetPath!).existsSync(), isTrue);

      final civ =
          kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_civilization');
      expect(civ.chapters.length, 5);

      final ram =
          kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_ramadan_science');
      expect(ram.chapters.length, 4);
    });


    test('Ashabul Kahf documentary has 6 clean story chapters, covers & Quran', () {
      final kahf = kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_kahf');
      expect(kahf.chapters.length, 6);
      expect(kahf.coverAssetPath, isNotNull);
      expect(File(kahf.coverAssetPath!).existsSync(), isTrue);
      for (var i = 0; i < kahf.chapters.length; i++) {
        final ch = kahf.chapters[i];
        expect(ch.number, i + 1);
        expect(ch.coverAssetPath, isNotNull);
        expect(File(ch.coverAssetPath!).existsSync(), isTrue);
        expect(ch.previewBn.trim().isNotEmpty, isTrue);
        expect(ch.bodyBn.trim().isNotEmpty, isTrue);
        expect(ch.verses.isNotEmpty, isTrue);
      }
      final combinedBn =
          kahf.chapters.map((c) => '${c.previewBn}\n${c.bodyBn}').join('\n');
      expect(combinedBn.contains('❓'), isFalse);
      expect(combinedBn.contains('❗'), isFalse);
      expect(combinedBn.contains('পর্ব ১:'), isFalse);
      expect(combinedBn.contains('পর্ব ৬ (শেষ):'), isFalse);
    });

    test('Saba documentary has 6 clean story chapters, covers & Quran/Hadith', () {
      final saba = kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_saba');
      expect(saba.chapters.length, 6);
      expect(saba.coverAssetPath, isNotNull);
      expect(File(saba.coverAssetPath!).existsSync(), isTrue);
      for (var i = 0; i < saba.chapters.length; i++) {
        final ch = saba.chapters[i];
        expect(ch.number, i + 1);
        expect(ch.coverAssetPath, isNotNull);
        expect(File(ch.coverAssetPath!).existsSync(), isTrue);
        expect(ch.previewBn.trim().isNotEmpty, isTrue);
        expect(ch.bodyBn.trim().isNotEmpty, isTrue);
        expect(ch.verses.isNotEmpty, isTrue);
      }
      final combinedBn =
          saba.chapters.map((c) => '${c.previewBn}\n${c.bodyBn}').join('\n');
      expect(combinedBn.contains('❓'), isFalse);
      expect(combinedBn.contains('❗'), isFalse);
      expect(combinedBn.contains('🤍'), isFalse);
      expect(combinedBn.contains('গল্পরূপ সংস্করণ'), isFalse);
      expect(combinedBn.contains('গল্পের সংস্করণ'), isFalse);
      expect(combinedBn.contains('গল্পে গল্পে'), isFalse);
      expect(combinedBn.contains('পর্ব ১:'), isFalse);
      expect(combinedBn.contains('পর্ব ৬ (শেষ):'), isFalse);
    });

    test('Water documentary chapters are clean, sequential, with covers & verses', () {
      final water = kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_water');
      for (var i = 0; i < water.chapters.length; i++) {
        final ch = water.chapters[i];
        expect(ch.number, i + 1);
        expect(ch.coverAssetPath, isNotNull);
        expect(
          File(ch.coverAssetPath!).existsSync(),
          isTrue,
          reason: 'Missing cover asset: ${ch.coverAssetPath}',
        );
        expect(ch.previewBn.trim().isNotEmpty, isTrue);
        expect(ch.bodyBn.trim().isNotEmpty, isTrue);
        expect(ch.previewEn.trim().isNotEmpty, isTrue);
        expect(ch.bodyEn.trim().isNotEmpty, isTrue);
        expect(ch.verses.length, greaterThanOrEqualTo(2));
        for (final v in ch.verses) {
          expect(v.arabic.trim().isNotEmpty, isTrue);
          expect(v.transliterationBn.trim().isNotEmpty, isTrue);
          expect(v.meaningBn.trim().isNotEmpty, isTrue);
          expect(v.meaningEn.trim().isNotEmpty, isTrue);
          expect(v.reference.trim().isNotEmpty, isTrue);
          expect(v.referenceEn.trim().isNotEmpty, isTrue);
        }
      }
      final combinedBn =
          water.chapters.map((c) => '${c.previewBn}\n${c.bodyBn}').join('\n');
      expect(combinedBn.contains('💎'), isFalse);
      expect(combinedBn.contains('✅'), isFalse);
      expect(combinedBn.contains('পার্ট ১'), isFalse);
      expect(combinedBn.contains('পার্ট ২'), isFalse);
      expect(combinedBn.contains('পার্ট ৩'), isFalse);
      expect(combinedBn.contains('পার্ট ৪'), isFalse);
      expect(combinedBn.contains('পার্ট ৫'), isFalse);
      expect(combinedBn.contains('পার্ট ৬'), isFalse);
    });

    test('Civilization documentary has sequential chapters 1-5 and verses', () {
      final civ =
          kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_civilization');
      for (var i = 0; i < civ.chapters.length; i++) {
        final ch = civ.chapters[i];
        expect(ch.number, i + 1);
        expect(ch.verses.isNotEmpty, isTrue);
      }
      final combinedBn =
          civ.chapters.map((c) => '${c.previewBn}\n${c.bodyBn}').join('\n');
      expect(combinedBn.contains('নষ্ট হওয় কিংবা'), isFalse);
      expect(combinedBn.contains('নষ্ট হওয়া কিংবা'), isTrue);
    });

    test('All qs_doc_* translation keys exist across all 28 languages', () {
      final file = File('assets/i18n/translations.json');
      expect(file.existsSync(), isTrue);
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final languages = data['languages'] as List<dynamic>;
      final strings = data['strings'] as Map<String, dynamic>;
      expect(languages.length, 28);

      final requiredKeys = <String>{
        'qs_doc_title',
        'qs_doc_subtitle',
        'qs_doc_series_label',
        'qs_doc_parts_label',
        'qs_doc_read_time',
        'qs_doc_read_more',
        'qs_doc_read_less',
        'qs_doc_expand_all',
        'qs_doc_collapse_all',
        'qs_doc_verse_label',
        'qs_doc_translit_label',
        'qs_doc_meaning_label',
        'qs_doc_copied',
        'qs_doc_progress_label',
        'qs_doc_upcoming_note',
        'qs_doc_lang_note',
        for (final s in kQsDocumentaries) ...[
          s.titleKey,
          s.subtitleKey,
          s.tagKey,
          for (final c in s.chapters) c.titleKey,
        ],
      };

      final bengaliRegex = RegExp(r'[\u0980-\u09FF]');
      for (final lang in languages) {
        final code = (lang as Map<String, dynamic>)['code'] as String;
        final dict = strings[code] as Map<String, dynamic>;
        for (final key in requiredKeys) {
          final value = (dict[key] as String?)?.trim() ?? '';
          expect(value.isNotEmpty, isTrue, reason: 'Missing $code.$key');
          if (code != 'bn_BD' && code != 'bn_IN') {
            expect(
              bengaliRegex.hasMatch(value),
              isFalse,
              reason: 'Bengali leak in $code.$key: $value',
            );
          }
        }
      }
    });
  });
}
