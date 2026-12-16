import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/family_sunnah_library.dart';

class BabyNamesLoader {
  static const String _favKey = 'qalbe_fav_baby_names_v1';

  static final ValueNotifier<List<IslamicBabyName>> namesNotifier =
      ValueNotifier<List<IslamicBabyName>>(kAllIslamicBabyNames);
  static final ValueNotifier<Set<int>> favoritesNotifier =
      ValueNotifier<Set<int>>(<int>{});

  static bool _loaded = false;
  static bool _loading = false;

  static List<IslamicBabyName> get allNames => namesNotifier.value;
  static Set<int> get favorites => favoritesNotifier.value;

  static Future<void> ensureLoaded() async {
    if (_loaded || _loading) return;
    _loading = true;
    try {
      await _loadFavorites();
      final bytes = await rootBundle.load('assets/data/baby_names_560.json.gz');
      final decoded = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
      final rawList = jsonDecode(decoded);
      if (rawList is List) {
        final merged = <IslamicBabyName>[...kAllIslamicBabyNames];
        final seenKeys = <String>{};
        for (final n in merged) {
          seenKeys.add(n.bnName.trim().toLowerCase());
          seenKeys.add(n.resolvedEnName.trim().toLowerCase());
        }
        for (final item in rawList) {
          if (item is! Map) continue;
          final bn = (item['bn'] ?? '').toString().trim();
          final en = (item['en'] ?? '').toString().trim();
          if (bn.isEmpty || en.isEmpty) continue;
          final kBn = bn.toLowerCase();
          final kEn = en.toLowerCase();
          if (seenKeys.contains(kBn) && seenKeys.contains(kEn)) continue;
          seenKeys.add(kBn);
          seenKeys.add(kEn);
          merged.add(
            IslamicBabyName(
              id: (item['id'] is int) ? item['id'] as int : (300 + merged.length),
              gender: (item['g'] ?? 'boy').toString(),
              arabic: (item['ar'] ?? '').toString(),
              bnName: bn,
              enName: en,
              hiName: (item['hi'] ?? '').toString(),
              meaningBn: (item['mbn'] ?? '').toString(),
              meaningEn: (item['men'] ?? '').toString(),
              noteBn: (item['nbn'] ?? '').toString(),
              noteEn: (item['nen'] ?? '').toString(),
              category: (item['c'] ?? 'classic').toString(),
            ),
          );
        }
        namesNotifier.value = List<IslamicBabyName>.unmodifiable(merged);
      }
      _loaded = true;
    } catch (_) {
      // Fallback safely to bundled 144 names if asset load fails in widget tests
      namesNotifier.value = kAllIslamicBabyNames;
    } finally {
      _loading = false;
    }
  }

  static Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_favKey) ?? const <String>[];
      final set = <int>{};
      for (final s in raw) {
        final v = int.tryParse(s);
        if (v != null) set.add(v);
      }
      favoritesNotifier.value = set;
    } catch (_) {}
  }

  static Future<void> toggleFavorite(int id) async {
    final next = Set<int>.from(favoritesNotifier.value);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    favoritesNotifier.value = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favKey, next.map((e) => e.toString()).toList());
    } catch (_) {}
  }
}
