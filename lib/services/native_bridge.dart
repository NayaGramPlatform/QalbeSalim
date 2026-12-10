import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QalbeNativeBridge {
  static const MethodChannel _channel = MethodChannel('org.nayagram.qalbesalim/native');
  static const EventChannel _compassChannel = EventChannel('org.nayagram.qalbesalim/compass');
  static const String _soundPrefKey = 'qalbe_sound_enabled';
  static bool _soundEnabled = true;
  static SharedPreferences? _cachedPrefs;

  static bool get isSoundEnabled => _soundEnabled;

  static Future<SharedPreferences> getPrefs() async {
    return _cachedPrefs ??= await SharedPreferences.getInstance();
  }

  static Future<bool> initSoundPref() async {
    try {
      final prefs = await getPrefs();
      _soundEnabled = prefs.getBool(_soundPrefKey) ?? true;
      await _channel.invokeMethod('setSoundEnabled', {'enabled': _soundEnabled});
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

  static Future<void> playSound([String type = 'click']) async {
    if (!_soundEnabled) return;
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
    if (withSound && _soundEnabled) {
      final soundType = pattern == 'tasbih_complete' || pattern == 'victory'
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

  static Future<bool> showLocalNotification(String title, String body) async {
    try {
      final res = await _channel.invokeMethod<bool>('showLocalNotification', {
        'title': title,
        'body': body,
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
  }) async {
    try {
      final res = await _channel.invokeMethod<bool>('scheduleDailyReminder', {
        'id': id,
        'hour': hour,
        'minute': minute,
        'title': title,
        'body': body,
      });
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

  static Stream<double> compassAzimuthStream() {
    return _compassChannel
        .receiveBroadcastStream()
        .map((event) => (event as num).toDouble())
        .handleError((_) {});
  }
}
