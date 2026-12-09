import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class _CityCoord {
  final String nameBn;
  final double lat;
  final double lon;
  const _CityCoord(this.nameBn, this.lat, this.lon);
}

const List<_CityCoord> _kCities = [
  _CityCoord('ঢাকা', 23.8103, 90.4125),
  _CityCoord('চট্টগ্রাম', 22.3569, 91.7832),
  _CityCoord('সিলেট', 24.8949, 91.8687),
  _CityCoord('রাজশাহী', 24.3745, 88.6042),
  _CityCoord('খুলনা', 22.8456, 89.5403),
  _CityCoord('বরিশাল', 22.7010, 90.3535),
  _CityCoord('রংপুর', 25.7439, 89.2752),
  _CityCoord('ময়মনসিংহ', 24.7471, 90.4203),
  _CityCoord('কুমিল্লা', 23.4607, 91.1809),
  _CityCoord('কক্সবাজার', 21.4272, 92.0058),
  _CityCoord('কলকাতা', 22.5726, 88.3639),
  _CityCoord('রিয়াদ', 24.7136, 46.6753),
  _CityCoord('মদিনা', 24.5247, 39.5692),
  _CityCoord('লন্ডন', 51.5072, -0.1276),
];

class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen> {
  StreamSubscription<double>? _sub;
  _CityCoord _city = _kCities[0];
  double _qiblaBearing = 277.6;
  double _sensorHeading = 0.0;
  double _manualHeading = 0.0;
  bool _hasSensor = false;
  bool _manualMode = false;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _loadBearing();
    _startCompassStream();
  }

  void _startCompassStream() {
    _sub?.cancel();
    _sub = QalbeNativeBridge.compassAzimuthStream().listen(
      (deg) {
        if (!mounted || deg.isNaN || deg.isInfinite) return;
        setState(() {
          _sensorHeading = deg;
          _hasSensor = true;
        });
        _checkAlignmentFeedback();
      },
      onError: (_) {},
    );
  }

  Future<void> _loadBearing() async {
    final b = await QalbeNativeBridge.getQiblaBearing(lat: _city.lat, lon: _city.lon);
    if (!mounted) return;
    setState(() => _qiblaBearing = b);
  }

  double get _activeHeading => _manualMode ? _manualHeading : _sensorHeading;

  double get _deltaToQibla => (_qiblaBearing - _activeHeading + 540.0) % 360.0 - 180.0;

  void _checkAlignmentFeedback() {
    final aligned = _deltaToQibla.abs() <= 6.0;
    if (aligned && !_wasAligned) {
      _wasAligned = true;
      QalbeNativeBridge.vibrate('taqwa_shield');
    } else if (!aligned && _deltaToQibla.abs() > 12.0) {
      _wasAligned = false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final heading = _activeHeading;
    final delta = _deltaToQibla;
    final isAligned = delta.abs() <= 6.0;
    final dialAngleRad = -heading * math.pi / 180.0;
    final qiblaNeedleRad = (_qiblaBearing - heading) * math.pi / 180.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('কিবলা কম্পাস (১০০% অফলাইন)', style: qalbeBnStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            onPressed: () {
              QalbeNativeBridge.playSound('toggle');
              setState(() {
                _manualMode = !_manualMode;
                if (!_manualMode) _startCompassStream();
              });
            },
            icon: Icon(_manualMode ? Icons.sensors_rounded : Icons.tune_rounded),
            tooltip: _manualMode ? 'লাইভ সেন্সর চালু করুন' : 'ম্যানুয়াল ডায়াল',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: qalbeCardDecoration(isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'আপনার শহর (অফলাইন ক্যালকুলেশন)',
                          style: qalbeBnStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                          ),
                        ),
                        Text(
                          'কিবলা: ${toBnDigits(_qiblaBearing.toStringAsFixed(1))}°',
                          style: qalbeBnStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: QalbePalette.emerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _kCities.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final c = _kCities[idx];
                          final selected = c.nameBn == _city.nameBn;
                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              QalbeNativeBridge.vibrate('tasbih_tick');
                              setState(() => _city = c);
                              _loadBearing();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? QalbePalette.emerald
                                    : (isDark ? const Color(0xFF102447) : const Color(0xFFEAF3FC)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                c.nameBn,
                                style: qalbeBnStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : (isDark ? Colors.white : QalbePalette.deepSapphire),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isAligned
                      ? QalbePalette.primaryBtnGradient
                      : QalbePalette.sapphireGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isAligned ? Icons.verified_rounded : Icons.explore_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isAligned
                            ? 'মাশাআল্লাহ! আপনি এখন সঠিক কিবলামুখী আছেন (কাবা শরিফ)'
                            : delta > 0
                                ? 'ফোনটি ডানে ${toBnDigits(delta.abs().round())}° ঘোরান'
                                : 'ফোনটি বামে ${toBnDigits(delta.abs().round())}° ঘোরান',
                        style: qalbeBnStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: isAligned
                        ? [const Color(0xFF064E3B), const Color(0xFF06204A)]
                        : [const Color(0xFF0B3A75), const Color(0xFF040D1E)],
                  ),
                  border: Border.all(
                    color: isAligned ? QalbePalette.emerald : QalbePalette.brightCyan,
                    width: isAligned ? 4.5 : 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isAligned ? QalbePalette.emerald : QalbePalette.cyan)
                          .withValues(alpha: 0.35),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 6,
                      child: Icon(
                        Icons.arrow_drop_down_rounded,
                        color: isAligned ? const Color(0xFF6EE7B7) : Colors.amberAccent,
                        size: 28,
                      ),
                    ),
                    Transform.rotate(
                      angle: dialAngleRad,
                      child: SizedBox(
                        width: 230,
                        height: 230,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 8,
                              child: Text('উত্তর (N)',
                                  style: qalbeBnStyle(
                                      color: Colors.redAccent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ),
                            Positioned(
                              bottom: 8,
                              child: Text('দক্ষিণ (S)',
                                  style: qalbeBnStyle(color: Colors.white70, fontSize: 11)),
                            ),
                            Positioned(
                              right: 6,
                              child: Text('পূর্ব',
                                  style: qalbeBnStyle(color: Colors.white70, fontSize: 11)),
                            ),
                            Positioned(
                              left: 6,
                              child: Text('পশ্চিম',
                                  style: qalbeBnStyle(color: Colors.white70, fontSize: 11)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: qiblaNeedleRad,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: isAligned ? QalbePalette.emerald : const Color(0xFF10B981),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 20),
                          ),
                          Container(
                            width: 4,
                            height: 68,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFF34D399), Color(0xFF22D3EE)],
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 54),
                        ],
                      ),
                    ),
                    Container(
                      width: 68,
                      height: 68,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF061630),
                        shape: BoxShape.circle,
                        border: Border.all(color: QalbePalette.brightCyan, width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${toBnDigits(heading.round())}°',
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _manualMode ? 'ম্যানুয়াল' : (_hasSensor ? 'লাইভ' : 'অপেক্ষা'),
                            style: qalbeBnStyle(
                              color: _hasSensor && !_manualMode
                                  ? const Color(0xFF6EE7B7)
                                  : Colors.amberAccent,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: qalbeCardDecoration(isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _manualMode
                          ? 'ম্যানুয়াল কম্পাস ডায়াল চালু আছে'
                          : (_hasSensor
                              ? 'লাইভ ম্যাগনেটোমিটার সেন্সর সক্রিয়'
                              : 'সেন্সর খুঁজছে — নিচে ম্যানুয়াল ডায়াল ব্যবহার করুন'),
                      style: qalbeBnStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: heading.clamp(0.0, 359.0),
                      min: 0,
                      max: 359,
                      activeColor: QalbePalette.emerald,
                      onChanged: (val) {
                        setState(() {
                          _manualMode = true;
                          _manualHeading = val;
                        });
                        _checkAlignmentFeedback();
                      },
                    ),
                    Text(
                      'টিপস: ফোনটি সমতল রেখে ∞ (আট) আকৃতিতে ২–৩ বার ঘোরান। ফোনে সেন্সর না থাকলে উত্তর দিক ঠিক করে উপরের স্লাইডার ঘুরিয়ে ${_city.nameBn}-এর কিবলা (${toBnDigits(_qiblaBearing.toStringAsFixed(1))}°) দেখে নিন।',
                      style: qalbeBnStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
