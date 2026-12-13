import 'dart:async';
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/global_prayer_service.dart';
import '../theme/qalbe_theme.dart';
import 'world_prayer_settings_screen.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';

class RamadanCalendarScreen extends StatefulWidget {
  const RamadanCalendarScreen({super.key});

  @override
  State<RamadanCalendarScreen> createState() => _RamadanCalendarScreenState();
}

class _RamadanCalendarScreenState extends State<RamadanCalendarScreen> {
  final ValueNotifier<DateTime> _nowNotifier = ValueNotifier<DateTime>(DateTime.now());
  Timer? _timer;
  int _tab = 0; // 0 = Ramadan Sehri/Iftar, 1 = Hijri Calendar & Sacred Days

  static const _sacredDays = [
    ('১০ মুহাররম', 'পবিত্র আশুরা', 'নফল রোজা (৯-১০ বা ১০-১১ মুহাররম) ও তওবা-ইস্তেগফার'),
    ('১২ রবিউল আউয়াল', 'সীরাতুন নবী ﷺ স্মরণ', 'দরূদ শরীফ পাঠ ও রাসূলুল্লাহ ﷺ-এর জীবনাদর্শ অধ্যয়ন'),
    ('২৭ রজব', 'ইসরা ও মেরাজ স্মরণ', 'পাঁচ ওয়াক্ত নামাজের গুরুত্ব ও কৃতজ্ঞতা'),
    ('১৫ শাবান', 'শবে বরাত (নিসফে শাবান)', 'তওবা, দুআ, ক্ষমা প্রার্থনা ও হিংসা-বিদ্বেষ ত্যাগ'),
    ('১ রমজান', 'পবিত্র মাহে রমজান শুরু', 'ফরজ সিয়াম, তারাবিহ, কুরআন তিলাওয়াত ও দান-সদকা'),
    ('২১–২৯ রমজান (বেজোড় রাত)', 'লাইলাতুল কদর অন্বেষণ', 'এক হাজার মাসের চেয়েও উত্তম রাত (সূরা কদর ৯৭:৩)'),
    ('১ শাওয়াল', 'ঈদুল ফিতর ও ফিতরা', 'সদকাতুল ফিতর আদায় ও শাওয়ালের ৬ নফল রোজা'),
    ('৯ জিলহজ', 'আরাফার দিন', 'নফল রোজায় বিগত ও আগামী ১ বছরের গুনাহ মাফ (সহীহ মুসলিম)'),
    ('১০ জিলহজ', 'ঈদুল আযহা ও কুরবানি', 'তাকবীরে তাশরীক ও আল্লাহর সন্তুষ্টির জন্য কুরবানি'),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _nowNotifier.value = DateTime.now();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nowNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<int>(
      valueListenable: GlobalPrayerService.notifier,
      builder: (_, __, ___) {
        final today = GlobalPrayerService.cityNow();
        final todaySchedule = computeFullDaySchedule(today);
        final hijri = computeHijriDateBn(today);
        return Scaffold(
      appBar: AppBar(
        title: Text(
          '${QalbeLocaleService.t('ramadan_mode')} · ${GlobalPrayerService.currentCity.displayName}',
          style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
        ),
        actions: [
          IconButton(
            tooltip: 'শহর ও হিজরি তারিখ সমন্বয়',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()),
              );
            },
            icon: const Icon(Icons.public_rounded, color: QalbePalette.royalBlue),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Ramadan Hero Card
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: IslamicGeometricPainter(color: Color(0x18FFFFFF)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            hijri,
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ValueListenableBuilder<DateTime>(
                          valueListenable: _nowNotifier,
                          builder: (_, now, __) {
                            final sched = computeFullDaySchedule(now);
                            final sehriDt = DateTime(
                              now.year,
                              now.month,
                              now.day,
                              sched.sehriEnd.hour,
                              sched.sehriEnd.minute,
                            );
                            final iftarDt = DateTime(
                              now.year,
                              now.month,
                              now.day,
                              sched.maghrib.hour,
                              sched.maghrib.minute,
                            );
                            String label;
                            Duration rem;
                            if (now.isBefore(sehriDt)) {
                              label = 'সাহরি শেষ হতে বাকি';
                              rem = sehriDt.difference(now);
                            } else if (now.isBefore(iftarDt)) {
                              label = 'ইফতারের বাকি সময়';
                              rem = iftarDt.difference(now);
                            } else {
                              final tom = now.add(const Duration(days: 1));
                              final tomSched = computeFullDaySchedule(tom);
                              final tomSehri = DateTime(
                                tom.year,
                                tom.month,
                                tom.day,
                                tomSched.sehriEnd.hour,
                                tomSched.sehriEnd.minute,
                              );
                              label = 'আগামীকাল সাহরির বাকি';
                              rem = tomSehri.difference(now);
                            }
                            final hh = rem.inHours.toString().padLeft(2, '0');
                            final mm = (rem.inMinutes % 60).toString().padLeft(2, '0');
                            final ss = (rem.inSeconds % 60).toString().padLeft(2, '0');
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: qalbeBnStyle(
                                    color: const Color(0xFFCCFBF1),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${toBnDigits(hh)}:${toBnDigits(mm)}:${toBnDigits(ss)}',
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _heroTimePill('সাহরি শেষ', todaySchedule.sehriEnd.formatted12hBn, Icons.nights_stay_rounded),
                            const SizedBox(width: 8),
                            _heroTimePill('সূর্যোদয়', todaySchedule.sunrise.formatted12hBn, Icons.wb_twilight_rounded),
                            const SizedBox(width: 8),
                            _heroTimePill('ইফতার', todaySchedule.maghrib.formatted12hBn, Icons.wb_sunny_rounded),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Segment Switcher
          Row(
            children: [
              Expanded(
                child: _segBtn(isDark, 0, '৩০ দিনের সাহরি-ইফতার'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _segBtn(isDark, 1, 'ইসলামিক দিবস ও ক্যালেন্ডার'),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_tab == 0)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QalbeSectionHeader(
                    icon: Icons.table_chart_rounded,
                    color: QalbePalette.cyan,
                    title: 'আগামী ৩০ দিনের সময়সূচি (${GlobalPrayerService.currentCity.cityBn})',
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < 30; i++) _buildDayRow(isDark, today.add(Duration(days: i)), i == 0),
                ],
              ),
            )
          else
            Column(
              children: _sacredDays.map((d) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: qalbeCardDecoration(isDark),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          d.$1,
                          style: qalbeBnStyle(
                            color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.$2, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            Text(
                              d.$3,
                              style: qalbeBnStyle(
                                fontSize: 12.5,
                                height: 1.45,
                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
        );
      },
    );
  }

  Widget _heroTimePill(String title, String time, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFFDE68A), size: 17),
            const SizedBox(height: 3),
            Text(title, style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11, fontWeight: FontWeight.w600)),
            Text(time, style: qalbeBnStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }

  Widget _segBtn(bool isDark, int index, String label) {
    final active = _tab == index;
    return InkWell(
      onTap: () {
        QalbeNativeBridge.playSound('click');
        setState(() => _tab = index);
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          gradient: active ? QalbePalette.primaryBtnGradient : null,
          color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active
                ? Colors.transparent
                : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: qalbeBnStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
          ),
        ),
      ),
    );
  }

  Widget _buildDayRow(bool isDark, DateTime date, bool isToday) {
    final sched = computeFullDaySchedule(date);
    final dateStr = '${toBnDigits(date.day)}/${toBnDigits(date.month)}';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: isToday
            ? QalbePalette.emerald.withValues(alpha: isDark ? 0.24 : 0.12)
            : (isDark ? const Color(0xFF122638) : const Color(0xFFF6FAFC)),
        borderRadius: BorderRadius.circular(12),
        border: isToday ? Border.all(color: QalbePalette.emerald) : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Text(
              isToday ? 'আজ' : dateStr,
              style: qalbeBnStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: isToday ? QalbePalette.emerald : null,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'সাহরি: ${sched.sehriEnd.formatted12hBn}',
              style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            'ইফতার: ${sched.maghrib.formatted12hBn}',
            style: qalbeBnStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
            ),
          ),
        ],
      ),
    );
  }
}
