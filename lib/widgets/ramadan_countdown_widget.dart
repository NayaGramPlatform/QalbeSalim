import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/ramadan_calendar_screen.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import 'islamic_pattern.dart';

class LiveRamadanCountdownBanner extends StatefulWidget {
  final bool compact;
  final bool allowNavigate;

  const LiveRamadanCountdownBanner({
    super.key,
    this.compact = false,
    this.allowNavigate = true,
  });

  @override
  State<LiveRamadanCountdownBanner> createState() => _LiveRamadanCountdownBannerState();
}

class _LiveRamadanCountdownBannerState extends State<LiveRamadanCountdownBanner> {
  final ValueNotifier<DateTime> _tick = ValueNotifier<DateTime>(GlobalPrayerService.cityNow());
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _tick.value = GlobalPrayerService.cityNow();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tick.dispose();
    super.dispose();
  }

  DateTime _nextGregorianForHijriMonthDay(DateTime now, int targetMonth, int targetDay) {
    final today = DateTime(now.year, now.month, now.day);
    for (int i = 0; i <= 380; i++) {
      final candidate = today.add(Duration(days: i));
      final h = computeHijriParts(candidate, dayOffset: 0);
      if (h.month == targetMonth && h.day == targetDay) {
        return candidate;
      }
    }
    return today.add(const Duration(days: 354));
  }

  String _formatDateLabel(DateTime dt, bool isBn) {
    const monBn = [
      'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
    ];
    const monEn = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = isBn ? monBn[dt.month - 1] : monEn[dt.month - 1];
    return '${QalbeLocaleService.formatDigits(dt.day)} $m ${QalbeLocaleService.formatDigits(dt.year)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;
    final primaryInk = Colors.white;
    final secondaryInk = const Color(0xFFECFEFF);
    final tertiaryInk = const Color(0xFFE0F2FE);
    final surfaceBorder = Colors.white.withValues(alpha: isDark ? 0.22 : 0.35);

    return ValueListenableBuilder<int>(
      valueListenable: GlobalPrayerService.notifier,
      builder: (_, __, ___) => ValueListenableBuilder<DateTime>(
        valueListenable: _tick,
        builder: (_, now, __) {
          final regionalOffset = GlobalPrayerService.isSouthAsiaCity ? -1 : 0;
          final todayH = computeHijriParts(now, dayOffset: regionalOffset);
          final inRamadan = todayH.month == 9;

          DateTime findTarget(int m, int d) {
            final today = DateTime(now.year, now.month, now.day);
            for (int i = 0; i <= 380; i++) {
              final cand = today.add(Duration(days: i));
              final h = computeHijriParts(cand, dayOffset: regionalOffset);
              if (h.month == m && h.day == d) return cand;
            }
            return _nextGregorianForHijriMonthDay(now, m, d);
          }

          final targetDate = inRamadan ? findTarget(10, 1) : findTarget(9, 1);
          final targetH = computeHijriParts(targetDate, dayOffset: regionalOffset);
          final meTarget = _nextGregorianForHijriMonthDay(now, inRamadan ? 10 : 9, 1);
          final bdTarget = meTarget.add(const Duration(days: 1));
          final diff = targetDate.isAfter(now) ? targetDate.difference(now) : Duration.zero;
          final days = diff.inDays;
          final hours = diff.inHours % 24;
          final mins = diff.inMinutes % 60;
          final secs = diff.inSeconds % 60;

          final card = ClipRRect(
            borderRadius: BorderRadius.circular(widget.compact ? 18 : 22),
            child: Container(
              padding: EdgeInsets.all(widget.compact ? 13 : 16),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0A2A66), Color(0xFF0D47A1), Color(0xFF0284C7)],
                      )
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
                      ),
                border: Border.all(color: surfaceBorder, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D47A1).withValues(alpha: isDark ? 0.30 : 0.26),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedIslamicPatternOverlay(
                      color: const Color(0x34FFFFFF),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: widget.compact ? 34 : 38,
                            height: widget.compact ? 34 : 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.34)),
                            ),
                            child: const Icon(Icons.nights_stay_rounded, color: Colors.white, size: 19),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  inRamadan
                                      ? QalbeLocaleService.tr(
                                          'মাহে রমজান চলছে · ${QalbeLocaleService.formatDigits(todayH.day)} রমজান',
                                          'Ramadan Mubarak · Day ${todayH.day}',
                                        )
                                      : QalbeLocaleService.tr(
                                          'মাহে রমজানের রিয়েল-টাইম কাউন্টডাউন',
                                          'Live Ramadan Countdown',
                                        ),
                                  style: qalbeBnStyle(
                                    color: primaryInk,
                                    fontSize: widget.compact ? 13 : 14.2,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  inRamadan
                                      ? QalbeLocaleService.tr(
                                          'সম্ভাব্য ঈদ (${_formatDateLabel(targetDate, isBn)}) · চাঁদ দেখার ওপর নির্ভরশীল',
                                          'Est. Eid (${_formatDateLabel(targetDate, isBn)}) · Subject to moon sighting',
                                        )
                                      : QalbeLocaleService.tr(
                                          '${GlobalPrayerService.currentCity.displayName}: সম্ভাব্য ${_formatDateLabel(targetDate, isBn)} (১ রমজান ${QalbeLocaleService.formatDigits(targetH.year)})',
                                          '${GlobalPrayerService.currentCity.displayName}: Est. ${_formatDateLabel(targetDate, isBn)} (1 Ramadan ${targetH.year})',
                                        ),
                                  style: qalbeBnStyle(
                                    color: secondaryInk,
                                    fontSize: 10.8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  QalbeLocaleService.tr(
                                    'মধ্যপ্রাচ্য: ${_formatDateLabel(meTarget, true)} · বাংলাদেশ: ${_formatDateLabel(bdTarget, true)} (চাঁদ দেখার ওপর নির্ভরশীল)',
                                    'Middle East: ${_formatDateLabel(meTarget, false)} · Bangladesh: ${_formatDateLabel(bdTarget, false)} (Moon sighting)',
                                  ),
                                  style: qalbeBnStyle(
                                    color: tertiaryInk,
                                    fontSize: 9.8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.40),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF86EFAC),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  QalbeLocaleService.tr('লাইভ', 'LIVE'),
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _unitBox(isDark, QalbeLocaleService.formatDigits(days), QalbeLocaleService.tr('দিন', 'Days')),
                          const SizedBox(width: 7),
                          _unitBox(isDark, QalbeLocaleService.formatDigits(hours.toString().padLeft(2, '0')), QalbeLocaleService.tr('ঘণ্টা', 'Hours')),
                          const SizedBox(width: 7),
                          _unitBox(isDark, QalbeLocaleService.formatDigits(mins.toString().padLeft(2, '0')), QalbeLocaleService.tr('মিনিট', 'Mins')),
                          const SizedBox(width: 7),
                          _unitBox(isDark, QalbeLocaleService.formatDigits(secs.toString().padLeft(2, '0')), QalbeLocaleService.tr('সেকেন্ড', 'Secs')),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

          if (!widget.allowNavigate) return card;
          return InkWell(
            borderRadius: BorderRadius.circular(widget.compact ? 18 : 22),
            onTap: () {
              QalbeNativeBridge.playSound('click');
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RamadanCalendarScreen()),
              );
            },
            child: card,
          );
        },
      ),
    );
  }

  Widget _unitBox(bool isDark, String val, String label) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: widget.compact ? 7 : 9, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.94),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.85),
          ),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                val,
                style: qalbeBnStyle(
                  color: isDark ? Colors.white : const Color(0xFF0D47A1),
                  fontSize: widget.compact ? 17.5 : 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: qalbeBnStyle(
                color: isDark ? const Color(0xFFE0F2FE) : const Color(0xFF0284C7),
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
