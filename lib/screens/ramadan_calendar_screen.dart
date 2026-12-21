import 'dart:async';
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/global_prayer_service.dart';
import '../theme/qalbe_theme.dart';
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
  int _tab = 0; // 0 = Ramadan Sehri/Iftar, 1 = Hijri Calendar & Sacred Days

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
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _nowNotifier.value = GlobalPrayerService.cityNow();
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
                      color: Color(0x3AFFFFFF),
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
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(color: Color(0x32FFFFFF)),
                      ),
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
              'দলিলগত নোট: রমজানকে রহমত, মাগফিরাত ও নাজাতের ৩ দশকে ভাগ করার বর্ণনাটি (ইবনে খুযাইমা/শুআবুল ঈমান) সনদগতভাবে দুর্বল বলে বহু মুহাদ্দিস মত দিয়েছেন; তবে এর অর্থ কুরআন-সুন্নাহ সমর্থিত এবং রমজানের প্রতিটি দিন-রাতই রহমত, ক্ষমা ও মুক্তির। শেষ দশকের লাইলাতুল কদরের দোয়াটি (তিরমিযী ৩৫১৩) সহীহ সনদে প্রমাণিত।',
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
}
