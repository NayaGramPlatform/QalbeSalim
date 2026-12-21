import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'locale_service.dart';
import 'quran_114_service.dart';
import 'native_bridge.dart';

class QuranReciter {
  final String id;
  final String nameBn;
  final String nameEn;
  final String styleBn;
  final String styleEn;
  final String countryBn;
  final String countryEn;
  final String bitrateLabel;

  const QuranReciter({
    required this.id,
    required this.nameBn,
    required this.nameEn,
    required this.styleBn,
    this.styleEn = 'Murattal',
    required this.countryBn,
    this.countryEn = '',
    required this.bitrateLabel,
  });

  String get displayName => QalbeLocaleService.isBengali ? nameBn : nameEn;
  String get displayStyle => QalbeLocaleService.isBengali ? styleBn : styleEn;
  String get displayCountry => QalbeLocaleService.isBengali ? countryBn : countryEn;
}

enum QuranRepeatMode {
  normal,
  ayah3x,
  ayahLoop,
  surahLoop,
}

/// Verified Authentic Quran Reciters (Dual-CDN: EveryAyah.com + Islamic.Network)
/// Zero AI-generated voices — 100% genuine human Qari studio recordings.
const List<QuranReciter> kVerifiedReciters = [
  QuranReciter(
    id: 'Alafasy_128kbps',
    nameBn: 'শায়খ মিশারি রশিদ আল-আফাসি',
    nameEn: 'Sheikh Mishary Rashid Alafasy',
    styleBn: 'মুরাত্তাল · স্পষ্ট ও সুললিত',
    styleEn: 'Murattal · Clear & Melodious',
    countryBn: 'কুয়েত',
    countryEn: 'Kuwait',
    bitrateLabel: '128 kbps MP3',
  ),
  QuranReciter(
    id: 'Husary_128kbps',
    nameBn: 'শায়খ মাহমুদ খলিল আল-হুসারি',
    nameEn: 'Sheikh Mahmoud Khalil Al-Husary',
    styleBn: 'তাজবীদ শিক্ষার জন্য সেরা',
    styleEn: 'Best for Tajweed Learning',
    countryBn: 'মিশর',
    countryEn: 'Egypt',
    bitrateLabel: '128 kbps MP3',
  ),
  QuranReciter(
    id: 'Abdul_Basit_Murattal_192kbps',
    nameBn: 'ক্বারী আব্দুল বাসিত আব্দুস সামাদ',
    nameEn: 'Qari Abdul Basit Abdus Samad',
    styleBn: 'মুরাত্তাল · ঐতিহ্যবাহী',
    styleEn: 'Classic Murattal',
    countryBn: 'মিশর',
    countryEn: 'Egypt',
    bitrateLabel: '192 kbps MP3',
  ),
  QuranReciter(
    id: 'Abdurrahmaan_As-Sudais_192kbps',
    nameBn: 'শায়খ আব্দুর রহমান আস-সুদাইস',
    nameEn: 'Sheikh Abdur-Rahman As-Sudais',
    styleBn: 'মসজিদুল হারাম, মক্কা',
    styleEn: 'Masjid al-Haram, Makkah',
    countryBn: 'সৌদি আরব',
    countryEn: 'Saudi Arabia',
    bitrateLabel: '192 kbps MP3',
  ),
  QuranReciter(
    id: 'Minshawy_Murattal_128kbps',
    nameBn: 'শায়খ মুহাম্মদ সিদ্দিক আল-মিনশাবী',
    nameEn: 'Sheikh Muhammad Siddiq Al-Minshawi',
    styleBn: 'হৃদয়স্পর্শী মুরাত্তাল',
    styleEn: 'Heart-touching Murattal',
    countryBn: 'মিশর',
    countryEn: 'Egypt',
    bitrateLabel: '128 kbps MP3',
  ),
  QuranReciter(
    id: 'MaherAlMuaiqly128kbps',
    nameBn: 'শায়খ মাহের আল-মুআইকলি',
    nameEn: 'Sheikh Maher Al-Muaiqly',
    styleBn: 'মসজিদুল হারাম, মক্কা',
    styleEn: 'Masjid al-Haram, Makkah',
    countryBn: 'সৌদি আরব',
    countryEn: 'Saudi Arabia',
    bitrateLabel: '128 kbps MP3',
  ),
];

class QuranAudioPlaybackState {
  final String state; // 'idle' | 'loading' | 'playing' | 'paused' | 'completed' | 'stopped' | 'error'
  final int surah;
  final int ayah;
  final String reciterId;
  final int positionMs;
  final int durationMs;
  final bool isOffline;
  final String? errorCode;

  const QuranAudioPlaybackState({
    this.state = 'idle',
    this.surah = 1,
    this.ayah = 1,
    this.reciterId = 'Alafasy_128kbps',
    this.positionMs = 0,
    this.durationMs = 0,
    this.isOffline = false,
    this.errorCode,
  });

  bool get isPlaying => state == 'playing';
  bool get isLoading => state == 'loading';
  bool get isPaused => state == 'paused';
  bool get isActive => isPlaying || isPaused || isLoading;
}

class SurahDownloadProgress {
  final String reciterId;
  final int surah;
  final int downloaded;
  final int total;
  final bool done;
  final bool active;
  final String? errorCode;

  const SurahDownloadProgress({
    required this.reciterId,
    required this.surah,
    required this.downloaded,
    required this.total,
    required this.done,
    required this.active,
    this.errorCode,
  });
}

class SurahAudioCacheStatus {
  final int downloadedCount;
  final int totalAyahs;
  final bool isComplete;
  final int sizeBytes;

  const SurahAudioCacheStatus({
    required this.downloadedCount,
    required this.totalAyahs,
    required this.isComplete,
    required this.sizeBytes,
  });

  String get sizeLabel {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class QuranAudioService {
  static const MethodChannel _method = MethodChannel('org.nayagram.qalbesalim/native');
  static const EventChannel _events = EventChannel('org.nayagram.qalbesalim/quran_audio');

  static final ValueNotifier<QuranAudioPlaybackState> playbackNotifier =
      ValueNotifier<QuranAudioPlaybackState>(const QuranAudioPlaybackState());
  static final ValueNotifier<SurahDownloadProgress?> downloadNotifier =
      ValueNotifier<SurahDownloadProgress?>(null);
  static final ValueNotifier<String> reciterIdNotifier =
      ValueNotifier<String>('Alafasy_128kbps');
  static final ValueNotifier<QuranRepeatMode> repeatModeNotifier =
      ValueNotifier<QuranRepeatMode>(QuranRepeatMode.normal);
  static final ValueNotifier<int> sleepRemainingSecNotifier = ValueNotifier<int>(0);
  static final ValueNotifier<bool> sleepEndOfSurahNotifier = ValueNotifier<bool>(false);

  static final StreamController<String> _remoteCmdController =
      StreamController<String>.broadcast();
  static Stream<String> get remoteCommandStream => _remoteCmdController.stream;

  static StreamSubscription<dynamic>? _sub;
  static double _speed = 1.0;
  static double _volume = 1.0;
  static String? _activeSurahTitle;
  static int _activeSurahForTitle = 1;
  static String? _lastCompletedKey;
  static int _ayah3xCounter = 0;

  /// Exact Ayah counts for all 114 Surahs (1-indexed via totalAyahsForSurah)
  static const List<int> kSurahAyahCounts = <int>[
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128,
    111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73,
    54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60,
    49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52,
    44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19,
    26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3,
    6, 3, 5, 4, 5, 6,
  ];

  static int totalAyahsForSurah(int surah) {
    if (surah < 1 || surah > kSurahAyahCounts.length) return 7;
    return kSurahAyahCounts[surah - 1];
  }

  static double get speed => _speed;
  static double get volume => _volume;

  static QuranReciter get currentReciter => kVerifiedReciters.firstWhere(
        (r) => r.id == reciterIdNotifier.value,
        orElse: () => kVerifiedReciters.first,
      );

  static Future<void> init() async {
    try {
      final p = await QalbeNativeBridge.getPrefs();
      final savedReciter = p.getString('qalbe_quran_reciter') ?? 'Alafasy_128kbps';
      if (kVerifiedReciters.any((r) => r.id == savedReciter)) {
        reciterIdNotifier.value = savedReciter;
      }
      _speed = (p.getDouble('qalbe_quran_speed') ?? 1.0).clamp(0.75, 2.0);
      _volume = (p.getDouble('qalbe_quran_volume') ?? 1.0).clamp(0.0, 1.0);
    } catch (_) {}

    _sub ??= _events.receiveBroadcastStream().listen((dynamic raw) {
      if (raw is! Map) return;
      final type = raw['type']?.toString();
      if (type == 'playback') {
        final nextPb = QuranAudioPlaybackState(
          state: raw['state']?.toString() ?? 'idle',
          surah: (raw['surah'] as num?)?.toInt() ?? 1,
          ayah: (raw['ayah'] as num?)?.toInt() ?? 1,
          reciterId: raw['reciterId']?.toString() ?? reciterIdNotifier.value,
          positionMs: (raw['positionMs'] as num?)?.toInt() ?? 0,
          durationMs: (raw['durationMs'] as num?)?.toInt() ?? 0,
          isOffline: raw['isOffline'] == true,
          errorCode: raw['errorCode']?.toString(),
        );
        playbackNotifier.value = nextPb;
        if (nextPb.state == 'playing' || nextPb.state == 'loading') {
          _lastCompletedKey = null;
        } else if (nextPb.state == 'completed') {
          final doneKey = '${nextPb.surah}:${nextPb.ayah}:${nextPb.reciterId}';
          if (_lastCompletedKey != doneKey) {
            _lastCompletedKey = doneKey;
            unawaited(_handleGlobalAyahCompleted(nextPb));
          }
        }
      } else if (type == 'download') {
        final done = raw['done'] == true;
        final err = raw['errorCode']?.toString();
        downloadNotifier.value = SurahDownloadProgress(
          reciterId: raw['reciterId']?.toString() ?? reciterIdNotifier.value,
          surah: (raw['surah'] as num?)?.toInt() ?? 1,
          downloaded: (raw['downloaded'] as num?)?.toInt() ?? 0,
          total: (raw['total'] as num?)?.toInt() ?? 1,
          done: done,
          active: !done && err == null,
          errorCode: err,
        );
      } else if (type == 'sleep_timer') {
        sleepRemainingSecNotifier.value = (raw['remainingSec'] as num?)?.toInt() ?? 0;
      } else if (type == 'remote_command') {
        final cmd = raw['command']?.toString() ?? '';
        if (cmd.isNotEmpty) {
          if (_remoteCmdController.hasListener) {
            _remoteCmdController.add(cmd);
          } else if (cmd == 'next') {
            unawaited(playNextAyah());
          } else if (cmd == 'prev') {
            unawaited(playPreviousAyah());
          }
        }
      }
    }, onError: (_) {});
  }

  static Future<void> selectReciter(String reciterId) async {
    if (!kVerifiedReciters.any((r) => r.id == reciterId)) return;
    reciterIdNotifier.value = reciterId;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString('qalbe_quran_reciter', reciterId);
    } catch (_) {}
  }

  static void setRepeatMode(QuranRepeatMode mode) {
    repeatModeNotifier.value = mode;
  }

  static String displaySurahName(int surah) {
    if (_activeSurahForTitle == surah && _activeSurahTitle != null && _activeSurahTitle!.isNotEmpty) {
      return _activeSurahTitle!;
    }
    if (QalbeLocaleService.isBengali && surah >= 1 && surah <= Quran114Service.kSurahNamesBn.length) {
      return Quran114Service.kSurahNamesBn[surah - 1];
    }
    final cached = Quran114Service.cachedSurahs;
    if (surah >= 1 && surah <= cached.length) {
      return cached[surah - 1].nameEn;
    }
    return '${QalbeLocaleService.t('surah_label')} ${QalbeLocaleService.formatDigits(surah)}';
  }

  static Future<bool> playAyah({
    required int surah,
    required int ayah,
    String? surahTitle,
    bool resetRepeatCounter = false,
  }) async {
    await init();
    if (resetRepeatCounter) {
      _ayah3xCounter = 0;
    }
    _lastCompletedKey = null;
    if (surahTitle != null && surahTitle.isNotEmpty) {
      _activeSurahTitle = surahTitle;
      _activeSurahForTitle = surah;
    } else if (_activeSurahForTitle != surah) {
      _activeSurahTitle = null;
      _activeSurahForTitle = surah;
    }
    String defaultSurahName() {
      if (QalbeLocaleService.isBengali && surah >= 1 && surah <= Quran114Service.kSurahNamesBn.length) {
        return Quran114Service.kSurahNamesBn[surah - 1];
      }
      final cached = Quran114Service.cachedSurahs;
      if (surah >= 1 && surah <= cached.length) {
        return 'Surah ${cached[surah - 1].nameEn}';
      }
      return '${QalbeLocaleService.t('surah_label')} $surah';
    }
    final resolvedTitle = (_activeSurahForTitle == surah && _activeSurahTitle != null)
        ? _activeSurahTitle!
        : defaultSurahName();
    try {
      final reciter = currentReciter;
      final ok = await _method.invokeMethod<bool>('quranPlayAyah', {
        'reciterId': reciter.id,
        'surah': surah,
        'ayah': ayah,
        'surahTitle': resolvedTitle,
        'reciterTitle': reciter.displayName,
        'speed': _speed,
        'volume': _volume,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _handleGlobalAyahCompleted(QuranAudioPlaybackState pb) async {
    final total = totalAyahsForSurah(pb.surah);
    final mode = repeatModeNotifier.value;

    if (mode == QuranRepeatMode.ayahLoop) {
      await playAyah(surah: pb.surah, ayah: pb.ayah);
      return;
    }
    if (mode == QuranRepeatMode.ayah3x && _ayah3xCounter < 2) {
      _ayah3xCounter++;
      await playAyah(surah: pb.surah, ayah: pb.ayah);
      return;
    }
    _ayah3xCounter = 0;

    if (pb.ayah < total) {
      await playAyah(surah: pb.surah, ayah: pb.ayah + 1);
      return;
    }

    // Reached final Ayah of Surah
    if (sleepEndOfSurahNotifier.value) {
      sleepEndOfSurahNotifier.value = false;
      await stop();
      return;
    }
    if (mode == QuranRepeatMode.surahLoop) {
      await playAyah(surah: pb.surah, ayah: 1);
      return;
    }
    if (pb.surah < 114) {
      _activeSurahTitle = null;
      await playAyah(surah: pb.surah + 1, ayah: 1);
    }
  }

  static Future<void> playNextAyah() async {
    final pb = playbackNotifier.value;
    _ayah3xCounter = 0;
    final total = totalAyahsForSurah(pb.surah);
    if (pb.ayah < total) {
      await playAyah(surah: pb.surah, ayah: pb.ayah + 1);
    } else if (pb.surah < 114) {
      _activeSurahTitle = null;
      await playAyah(surah: pb.surah + 1, ayah: 1);
    }
  }

  static Future<void> playPreviousAyah() async {
    final pb = playbackNotifier.value;
    _ayah3xCounter = 0;
    if (pb.ayah > 1) {
      await playAyah(surah: pb.surah, ayah: pb.ayah - 1);
    } else if (pb.surah > 1) {
      final prevSurah = pb.surah - 1;
      _activeSurahTitle = null;
      await playAyah(surah: prevSurah, ayah: totalAyahsForSurah(prevSurah));
    }
  }

  static Future<void> pause() async {
    try {
      await _method.invokeMethod('quranPause');
    } catch (_) {}
  }

  static Future<void> resume() async {
    try {
      await _method.invokeMethod('quranResume');
    } catch (_) {}
  }

  static Future<void> stop() async {
    sleepEndOfSurahNotifier.value = false;
    sleepRemainingSecNotifier.value = 0;
    try {
      await _method.invokeMethod('quranStop');
    } catch (_) {}
  }

  static Future<void> seekTo(int positionMs) async {
    try {
      await _method.invokeMethod('quranSeekTo', {'positionMs': positionMs});
    } catch (_) {}
  }

  static Future<void> seekRelative(int deltaMs) async {
    try {
      await _method.invokeMethod('quranSeekRelative', {'deltaMs': deltaMs});
    } catch (_) {}
  }

  static Future<void> setSpeed(double speed) async {
    _speed = speed.clamp(0.75, 2.0);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setDouble('qalbe_quran_speed', _speed);
      await _method.invokeMethod('quranSetSpeed', {'speed': _speed});
    } catch (_) {}
  }

  static Future<void> setVolume(double vol) async {
    _volume = vol.clamp(0.0, 1.0);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setDouble('qalbe_quran_volume', _volume);
      await _method.invokeMethod('quranSetVolume', {'volume': _volume});
    } catch (_) {}
  }

  static Future<void> setSleepTimerMinutes(int minutes, {bool endOfSurah = false}) async {
    sleepEndOfSurahNotifier.value = endOfSurah;
    if (endOfSurah) {
      sleepRemainingSecNotifier.value = 0;
      try {
        await _method.invokeMethod('quranSetSleepTimer', {'minutes': 0});
      } catch (_) {}
      return;
    }
    try {
      await _method.invokeMethod('quranSetSleepTimer', {'minutes': minutes});
    } catch (_) {}
    if (minutes <= 0) {
      sleepRemainingSecNotifier.value = 0;
    } else {
      sleepRemainingSecNotifier.value = minutes * 60;
    }
  }

  static Future<Map<String, dynamic>> getDiagnostics() async {
    try {
      final res = await _method.invokeMethod<Map<dynamic, dynamic>>('quranGetDiagnostics');
      if (res != null) {
        return res.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return {'engine': 'AndroidX Media3 ExoPlayer 1.4.1'};
  }

  static Future<bool> downloadSurah({required int surah, required int totalAyahs}) async {
    await init();
    try {
      final ok = await _method.invokeMethod<bool>('quranDownloadSurah', {
        'reciterId': reciterIdNotifier.value,
        'surah': surah,
        'totalAyahs': totalAyahs,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> cancelDownload() async {
    try {
      await _method.invokeMethod('quranCancelDownload');
    } catch (_) {}
  }

  static Future<SurahAudioCacheStatus> getSurahStatus({
    required int surah,
    required int totalAyahs,
    String? reciterId,
  }) async {
    try {
      final res = await _method.invokeMethod<Map<dynamic, dynamic>>('quranGetSurahStatus', {
        'reciterId': reciterId ?? reciterIdNotifier.value,
        'surah': surah,
        'totalAyahs': totalAyahs,
      });
      if (res != null) {
        return SurahAudioCacheStatus(
          downloadedCount: (res['downloadedCount'] as num?)?.toInt() ?? 0,
          totalAyahs: (res['totalAyahs'] as num?)?.toInt() ?? totalAyahs,
          isComplete: res['isComplete'] == true,
          sizeBytes: (res['sizeBytes'] as num?)?.toInt() ?? 0,
        );
      }
    } catch (_) {}
    return SurahAudioCacheStatus(
      downloadedCount: 0,
      totalAyahs: totalAyahs,
      isComplete: false,
      sizeBytes: 0,
    );
  }

  static Future<void> deleteSurahAudio({required int surah, required int totalAyahs}) async {
    try {
      await _method.invokeMethod('quranDeleteSurah', {
        'reciterId': reciterIdNotifier.value,
        'surah': surah,
        'totalAyahs': totalAyahs,
      });
    } catch (_) {}
  }

  static Future<Set<int>> getCachedSurahs() async {
    try {
      final raw = await _method.invokeMethod<List<dynamic>>('quranGetCachedSurahs', {
        'reciterId': reciterIdNotifier.value,
      });
      if (raw == null) return <int>{};
      return raw.map((e) => (e as num).toInt()).toSet();
    } catch (_) {
      return <int>{};
    }
  }

  static Future<int> getTotalCacheBytes() async {
    try {
      final res = await _method.invokeMethod<num>('quranGetTotalCacheBytes');
      return res?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Pure helper for formatting playback duration (mm:ss) using active locale digits.
  static String formatDurationMs(int ms) {
    final safeSec = (ms / 1000).floor().clamp(0, 35999);
    final m = (safeSec ~/ 60).toString().padLeft(2, '0');
    final s = (safeSec % 60).toString().padLeft(2, '0');
    return '${QalbeLocaleService.formatDigits(m)}:${QalbeLocaleService.formatDigits(s)}';
  }

  /// Pure helper for computing clamped +-10s relative seek position.
  static int computeClampedSeekMs(int currentMs, int deltaMs, int durationMs) {
    final target = currentMs + deltaMs;
    if (target < 0) return 0;
    if (durationMs > 0 && target > durationMs) return durationMs;
    return target;
  }

  static String errorMessageBn(String? code) {
    switch (code) {
      case 'NO_INTERNET':
        return QalbeLocaleService.t('audio_err_no_internet');
      case 'DOWNLOAD_FAILED':
        return QalbeLocaleService.t('audio_err_download');
      case 'CANCELLED':
        return QalbeLocaleService.t('audio_err_cancelled');
      default:
        return QalbeLocaleService.t('audio_err_playback');
    }
  }
}
