import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';

class QalbeNativeBridge {
  static const MethodChannel _channel = MethodChannel('org.nayagram.qalbesalim/native');
  static const EventChannel _compassChannel = EventChannel('org.nayagram.qalbesalim/compass');

  static Future<void> vibrate(String pattern) async {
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

  static Stream<double> compassAzimuthStream() {
    return _compassChannel
        .receiveBroadcastStream()
        .map((event) => (event as num).toDouble())
        .handleError((_) {});
  }
}
