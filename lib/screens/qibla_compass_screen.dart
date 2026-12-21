import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class _CityCoord {
  final String nameBn;
  final String regionBn;
  final double lat;
  final double lon;
  final double tz;

  const _CityCoord(this.nameBn, this.regionBn, this.lat, this.lon, this.tz);
}

const List<_CityCoord> _kCities = [
  _CityCoord('ঢাকা', 'বাংলাদেশ', 23.8103, 90.4125, 6.0),
  _CityCoord('চট্টগ্রাম', 'বাংলাদেশ', 22.3569, 91.7832, 6.0),
  _CityCoord('সিলেট', 'বাংলাদেশ', 24.8949, 91.8687, 6.0),
  _CityCoord('রাজশাহী', 'বাংলাদেশ', 24.3745, 88.6042, 6.0),
  _CityCoord('খুলনা', 'বাংলাদেশ', 22.8456, 89.5403, 6.0),
  _CityCoord('বরিশাল', 'বাংলাদেশ', 22.7010, 90.3535, 6.0),
  _CityCoord('রংপুর', 'বাংলাদেশ', 25.7439, 89.2752, 6.0),
  _CityCoord('ময়মনসিংহ', 'বাংলাদেশ', 24.7471, 90.4203, 6.0),
  _CityCoord('কুমিল্লা', 'বাংলাদেশ', 23.4607, 91.1809, 6.0),
  _CityCoord('কক্সবাজার', 'বাংলাদেশ', 21.4272, 92.0058, 6.0),
  _CityCoord('মক্কা মুকাররমা', 'সৌদি আরব', 21.4225, 39.8262, 3.0),
  _CityCoord('মদিনা মুনাওয়ারা', 'সৌদি আরব', 24.4672, 39.6112, 3.0),
  _CityCoord('রিয়াদ', 'সৌদি আরব', 24.7136, 46.6753, 3.0),
  _CityCoord('দুবাই', 'সংযুক্ত আরব আমিরাত', 25.2048, 55.2708, 4.0),
  _CityCoord('কুয়ালালামপুর', 'মালয়েশিয়া', 3.1390, 101.6869, 8.0),
  _CityCoord('সিঙ্গাপুর', 'সিঙ্গাপুর', 1.3521, 103.8198, 8.0),
  _CityCoord('লন্ডন', 'যুক্তরাজ্য', 51.5072, -0.1276, 0.0),
  _CityCoord('নিউ ইয়র্ক', 'যুক্তরাষ্ট্র', 40.7128, -74.0060, -5.0),
];

class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen>
    with SingleTickerProviderStateMixin {
  int _cityIdx = 0;
  double _qiblaBearing = 277.6;
  double _heading = 0.0;
  double _smoothedDialTurns = 0.0;
  bool _hasLiveSensor = false;
  bool _manualMode = false;
  bool _alignedNotified = false;
  bool _showSunGuide = false;

  String _activeSensor = 'detecting';
  int _accuracy = 0;
  double _declinationDeg = 0.0;

  StreamSubscription<double>? _sub;
  Timer? _diagTimer;

  @override
  void initState() {
    super.initState();
    _loadCityAndStart();
  }

  Future<void> _loadCityAndStart() async {
    final prefs = await QalbeNativeBridge.getPrefs();
    final savedIdx = (prefs.getInt('qalbe_qibla_city_idx') ?? 0).clamp(0, _kCities.length - 1);
    if (mounted) {
      setState(() => _cityIdx = savedIdx);
    }
    await _recalculateBearing();
    _startCompassStream();
    _refreshDiagnostics();
    _diagTimer = Timer.periodic(const Duration(seconds: 3), (_) => _refreshDiagnostics());
  }

  Future<void> _recalculateBearing() async {
    final city = _kCities[_cityIdx];
    final bearing = await QalbeNativeBridge.getQiblaBearing(lat: city.lat, lon: city.lon);
    if (!mounted) return;
    setState(() => _qiblaBearing = bearing);
  }

  Future<void> _refreshDiagnostics() async {
    final diag = await QalbeNativeBridge.getCompassDiagnostics();
    if (!mounted) return;
    setState(() {
      _activeSensor = (diag['activeSensor'] ?? 'none').toString();
      _accuracy = (diag['accuracy'] as num?)?.toInt() ?? 0;
      _declinationDeg = (diag['declinationDeg'] as num?)?.toDouble() ?? 0.0;
    });
  }

  void _startCompassStream() {
    _sub?.cancel();
    _sub = QalbeNativeBridge.compassAzimuthStream().listen((deg) {
      if (!mounted || _manualMode) return;
      _applyHeading(deg, fromSensor: true);
    });
  }

  void _applyHeading(double deg, {required bool fromSensor}) {
    final normalized = (deg % 360.0 + 360.0) % 360.0;
    final targetTurns = -normalized / 360.0;
    // Shortest-arc unwrapping so 359° -> 1° never spins backwards
    double delta = targetTurns - (_smoothedDialTurns % 1.0);
    if (delta > 0.5) delta -= 1.0;
    if (delta < -0.5) delta += 1.0;
    final nextTurns = _smoothedDialTurns + delta;

    final diff = _angularDiff(normalized, _qiblaBearing);
    final aligned = diff <= 6.0;
    if (aligned && !_alignedNotified) {
      _alignedNotified = true;
      QalbeNativeBridge.vibrate('taqwa_shield', withSound: true);
    } else if (!aligned && diff > 12.0) {
      _alignedNotified = false;
    }

    setState(() {
      if (fromSensor) _hasLiveSensor = true;
      _heading = normalized;
      _smoothedDialTurns = nextTurns;
    });
  }

  double _angularDiff(double a, double b) {
    final d = ((a - b).abs()) % 360.0;
    return d > 180.0 ? 360.0 - d : d;
  }

  double _signedDeltaToQibla() {
    double d = (_qiblaBearing - _heading) % 360.0;
    if (d > 180.0) d -= 360.0;
    if (d < -180.0) d += 360.0;
    return d;
  }

  /// 100% Offline Astronomical Sun Azimuth (0°=North, 90°=East, 180°=South, 270°=West)
  double? _computeSunAzimuthDeg() {
    final city = _kCities[_cityIdx];
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    final gamma = 2.0 * math.pi / 365.0 * (dayOfYear - 1);
    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));
    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma);

    final localMin = now.hour * 60.0 + now.minute + now.second / 60.0;
    final trueSolarTime = (localMin + eqTime + 4.0 * city.lon - 60.0 * city.tz) % 1440.0;
    final hourAngleDeg = (trueSolarTime / 4.0) - 180.0;
    final ha = hourAngleDeg * math.pi / 180.0;
    final lat = city.lat * math.pi / 180.0;

    final sinAlt = math.sin(lat) * math.sin(decl) + math.cos(lat) * math.cos(decl) * math.cos(ha);
    final alt = math.asin(sinAlt.clamp(-1.0, 1.0));
    if (alt <= 0.02) return null; // Nighttime (sun below horizon)

    final cosAz = ((math.sin(decl) - math.sin(lat) * math.sin(alt)) /
            (math.cos(lat) * math.cos(alt)))
        .clamp(-1.0, 1.0);
    double azDeg = math.acos(cosAz) * 180.0 / math.pi;
    if (hourAngleDeg > 0) {
      azDeg = 360.0 - azDeg;
    }
    return azDeg % 360.0;
  }

  String _sensorLabelBn() {
    if (_manualMode) return 'ম্যানুয়াল ও সূর্য মোড';
    switch (_activeSensor) {
      case 'rotation_vector':
        return 'অটো থ্রি-ডি সেন্সর (উচ্চ নির্ভুলতা)';
      case 'geomagnetic_rotation':
        return 'জিওম্যাগনেটিক অটো সেন্সর';
      case 'accel_mag':
        return 'ম্যাগনেটোমিটার + টিল্ট সেন্সর';
      case 'legacy_orientation':
        return 'অরিয়েন্টেশন সেন্সর সক্রিয়';
      default:
        return _hasLiveSensor ? 'অটো কম্পাস সক্রিয়' : 'সেন্সর খুঁজছে · ম্যানুয়াল সাপোর্ট';
    }
  }

  Future<void> _selectCity(int index) async {
    QalbeNativeBridge.playSound('click');
    final prefs = await QalbeNativeBridge.getPrefs();
    await prefs.setInt('qalbe_qibla_city_idx', index);
    if (!mounted) return;
    setState(() => _cityIdx = index);
    await _recalculateBearing();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _diagTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final city = _kCities[_cityIdx];
    final signedDelta = _signedDeltaToQibla();
    final absDelta = signedDelta.abs();
    final isAligned = absDelta <= 6.0;
    final sunAz = _computeSunAzimuthDeg();

    final String guidanceBn;
    if (isAligned) {
      guidanceBn = 'মাশাআল্লাহ! সঠিক ক্বিবলামুখী হয়েছেন';
    } else if (signedDelta > 0) {
      guidanceBn = 'ডানে ঘুরুন ${QalbeLocaleService.formatDigits(absDelta.round())}°';
    } else {
      guidanceBn = 'বামে ঘুরুন ${QalbeLocaleService.formatDigits(absDelta.round())}°';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.t('qibla_compass'),
          style: qalbeBnStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: QalbeLocaleService.tr('ক্যালিব্রেশন গাইড', 'Calibration Guide'),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              _showCalibrationDialog(context);
            },
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          // Top Status & City Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: QalbePalette.heroGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _hasLiveSensor && !_manualMode
                                ? Icons.sensors_rounded
                                : Icons.explore_rounded,
                            size: 15,
                            color: const Color(0xFF6EE7B7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _sensorLabelBn(),
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        QalbeNativeBridge.playSound('toggle');
                        setState(() => _manualMode = !_manualMode);
                      },
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _manualMode
                              ? QalbePalette.softGold
                              : Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          _manualMode ? 'অটো চালু করুন' : 'ম্যানুয়াল',
                          style: qalbeBnStyle(
                            color: _manualMode ? const Color(0xFF1F1300) : Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${city.nameBn}, ${city.regionBn}',
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'ক্বিবলার কোণ: ${QalbeLocaleService.formatDigits(_qiblaBearing.toStringAsFixed(1))}° · আপনার দিক: ${QalbeLocaleService.formatDigits(_heading.round())}°',
                            style: qalbeBnStyle(
                              color: const Color(0xFFCCFBF1),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _openCityPicker(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: QalbePalette.deepSapphire,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.location_city_rounded, size: 17),
                      label: Text(
                        'শহর',
                        style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Live Direction Guidance Pill
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isAligned
                  ? QalbePalette.emerald.withValues(alpha: isDark ? 0.28 : 0.14)
                  : (isDark ? QalbePalette.darkCard : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isAligned
                    ? QalbePalette.emerald
                    : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                width: isAligned ? 1.8 : 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isAligned
                      ? Icons.verified_rounded
                      : (signedDelta > 0
                          ? Icons.rotate_right_rounded
                          : Icons.rotate_left_rounded),
                  color: isAligned ? QalbePalette.emerald : QalbePalette.cyan,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    guidanceBn,
                    textAlign: TextAlign.center,
                    style: qalbeBnStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isAligned
                          ? (isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald)
                          : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Precision Interactive Compass Dial
          Center(
            child: GestureDetector(
              onHorizontalDragUpdate: (details) {
                if (!_manualMode && _hasLiveSensor) return;
                _applyHeading(_heading + details.delta.dx * 0.7, fromSensor: false);
              },
              child: SizedBox(
                width: 304,
                height: 304,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer Emerald Alignment Halo
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      width: 304,
                      height: 304,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (isAligned ? QalbePalette.emerald : QalbePalette.cyan)
                                .withValues(alpha: isAligned ? 0.36 : 0.14),
                            blurRadius: isAligned ? 28 : 16,
                            spreadRadius: isAligned ? 4 : 0,
                          ),
                        ],
                      ),
                    ),

                    // Fixed Top Phone Heading Indicator Triangle
                    Positioned(
                      top: 2,
                      child: Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 34,
                        color: isAligned ? QalbePalette.emerald : QalbePalette.gold,
                      ),
                    ),

                    // Rotating Compass Dial + Qibla Golden Needle + Sun Marker
                    AnimatedRotation(
                      turns: _smoothedDialTurns,
                      duration: const Duration(milliseconds: 110),
                      curve: Curves.easeOut,
                      child: CustomPaint(
                        size: const Size(276, 276),
                        painter: _QiblaDialPainter(
                          isDark: isDark,
                          qiblaBearing: _qiblaBearing,
                          isAligned: isAligned,
                          sunAzimuth: _showSunGuide ? sunAz : null,
                        ),
                      ),
                    ),

                    // Center Kaaba Jewel Hub
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isAligned
                            ? QalbePalette.primaryBtnGradient
                            : QalbePalette.sapphireGradient,
                        border: Border.all(
                          color: isAligned ? const Color(0xFFA7F3D0) : QalbePalette.softGold,
                          width: 2.4,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.mosque_rounded, color: Colors.white, size: 22),
                          const SizedBox(height: 1),
                          Text(
                            '${QalbeLocaleService.formatDigits(_heading.round())}°',
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Manual Slider (visible in manual mode or if phone has no magnetometer)
          if (_manualMode || !_hasLiveSensor)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              decoration: BoxDecoration(
                color: isDark ? QalbePalette.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tune_rounded, size: 18, color: QalbePalette.gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          !_hasLiveSensor
                              ? 'ফোনে ম্যাগনেটিক সেন্সর সাড়া দিচ্ছে না — ডায়াল ঘুরিয়ে বা সূর্য গাইড দিয়ে দিক ঠিক করুন'
                              : 'ম্যানুয়াল কম্পাস অ্যাডজাস্টমেন্ট (${QalbeLocaleService.formatDigits(_heading.round())}°)',
                          style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _heading,
                    min: 0,
                    max: 359,
                    activeColor: QalbePalette.emerald,
                    onChanged: (v) => _applyHeading(v, fromSensor: false),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),

          // Astronomical Sun-Bearing Qibla Backup Card (100% Offline)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? QalbePalette.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: QalbePalette.softGold.withValues(alpha: isDark ? 0.22 : 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.wb_sunny_rounded, color: QalbePalette.gold),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'সূর্য-ভিত্তিক অফলাইন ক্বিবলা ব্যাকআপ',
                            style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            sunAz != null
                                ? 'এখন সূর্যের দিক: ${QalbeLocaleService.formatDigits(sunAz.round())}° · সূর্যের চিহ্নটি সূর্যের দিকে ধরুন'
                                : 'এখন সূর্য অস্ত গেছে — দিনের বেলায় সূর্য চিহ্ন সক্রিয় থাকবে',
                            style: qalbeBnStyle(
                              fontSize: 12,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _showSunGuide,
                      activeTrackColor: QalbePalette.softGold,
                      onChanged: (v) {
                        QalbeNativeBridge.playSound('toggle');
                        setState(() => _showSunGuide = v);
                      },
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Icon(Icons.all_inclusive_rounded, size: 19, color: QalbePalette.cyan),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'সঠিক দিক পেতে ফোনটি বাতাসে ৮ (∞) আকৃতিতে ৩ বার ঘোরান এবং চুম্বক বা ধাতব কভার থেকে দূরে রাখুন। '
                        '${_declinationDeg != 0 ? '(True-North সংশোধন: ${_declinationDeg.toStringAsFixed(1)}°)' : ''}'
                        '${_accuracy > 0 ? ' · সেন্সর মান: ${QalbeLocaleService.formatDigits(_accuracy)}/৩' : ''}',
                        style: qalbeBnStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openCityPicker(BuildContext context) {
    QalbeNativeBridge.playSound('click');
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.62,
        maxChildSize: 0.85,
        builder: (_, controller) => ListView.builder(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: _kCities.length,
          itemBuilder: (_, i) {
            final c = _kCities[i];
            final selected = i == _cityIdx;
            return ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              selected: selected,
              leading: Icon(
                selected ? Icons.check_circle_rounded : Icons.location_on_outlined,
                color: selected ? QalbePalette.emerald : QalbePalette.cyan,
              ),
              title: Text(c.nameBn, style: qalbeBnStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(c.regionBn, style: qalbeBnStyle(fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                _selectCity(i);
              },
            );
          },
        ),
      ),
    );
  }

  void _showCalibrationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(QalbeLocaleService.tr('কম্পাস ক্যালিব্রেশন গাইড', 'Compass Calibration Guide'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
        content: Text(
          '১. ফোনটি হাতের তালুতে সমতলভাবে ধরুন।\n'
          '২. বাতাসে ইংরেজি 8 (∞) আকৃতিতে ৩-৪ বার ঘোরান।\n'
          '৩. লোহা, স্পিকার বা ম্যাগনেটিক ব্যাক কভার থাকলে খুলে নিন।\n'
          '৪. যদি আপনার ফোনে হার্ডওয়্যার ম্যাগনেটোমিটার না থাকে, তবে উপরের "সূর্য-ভিত্তিক ব্যাকআপ" চালু করে সূর্যের সাহায্যে ১০০% অফলাইনে ক্বিবলা বের করতে পারবেন।',
          style: qalbeBnStyle(fontSize: 13.5, height: 1.55),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(QalbeLocaleService.tr('বুঝেছি', 'Got it'), style: qalbeBnStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _QiblaDialPainter extends CustomPainter {
  final bool isDark;
  final double qiblaBearing;
  final bool isAligned;
  final double? sunAzimuth;

  const _QiblaDialPainter({
    required this.isDark,
    required this.qiblaBearing,
    required this.isAligned,
    required this.sunAzimuth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Dial Background
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? const [Color(0xFF102A36), Color(0xFF07161E)]
            : const [Color(0xFFFFFFFF), Color(0xFFEAF4F2)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    // Outer Ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = isAligned
          ? QalbePalette.emerald
          : (isDark ? const Color(0xFF264D5E) : const Color(0xFFBBD7D3));
    canvas.drawCircle(center, radius - 2, ringPaint);

    // Inner Subtle Guide Circle
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = (isDark ? Colors.white : QalbePalette.sapphire).withValues(alpha: 0.12);
    canvas.drawCircle(center, radius * 0.68, innerPaint);

    // Degree Ticks (every 5°)
    final tickPaint = Paint()..strokeCap = StrokeCap.round;
    for (int deg = 0; deg < 360; deg += 5) {
      final rad = (deg - 90) * math.pi / 180.0;
      final isMajor = deg % 90 == 0;
      final isMid = deg % 30 == 0;
      final len = isMajor ? 14.0 : (isMid ? 10.0 : 5.5);
      tickPaint
        ..strokeWidth = isMajor ? 2.4 : (isMid ? 1.6 : 1.0)
        ..color = deg == 0
            ? const Color(0xFFEF4444)
            : (isDark
                ? Colors.white.withValues(alpha: isMid ? 0.65 : 0.25)
                : QalbePalette.sapphire.withValues(alpha: isMid ? 0.65 : 0.24));
      final p1 = Offset(
        center.dx + (radius - 6) * math.cos(rad),
        center.dy + (radius - 6) * math.sin(rad),
      );
      final p2 = Offset(
        center.dx + (radius - 6 - len) * math.cos(rad),
        center.dy + (radius - 6 - len) * math.sin(rad),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Cardinal Labels (N / E / S / W)
    const cardinals = [
      (0.0, 'উত্তর', Color(0xFFEF4444)),
      (90.0, 'পূর্ব', Color(0xFF0891B2)),
      (180.0, 'দক্ষিণ', Color(0xFF64748B)),
      (270.0, 'পশ্চিম', Color(0xFF059669)),
    ];
    for (final item in cardinals) {
      final rad = (item.$1 - 90) * math.pi / 180.0;
      final pos = Offset(
        center.dx + (radius - 34) * math.cos(rad),
        center.dy + (radius - 34) * math.sin(rad),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: item.$2,
          style: TextStyle(
            color: item.$1 == 0
                ? item.$3
                : (isDark ? const Color(0xFFE2F1F0) : QalbePalette.sapphire),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // Sun Azimuth Marker (if enabled & daytime)
    if (sunAzimuth != null) {
      final sunRad = (sunAzimuth! - 90) * math.pi / 180.0;
      final sunPos = Offset(
        center.dx + (radius - 20) * math.cos(sunRad),
        center.dy + (radius - 20) * math.sin(sunRad),
      );
      canvas.drawCircle(sunPos, 9, Paint()..color = const Color(0xFFF59E0B));
      canvas.drawCircle(sunPos, 13, Paint()..color = const Color(0x44F59E0B));
    }

    // Golden Qibla Pointer Needle
    final qRad = (qiblaBearing - 90) * math.pi / 180.0;
    final tip = Offset(
      center.dx + (radius - 16) * math.cos(qRad),
      center.dy + (radius - 16) * math.sin(qRad),
    );
    final leftBase = Offset(
      center.dx + 12 * math.cos(qRad + math.pi / 2),
      center.dy + 12 * math.sin(qRad + math.pi / 2),
    );
    final rightBase = Offset(
      center.dx + 12 * math.cos(qRad - math.pi / 2),
      center.dy + 12 * math.sin(qRad - math.pi / 2),
    );

    final needlePath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(leftBase.dx, leftBase.dy)
      ..lineTo(rightBase.dx, rightBase.dy)
      ..close();
    canvas.drawPath(
      needlePath,
      Paint()
        ..shader = LinearGradient(
          colors: isAligned
              ? const [Color(0xFF10B981), Color(0xFF047857)]
              : const [Color(0xFFF59E0B), Color(0xFFD97706)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Kaaba Gold Square Badge near Qibla Tip
    final kaabaPos = Offset(
      center.dx + (radius - 48) * math.cos(qRad),
      center.dy + (radius - 48) * math.sin(qRad),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: kaabaPos, width: 22, height: 22),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF111827),
    );
    canvas.drawLine(
      Offset(kaabaPos.dx - 10, kaabaPos.dy - 4),
      Offset(kaabaPos.dx + 10, kaabaPos.dy - 4),
      Paint()
        ..color = const Color(0xFFFBBF24)
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.qiblaBearing != qiblaBearing ||
        oldDelegate.isAligned != isAligned ||
        oldDelegate.sunAzimuth != sunAzimuth;
  }
}
