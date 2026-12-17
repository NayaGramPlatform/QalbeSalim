import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QalbeNotificationPayload {
  final int id;
  final String title;
  final String body;
  final int timeMs;
  final String route;

  const QalbeNotificationPayload({
    required this.id,
    required this.title,
    required this.body,
    required this.timeMs,
    this.route = 'reminder_detail',
  });

  factory QalbeNotificationPayload.fromMap(Map<dynamic, dynamic> map) {
    return QalbeNotificationPayload(
      id: (map['id'] as num?)?.toInt() ?? 2001,
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      timeMs: (map['timeMs'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      route: map['route']?.toString() ?? 'reminder_detail',
    );
  }
}

class QalbeNativeBridge {
  static const MethodChannel _channel = MethodChannel('org.nayagram.qalbesalim/native');
  static const EventChannel _compassChannel = EventChannel('org.nayagram.qalbesalim/compass');
  static const EventChannel _notifTapChannel = EventChannel('org.nayagram.qalbesalim/notification_taps');

  static const String _soundPrefKey = 'qalbe_sound_enabled';
  static const String _volumePrefKey = 'qalbe_sound_volume';
  static const String _vibPrefKey = 'qalbe_vibration_enabled';
  static bool _soundEnabled = true;
  static bool _vibrationEnabled = true;
  static double _soundVolume = 0.85;
  static SharedPreferences? _cachedPrefs;

  static bool get isSoundEnabled => _soundEnabled;
  static bool get isVibrationEnabled => _vibrationEnabled;
  static double get soundVolume => _soundVolume;

  static Future<SharedPreferences> getPrefs() async {
    return _cachedPrefs ??= await SharedPreferences.getInstance();
  }

  static Future<bool> initSoundPref() async {
    try {
      final prefs = await getPrefs();
      _soundEnabled = prefs.getBool(_soundPrefKey) ?? true;
      _vibrationEnabled = prefs.getBool(_vibPrefKey) ?? true;
      _soundVolume = (prefs.getDouble(_volumePrefKey) ?? 0.85).clamp(0.0, 1.0);
      await _channel.invokeMethod('setSoundEnabled', {'enabled': _soundEnabled});
      await _channel.invokeMethod('setSoundVolume', {'volume': _soundVolume});
    } catch (_) {}
    return _soundEnabled;
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    try {
      final prefs = await getPrefs();
      await prefs.setBool(_soundPrefKey, enabled);
      await _channel.invokeMethod('setSoundEnabled', {'enabled': enabled});
    } catch (_) {}
    if (enabled) {
      await playSound('toggle');
    }
  }

  static Future<void> setSoundVolume(double volume) async {
    _soundVolume = volume.clamp(0.0, 1.0);
    try {
      final prefs = await getPrefs();
      await prefs.setDouble(_volumePrefKey, _soundVolume);
      await _channel.invokeMethod('setSoundVolume', {'volume': _soundVolume});
    } catch (_) {}
  }

  static Future<void> setVibrationEnabled(bool enabled) async {
    _vibrationEnabled = enabled;
    try {
      final prefs = await getPrefs();
      await prefs.setBool(_vibPrefKey, enabled);
    } catch (_) {}
  }

  static Future<void> setAppLocale(String bcp47) async {
    try {
      await _channel.invokeMethod('setAppLocale', {'locale': bcp47});
    } catch (_) {}
  }

  static Future<void> vibrateOnly(String pattern) async {
    if (!_vibrationEnabled) return;
    try {
      await _channel.invokeMethod('vibratePattern', {'pattern': pattern});
    } catch (_) {
      if (pattern == 'tasbih_complete' || pattern == 'taqwa_shield' || pattern == 'victory') {
        await HapticFeedback.heavyImpact();
      } else {
        await HapticFeedback.lightImpact();
      }
    }
  }

  static Future<void> playSound([String type = 'click']) async {
    if (!_soundEnabled && !type.startsWith('notif_')) return;
    try {
      final ok = await _channel.invokeMethod<bool>('playSound', {'type': type});
      if (ok != true) {
        await SystemSound.play(SystemSoundType.click);
      }
    } catch (_) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  static Future<void> vibrate(String pattern, {bool withSound = true}) async {
    if (withSound && _soundEnabled && pattern != 'light' && pattern != 'heavy' && pattern != 'selection') {
      final soundType = pattern == 'tasbih_complete' || pattern == 'victory' || pattern == 'tasbih_milestone'
          ? 'complete'
          : pattern == 'taqwa_shield'
              ? 'qibla'
              : 'tasbih';
      unawaited(playSound(soundType));
    }
    try {
      await _channel.invokeMethod('vibratePattern', {'pattern': pattern});
    } catch (_) {
      if (pattern == 'taqwa_shield' || pattern == 'victory') {
        await HapticFeedback.heavyImpact();
      } else {
        await HapticFeedback.lightImpact();
      }
    }
  }

  static Future<bool> setScreenSecure(bool enabled) async {
    try {
      final res = await _channel.invokeMethod<bool>('setScreenSecure', {'enabled': enabled});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<double> getQiblaBearing({double lat = 23.8103, double lon = 90.4125}) async {
    try {
      final res = await _channel.invokeMethod<double>('getQiblaBearing', {
        'lat': lat,
        'lon': lon,
      });
      if (res != null) return res;
    } catch (_) {}
    const double kaabaLat = 21.422487;
    const double kaabaLon = 39.826206;
    final double lat1 = lat * math.pi / 180.0;
    final double lat2 = kaabaLat * math.pi / 180.0;
    final double dLon = (kaabaLon - lon) * math.pi / 180.0;
    final double y = math.sin(dLon);
    final double x = math.cos(lat1) * math.tan(lat2) - math.sin(lat1) * math.cos(dLon);
    return (math.atan2(y, x) * 180.0 / math.pi + 360.0) % 360.0;
  }

  static Future<Map<String, dynamic>> getCompassDiagnostics() async {
    try {
      final res = await _channel.invokeMethod<Map<dynamic, dynamic>>('getCompassDiagnostics');
      if (res != null) {
        return res.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return {'hasHardwareCompass': false, 'activeSensor': 'none', 'accuracy': 0, 'declinationDeg': 0.0};
  }

  static Future<bool> showLocalNotification(
    String title,
    String body, {
    String route = 'reminder_detail',
    String? channelId,
  }) async {
    try {
      final res = await _channel.invokeMethod<bool>('showLocalNotification', {
        'title': title,
        'body': body,
        'route': route,
        if (channelId != null) 'channelId': channelId,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> scheduleDailyReminder({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String route = 'reminder_detail',
    String? azanPath,
    String? channelId,
    String mode = 'full_azan',
    int dayOfWeek = 0,
  }) async {
    try {
      final res = await _channel.invokeMethod<bool>('scheduleDailyReminder', {
        'id': id,
        'hour': hour,
        'minute': minute,
        'title': title,
        'body': body,
        'route': route,
        if (azanPath != null && azanPath.isNotEmpty) 'azanPath': azanPath,
        if (channelId != null && channelId.isNotEmpty) 'channelId': channelId,
        'mode': mode,
        'dayOfWeek': dayOfWeek,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> detectCoarseLocation() async {
    try {
      final res = await _channel.invokeMethod<Map<dynamic, dynamic>>('detectCoarseLocation');
      if (res != null) {
        return res.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return {'granted': false, 'found': false, 'requested': false};
  }

  static Future<Map<String, dynamic>> getDeviceReliabilityInfo() async {
    try {
      final res = await _channel.invokeMethod<Map<dynamic, dynamic>>('getDeviceReliabilityInfo');
      if (res != null) {
        return res.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return {
      'sdkInt': 0,
      'manufacturer': 'Android',
      'model': 'Device',
      'notificationsEnabled': true,
      'ignoringBatteryOpt': false,
      'activeAlarms': 0,
    };
  }

  static Future<bool> openBatteryOptimizationSettings() async {
    try {
      final res = await _channel.invokeMethod<bool>('openBatteryOptimizationSettings');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openAppNotificationSettings() async {
    try {
      final res = await _channel.invokeMethod<bool>('openAppNotificationSettings');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openExternalUrl(String url) async {
    try {
      final res = await _channel.invokeMethod<bool>('openExternalUrl', {'url': url});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> sharePlainText(String text, {String subject = 'Qalbe Salim'}) async {
    try {
      final res = await _channel.invokeMethod<bool>('sharePlainText', {
        'text': text,
        'subject': subject,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> syncHomeWidget({
    required String brand,
    required String subtitle,
    required String nextLabel,
    required String nextName,
    required String nextTime,
    required String fajrL,
    required String fajrT,
    required String dhuhrL,
    required String dhuhrT,
    required String asrL,
    required String asrT,
    required String maghribL,
    required String maghribT,
    required String ishaL,
    required String ishaT,
  }) async {
    try {
      final res = await _channel.invokeMethod<bool>('syncHomeWidget', {
        'brand': brand,
        'subtitle': subtitle,
        'nextLabel': nextLabel,
        'nextName': nextName,
        'nextTime': nextTime,
        'fajrL': fajrL, 'fajrT': fajrT,
        'dhuhrL': dhuhrL, 'dhuhrT': dhuhrT,
        'asrL': asrL, 'asrT': asrT,
        'maghribL': maghribL, 'maghribT': maghribT,
        'ishaL': ishaL, 'ishaT': ishaT,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> pinHomeWidget({String type = 'full_prayer'}) async {
    try {
      final res = await _channel.invokeMethod<bool>('pinHomeWidget', {'type': type});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> clearAllQuranAudioCache() async {
    try {
      final res = await _channel.invokeMethod<bool>('quranClearAllCache');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> cancelReminder(int id) async {
    try {
      final res = await _channel.invokeMethod<bool>('cancelReminder', {'id': id});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<QalbeNotificationPayload?> getInitialNotificationPayload() async {
    try {
      final res = await _channel.invokeMethod<Map<dynamic, dynamic>>('getInitialNotificationPayload');
      if (res != null && res.isNotEmpty) {
        return QalbeNotificationPayload.fromMap(res);
      }
    } catch (_) {}
    return null;
  }

  static Stream<QalbeNotificationPayload> notificationTapStream() {
    return _notifTapChannel
        .receiveBroadcastStream()
        .where((ev) => ev is Map)
        .map((ev) => QalbeNotificationPayload.fromMap(ev as Map<dynamic, dynamic>))
        .handleError((_) {});
  }

  static Stream<double> compassAzimuthStream() {
    return _compassChannel
        .receiveBroadcastStream()
        .map((event) => (event as num).toDouble())
        .handleError((_) {});
  }
}
