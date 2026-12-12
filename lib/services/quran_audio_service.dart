import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'native_bridge.dart';

class QuranReciter {
  final String id;
  final String nameBn;
  final String nameEn;
  final String styleBn;
  final String countryBn;
  final String bitrateLabel;

  const QuranReciter({
    required this.id,
    required this.nameBn,
    required this.nameEn,
    required this.styleBn,
    required this.countryBn,
    required this.bitrateLabel,
  });
}

/// Verified Authentic Quran Reciters (Source: EveryAyah.com Open Educational Quran Audio Archive)
/// Zero AI-generated voices — 100% genuine human Qari studio recordings.
const List<QuranReciter> kVerifiedReciters = [
  QuranReciter(
    id: 'Alafasy_128kbps',
    nameBn: 'শায়খ মিশারি রশিদ আল-আফাসি',
    nameEn: 'Sheikh Mishary Rashid Alafasy',
    styleBn: 'মুরাত্তাল · স্পষ্ট ও সুললিত',
    countryBn: 'কুয়েত',
    bitrateLabel: '128 kbps MP3',
  ),
  QuranReciter(
    id: 'Husary_128kbps',
    nameBn: 'শায়খ মাহমুদ খলিল আল-হুসারি',
    nameEn: 'Sheikh Mahmoud Khalil Al-Husary',
    styleBn: 'তাজবীদ শিক্ষার জন্য সেরা',
    countryBn: 'মিশর',
    bitrateLabel: '128 kbps MP3',
  ),
  QuranReciter(
    id: 'Abdul_Basit_Murattal_192kbps',
    nameBn: 'ক্বারী আব্দুল বাসিত আব্দুস সামাদ',
    nameEn: 'Qari Abdul Basit Abdus Samad',
    styleBn: 'মুরাত্তাল · ঐতিহ্যবাহী',
    countryBn: 'মিশর',
    bitrateLabel: '192 kbps MP3',
  ),
  QuranReciter(
    id: 'MaherAlMuaiqly128kbps',
    nameBn: 'শায়খ মাহের আল-মুআইকলি',
    nameEn: 'Sheikh Maher Al-Muaiqly',
    styleBn: 'মসজিদুল হারাম, মক্কা',
    countryBn: 'সৌদি আরব',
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

  static StreamSubscription<dynamic>? _sub;
  static double _speed = 1.0;
  static double _volume = 1.0;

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
      _speed = (p.getDouble('qalbe_quran_speed') ?? 1.0).clamp(0.75, 1.5);
      _volume = (p.getDouble('qalbe_quran_volume') ?? 1.0).clamp(0.0, 1.0);
    } catch (_) {}

    _sub ??= _events.receiveBroadcastStream().listen((dynamic raw) {
      if (raw is! Map) return;
      final type = raw['type']?.toString();
      if (type == 'playback') {
        playbackNotifier.value = QuranAudioPlaybackState(
          state: raw['state']?.toString() ?? 'idle',
          surah: (raw['surah'] as num?)?.toInt() ?? 1,
          ayah: (raw['ayah'] as num?)?.toInt() ?? 1,
          reciterId: raw['reciterId']?.toString() ?? reciterIdNotifier.value,
          positionMs: (raw['positionMs'] as num?)?.toInt() ?? 0,
          durationMs: (raw['durationMs'] as num?)?.toInt() ?? 0,
          isOffline: raw['isOffline'] == true,
          errorCode: raw['errorCode']?.toString(),
        );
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

  static Future<bool> playAyah({required int surah, required int ayah}) async {
    await init();
    try {
      final ok = await _method.invokeMethod<bool>('quranPlayAyah', {
        'reciterId': reciterIdNotifier.value,
        'surah': surah,
        'ayah': ayah,
        'speed': _speed,
        'volume': _volume,
      });
      return ok ?? false;
    } catch (_) {
      return false;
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
    try {
      await _method.invokeMethod('quranStop');
    } catch (_) {}
  }

  static Future<void> seekTo(int positionMs) async {
    try {
      await _method.invokeMethod('quranSeekTo', {'positionMs': positionMs});
    } catch (_) {}
  }

  static Future<void> setSpeed(double speed) async {
    _speed = speed.clamp(0.75, 1.5);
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

  static Future<int> getTotalCacheBytes() async {
    try {
      final res = await _method.invokeMethod<num>('quranGetTotalCacheBytes');
      return res?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static String errorMessageBn(String? code) {
    switch (code) {
      case 'NO_INTERNET':
        return 'ইন্টারনেট সংযোগ পাওয়া যায়নি। আগে থেকে ডাউনলোড করা সূরাগুলো অফলাইনে শুনতে পারবেন।';
      case 'DOWNLOAD_FAILED':
        return 'অডিও ডাউনলোড করা যায়নি। অনুগ্রহ করে ইন্টারনেট পরীক্ষা করে আবার চেষ্টা করুন।';
      case 'CANCELLED':
        return 'ডাউনলোড বাতিল করা হয়েছে।';
      default:
        return 'অডিও প্লে করতে সমস্যা হয়েছে। অনুগ্রহ করে আবার চেষ্টা করুন।';
    }
  }
}
