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
    final d = toBnDigits(dt.day);
    final y = toBnDigits(dt.year);
    return '$wd, $d $mon $y';
  }

  String _formatLiveTime(DateTime dt) {
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hh = toBnDigits(h12.toString().padLeft(2, '0'));
    final mm = toBnDigits(dt.minute.toString().padLeft(2, '0'));
    final ss = toBnDigits(dt.second.toString().padLeft(2, '0'));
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
                        colors: [Color(0xFF0A2442), Color(0xFF0B3E5E), Color(0xFF0A5253)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFECFEFF), Color(0xFFECFDF5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF22D3EE).withValues(alpha: 0.35)
                      : const Color(0xFFBAE6FD),
                  width: 1.25,
                ),
                boxShadow: [
                  BoxShadow(
                    color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.28 : 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedIslamicPatternOverlay(
                      color: isDark ? const Color(0x1CFFFFFF) : const Color(0x140284C7),
                    ),
                  ),
                  // Soft Cyan / Emerald Atmospheric Orb Glow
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
                            (isDark ? const Color(0xFF67E8F9) : const Color(0xFF38BDF8))
                                .withValues(alpha: isDark ? 0.22 : 0.14),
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
    final badgeBg = isDark ? Colors.white.withValues(alpha: 0.16) : const Color(0xFFE0F2FE);
    final badgeBorder = isDark ? const Color(0xFFA5F3FC).withValues(alpha: 0.45) : const Color(0xFFBAE6FD);
    final badgeInk = isDark ? const Color(0xFFA5F3FC) : const Color(0xFF0369A1);
    final mainInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final subInk = isDark ? const Color(0xFFCCFBF1) : const Color(0xFF047857);

    return Column(
      key: key,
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
              color: badgeInk,
              fontSize: 10.8,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 21.5,
              fontWeight: FontWeight.w700,
              color: mainInk,
              height: 1.38,
            ),
          ),
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            QalbeLocaleService.t('greeting'),
            textAlign: TextAlign.center,
            maxLines: 1,
            style: qalbeBnStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w900,
              color: subInk,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _dot(true, isDark ? const Color(0xFFA5F3FC) : const Color(0xFF0284C7)),
            const SizedBox(width: 5),
            _dot(false, isDark ? Colors.white54 : const Color(0xFF94A3B8)),
          ],
        ),
      ],
    );
  }

  Widget _buildAsmaSlide(
    bool isDark, {
    required Key key,
    required AllahName activeName,
    required List<AllahName> batchNames,
  }) {
    final badgeBg = isDark ? Colors.white.withValues(alpha: 0.16) : const Color(0xFFE0F2FE);
    final badgeBorder = isDark ? Colors.white.withValues(alpha: 0.30) : const Color(0xFFBAE6FD);
    final badgeInk = isDark ? const Color(0xFFA5F3FC) : const Color(0xFF0369A1);
    final primaryInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final secondaryInk = isDark ? const Color(0xFFE0F2FE) : const Color(0xFF0F4C5C);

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
                '✦ ${QalbeLocaleService.t('asmaul_carousel_15_label')} (${toBnDigits((_asmaBatchIndex * 3) + _asmaStepInBatch + 1)}/${toBnDigits(15)})',
                style: qalbeBnStyle(
                  color: badgeInk,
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
                style: TextStyle(
                  fontSize: 25.5,
                  fontWeight: FontWeight.w800,
                  color: primaryInk,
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
                      fontSize: 15.8,
                      fontWeight: FontWeight.w900,
                      color: primaryInk,
                    ),
                  ),
                  Text(
                    activeName.displayMeaning,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: qalbeBnStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: secondaryInk,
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
                ? (isDark ? const Color(0xFF0284C7) : const Color(0xFF0284C7))
                : (isDark ? Colors.white.withValues(alpha: 0.12) : Colors.white);
            final chipBorder = active
                ? (isDark ? const Color(0xFF67E8F9) : const Color(0xFF0284C7))
                : (isDark ? Colors.white.withValues(alpha: 0.24) : const Color(0xFFCBD5E1));
            final chipInk = active
                ? Colors.white
                : (isDark ? Colors.white.withValues(alpha: 0.90) : const Color(0xFF0B2545));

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
                        fontWeight: active ? FontWeight.w800 : FontWeight.w700,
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
