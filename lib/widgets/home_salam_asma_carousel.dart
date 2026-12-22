import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/material.dart';
import '../data/asmaul_husna.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../screens/ramadan_calendar_screen.dart';
import '../screens/world_prayer_settings_screen.dart';

/// Animated Home Hero Carousel:
/// - Phase A (up to 12 seconds): Full, prominent Salam greeting with Arabic calligraphy
/// - Phase B (9 seconds): Smooth horizontal sliding showcase of 3 curated Names of Allah (3s each)
/// - Live Country-Aware Clock Strip: Real-time Period + HH:MM:SS AM/PM + City/Country + Gregorian & Hijri Dates
class HomeSalamAsmaCarousel extends StatefulWidget {
  final String iftarTimeFormatted;

  const HomeSalamAsmaCarousel({
    super.key,
    required this.iftarTimeFormatted,
  });

  @override
  State<HomeSalamAsmaCarousel> createState() => _HomeSalamAsmaCarouselState();
}

class _HomeSalamAsmaCarouselState extends State<HomeSalamAsmaCarousel> {
  final ValueNotifier<DateTime> _clockNotifier = ValueNotifier<DateTime>(DateTime.now());
  Timer? _clockTimer;
  Timer? _carouselTimer;
  bool _showingSalam = true;
  int _asmaBatchIndex = 0; // 0..4 across 15 curated Names
  int _asmaStepInBatch = 0; // 0..2 inside the 9s batch
  int _tickInPhase = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _asmaBatchIndex = (now.hour * 3 + now.day) % 5;

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _clockNotifier.value = DateTime.now();
    });

    // 12s Salam -> 9s (3 curated Names of Allah, 3s each) -> smooth horizontal slide loop
    _carouselTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _tickInPhase++;
        if (_showingSalam) {
          if (_tickInPhase >= 12) {
            _showingSalam = false;
            _tickInPhase = 0;
            _asmaStepInBatch = 0;
          }
        } else {
          if (_tickInPhase >= 9) {
            _showingSalam = true;
            _tickInPhase = 0;
            _asmaBatchIndex = (_asmaBatchIndex + 1) % 5;
            _asmaStepInBatch = 0;
          } else {
            _asmaStepInBatch = (_tickInPhase ~/ 3).clamp(0, 2);
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _carouselTimer?.cancel();
    _clockNotifier.dispose();
    super.dispose();
  }

  static const List<int> _curated15Numbers = [1, 2, 3, 4, 5, 14, 17, 18, 19, 30, 46, 47, 48, 52, 68];

  List<AllahName> get _curated15Names {
    final list = <AllahName>[];
    for (final numId in _curated15Numbers) {
      final idx = (numId - 1).clamp(0, kAsmaulHusna.length - 1);
      list.add(kAsmaulHusna[idx]);
    }
    return list;
  }

  List<AllahName> get _currentBatchNames {
    final curated = _curated15Names;
    final start = (_asmaBatchIndex * 3) % curated.length;
    return List<AllahName>.generate(
      3,
      (i) => curated[(start + i) % curated.length],
    );
  }

  String _formatGregorianFull(DateTime dt) {
    final isBn = QalbeLocaleService.isBengali;
    const wdBn = ['সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার'];
    const wdEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const monBn = [
      'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
    ];
    const monEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final wd = isBn ? wdBn[(dt.weekday - 1) % 7] : wdEn[(dt.weekday - 1) % 7];
    final mon = isBn ? monBn[(dt.month - 1) % 12] : monEn[(dt.month - 1) % 12];
    final d = QalbeLocaleService.formatDigits(dt.day);
    final y = QalbeLocaleService.formatDigits(dt.year);
    return '$wd, $d $mon $y';
  }

  String _formatLiveTime(DateTime dt) {
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hh = QalbeLocaleService.formatDigits(h12.toString().padLeft(2, '0'));
    final mm = QalbeLocaleService.formatDigits(dt.minute.toString().padLeft(2, '0'));
    final ss = QalbeLocaleService.formatDigits(dt.second.toString().padLeft(2, '0'));
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    final period = qalbeTimePeriodLocalized(dt.hour, dt.minute);
    return '$period · $hh:$mm:$ss $amPm';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final batchNames = _currentBatchNames;
    final activeAllahName = batchNames[_asmaStepInBatch.clamp(0, 2)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Bright Serene Hero Carousel (12s Salam <-> 9s Asmaul Husna)
        GestureDetector(
          onTap: () {
            QalbeNativeBridge.playSound('click');
            setState(() {
              if (_showingSalam) {
                _showingSalam = false;
                _tickInPhase = 0;
                _asmaStepInBatch = 0;
              } else if (_asmaStepInBatch < 2) {
                _asmaStepInBatch++;
                _tickInPhase = _asmaStepInBatch * 3;
              } else {
                _showingSalam = true;
                _tickInPhase = 0;
                _asmaBatchIndex = (_asmaBatchIndex + 1) % 5;
                _asmaStepInBatch = 0;
              }
            });
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              constraints: const BoxConstraints(minHeight: 146),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                        colors: [Color(0xFF0A2A66), Color(0xFF0D47A1), Color(0xFF0284C7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.42),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D47A1).withValues(alpha: isDark ? 0.30 : 0.26),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: AnimatedIslamicPatternOverlay(
                      color: Color(0x44FFFFFF),
                    ),
                  ),
                  // Country-aware progressive twinkling white night stars (Maghrib+dusk -> Tahajjud peak -> vanishes by sunrise)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ValueListenableBuilder<int>(
                        valueListenable: GlobalPrayerService.notifier,
                        builder: (_, __, ___) => ValueListenableBuilder<DateTime>(
                          valueListenable: _clockNotifier,
                          builder: (_, __, ___) => _NightSkyStarsOverlay(
                            localNow: GlobalPrayerService.cityNow(DateTime.now()),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Soft Luminous Sky/Emerald Orb Glow
                  Positioned(
                    left: -34,
                    top: -34,
                    child: Container(
                      width: 126,
                      height: 126,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: isDark ? 0.14 : 0.22),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 520),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.32, 0.0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: _showingSalam
                          ? _buildSalamSlide(isDark, key: const ValueKey('salam_slide'))
                          : _buildAsmaSlide(
                              isDark,
                              key: ValueKey('asma_${_asmaBatchIndex}_$_asmaStepInBatch'),
                              activeName: activeAllahName,
                              batchNames: batchNames,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. Live Country Clock (Period + HH:MM:SS AM/PM) + City/Country + Gregorian & Hijri Dates + Iftar Pill
        ValueListenableBuilder<int>(
          valueListenable: GlobalPrayerService.notifier,
          builder: (_, __, ___) => ValueListenableBuilder<DateTime>(
            valueListenable: _clockNotifier,
            builder: (_, now, __) {
              final activeCity = GlobalPrayerService.currentCity;
              final localNow = GlobalPrayerService.cityNow(now);
              final gregorianFull = _formatGregorianFull(localNow);
              final hijriFull = computeHijriDateBn(localNow);
              final liveTime = _formatLiveTime(localNow);

              return Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: isDark ? QalbePalette.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? QalbePalette.darkBorder
                        : const Color(0xFFDCE7F0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Live ticking country clock badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0369A1) : const Color(0xFF0284C7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.schedule_rounded, color: Colors.white, size: 15),
                              const SizedBox(width: 6),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 192),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    liveTime,
                                    maxLines: 1,
                                    style: qalbeBnStyle(
                                      color: Colors.white,
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // City / Country selector chip
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              QalbeNativeBridge.playSound('click');
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()),
                              );
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? QalbePalette.royalBlue.withValues(alpha: 0.22)
                                    : const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.public_rounded,
                                    size: 14,
                                    color: isDark ? QalbePalette.brightCyan : const Color(0xFF0369A1),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          '${activeCity.displayName} · ${activeCity.utcShortLabel}',
                                          maxLines: 1,
                                          style: qalbeBnStyle(
                                            fontSize: 11.6,
                                            fontWeight: FontWeight.w800,
                                            color: isDark
                                                ? QalbePalette.brightCyan
                                                : const Color(0xFF0B2545),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 13.5,
                          color: QalbePalette.emerald,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            gregorianFull,
                            style: qalbeBnStyle(
                              fontSize: 12.6,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : const Color(0xFF0B2545),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.dark_mode_rounded,
                                size: 13.5,
                                color: isDark ? QalbePalette.brightViolet : const Color(0xFF0F766E),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  hijriFull,
                                  maxLines: 2,
                                  style: qalbeBnStyle(
                                    fontSize: 11.8,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? QalbePalette.darkMuted : const Color(0xFF334155),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            QalbeNativeBridge.playSound('click');
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RamadanCalendarScreen()),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? QalbePalette.violet.withValues(alpha: 0.24)
                                  : const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? QalbePalette.violet.withValues(alpha: 0.35)
                                    : const Color(0xFFA7F3D0),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.nights_stay_rounded,
                                  size: 14,
                                  color: isDark ? QalbePalette.brightViolet : const Color(0xFF047857),
                                ),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 138),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${QalbeLocaleService.t('prayer_iftar')} ${widget.iftarTimeFormatted}',
                                      maxLines: 1,
                                      style: qalbeBnStyle(
                                        fontSize: 11.2,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? QalbePalette.brightViolet
                                            : const Color(0xFF065F46),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSalamSlide(bool isDark, {required Key key}) {
    final badgeBg = Colors.white.withValues(alpha: 0.20);
    final badgeBorder = Colors.white.withValues(alpha: 0.38);

    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: badgeBorder),
            ),
            child: Text(
              '✨ ${QalbeLocaleService.t('salam_badge')}',
              style: qalbeBnStyle(
                color: Colors.white,
                fontSize: 10.8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.42,
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            QalbeLocaleService.t('greeting'),
            textAlign: TextAlign.center,
            maxLines: 2,
            softWrap: true,
            style: qalbeBnStyle(
              fontSize: 15.6,
              height: 1.34,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFF0FDFA),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot(true, Colors.white),
              const SizedBox(width: 5),
              _dot(false, Colors.white.withValues(alpha: 0.45)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAsmaSlide(
    bool isDark, {
    required Key key,
    required AllahName activeName,
    required List<AllahName> batchNames,
  }) {
    final badgeBg = Colors.white.withValues(alpha: 0.20);
    final badgeBorder = Colors.white.withValues(alpha: 0.36);

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: badgeBorder),
              ),
              child: Text(
                '✦ ${QalbeLocaleService.t('asmaul_carousel_15_label')} (${QalbeLocaleService.formatDigits((_asmaBatchIndex * 3) + _asmaStepInBatch + 1)}/${QalbeLocaleService.formatDigits(15)})',
                style: qalbeBnStyle(
                  color: Colors.white,
                  fontSize: 10.6,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                activeName.arabic,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 25.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeName.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: qalbeBnStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    activeName.displayMeaning,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: qalbeBnStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFECFEFF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: List.generate(batchNames.length, (i) {
            final item = batchNames[i];
            final active = i == _asmaStepInBatch;
            final chipBg = active
                ? Colors.white
                : Colors.white.withValues(alpha: 0.18);
            final chipBorder = active
                ? Colors.white
                : Colors.white.withValues(alpha: 0.34);
            final chipInk = active
                ? const Color(0xFF0369A1)
                : Colors.white;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _asmaStepInBatch = i;
                    _tickInPhase = i * 3;
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(right: i < batchNames.length - 1 ? 6 : 0),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: chipBorder,
                      width: active ? 1.3 : 1.0,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${item.arabic} · ${item.displayName}',
                      maxLines: 1,
                      style: qalbeBnStyle(
                        fontSize: 11.2,
                        fontWeight: active ? FontWeight.w900 : FontWeight.w700,
                        color: chipInk,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _dot(bool active, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: active ? 20 : 7,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}


/// Country-aware progressive white twinkling starfield for the blue Salam Hero Card.
/// Dynamically computes night progression from the selected city/country's own Maghrib -> Sunrise:
///   • Daytime / early dusk (<14% of night): 0 stars
///   • ~14% (BD ~7:15 PM):  5 gentle white stars fade in
///   • ~38% (BD ~10:25 PM): 10 twinkling stars
///   • ~56% (BD ~12:45 AM): 16 stars
///   • ~71% (BD ~2:45 AM):  22 stars
///   • ~82% (BD ~4:18 AM):  30 sparkling pre-Fajr stars (serene, not overcrowded)
///   • ~97% -> 100% (BD ~6:30 AM -> Sunrise): smoothly fades out and vanishes
class _NightSkyStarsOverlay extends StatefulWidget {
  final DateTime localNow;

  const _NightSkyStarsOverlay({required this.localNow});

  @override
  State<_NightSkyStarsOverlay> createState() => _NightSkyStarsOverlayState();
}

class _NightSkyStarsOverlayState extends State<_NightSkyStarsOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkleCtrl;

  // 30 balanced, hand-spaced deterministic coordinates across the card (avoiding center Salam text clutter)
  static const List<List<double>> _stars = [
    // Tier 1 (5 stars — ~7:15 PM BD / 14% of night)
    [0.09, 0.19, 2.3, 0.2],
    [0.88, 0.18, 2.6, 1.4],
    [0.24, 0.13, 1.7, 2.8],
    [0.76, 0.22, 1.9, 4.1],
    [0.93, 0.68, 2.2, 5.2],
    // Tier 2 (+5 -> 10 stars — ~10:25 PM BD / 38% of night)
    [0.05, 0.44, 1.8, 0.9],
    [0.18, 0.80, 2.1, 2.3],
    [0.64, 0.12, 1.6, 3.6],
    [0.82, 0.83, 2.0, 4.8],
    [0.37, 0.11, 1.5, 5.9],
    // Tier 3 (+6 -> 16 stars — ~12:45 AM BD / 56% of night)
    [0.14, 0.31, 1.4, 0.5],
    [0.49, 0.09, 1.7, 1.9],
    [0.71, 0.86, 1.8, 3.1],
    [0.95, 0.42, 1.6, 4.4],
    [0.30, 0.87, 1.5, 5.4],
    [0.08, 0.72, 1.9, 1.1],
    // Tier 4 (+6 -> 22 stars — ~2:45 AM BD / 71% of night)
    [0.57, 0.18, 1.4, 2.6],
    [0.84, 0.36, 1.5, 3.9],
    [0.42, 0.89, 1.7, 5.0],
    [0.12, 0.58, 1.3, 0.7],
    [0.91, 0.55, 1.4, 2.1],
    [0.21, 0.23, 1.5, 4.6],
    // Tier 5 (+8 -> 30 stars — ~4:18 AM BD / 82% of night, serene pre-Fajr sparkle)
    [0.66, 0.29, 1.3, 1.5],
    [0.53, 0.87, 1.4, 2.9],
    [0.04, 0.25, 1.5, 3.4],
    [0.78, 0.11, 1.6, 4.9],
    [0.33, 0.22, 1.2, 5.7],
    [0.87, 0.74, 1.3, 0.3],
    [0.25, 0.74, 1.2, 1.8],
    [0.62, 0.82, 1.4, 3.2],
  ];

  @override
  void initState() {
    super.initState();
    _twinkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduceMotion) _twinkleCtrl.repeat();
    });
  }

  @override
  void dispose() {
    _twinkleCtrl.dispose();
    super.dispose();
  }

  /// Returns (targetStarCount, globalFadeOpacity) based on selected country's actual Maghrib -> Sunrise night progress.
  static (int, double) _computeNightSkyState(DateTime localNow) {
    final todaySched = computeFullDaySchedule(localNow);
    final maghribToday = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      todaySched.maghrib.hour,
      todaySched.maghrib.minute,
    );
    final sunriseToday = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      todaySched.sunrise.hour,
      todaySched.sunrise.minute,
    );

    DateTime nightStart;
    DateTime nightEnd;
    if (!localNow.isBefore(maghribToday)) {
      final tomorrow = localNow.add(const Duration(days: 1));
      final tomSched = computeFullDaySchedule(tomorrow);
      nightStart = maghribToday;
      nightEnd = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        tomSched.sunrise.hour,
        tomSched.sunrise.minute,
      );
    } else if (localNow.isBefore(sunriseToday)) {
      final yesterday = localNow.subtract(const Duration(days: 1));
      final yestSched = computeFullDaySchedule(yesterday);
      nightStart = DateTime(
        yesterday.year,
        yesterday.month,
        yesterday.day,
        yestSched.maghrib.hour,
        yestSched.maghrib.minute,
      );
      nightEnd = sunriseToday;
    } else {
      // Daytime: completely clear sky
      return (0, 0.0);
    }

    final totalMins = nightEnd.difference(nightStart).inMinutes.toDouble();
    if (totalMins <= 60.0) return (0, 0.0);
    final elapsedMins = localNow.difference(nightStart).inSeconds / 60.0;
    final p = (elapsedMins / totalMins).clamp(0.0, 1.0);

    // Before ~13% of night (BD ~7:05 PM), sky is still bright dusk
    if (p < 0.13) return (0, 0.0);

    // Fade in gently between 13% -> 17% (clearly glowing by ~7:15 PM BD), then fade out smoothly before sunrise (94% -> 99%)
    double fade = 1.0;
    if (p < 0.17) {
      fade = ((p - 0.13) / 0.04).clamp(0.0, 1.0);
    } else if (p > 0.94) {
      fade = ((0.99 - p) / 0.05).clamp(0.0, 1.0);
    }

    int count;
    if (p < 0.38) {
      // ~7:15 PM -> ~10:25 PM BD
      count = 5;
    } else if (p < 0.55) {
      // ~10:25 PM -> ~12:45 AM BD
      count = 10;
    } else if (p < 0.70) {
      // ~12:45 AM -> ~2:45 AM BD
      count = 16;
    } else if (p < 0.82) {
      // ~2:45 AM -> ~4:18 AM BD
      count = 22;
    } else {
      // ~4:18 AM -> ~6:30 AM BD (peak serene Tahajjud sky)
      count = 30;
    }
    return (count, fade);
  }

  @override
  Widget build(BuildContext context) {
    final (starCount, fade) = _computeNightSkyState(widget.localNow);
    if (starCount <= 0 || fade <= 0.01) return const SizedBox.shrink();

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _twinkleCtrl,
        builder: (_, __) => CustomPaint(
          painter: _NightStarsPainter(
            stars: _stars,
            visibleCount: starCount,
            globalFade: fade,
            phase: reduceMotion ? 0.0 : _twinkleCtrl.value * 2 * math.pi,
          ),
        ),
      ),
    );
  }
}

class _NightStarsPainter extends CustomPainter {
  final List<List<double>> stars;
  final int visibleCount;
  final double globalFade;
  final double phase;

  const _NightStarsPainter({
    required this.stars,
    required this.visibleCount,
    required this.globalFade,
    required this.phase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final limit = math.min(visibleCount, stars.length);
    for (int i = 0; i < limit; i++) {
      final s = stars[i];
      final cx = s[0] * size.width;
      final cy = s[1] * size.height;
      final baseR = s[2];
      final offset = s[3];

      // Individual calm sparkling wave (never harsh flashing)
      final wave = 0.5 + 0.5 * math.sin(phase + offset);
      final alpha = (0.36 + 0.62 * wave) * globalFade;
      final radius = baseR * (0.82 + 0.34 * wave);

      // Soft ambient white glow halo
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: (alpha * 0.32).clamp(0.0, 1.0))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.8);
      canvas.drawCircle(Offset(cx, cy), radius * 1.9, glowPaint);

      // Bright white pinpoint core
      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(cx, cy), radius * 0.85, corePaint);

      // Delicate 4-point sparkle cross on brighter stars
      if (baseR >= 1.75) {
        final rayLen = radius * 2.55;
        final rayPaint = Paint()
          ..color = Colors.white.withValues(alpha: (alpha * 0.85).clamp(0.0, 1.0))
          ..strokeWidth = 0.85
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(cx - rayLen, cy), Offset(cx + rayLen, cy), rayPaint);
        canvas.drawLine(Offset(cx, cy - rayLen), Offset(cx, cy + rayLen), rayPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NightStarsPainter old) =>
      old.visibleCount != visibleCount ||
      old.globalFade != globalFade ||
      old.phase != phase;
}
