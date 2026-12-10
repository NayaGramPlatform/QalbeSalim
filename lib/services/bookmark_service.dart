import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'native_bridge.dart';

class QalbeBookmark {
  final String id;
  final String type; // quran | hadith | dua | science
  final String title;
  final String subtitle;
  final String arabic;
  final String body;
  final int savedAtMs;

  const QalbeBookmark({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.arabic,
    required this.body,
    required this.savedAtMs,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'arabic': arabic,
        'body': body,
        'savedAtMs': savedAtMs,
      };

  static QalbeBookmark fromJson(Map<dynamic, dynamic> j) => QalbeBookmark(
        id: (j['id'] ?? '').toString(),
        type: (j['type'] ?? 'quran').toString(),
        title: (j['title'] ?? '').toString(),
        subtitle: (j['subtitle'] ?? '').toString(),
        arabic: (j['arabic'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        savedAtMs: (j['savedAtMs'] as num?)?.toInt() ?? 0,
      );
}

class QalbeBookmarkService {
  static const String _prefKey = 'qalbe_bookmarks_v1';
  static final ValueNotifier<List<QalbeBookmark>> notifier =
      ValueNotifier<List<QalbeBookmark>>(const []);

  static Future<void> init() async {
    final p = await QalbeNativeBridge.getPrefs();
    final raw = p.getString(_prefKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List;
      notifier.value = decoded
          .whereType<Map>()
          .map(QalbeBookmark.fromJson)
          .toList(growable: false);
    } catch (_) {}
  }

  static bool isBookmarked(String id) {
    return notifier.value.any((b) => b.id == id);
  }

  static Future<bool> toggle(QalbeBookmark item) async {
    final current = List<QalbeBookmark>.from(notifier.value);
    final idx = current.indexWhere((b) => b.id == item.id);
    bool added;
    if (idx >= 0) {
      current.removeAt(idx);
      added = false;
    } else {
      current.insert(0, item);
      added = true;
    }
    notifier.value = List.unmodifiable(current);
    final p = await QalbeNativeBridge.getPrefs();
    await p.setString(_prefKey, jsonEncode(current.map((e) => e.toJson()).toList()));
    return added;
  }

  static Future<void> remove(String id) async {
    final current = notifier.value.where((b) => b.id != id).toList(growable: false);
    notifier.value = current;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setString(_prefKey, jsonEncode(current.map((e) => e.toJson()).toList()));
  }
}
