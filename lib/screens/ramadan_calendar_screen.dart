import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/ramadan_2027_data.dart';
import '../data/ramadan_science_data.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/global_prayer_service.dart';
import '../theme/qalbe_theme.dart';
import 'digital_tasbih_screen.dart';
import 'roza_masala_screen.dart';
import 'world_prayer_settings_screen.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';
import '../widgets/ramadan_countdown_widget.dart';

class RamadanCalendarScreen extends StatefulWidget {
  const RamadanCalendarScreen({super.key});

  @override
  State<RamadanCalendarScreen> createState() => _RamadanCalendarScreenState();
}

class _RamadanCalendarScreenState extends State<RamadanCalendarScreen> {
  final ValueNotifier<DateTime> _nowNotifier = ValueNotifier<DateTime>(GlobalPrayerService.cityNow());
  Timer? _timer;
  int _tab = 0; // 0 = Ramadan Sehri/Iftar, 1 = Hijri Calendar & Sacred Days, 2 = Ramadan 2027
  static const String _kAmalPrefsKey = 'qalbe_ramadan_2027_amal_done';
  final Set<String> _completedAmals = <String>{};
  int _expandedStage = 0;
  final Set<String> _expandedScienceChapters = <String>{};

  // Each entry: (hijriMonth, hijriDay, hijriLabelBn, hijriLabelEn, titleBn, titleEn, descBn, descEn)
  static const _sacredDays = [
    (1, 1, '১ মুহাররম', '1 Muharram', 'ইসলামিক নববর্ষ (হিজরি নববর্ষ)', 'Islamic New Year (Hijri)', 'নতুন হিজরি বছরের শুরু, আত্মসমালোচনা ও কল্যাণের দোয়া', 'Start of the new Hijri year, reflection, and supplication for barakah'),
    (1, 10, '১০ মুহাররম', '10 Muharram', 'পবিত্র আশুরা', 'Day of Ashura', 'নফল রোজা (৯-১০ বা ১০-১১ মুহাররম) ও তওবা-ইস্তেগফার', 'Voluntary fasting (9–10 or 10–11 Muharram) & sincere repentance'),
    (3, 12, '১২ রবিউল আউয়াল', '12 Rabi al-Awwal', 'সীরাতুন নবী ﷺ স্মরণ', 'Seerah of Prophet Muhammad ﷺ', 'দরূদ শরীফ পাঠ ও রাসূলুল্লাহ ﷺ-এর জীবনাদর্শ অধ্যয়ন', 'Sending Salawat & studying the authentic life of Prophet Muhammad ﷺ'),
    (7, 27, '২৭ রজব', '27 Rajab', 'ইসরা ও মেরাজ স্মরণ', 'Al-Isra wal-Mi‘raj', 'পাঁচ ওয়াক্ত নামাজের গুরুত্ব ও মহান আল্লাহর প্রতি কৃতজ্ঞতা', 'Reflecting on the gift of the five daily prayers & gratitude'),
    (8, 15, '১৫ শাবান', '15 Sha‘ban', 'নিসফে শাবান (শবে বরাত)', 'Mid-Sha‘ban (Laylat al-Bara‘ah)', 'তওবা, দুআ, ক্ষমা প্রার্থনা ও হিংসা-বিদ্বেষ ত্যাগ', 'Repentance, seeking forgiveness, and purifying the heart of malice'),
    (9, 1, '১ রমজান', '1 Ramadan', 'পবিত্র মাহে রমজান শুরু', 'Start of Holy Ramadan', 'ফরজ সিয়াম, তারাবিহ, কুরআন তিলাওয়াত ও দান-সদকা', 'Obligatory fasting, Taraweeh, Quran recitation & charity'),
    (9, 27, '২১–২৯ রমজান (বেজোড় রাত)', '21–29 Ramadan (Odd Nights)', 'লাইলাতুল কদর অন্বেষণ', 'Laylat al-Qadr (Night of Decree)', 'এক হাজার মাসের চেয়েও উত্তম রাত (সূরা কদর ৯৭:৩)', 'Better than a thousand months (Surah Al-Qadr 97:3)'),
    (10, 1, '১ শাওয়াল', '1 Shawwal', 'পবিত্র ঈদুল ফিতর ও ফিতরা', 'Eid al-Fitr', 'সদকাতুল ফিতর আদায়, ঈদের নামাজ ও শাওয়ালের ৬ নফল রোজা', 'Zakat al-Fitr, Eid prayer, joy & 6 voluntary fasts of Shawwal'),
    (12, 9, '৯ জিলহজ', '9 Dhul-Hijjah', 'পবিত্র আরাফার দিন', 'Day of Arafah', 'নফল রোজায় বিগত ও আগামী ১ বছরের গুনাহ মাফ (সহীহ মুসলিম)', 'Fasting expiates sins of the previous & coming year (Sahih Muslim)'),
    (12, 10, '১০ জিলহজ', '10 Dhul-Hijjah', 'পবিত্র ঈদুল আযহা ও কুরবানি', 'Eid al-Adha', 'তাকবীরে তাশরীক, ঈদের নামাজ ও আল্লাহর সন্তুষ্টির জন্য কুরবানি', 'Takbeer Tashreeq, Eid prayer & Qurbani for the pleasure of Allah'),
  ];

  /// Astronomical/Tabular Islamic-to-Gregorian conversion (returns upcoming occurrence on/after today)
  DateTime _nextGregorianForHijri(int hMonth, int hDay, DateTime ref) {
    DateTime hijriToGregorian(int hy, int hm, int hd) {
      final jd = ((11 * hy + 3) ~/ 30) +
          354 * hy +
          30 * hm -
          ((hm - 1) ~/ 2) +
          hd +
          1948440 -
          385;
      int l = jd + 68569;
      final n = (4 * l) ~/ 146097;
      l = l - ((146097 * n + 3) ~/ 4);
      final i = (4000 * (l + 1)) ~/ 1461001;
      l = l - ((1461 * i) ~/ 4) + 31;
      final j = (80 * l) ~/ 2447;
      final day = l - ((2447 * j) ~/ 80);
      l = j ~/ 11;
      final month = j + 2 - 12 * l;
      final year = 100 * (n - 49) + i + l;
      return DateTime(year, month, day);
    }

    // Estimate current Hijri year from ref Gregorian year
    final approxHy = ((ref.year - 622) * 33 ~/ 32) + 1;
    final todayOnly = DateTime(ref.year, ref.month, ref.day);
    for (int hy = approxHy - 1; hy <= approxHy + 2; hy++) {
      final candidate = hijriToGregorian(hy, hMonth, hDay);
      if (!candidate.isBefore(todayOnly.subtract(const Duration(days: 2)))) {
        return candidate;
      }
    }
    return hijriToGregorian(approxHy, hMonth, hDay);
  }

  String _formatGregorianBadge(DateTime dt) {
    const monBn = [
      'জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে',
    ];
    const monEn = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final isBn = QalbeLocaleService.isBengali;
    final mon = isBn ? monBn[dt.month - 1] : monEn[dt.month - 1];
    return '${QalbeLocaleService.formatDigits(dt.day)} $mon ${QalbeLocaleService.formatDigits(dt.year)}';
  }

  @override
  void initState() {
    super.initState();
    _loadRamadan2027Progress();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _nowNotifier.value = GlobalPrayerService.cityNow();
    });
  }

  Future<void> _loadRamadan2027Progress() async {
    final prefs = await QalbeNativeBridge.getPrefs();
    final saved = prefs.getStringList(_kAmalPrefsKey) ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _completedAmals
        ..clear()
        ..addAll(saved);
    });
  }

  Future<void> _toggleRamadanAmal(String id) async {
    QalbeNativeBridge.playSound('toggle');
    setState(() {
      if (_completedAmals.contains(id)) {
        _completedAmals.remove(id);
      } else {
        _completedAmals.add(id);
      }
    });
    final prefs = await QalbeNativeBridge.getPrefs();
    await prefs.setStringList(_kAmalPrefsKey, _completedAmals.toList());
  }

  Future<void> _resetRamadanAmals() async {
    QalbeNativeBridge.playSound('click');
    setState(() => _completedAmals.clear());
    final prefs = await QalbeNativeBridge.getPrefs();
    await prefs.remove(_kAmalPrefsKey);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          QalbeLocaleService.tr('রমজান ২০২৭ আমল চেকলিস্ট রিসেট হয়েছে।', 'Ramadan 2027 amal checklist reset.'),
          style: qalbeBnStyle(color: Colors.white, fontSize: 12.5),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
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
          QalbeLocaleService.tr('রমজান ও হিজরি', 'Ramadan & Hijri'),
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
                    child: AnimatedIslamicPatternOverlay(
                      color: Color(0x46FFFFFF),
                      duration: Duration(seconds: 26),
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
                                  '${QalbeLocaleService.formatDigits(hh)}:${QalbeLocaleService.formatDigits(mm)}:${QalbeLocaleService.formatDigits(ss)}',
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
                            _heroTimePill('সাহরি শেষ', todaySchedule.sehriEnd.formatted12hPeriodBn, Icons.nights_stay_rounded),
                            const SizedBox(width: 8),
                            _heroTimePill('সূর্যোদয়', todaySchedule.sunrise.formatted12hPeriodBn, Icons.wb_twilight_rounded),
                            const SizedBox(width: 8),
                            _heroTimePill('ইফতার', todaySchedule.maghrib.formatted12hPeriodBn, Icons.wb_sunny_rounded),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),
          const LiveRamadanCountdownBanner(compact: true, allowNavigate: false),
          const SizedBox(height: 14),
          _buildRamadanThreeAshras(isDark, today),
          const SizedBox(height: 14),

          // Segment Switcher (4 overflow-proof scrollable tabs)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildRamadanTabChip(isDark, 0, QalbeLocaleService.tr('সাহরি-ইফতার', 'Schedule'), Icons.schedule_rounded),
                _buildRamadanTabChip(isDark, 1, QalbeLocaleService.tr('ইসলামিক দিবস', 'Sacred Days'), Icons.event_rounded),
                _buildRamadanTabChip(isDark, 2, QalbeLocaleService.tr('রমজান ২০২৭', 'Ramadan 2027'), Icons.nights_stay_rounded),
                _buildRamadanTabChip(isDark, 3, QalbeLocaleService.t('ramadan_science_tab'), Icons.science_rounded),
              ],
            ),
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
          else if (_tab == 2)
            _buildRamadan2027Section(isDark, today)
          else if (_tab == 3)
            _buildRamadanScienceSection(isDark)
          else
            Column(
              children: _sacredDays.map((d) {
                final isBn = QalbeLocaleService.isBengali;
                final gregDate = _nextGregorianForHijri(d.$1, d.$2, today);
                final gregLabel = _formatGregorianBadge(gregDate);
                final daysLeft = gregDate.difference(DateTime(today.year, today.month, today.day)).inDays;
                return Container(
                  margin: const EdgeInsets.only(bottom: 11),
                  padding: const EdgeInsets.all(14),
                  decoration: qalbeCardDecoration(isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: QalbePalette.violet.withValues(alpha: 0.25)),
                            ),
                            child: Text(
                              isBn ? d.$3 : d.$4,
                              style: qalbeBnStyle(
                                color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                                fontSize: 11.4,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.10),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: QalbePalette.royalBlue.withValues(alpha: 0.25)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_rounded,
                                  size: 12.5,
                                  color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  gregLabel,
                                  style: qalbeBnStyle(
                                    color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                    fontSize: 11.4,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (daysLeft >= 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: QalbePalette.emerald.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                daysLeft == 0
                                    ? (isBn ? 'আজ' : 'Today')
                                    : (isBn ? '${QalbeLocaleService.formatDigits(daysLeft)} দিন বাকি' : '${daysLeft}d left'),
                                style: qalbeBnStyle(
                                  color: QalbePalette.emerald,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        isBn ? d.$5 : d.$6,
                        style: qalbeBnStyle(fontSize: 14.8, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isBn ? d.$7 : d.$8,
                        style: qalbeBnStyle(
                          fontSize: 12.5,
                          height: 1.48,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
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
            Icon(icon, color: const Color(0xFFA5F3FC), size: 17),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(title, maxLines: 1, style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(time, maxLines: 1, style: qalbeBnStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayRow(bool isDark, DateTime date, bool isToday) {
    final sched = computeFullDaySchedule(date);
    final dateStr = '${QalbeLocaleService.formatDigits(date.day)}/${QalbeLocaleService.formatDigits(date.month)}';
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
              'সাহরি: ${sched.sehriEnd.formatted12hAmPm}',
              style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            'ইফতার: ${sched.maghrib.formatted12hAmPm}',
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

  Widget _buildRamadanThreeAshras(bool isDark, DateTime today) {
    final regionalOffset = GlobalPrayerService.isSouthAsiaCity ? -1 : 0;
    final hToday = computeHijriParts(today, dayOffset: regionalOffset);
    final inRamadan = hToday.month == 9;
    final activeAshra = inRamadan
        ? (hToday.day <= 10 ? 0 : (hToday.day <= 20 ? 1 : 2))
        : -1;

    final ashras = [
      (
        title: QalbeLocaleService.tr('১ম দশক · রহমত (রহমতের ১০ দিন)', '1st Ashra · Mercy (Days 1–10)'),
        days: QalbeLocaleService.tr('১–১০ রমজান', '1–10 Ramadan'),
        arabic: 'رَبِّ اغْفِرْ وَارْحَمْ وَأَنْتَ خَيْرُ الرَّاحِمِينَ',
        pronunciation: 'রব্বিগফির ওয়ারহাম ওয়া আনতা খাইরুর রাহিমীন',
        meaning: QalbeLocaleService.tr('হে আমার প্রতিপালক! ক্ষমা করুন ও দয়া করুন; আপনিই সর্বশ্রেষ্ঠ দয়ালু।', 'My Lord, forgive and have mercy; You are the best of the merciful.'),
        tip: 'বেশি বেশি তিলাওয়াত, দয়া, দান-সদকা ও পিতা-মাতার সেবা।',
        colors: const [Color(0xFF0D47A1), Color(0xFF0284C7)],
        icon: Icons.water_drop_rounded,
      ),
      (
        title: QalbeLocaleService.tr('২য় দশক · মাগফিরাত (ক্ষমার ১০ দিন)', '2nd Ashra · Forgiveness (Days 11–20)'),
        days: QalbeLocaleService.tr('১১–২০ রমজান', '11–20 Ramadan'),
        arabic: 'أَسْتَغْفِرُ اللَّهَ رَبِّي مِنْ كُلِّ ذَنْبٍ وَأَتُوبُ إِلَيْهِ',
        pronunciation: 'আস্তাগফিরুল্লাহা রাব্বী মিন কুল্লি যাম্বিঁও ওয়া আতূবু ইলাইহ',
        meaning: QalbeLocaleService.tr('আমি আমার সকল গুনাহের জন্য প্রতিপালক আল্লাহর কাছে ক্ষমা চাই ও তাঁর দিকে তাওবা করছি।', 'I seek forgiveness from Allah my Lord for every sin and turn to Him in repentance.'),
        tip: 'খাঁটি তাওবা, ইস্তিগফার, মানুষের হক আদায় ও ক্ষমাশীলতা।',
        colors: const [Color(0xFF0284C7), Color(0xFF00838F)],
        icon: Icons.volunteer_activism_rounded,
      ),
      (
        title: QalbeLocaleService.tr('৩য় দশক · নাজাত (মুক্তির ১০ দিন ও কদর)', '3rd Ashra · Refuge & Laylat al-Qadr'),
        days: QalbeLocaleService.tr('২১–৩০ রমজান', '21–30 Ramadan'),
        arabic: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
        pronunciation: 'আল্লাহুম্মা ইন্নাকা ‘আফুউউন তুহিব্বুল ‘আফওয়া ফা‘ফু ‘আন্নী',
        meaning: QalbeLocaleService.tr('হে আল্লাহ! আপনি পরম ক্ষমাশীল, ক্ষমা পছন্দ করেন; অতএব আমাকে ক্ষমা করে দিন। (তিরমিযী ৩৫১৩, সহীহ)', 'O Allah, You are Most Forgiving and love forgiveness, so forgive me. (Tirmidhi 3513, Sahih)'),
        tip: 'শেষ দশকের বিজোড় রাতে লাইলাতুল কদর অনুসন্ধান, ইতিকাফ ও তাহাজ্জুদ।',
        colors: const [Color(0xFF0A2A66), Color(0xFF0D47A1)],
        icon: Icons.nights_stay_rounded,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QalbeSectionHeader(
            icon: Icons.auto_awesome_rounded,
            color: QalbePalette.royalBlue,
            title: QalbeLocaleService.tr('রমজানের ৩টি ভাগ (রহমত, মাগফিরাত ও নাজাত)', '3 Ashras of Ramadan (Mercy, Forgiveness & Refuge)'),
          ),
          const SizedBox(height: 6),
          Text(
            QalbeLocaleService.tr('ফরজ রোজার এই তিন দশকের প্রতিটিতেই আল্লাহর অশেষ রহমত, ক্ষমা ও নাজাত বিরাজমান। প্রচলিত আধ্যাত্মিক বিন্যাস অনুযায়ী বিশেষ আমল ও দোয়া:', 'Every day of Ramadan carries mercy, forgiveness, and salvation. Traditional spiritual grouping and authentic duas:'),
            style: qalbeBnStyle(
              fontSize: 11.8,
              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < ashras.length; i++) ...[
            Builder(builder: (_) {
              final a = ashras[i];
              final isCurrent = activeAshra == i;
              return Container(
                margin: EdgeInsets.only(bottom: i < 2 ? 11 : 0),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: a.colors,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isCurrent
                        ? const Color(0xFFA5F3FC)
                        : Colors.white.withValues(alpha: 0.28),
                    width: isCurrent ? 2.0 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: a.colors.first.withValues(alpha: 0.24),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: AnimatedIslamicPatternOverlay(color: Color(0x40FFFFFF), duration: Duration(seconds: 24)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.20),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(a.icon, color: Colors.white, size: 19),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      a.title,
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      a.days,
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFE0F2FE),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isCurrent)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    'চলমান',
                                    style: qalbeBnStyle(
                                      color: const Color(0xFF0D47A1),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
                            ),
                            child: Text(
                              a.arabic,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: qalbeArabicStyle(
                                color: Colors.white,
                                fontSize: 19,
                                height: 1.45,
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'উচ্চারণ: ${a.pronunciation}',
                            style: qalbeBnStyle(
                              color: const Color(0xFFE0F2FE),
                              fontSize: 11.4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'অর্থ: ${a.meaning}',
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 11.8,
                              height: 1.38,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'বিশেষ আমল: ${a.tip}',
                            style: qalbeBnStyle(
                              color: const Color(0xFFBAE6FD),
                              fontSize: 11.1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF102438) : const Color(0xFFF0F9FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF1E3A5F) : const Color(0xFFBAE6FD),
              ),
            ),
            child: Text(
              QalbeLocaleService.tr(kRamadanThreeStagesDisclaimerBn, kRamadanThreeStagesDisclaimerEn),
              style: qalbeBnStyle(
                fontSize: 10.6,
                height: 1.4,
                color: isDark ? const Color(0xFFBAE6FD) : const Color(0xFF0C4A6E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRamadan2027Section(bool isDark, DateTime today) {
    final isBn = QalbeLocaleService.isBengali;
    final offset = GlobalPrayerService.hijriDayOffset;
    final estStart = estimateRamadan2027Start(moonOffsetDays: offset);
    final estEnd = estStart.add(const Duration(days: 29));
    final totalAmals = totalRamadan2027AmalCount;
    final doneCount = _completedAmals.length;
    final progress = totalAmals > 0 ? (doneCount / totalAmals).clamp(0.0, 1.0) : 0.0;
    final todayDate = DateTime(today.year, today.month, today.day);
    final daysUntil = estStart.difference(todayDate).inDays;
    final inRamadan2027 = !todayDate.isBefore(estStart) && !todayDate.isAfter(estEnd);
    final currentDay2027 = inRamadan2027 ? todayDate.difference(estStart).inDays + 1 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Countdown & Dynamic Moon-Sighting Adjustment Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A2A66), Color(0xFF0284C7), Color(0xFF059669)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.nights_stay_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          QalbeLocaleService.tr('রমজান ২০২৭ (১৪৪৮ হিজরি)', 'Ramadan 2027 (1448 AH)'),
                          style: qalbeBnStyle(color: Colors.white, fontSize: 15.8, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          QalbeLocaleService.tr(
                            'সম্ভাব্য শুরু: ${_formatGregorianBadge(estStart)} · চাঁদ দেখার ওপর নির্ভরশীল',
                            'Estimated start: ${_formatGregorianBadge(estStart)} · Subject to moon sighting',
                          ),
                          style: qalbeBnStyle(color: const Color(0xFFDCFCE7), fontSize: 11.4, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                ),
                child: Text(
                  inRamadan2027
                      ? QalbeLocaleService.tr(
                          'চলমান রমজান ২০২৭ — আজ সম্ভাব্য ${QalbeLocaleService.formatDigits(currentDay2027)}তম রোজা',
                          'Ramadan 2027 in progress — Est. Day $currentDay2027',
                        )
                      : daysUntil >= 0
                          ? QalbeLocaleService.tr(
                              'সম্ভাব্য রমজান ২০২৭ শুরু হতে আর ${QalbeLocaleService.formatDigits(daysUntil)} দিন বাকি',
                              'Est. $daysUntil days until Ramadan 2027 begins',
                            )
                          : QalbeLocaleService.tr(
                              'রমজান ১৪৪৮ হিজরি (২০২৭) এর শিক্ষামূলক সংকলন',
                              'Educational archive for Ramadan 1448 AH (2027)',
                            ),
                  textAlign: TextAlign.center,
                  style: qalbeBnStyle(color: Colors.white, fontSize: 13.4, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                QalbeLocaleService.tr(
                  'হিজরি তারিখ / চাঁদ দেখার সমন্বয় (দিন):',
                  'Moon-sighting offset (days):',
                ),
                style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.2, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Row(
                children: [-2, -1, 0, 1, 2].map((d) {
                  final active = offset == d;
                  final label = d > 0 ? '+${QalbeLocaleService.formatDigits(d)}' : QalbeLocaleService.formatDigits(d);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          QalbeNativeBridge.playSound('toggle');
                          GlobalPrayerService.setHijriOffset(d);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: active ? Colors.white : Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: active ? Colors.white : Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: qalbeBnStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w900,
                              color: active ? const Color(0xFF0A2A66) : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Scholarly Honesty Disclaimer
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF102438) : const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isDark ? const Color(0xFF1E3A5F) : const Color(0xFFBAE6FD)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 19, color: isDark ? const Color(0xFF7DD3FC) : QalbePalette.royalBlue),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  QalbeLocaleService.tr(kRamadanThreeStagesDisclaimerBn, kRamadanThreeStagesDisclaimerEn),
                  style: qalbeBnStyle(
                    fontSize: 11.4,
                    height: 1.44,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFFE0F2FE) : const Color(0xFF0C4A6E),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Offline Daily Amal Progress Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.task_alt_rounded, color: QalbePalette.emerald, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      QalbeLocaleService.tr(
                        'দৈনিক ইবাদত ট্র্যাকার (${QalbeLocaleService.formatDigits(doneCount)}/${QalbeLocaleService.formatDigits(totalAmals)})',
                        'Daily Amal Tracker ($doneCount/$totalAmals)',
                      ),
                      style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                  ),
                  if (doneCount > 0)
                    TextButton(
                      onPressed: _resetRamadanAmals,
                      child: Text(
                        QalbeLocaleService.tr('রিসেট', 'Reset'),
                        style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800, color: QalbePalette.royalBlue),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              QalbeReadingProgressBar(progress: progress, color: QalbePalette.emerald),
              const SizedBox(height: 5),
              Text(
                QalbeLocaleService.tr(
                  'সব অগ্রগতি ১০০% অফলাইনে আপনার ফোনেই সংরক্ষিত থাকে। নিচের প্রতিটি পর্যায়ে টিক চিহ্ন দিন।',
                  'All progress is saved 100% offline on your device. Check off items inside each stage below.',
                ),
                style: qalbeBnStyle(fontSize: 11.2, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3 Educational Stages Cards
        for (int i = 0; i < kRamadan2027Stages.length; i++)
          _buildRamadan2027StageCard(isDark, isBn, kRamadan2027Stages[i], i),

        const SizedBox(height: 12),

        // Laylatul Qadr Worship Guide
        Container(
          padding: const EdgeInsets.all(15),
          decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.violet.withValues(alpha: 0.45)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QalbeSectionHeader(
                icon: Icons.auto_awesome_rounded,
                color: QalbePalette.violet,
                title: QalbeLocaleService.tr('শেষ দশক ও লাইলাতুল কদরের শিক্ষা', 'Last 10 Nights & Laylatul Qadr Guide'),
              ),
              const SizedBox(height: 10),
              ...kLaylatulQadrGuide.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF14273A) : const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: QalbePalette.violet.withValues(alpha: isDark ? 0.35 : 0.18)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isBn ? item.titleBn : item.titleEn,
                              style: qalbeBnStyle(fontSize: 13.4, fontWeight: FontWeight.w900),
                            ),
                          ),
                          Text(
                            item.ref,
                            style: qalbeBnStyle(
                              fontSize: 10.6,
                              fontWeight: FontWeight.w700,
                              color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isBn ? item.detailBn : item.detailEn,
                        style: qalbeBnStyle(fontSize: 12.2, height: 1.46),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Quick Links to Existing Companion Screens
        Row(
          children: [
            Expanded(
              child: QalbeSecondaryButton(
                label: QalbeLocaleService.tr('রোজার মাসআলা', 'Fasting Masala'),
                icon: Icons.menu_book_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RozaMasalaScreen()),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: QalbeSecondaryButton(
                label: QalbeLocaleService.tr('ডিজিটাল তাসবীহ', 'Digital Tasbih'),
                icon: Icons.touch_app_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DigitalTasbihScreen()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRamadan2027StageCard(bool isDark, bool isBn, RamadanStage2027 stage, int idx) {
    final isExpanded = _expandedStage == idx;
    final startColor = Color(stage.gradientStartHex);
    final endColor = Color(stage.gradientEndHex);
    final stageDone = stage.dailyAmals.where((a) => _completedAmals.contains(a.id)).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: qalbeCardDecoration(isDark, accentBorder: isExpanded ? startColor.withValues(alpha: 0.45) : null),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              QalbeNativeBridge.playSound('click');
              setState(() => _expandedStage = isExpanded ? -1 : idx);
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [startColor, endColor],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      QalbeLocaleService.formatDigits(stage.stageNumber),
                      style: qalbeBnStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBn ? stage.titleBn : stage.titleEn,
                          style: qalbeBnStyle(color: Colors.white, fontSize: 14.4, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${isBn ? stage.daysLabelBn : stage.daysLabelEn} · ${QalbeLocaleService.formatDigits(stageDone)}/${QalbeLocaleService.formatDigits(stage.dailyAmals.length)}',
                          style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.2, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    stage.arabicTitle,
                    textDirection: TextDirection.rtl,
                    style: qalbeArabicStyle(color: Colors.white, fontSize: 18, height: 1.2),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verified Quran Verse
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF102438) : const Color(0xFFF0F9FF),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: startColor.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stage.verse.arabic,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: qalbeArabicStyle(fontSize: 19, height: 1.65),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isBn ? stage.verse.translationBn : stage.verse.translationEn,
                          style: qalbeBnStyle(fontSize: 12.6, height: 1.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stage.verse.reference,
                          style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w800, color: startColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Verified Sahih Hadiths
                  Text(
                    QalbeLocaleService.tr('নির্ভরযোগ্য হাদিস', 'Authentic Hadiths'),
                    style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  ...stage.hadiths.map(
                    (h) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF112639) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isBn ? h.textBn : h.textEn, style: qalbeBnStyle(fontSize: 12.4, height: 1.48)),
                          const SizedBox(height: 4),
                          Text(
                            '${h.source} · ${isBn ? h.gradeBn : h.gradeEn}',
                            style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Duas with Copy button
                  Text(
                    QalbeLocaleService.tr('দোয়া, উচ্চারণ ও অর্থ', 'Duas & Meanings'),
                    style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  ...stage.duas.map(
                    (d) => Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0E2A27) : const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isBn ? d.titleBn : d.titleEn,
                                  style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
                                icon: const Icon(Icons.copy_rounded, size: 17, color: QalbePalette.emerald),
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(
                                      text: '${d.arabic}\n${d.pronunciationBn}\n${isBn ? d.meaningBn : d.meaningEn}\n(${isBn ? d.sourceNoteBn : d.sourceNoteEn})',
                                    ),
                                  );
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(QalbeLocaleService.t('copied_to_clipboard')),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          Text(
                            d.arabic,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: qalbeArabicStyle(fontSize: 18, height: 1.6),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${QalbeLocaleService.tr("উচ্চারণ", "Transliteration")}: ${d.pronunciationBn}',
                            style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${QalbeLocaleService.tr("অর্থ", "Meaning")}: ${isBn ? d.meaningBn : d.meaningEn}',
                            style: qalbeBnStyle(fontSize: 12, height: 1.44),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isBn ? d.sourceNoteBn : d.sourceNoteEn,
                            style: qalbeBnStyle(fontSize: 10.6, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tazkiyah Reflection
                  Text(
                    isBn ? stage.reflectionTitleBn : stage.reflectionTitleEn,
                    style: qalbeBnStyle(fontSize: 13.4, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isBn ? stage.reflectionBn : stage.reflectionEn,
                    style: qalbeBnStyle(fontSize: 12.4, height: 1.52, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                  ),
                  const SizedBox(height: 12),

                  // Checkable Daily Amals
                  Text(
                    QalbeLocaleService.tr('প্রতিদিনের আমল (টিক দিন)', 'Daily Amals (Tap to Track)'),
                    style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  ...stage.dailyAmals.map((a) {
                    final checked = _completedAmals.contains(a.id);
                    return InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => _toggleRamadanAmal(a.id),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 7),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                        decoration: BoxDecoration(
                          color: checked
                              ? QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.11)
                              : (isDark ? const Color(0xFF112639) : const Color(0xFFF6FAFC)),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: checked
                                ? QalbePalette.emerald.withValues(alpha: 0.55)
                                : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              checked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                              size: 20,
                              color: checked ? QalbePalette.emerald : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                isBn ? a.titleBn : a.titleEn,
                                style: qalbeBnStyle(
                                  fontSize: 12.4,
                                  fontWeight: checked ? FontWeight.w800 : FontWeight.w600,
                                ).copyWith(
                                  decoration: checked ? TextDecoration.lineThrough : TextDecoration.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRamadanTabChip(bool isDark, int index, String label, IconData icon) {
    final active = _tab == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (active) return;
          QalbeNativeBridge.playSound('toggle');
          setState(() => _tab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active ? QalbePalette.royalBlue : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? QalbePalette.royalBlue : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? Colors.white : (isDark ? QalbePalette.darkMuted : QalbePalette.royalBlue),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: qalbeBnStyle(
                  fontSize: 12.2,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w700,
                  color: active ? Colors.white : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRamadanScienceSection(bool isDark) {
    final isBn = QalbeLocaleService.isBengali;
    final total = kRamadanScienceChapters.length;
    final opened = _expandedScienceChapters.length;
    final allExpanded = opened == total;
    final totalMinutes = kRamadanScienceChapters.fold<int>(0, (sum, c) => sum + c.readMinutes);
    final progress = total > 0 ? (opened / total).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Header Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A2A66), Color(0xFF0E7490), Color(0xFF059669)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.science_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          QalbeLocaleService.t('ramadan_science_title'),
                          style: qalbeBnStyle(color: Colors.white, fontSize: 15.2, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${QalbeLocaleService.formatDigits(totalMinutes)} ${QalbeLocaleService.t('ramadan_science_read_time')} · ${QalbeLocaleService.t('ramadan_science_progress_label')}: ${QalbeLocaleService.formatDigits(opened)}/${QalbeLocaleService.formatDigits(total)}',
                          style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11.4, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                QalbeLocaleService.t('ramadan_science_subtitle'),
                style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 12.2, height: 1.44),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFA7F3D0)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      QalbeLocaleService.t('ramadan_science_lang_note'),
                      style: qalbeBnStyle(color: const Color(0xFFBAE6FD), fontSize: 10.8, height: 1.35),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      QalbeNativeBridge.playSound('toggle');
                      setState(() {
                        if (allExpanded) {
                          _expandedScienceChapters.clear();
                        } else {
                          _expandedScienceChapters.addAll(kRamadanScienceChapters.map((c) => c.id));
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            allExpanded ? Icons.unfold_less_rounded : Icons.unfold_more_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            QalbeLocaleService.t(
                              allExpanded ? 'ramadan_science_collapse_all' : 'ramadan_science_expand_all',
                            ),
                            style: qalbeBnStyle(color: Colors.white, fontSize: 11.4, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4 Collapsible Article Chapters with "Read More / আরও পড়ুন" button & icon
        ...kRamadanScienceChapters.map((ch) {
          final isExpanded = _expandedScienceChapters.contains(ch.id);
          final preview = isBn ? ch.previewBn : ch.previewEn;
          final body = isBn ? ch.bodyBn : ch.bodyEn;
          final title = QalbeLocaleService.t(ch.titleKey);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(15),
            decoration: qalbeCardDecoration(
              isDark,
              accentBorder: isExpanded ? QalbePalette.cyan.withValues(alpha: 0.45) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: QalbePalette.cyan.withValues(alpha: isDark ? 0.25 : 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        QalbeLocaleService.formatDigits(ch.number),
                        style: qalbeBnStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: qalbeBnStyle(fontSize: 14.4, fontWeight: FontWeight.w900, height: 1.35),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${QalbeLocaleService.formatDigits(ch.readMinutes)} ${QalbeLocaleService.t('ramadan_science_read_time')}',
                            style: qalbeBnStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isExpanded)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
                        icon: const Icon(Icons.copy_rounded, size: 18, color: QalbePalette.cyan),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: '$title\n\n$preview\n\n$body'),
                          );
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(QalbeLocaleService.t('ramadan_science_copied')),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  preview,
                  style: qalbeBnStyle(fontSize: 13.2, height: 1.62),
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 220),
                  crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 14),
                        Text(
                          body,
                          style: qalbeBnStyle(fontSize: 13.1, height: 1.68),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    QalbeNativeBridge.playSound('toggle');
                    setState(() {
                      if (isExpanded) {
                        _expandedScienceChapters.remove(ch.id);
                      } else {
                        _expandedScienceChapters.add(ch.id);
                      }
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
                    decoration: BoxDecoration(
                      color: isExpanded
                          ? (isDark ? const Color(0xFF14273A) : const Color(0xFFF1F5F9))
                          : QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isExpanded
                            ? (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder)
                            : QalbePalette.royalBlue.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                          size: 20,
                          color: isExpanded
                              ? (isDark ? QalbePalette.darkInk : QalbePalette.lightInk)
                              : (isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          QalbeLocaleService.t(
                            isExpanded ? 'ramadan_science_read_less' : 'ramadan_science_read_more',
                          ),
                          style: qalbeBnStyle(
                            fontSize: 12.6,
                            fontWeight: FontWeight.w800,
                            color: isExpanded
                                ? (isDark ? QalbePalette.darkInk : QalbePalette.lightInk)
                                : (isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
