import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/azan_library.dart';
import '../theme/qalbe_theme.dart';
import 'global_prayer_service.dart';
import 'locale_service.dart';
import 'native_bridge.dart';

class AzanPlaybackState {
  final String activeId;
  final String state; // idle | loading | playing | paused | stopped | completed | error
  final int positionMs;
  final int durationMs;
  final bool isOffline;
  final double volume;
  final bool looping;
  final String? errorCode;

  const AzanPlaybackState({
    this.activeId = '',
    this.state = 'idle',
    this.positionMs = 0,
    this.durationMs = 0,
    this.isOffline = false,
    this.volume = 1.0,
    this.looping = false,
    this.errorCode,
  });

  bool get isPlaying => state == 'playing';
  bool get isPaused => state == 'paused';
  bool get isLoading => state == 'loading';
  bool get hasActiveTrack =>
      activeId.isNotEmpty && (state == 'playing' || state == 'paused' || state == 'loading');
}

class AzanManagerService {
  static const MethodChannel _ch = MethodChannel('org.nayagram.qalbesalim/native');
  static const EventChannel _events = EventChannel('org.nayagram.qalbesalim/azan_audio');
  static const String customAzanId = 'custom_user';
  static const List<String> prayerKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  static const List<String> alertModes = ['full_azan', 'short_azan', 'silent', 'vibration'];

  static final ValueNotifier<AzanPlaybackState> playbackNotifier =
      ValueNotifier<AzanPlaybackState>(const AzanPlaybackState());
  static final ValueNotifier<Map<String, int>> downloadedFilesNotifier =
      ValueNotifier<Map<String, int>>(<String, int>{});
  static final ValueNotifier<Map<String, int>> downloadProgressNotifier =
      ValueNotifier<Map<String, int>>(<String, int>{});
  static final ValueNotifier<int> configVersionNotifier = ValueNotifier<int>(0);
  static final ValueNotifier<double> volumeNotifier = ValueNotifier<double>(0.95);
  static final ValueNotifier<bool> loopingNotifier = ValueNotifier<bool>(false);

  static String defaultAzanId = 'makkah_haram';
  static int prePrayerMinutes = 10; // 0 | 5 | 10 | 15 | 30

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

  /// Per-prayer alert mode: full_azan | short_azan | silent | vibration
  static final Map<String, String> perPrayerMode = {
    'fajr': 'full_azan',
    'dhuhr': 'full_azan',
    'asr': 'full_azan',
    'maghrib': 'full_azan',
    'isha': 'full_azan',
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
      prePrayerMinutes = p.getInt('qalbe_notif_pre_min') ?? 10;
      volumeNotifier.value = (p.getDouble('qalbe_azan_volume') ?? 0.95).clamp(0.0, 1.0);
      loopingNotifier.value = p.getBool('qalbe_azan_loop') ?? false;
      for (final k in prayerKeys) {
        final saved = p.getString('qalbe_azan_prayer_$k');
        if (saved != null && saved.isNotEmpty) {
          perPrayerAzan[k] = saved;
        }
        perPrayerEnabled[k] = p.getBool('qalbe_azan_en_$k') ?? true;
        final savedMode = p.getString('qalbe_azan_mode_$k');
        if (savedMode != null && alertModes.contains(savedMode)) {
          perPrayerMode[k] = savedMode;
        }
      }
    } catch (_) {}

    _sub ??= _events.receiveBroadcastStream().listen((ev) {
      if (ev is! Map) return;
      final type = ev['type']?.toString() ?? '';
      if (type == 'azan_playback' || type == 'playback') {
        final vol = (ev['volume'] as num?)?.toDouble() ?? volumeNotifier.value;
        final loop = ev['looping'] == true;
        volumeNotifier.value = vol.clamp(0.0, 1.0);
        loopingNotifier.value = loop;
        playbackNotifier.value = AzanPlaybackState(
          activeId: ev['id']?.toString() ?? '',
          state: ev['state']?.toString() ?? 'idle',
          positionMs: (ev['positionMs'] as num?)?.toInt() ?? 0,
          durationMs: (ev['durationMs'] as num?)?.toInt() ?? 0,
          isOffline: ev['isOffline'] == true,
          volume: vol.clamp(0.0, 1.0),
          looping: loop,
          errorCode: ev['errorCode']?.toString(),
        );
      } else if (type == 'azan_download' || type == 'download') {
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
    try {
      await _ch.invokeMethod('azanSetVolume', {'volume': volumeNotifier.value});
      await _ch.invokeMethod('azanSetLooping', {'loop': loopingNotifier.value});
    } catch (_) {}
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

  static List<AzanTrack> get allAvailableVoices => kAuthenticAzanLibrary;
  static bool isBundledVoice(String id) => kAuthenticAzanLibrary.any((v) => v.id == id);
  static bool isDownloaded(String id) => isBundledVoice(id) || downloadedFilesNotifier.value.containsKey(id);

  static String titleForId(String id) {
    if (id == customAzanId) return QalbeLocaleService.t('azan_custom_active');
    return findAzanById(id)?.displayTitle ?? kAuthenticAzanLibrary.first.displayTitle;
  }

  static String modeLabel(String mode) {
    switch (mode) {
      case 'short_azan':
        return QalbeLocaleService.t('adhan_mode_short');
      case 'silent':
        return QalbeLocaleService.t('adhan_mode_silent');
      case 'vibration':
        return QalbeLocaleService.t('adhan_mode_vibrate');
      default:
        return QalbeLocaleService.t('adhan_mode_full');
    }
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  static String formatDuration(int ms) {
    final totalSec = (ms / 1000).floor().clamp(0, 35999);
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static Future<bool> preview(String id, {String? url, String? title}) async {
    await init();
    final cur = playbackNotifier.value;
    if (cur.activeId == id && cur.isPlaying) {
      await pause();
      return true;
    }
    if (cur.activeId == id && cur.isPaused) {
      return resume();
    }
    final track = findAzanById(id);
    final resolvedUrl = url ?? track?.audioUrl ?? '';
    final resolvedFallback = track?.fallbackUrl ?? 'https://cdn.aladhan.com/audio/adhans/a1.mp3';
    final resolvedTitle = title ?? titleForId(id);
    playbackNotifier.value = AzanPlaybackState(
      activeId: id,
      state: 'loading',
      positionMs: 0,
      durationMs: 0,
      isOffline: isDownloaded(id),
      volume: volumeNotifier.value,
      looping: loopingNotifier.value,
    );
    try {
      final ok = await _ch.invokeMethod<bool>('azanPreview', {
        'id': id,
        'url': resolvedUrl,
        'fallbackUrl': resolvedFallback,
        'title': resolvedTitle,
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

  static Future<bool> resume() async {
    try {
      final ok = await _ch.invokeMethod<bool>('azanResume');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> seekTo(int positionMs) async {
    try {
      await _ch.invokeMethod('azanSeekTo', {'positionMs': positionMs.clamp(0, 3600000)});
    } catch (_) {}
  }

  static Future<void> setVolume(double volume) async {
    final v = volume.clamp(0.0, 1.0);
    volumeNotifier.value = v;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setDouble('qalbe_azan_volume', v);
      await _ch.invokeMethod('azanSetVolume', {'volume': v});
    } catch (_) {}
  }

  static Future<void> setLooping(bool loop) async {
    loopingNotifier.value = loop;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_azan_loop', loop);
      await _ch.invokeMethod('azanSetLooping', {'loop': loop});
    } catch (_) {}
  }

  static Future<void> stop() async {
    playbackNotifier.value = AzanPlaybackState(
      activeId: '',
      state: 'stopped',
      positionMs: 0,
      durationMs: 0,
      isOffline: true,
      volume: volumeNotifier.value,
      looping: loopingNotifier.value,
    );
    try {
      await _ch.invokeMethod('azanStop');
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> getDiagnostics() async {
    try {
      final res = await _ch.invokeMethod<Map<dynamic, dynamic>>('azanGetDiagnostics');
      if (res != null) {
        return res.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return const {'state': 'idle', 'downloadedCount': 0};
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
        'fallbackUrl': track.fallbackUrl,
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
      await p.setBool('qalbe_notif_p_$prayerKey', enabled);
    } catch (_) {}
  }

  static Future<void> setPrayerMode(String prayerKey, String mode) async {
    final safe = alertModes.contains(mode) ? mode : 'full_azan';
    perPrayerMode[prayerKey] = safe;
    configVersionNotifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString('qalbe_azan_mode_$prayerKey', safe);
    } catch (_) {}
  }

  static Future<void> setPrePrayerMinutes(int minutes) async {
    prePrayerMinutes = minutes.clamp(0, 60);
    configVersionNotifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setInt('qalbe_notif_pre_min', prePrayerMinutes);
    } catch (_) {}
  }

  static Future<String?> getLocalPathForPrayer(String prayerKey) async {
    if (perPrayerEnabled[prayerKey] != true) return null;
    final mode = perPrayerMode[prayerKey] ?? 'full_azan';
    if (mode == 'silent' || mode == 'vibration') return null;
    final id = perPrayerAzan[prayerKey] ?? defaultAzanId;
    try {
      final path = await _ch.invokeMethod<String>('azanGetLocalPath', {'id': id});
      if (path != null && path.isNotEmpty) return path;
      if (isBundledVoice(id)) return 'raw://$id';
      final defPath = await _ch.invokeMethod<String>('azanGetLocalPath', {'id': defaultAzanId});
      if (defPath != null && defPath.isNotEmpty) return defPath;
      return 'raw://$defaultAzanId';
    } catch (_) {
      return isBundledVoice(id) ? 'raw://$id' : 'raw://$defaultAzanId';
    }
  }

  /// Syncs all 5 daily prayer alarms + optional pre-prayer alerts with Android AlarmManager
  /// and persistent boot registry.
  static Future<int> syncAllPrayerAlarms() async {
    final today = GlobalPrayerService.cityNow(DateTime.now());
    final waqts = computeDailyPrayers(today);
    final cityName = GlobalPrayerService.currentCity.displayName;
    int scheduled = 0;

    for (int i = 0; i < waqts.length; i++) {
      final w = waqts[i];
      final enabled = perPrayerEnabled[w.key] ?? true;
      final mode = perPrayerMode[w.key] ?? 'full_azan';
      final prayerId = 2101 + i;
      final preId = 2151 + i;

      if (enabled) {
        final azanPath = await getLocalPathForPrayer(w.key);
        final channel = mode == 'silent'
            ? 'qalbe_salim_silent_channel'
            : mode == 'vibration'
                ? 'qalbe_salim_vibe_channel'
                : 'qalbe_salim_adhan_voice_v2';
        final String bnAdhanTitle = switch (w.key) {
          'fajr' => 'ফজরের আজান',
          'dhuhr' => 'যোহরের আজান',
          'asr' => 'আসরের আজান',
          'maghrib' => 'মাগরিবের আজান',
          'isha' => 'এশার আজান',
          _ => '${w.localizedName} আজান',
        };
        final String bnAdhanBody = 'এখন ${w.localizedName} নামাজের সময় হয়েছে · $cityName (${w.formatted12hBn})';
        final String notifTitle = QalbeLocaleService.isBengali
            ? bnAdhanTitle
            : '${w.localizedName} ${QalbeLocaleService.t('adhan_alert_title')}';
        final String notifBody = QalbeLocaleService.isBengali
            ? bnAdhanBody
            : 'It is now time for ${w.localizedName} prayer · $cityName (${w.formatted12hBn})';
        await QalbeNativeBridge.scheduleDailyReminder(
          id: prayerId,
          hour: w.hour,
          minute: w.minute,
          title: notifTitle,
          body: notifBody,
          route: 'prayer_${w.key}',
          azanPath: azanPath,
          channelId: channel,
          mode: mode,
        );
        scheduled++;

        if (prePrayerMinutes > 0) {
          final totalMin = (w.hour * 60 + w.minute - prePrayerMinutes + 1440) % 1440;
          await QalbeNativeBridge.scheduleDailyReminder(
            id: preId,
            hour: totalMin ~/ 60,
            minute: totalMin % 60,
            title: '${w.localizedName} • $prePrayerMinutes ${QalbeLocaleService.t('adhan_min_before')}',
            body: '${QalbeLocaleService.t('adhan_prepare_wudu')} • $cityName (${w.formatted12hBn})',
            route: 'prayer_${w.key}',
            channelId: 'qalbe_salim_pre_prayer_v5',
            mode: 'vibration',
          );
          scheduled++;
        } else {
          await QalbeNativeBridge.cancelReminder(preId);
        }
      } else {
        await QalbeNativeBridge.cancelReminder(prayerId);
        await QalbeNativeBridge.cancelReminder(preId);
      }
    }
    return scheduled;
  }
}
