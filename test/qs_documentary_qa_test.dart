import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qalbe_salim/data/qs_documentary_data.dart';

void main() {
  group('QS Documentary Data, Covers & 28-Language QA', () {
    test('contains Ayyub, Kahf, Saba, Water, Civilization, and Ramadan Science', () {
      expect(kQsDocumentaries.length, greaterThanOrEqualTo(10));
      final ids = kQsDocumentaries.map((s) => s.id).toList();
      expect(ids, contains('qs_doc_nuh'));
      expect(ids, contains('qs_doc_yusuf'));
      expect(ids, contains('qs_doc_sulaiman'));
      expect(ids, contains('qs_doc_hijr'));
      expect(ids, contains('qs_doc_ayyub'));
      expect(ids, contains('qs_doc_kahf'));
      expect(ids, contains('qs_doc_saba'));
      expect(ids, contains('qs_doc_water'));
      expect(ids, contains('qs_doc_civilization'));
      expect(ids, contains('qs_doc_ramadan_science'));

      for (final id in ['qs_doc_nuh', 'qs_doc_yusuf', 'qs_doc_sulaiman', 'qs_doc_hijr', 'qs_doc_ayyub', 'qs_doc_kahf', 'qs_doc_saba', 'qs_doc_water']) {
        final s = kQsDocumentaries.firstWhere((e) => e.id == id);
        expect(s.chapters.length, 3, reason: '$id should be merged into 3 long chapters');
        expect(s.coverAssetPath, isNotNull);
        expect(File(s.coverAssetPath!).existsSync(), isTrue);
      }

      final civ = kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_civilization');
      expect(civ.chapters.length, 5);
      final ram = kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_ramadan_science');
      expect(ram.chapters.length, 4);
    });

    test('All 3-part seamless documentaries have clean prose, covers & verses', () {
      for (final id in ['qs_doc_nuh', 'qs_doc_yusuf', 'qs_doc_sulaiman', 'qs_doc_hijr', 'qs_doc_ayyub', 'qs_doc_kahf', 'qs_doc_saba', 'qs_doc_water']) {
        final s = kQsDocumentaries.firstWhere((e) => e.id == id);
        for (var i = 0; i < s.chapters.length; i++) {
          final ch = s.chapters[i];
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
          expect(ch.verses.isNotEmpty, isTrue);
          for (final v in ch.verses) {
            expect(v.arabic.trim().isNotEmpty, isTrue);
            expect(v.transliterationBn.trim().isNotEmpty, isTrue);
            expect(v.meaningBn.trim().isNotEmpty, isTrue);
            expect(v.meaningEn.trim().isNotEmpty, isTrue);
            expect(v.reference.trim().isNotEmpty, isTrue);
            expect(v.referenceEn.trim().isNotEmpty, isTrue);
          }
          // Only Chapter 1 should open with Salam; Chapters 2-3 must flow continuously
          if (i > 0) {
            expect(ch.previewBn.contains('আসসালামু আলাইকুম'), isFalse,
                reason: '$id ch${i+1} preview should not repeat salam');
            expect(ch.bodyBn.contains('আসসালামু আলাইকুম'), isFalse,
                reason: '$id ch${i+1} body should not repeat salam');
          }
          // Chapters 1-2 must not say Allah Hafiz mid-series
          if (i < s.chapters.length - 1) {
            expect(ch.bodyBn.contains('আল্লাহ হাফেজ'), isFalse,
                reason: '$id ch${i+1} should not say Allah Hafiz mid-series');
          }
        }
        final combinedBn =
            s.chapters.map((c) => '${c.previewBn}\n${c.bodyBn}').join('\n');
        expect(combinedBn.contains('❓'), isFalse);
        expect(combinedBn.contains('❗'), isFalse);
        expect(combinedBn.contains('💎'), isFalse);
        expect(combinedBn.contains('পর্ব ১:'), isFalse);
        expect(combinedBn.contains('পর্ব ৬ (শেষ):'), isFalse);
      }
    });

    test('Civilization documentary has sequential chapters 1-5 and verses', () {
      final civ = kQsDocumentaries.firstWhere((s) => s.id == 'qs_doc_civilization');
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
