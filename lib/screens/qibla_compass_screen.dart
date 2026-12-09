import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class QiblaCity {
  final String nameBn;
  final double lat;
  final double lon;
  const QiblaCity(this.nameBn, this.lat, this.lon);
}

const List<QiblaCity> kOfflineCities = [
  QiblaCity('ঢাকা', 23.8103, 90.4125),
  QiblaCity('চট্টগ্রাম', 22.3569, 91.7832),
  QiblaCity('সিলেট', 24.8949, 91.8687),
  QiblaCity('খুলনা', 22.8456, 89.5403),
  QiblaCity('রাজশাহী', 24.3745, 88.6042),
  QiblaCity('রংপুর', 25.7439, 89.2752),
  QiblaCity('বরিশাল', 22.7010, 90.3535),
  QiblaCity('লন্ডন', 51.5074, -0.1278),
  QiblaCity('নিউ ইয়র্ক', 40.7128, -74.0060),
];

class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen> {
  QiblaCity _city = kOfflineCities.first;
  double _qiblaBearing = 277.6;
  double _deviceAzimuth = 0.0;
  bool _hasLiveSensor = false;
  StreamSubscription<double>? _sub;

  @override
  void initState() {
    super.initState();
    _loadBearing();
    _sub = QalbeNativeBridge.compassAzimuthStream().listen((deg) {
      if (!mounted) return;
      setState(() {
        _deviceAzimuth = deg;
        _hasLiveSensor = true;
      });
    });
  }

  Future<void> _loadBearing() async {
    final b = await QalbeNativeBridge.getQiblaBearing(lat: _city.lat, lon: _city.lon);
    if (!mounted) return;
    setState(() => _qiblaBearing = b);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final relativeAngle = (_qiblaBearing - _deviceAzimuth + 360) % 360;
    final aligned = relativeAngle < 8 || relativeAngle > 352;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: QalbePalette.shieldBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.12)),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'কিবলা কম্পাস (১০০% অফলাইন)',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Native Java SensorManager · পবিত্র কাবা শরীফ',
                            style: TextStyle(color: Color(0xFF93C5FD), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: kOfflineCities.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final c = kOfflineCities[idx];
                    final selected = c.nameBn == _city.nameBn;
                    return GestureDetector(
                      onTap: () {
                        QalbeNativeBridge.vibrate('tasbih_tick');
                        setState(() => _city = c);
                        _loadBearing();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: selected ? QalbePalette.primaryBtnGradient : null,
                          color: selected ? null : Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? QalbePalette.brightCyan : Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          c.nameBn,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Spacer(),
              Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      aligned
                          ? QalbePalette.emerald.withValues(alpha: 0.35)
                          : QalbePalette.royalBlue.withValues(alpha: 0.25),
                      const Color(0xFF061630),
                    ],
                  ),
                  border: Border.all(
                    color: aligned ? const Color(0xFF34D399) : QalbePalette.brightCyan,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (aligned ? QalbePalette.emerald : QalbePalette.cyan).withValues(alpha: 0.35),
                      blurRadius: 32,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: -_deviceAzimuth * math.pi / 180.0,
                      child: const SizedBox(
                        width: 248,
                        height: 248,
                        child: Stack(
                          children: [
                            Align(
                              alignment: Alignment.topCenter,
                              child: Text('উ', style: TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w800, fontSize: 16)),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Text('দ', style: TextStyle(color: Colors.white60, fontWeight: FontWeight.w700)),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text('পূ', style: TextStyle(color: Colors.white60, fontWeight: FontWeight.w700)),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('প', style: TextStyle(color: Colors.white60, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: relativeAngle * math.pi / 180.0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: QalbePalette.primaryBtnGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: QalbePalette.brightCyan.withValues(alpha: 0.55),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 22),
                          ),
                          Container(
                            width: 5,
                            height: 76,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFF34D399), Color(0xFF22D3EE)],
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 58),
                        ],
                      ),
                    ),
                    Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                ),
                child: Column(
                  children: [
                    Text(
                      aligned ? 'আলহামদুলিল্লাহ! কিবলার দিক মিলেছে' : '${_city.nameBn} থেকে কাবা শরীফের কোণ',
                      style: TextStyle(
                        color: aligned ? const Color(0xFF34D399) : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${toBnDigits(_qiblaBearing.toStringAsFixed(1))}° (উত্তর থেকে ঘড়ির কাঁটার দিকে)',
                      style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _hasLiveSensor
                          ? 'লাইভ সেন্সর সক্রিয় · বর্তমান মুখ: ${toBnDigits(_deviceAzimuth.toStringAsFixed(0))}°'
                          : 'ফোনটি সমতলে ধরে ৮-আকৃতিতে হালকা ঘোরান (অথবা উপরের কোণ অনুসরণ করুন)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
