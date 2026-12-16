import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/offline_library.dart';

class HadithLibraryLoader {
  static final ValueNotifier<List<SahihHadith>> hadithsNotifier =
      ValueNotifier<List<SahihHadith>>(kSahihHadiths);

  static bool _loaded = false;
  static bool _loading = false;

  static List<SahihHadith> get allHadiths => hadithsNotifier.value;

  static Future<void> ensureLoaded() async {
    if (_loaded || _loading) return;
    _loading = true;
    try {
      final bytes = await rootBundle.load('assets/data/hadiths_360.json.gz');
      final decoded = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
      final rawList = jsonDecode(decoded);
      if (rawList is List) {
        final merged = <SahihHadith>[...kSahihHadiths];
        final seenTitles = <String>{};
        for (final h in merged) {
          seenTitles.add(h.titleBn.trim().toLowerCase());
        }
        int nextId = 200;
        for (final item in rawList) {
          if (item is! Map) continue;
          final titleBn = (item['tbn'] ?? '').toString().trim();
          final textBn = (item['bn'] ?? '').toString().trim();
          if (titleBn.isEmpty || textBn.isEmpty) continue;
          final key = titleBn.toLowerCase();
          if (seenTitles.contains(key)) continue;
          seenTitles.add(key);
          final parsedId = (item['id'] is int) ? item['id'] as int : nextId++;
          merged.add(
            SahihHadith(
              id: parsedId,
              titleBn: titleBn,
              titleEn: (item['ten'] ?? '').toString().trim(),
              arabic: (item['ar'] ?? '').toString().trim(),
              textBn: textBn,
              textEn: (item['en'] ?? '').toString().trim(),
              source: (item['s'] ?? '').toString().trim(),
              category: (item['c'] ?? 'general').toString().trim(),
            ),
          );
        }
        hadithsNotifier.value = List<SahihHadith>.unmodifiable(merged);
      }
      _loaded = true;
    } catch (_) {
      hadithsNotifier.value = kSahihHadiths;
    } finally {
      _loading = false;
    }
  }
}
