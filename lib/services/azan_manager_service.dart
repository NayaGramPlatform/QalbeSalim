import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/azan_library.dart';
import 'locale_service.dart';
import 'native_bridge.dart';

class AzanPlaybackState {
  final String activeId;
  final String state; // idle | loading | playing | paused | stopped | completed | error
  final int positionMs;
  final int durationMs;
  final bool isOffline;
  final String? errorCode;

  const AzanPlaybackState({
    this.activeId = '',
    this.state = 'idle',
    this.positionMs = 0,
    this.durationMs = 0,
    this.isOffline = false,
    this.errorCode,
  });

  bool get isPlaying => state == 'playing';
  bool get isLoading => state == 'loading';
}

class AzanManagerService {
  static const MethodChannel _ch = MethodChannel('org.nayagram.qalbesalim/native');
  static const EventChannel _events = EventChannel('org.nayagram.qalbesalim/azan_audio');

  static const String customAzanId = 'custom_user';
  static const List<String> prayerKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  static final ValueNotifier<AzanPlaybackState> playbackNotifier =
      ValueNotifier<AzanPlaybackState>(const AzanPlaybackState());
  static final ValueNotifier<Map<String, int>> downloadedFilesNotifier =
      ValueNotifier<Map<String, int>>(<String, int>{});
  static final ValueNotifier<Map<String, int>> downloadProgressNotifier =
      ValueNotifier<Map<String, int>>(<String, int>{});
  static final ValueNotifier<int> configVersionNotifier = ValueNotifier<int>(0);

  static String defaultAzanId = 'makkah_haram';
  static final Map<String, String> perPrayerAzan = {
    'fajr': 'makkah_fajr',
    'dhuhr': 'makkah_haram',
    'asr': 'madinah_nabawi',
    'maghrib': 'alafasy_kuwait',
    'isha': 'makkah_haram',
  };
  static final Map<String, bool> perPrayerEnabled = {
    'fajr': true,
    'dhuhr': true,
    'asr': true,
    'maghrib': true,
    'isha': true,
  };

  static int totalStorageBytes = 0;
  static bool _initialized = false;
  static StreamSubscription<dynamic>? _sub;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      defaultAzanId = p.getString('qalbe_azan_default') ?? 'makkah_haram';
      for (final k in prayerKeys) {
        final saved = p.getString('qalbe_azan_prayer_$k');
        if (saved != null && saved.isNotEmpty) {
          perPrayerAzan[k] = saved;
        }
        perPrayerEnabled[k] = p.getBool('qalbe_azan_en_$k') ?? true;
      }
    } catch (_) {}

    _sub ??= _events.receiveBroadcastStream().listen((ev) {
      if (ev is! Map) return;
      final type = ev['type']?.toString() ?? '';
      if (type == 'azan_playback') {
        playbackNotifier.value = AzanPlaybackState(
          activeId: ev['id']?.toString() ?? '',
          state: ev['state']?.toString() ?? 'idle',
          positionMs: (ev['positionMs'] as num?)?.toInt() ?? 0,
          durationMs: (ev['durationMs'] as num?)?.toInt() ?? 0,
          isOffline: ev['isOffline'] == true,
          errorCode: ev['errorCode']?.toString(),
        );
      } else if (type == 'azan_download') {
        final id = ev['id']?.toString() ?? '';
        final pct = (ev['progress'] as num?)?.toInt() ?? 0;
        final done = ev['done'] == true;
        final err = ev['errorCode']?.toString();
        final nextProg = Map<String, int>.from(downloadProgressNotifier.value);
        if (done || err != null) {
          nextProg.remove(id);
          unawaited(refreshStorageInfo());
        } else {
          nextProg[id] = pct;
        }
        downloadProgressNotifier.value = nextProg;
      }
    }, onError: (_) {});

    await refreshStorageInfo();
    configVersionNotifier.value++;
  }

  static Future<void> refreshStorageInfo() async {
    try {
      final res = await _ch.invokeMethod<Map<dynamic, dynamic>>('azanGetStorageInfo');
      if (res != null) {
        totalStorageBytes = (res['totalBytes'] as num?)?.toInt() ?? 0;
        final rawFiles = res['files'] as Map<dynamic, dynamic>? ?? const {};
        final parsed = <String, int>{};
        for (final e in rawFiles.entries) {
          parsed[e.key.toString()] = (e.value as num?)?.toInt() ?? 0;
        }
        downloadedFilesNotifier.value = parsed;
      }
    } catch (_) {}
  }

  static bool isDownloaded(String id) => downloadedFilesNotifier.value.containsKey(id);

  static String titleForId(String id) {
    if (id == customAzanId) return QalbeLocaleService.t('azan_custom_active');
    return findAzanById(id)?.displayTitle ?? kAuthenticAzanLibrary.first.displayTitle;
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  static Future<bool> preview(String id, {String? url}) async {
    await init();
    final cur = playbackNotifier.value;
    if (cur.activeId == id && cur.isPlaying) {
      await pause();
      return true;
    }
    final resolvedUrl = url ?? findAzanById(id)?.audioUrl ?? '';
    try {
      final ok = await _ch.invokeMethod<bool>('azanPreview', {
        'id': id,
        'url': resolvedUrl,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> pause() async {
    try {
      await _ch.invokeMethod('azanPause');
    } catch (_) {}
  }

  static Future<void> stop() async {
    try {
      await _ch.invokeMethod('azanStop');
    } catch (_) {}
  }

  static Future<bool> download(AzanTrack track) async {
    await init();
    final nextProg = Map<String, int>.from(downloadProgressNotifier.value);
    nextProg[track.id] = 1;
    downloadProgressNotifier.value = nextProg;
    try {
      final ok = await _ch.invokeMethod<bool>('azanDownload', {
        'id': track.id,
        'url': track.audioUrl,
      });
      return ok ?? false;
    } catch (_) {
      final cleanup = Map<String, int>.from(downloadProgressNotifier.value);
      cleanup.remove(track.id);
      downloadProgressNotifier.value = cleanup;
      return false;
    }
  }

  static Future<bool> deleteAzan(String id) async {
    try {
      final ok = await _ch.invokeMethod<bool>('azanDelete', {'id': id});
      await refreshStorageInfo();
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> clearAllDownloaded() async {
    try {
      final ok = await _ch.invokeMethod<bool>('azanClearAll');
      await refreshStorageInfo();
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> pickCustomAzan() async {
    await init();
    try {
      final ok = await _ch.invokeMethod<bool>('azanPickCustomAudio');
      if (ok == true) {
        await refreshStorageInfo();
        await setDefaultAzan(customAzanId);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setDefaultAzan(String id) async {
    defaultAzanId = id;
    configVersionNotifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString('qalbe_azan_default', id);
    } catch (_) {}
  }

  static Future<void> setPrayerAzan(String prayerKey, String azanId) async {
    perPrayerAzan[prayerKey] = azanId;
    configVersionNotifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString('qalbe_azan_prayer_$prayerKey', azanId);
    } catch (_) {}
  }

  static Future<void> setPrayerAzanEnabled(String prayerKey, bool enabled) async {
    perPrayerEnabled[prayerKey] = enabled;
    configVersionNotifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_azan_en_$prayerKey', enabled);
    } catch (_) {}
  }

  static Future<String?> getLocalPathForPrayer(String prayerKey) async {
    if (perPrayerEnabled[prayerKey] != true) return null;
    final id = perPrayerAzan[prayerKey] ?? defaultAzanId;
    try {
      final path = await _ch.invokeMethod<String>('azanGetLocalPath', {'id': id});
      if (path != null && path.isNotEmpty) return path;
      final defPath = await _ch.invokeMethod<String>('azanGetLocalPath', {'id': defaultAzanId});
      return (defPath != null && defPath.isNotEmpty) ? defPath : null;
    } catch (_) {
      return null;
    }
  }
}
