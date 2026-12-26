import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/ramadan_countdown_widget.dart';

/// 1) 3-in-1 Calendar: Gregorian + Hijri + Bangladesh Bangla Date
class ThreeInOneCalendarScreen extends StatefulWidget {
  const ThreeInOneCalendarScreen({super.key});

  @override
  State<ThreeInOneCalendarScreen> createState() => _ThreeInOneCalendarScreenState();
}

class _ThreeInOneCalendarScreenState extends State<ThreeInOneCalendarScreen> {
  late DateTime _viewMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = GlobalPrayerService.cityNow();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _viewMonth = DateTime(now.year, now.month, 1);
  }

  static const List<String> _gregMonthsBn = [
    'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
    'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
  ];
  static const List<String> _gregMonthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const List<String> _weekdaysBn = ['শনি', 'রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র'];
  static const List<String> _weekdaysEn = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  static const List<String> _fullDayBn = ['সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার'];

  int _satFirstColumn(int dartWeekday) {
    // Dart DateTime.weekday: Mon=1 .. Fri=5, Sat=6, Sun=7
    // Sat=0, Sun=1, Mon=2 .. Fri=6
    return (dartWeekday + 1) % 7;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;
    final now = GlobalPrayerService.cityNow();
    final today = DateTime(now.year, now.month, now.day);

    final selHijri = computeHijriParts(_selectedDate);
    final selBangla = computeBanglaDate(_selectedDate);
    final isToday = _selectedDate == today;

    final firstOfMonth = DateTime(_viewMonth.year, _viewMonth.month, 1);
    final nextMonth = DateTime(_viewMonth.year, _viewMonth.month + 1, 1);
    final daysInMonth = nextMonth.difference(firstOfMonth).inDays;
    final startCol = _satFirstColumn(firstOfMonth.weekday);

    final firstHijri = computeHijriParts(firstOfMonth);
    final lastHijri = computeHijriParts(nextMonth.subtract(const Duration(days: 1)));
    final firstBangla = computeBanglaDate(firstOfMonth);
    final lastBangla = computeBanglaDate(nextMonth.subtract(const Duration(days: 1)));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.tr('ক্যালেন্ডার (ইংরেজি · হিজরি · বাংলা)', '3-in-1 Islamic Calendar'),
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              setState(() {
                _selectedDate = today;
                _viewMonth = DateTime(today.year, today.month, 1);
              });
            },
            icon: const Icon(Icons.today_rounded, size: 17),
            label: Text(QalbeLocaleService.tr('আজ', 'Today'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Top Today / Selected Date Hero Card
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: IslamicGeometricPainter(color: Color(0x2CFFFFFF))),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              isToday
                                  ? '${QalbeLocaleService.tr('আজ', 'Today')} · ${_fullDayBn[_selectedDate.weekday - 1]}'
                                  : _fullDayBn[_selectedDate.weekday - 1],
                              style: qalbeBnStyle(color: const Color(0xFFA5F3FC), fontSize: 11.2, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              selBangla.seasonBn,
                              style: qalbeBnStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            QalbeLocaleService.formatDigits(_selectedDate.day),
                            style: qalbeBnStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${isBn ? _gregMonthsBn[_selectedDate.month - 1] : _gregMonthsEn[_selectedDate.month - 1]} ${QalbeLocaleService.formatDigits(_selectedDate.year)}',
                              style: qalbeBnStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    QalbeLocaleService.tr('হিজরি তারিখ', 'Hijri Date'),
                                    style: qalbeBnStyle(color: const Color(0xFFA5F3FC), fontSize: 10.5, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${QalbeLocaleService.formatDigits(selHijri.day)} ${isBn ? selHijri.monthBn : selHijri.monthEn} ${QalbeLocaleService.formatDigits(selHijri.year)}',
                                    style: qalbeBnStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    QalbeLocaleService.tr('বঙ্গাব্দ (বাংলা)', 'Bangla Date'),
                                    style: qalbeBnStyle(color: const Color(0xFFA7F3D0), fontSize: 10.5, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    selBangla.formattedBn,
                                    style: qalbeBnStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Interactive Month Grid Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        QalbeNativeBridge.playSound('click');
                        setState(() => _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1, 1));
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '${isBn ? _gregMonthsBn[_viewMonth.month - 1] : _gregMonthsEn[_viewMonth.month - 1]} ${QalbeLocaleService.formatDigits(_viewMonth.year)}',
                            style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900, color: isDark ? Colors.white : QalbePalette.deepSapphire),
                          ),
                          Text(
                            '${isBn ? firstHijri.monthBn : firstHijri.monthEn}${firstHijri.month != lastHijri.month ? " - ${isBn ? lastHijri.monthBn : lastHijri.monthEn}" : ""} ${QalbeLocaleService.formatDigits(lastHijri.year)} · ${firstBangla.monthBn}${firstBangla.monthIndex != lastBangla.monthIndex ? " - ${lastBangla.monthBn}" : ""} ${QalbeLocaleService.formatDigits(lastBangla.year)}',
                            textAlign: TextAlign.center,
                            style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w700, color: QalbePalette.royalBlue),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        QalbeNativeBridge.playSound('click');
                        setState(() => _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1, 1));
                      },
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(7, (col) {
                    final isFri = col == 6;
                    return Expanded(
                      child: Center(
                        child: Text(
                          isBn ? _weekdaysBn[col] : _weekdaysEn[col],
                          style: qalbeBnStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                            color: isFri ? QalbePalette.emerald : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: startCol + daysInMonth,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 5,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (_, idx) {
                    if (idx < startCol) return const SizedBox.shrink();
                    final dayNum = idx - startCol + 1;
                    final cellDate = DateTime(_viewMonth.year, _viewMonth.month, dayNum);
                    final h = computeHijriParts(cellDate);
                    final isCellToday = cellDate == today;
                    final isCellSelected = cellDate == _selectedDate;
                    final isFri = cellDate.weekday == DateTime.friday;
                    return InkWell(
                      onTap: () {
                        QalbeNativeBridge.playSound('click');
                        setState(() => _selectedDate = cellDate);
                      },
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: isCellSelected ? QalbePalette.primaryBtnGradient : null,
                          color: isCellSelected
                              ? null
                              : isCellToday
                                  ? QalbePalette.emerald.withValues(alpha: 0.14)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(11),
                          border: isCellToday && !isCellSelected
                              ? Border.all(color: QalbePalette.emerald, width: 1.4)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              QalbeLocaleService.formatDigits(dayNum),
                              style: qalbeBnStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: isCellSelected
                                    ? Colors.white
                                    : (isFri ? QalbePalette.emerald : (isDark ? Colors.white : QalbePalette.lightInk)),
                              ),
                            ),
                            Text(
                              QalbeLocaleService.formatDigits(h.day),
                              style: qalbeBnStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: isCellSelected
                                    ? const Color(0xFFE0F2FE)
                                    : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 2) Islamic Days & Live Countdown Screen
class IslamicDaysScreen extends StatefulWidget {
  const IslamicDaysScreen({super.key});

  @override
  State<IslamicDaysScreen> createState() => _IslamicDaysScreenState();
}

class _IslamicDayEvent {
  final int hMonth;
  final int hDay;
  final String titleBn;
  final String titleEn;
  final String subBn;
  final String subEn;
  const _IslamicDayEvent(this.hMonth, this.hDay, this.titleBn, this.titleEn, this.subBn, this.subEn);
}

class _IslamicDaysScreenState extends State<IslamicDaysScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  static const List<_IslamicDayEvent> _events = [
    _IslamicDayEvent(1, 1, 'হিজরি নববর্ষ', 'Islamic New Year', 'মুহাররম মাসের শুরু — সম্মানিত মাস', '1st of Muharram — Sacred month'),
    _IslamicDayEvent(1, 10, 'পবিত্র আশুরা', 'Day of Ashura', '১০ মুহাররম — নফল রোজার দিন (৯ ও ১০ বা ১০ ও ১১)', '10th Muharram — Sunnah fasting'),
    _IslamicDayEvent(3, 12, 'সীরাতুন নবী ﷺ স্মরণ', '12th Rabi al-Awwal', 'নবী কারীম ﷺ-এর জন্ম ও ওফাত দিবস স্মরণ', 'Reflect on the noble Seerah of the Prophet ﷺ'),
    _IslamicDayEvent(7, 27, 'শবে মেরাজ (ইসরা ও মেরাজ)', 'Al-Isra wal-Miraj', '২৭ রজব — ৫ ওয়াক্ত নামাজ ফরয হওয়ার স্মরণ', '27th Rajab — Night Journey reflection'),
    _IslamicDayEvent(8, 15, 'শবে বরাত (নিসফে শাবান)', 'Mid-Shaban Night', '১৫ শাবান — ক্ষমা ও দোয়ার ফজিলতপূর্ণ রাত', '15th Shaban — Night of forgiveness & dua'),
    _IslamicDayEvent(9, 1, 'পবিত্র রমজান শুরু', '1st of Ramadan', 'রহমত, মাগফিরাত ও নাজাতের মাস শুরু', 'Beginning of the blessed month of fasting'),
    _IslamicDayEvent(9, 27, 'শবে কদর (শেষ দশক অনুসন্ধান)', 'Laylatul Qadr Search', 'রমজানের শেষ দশকের বিজোড় রাতসমূহে ইবাদত', 'Seek the Night of Decree in the odd nights'),
    _IslamicDayEvent(10, 1, 'পবিত্র ঈদুল ফিতর', 'Eid al-Fitr', '১ শাওয়াল — আনন্দের দিন ও ফিতরা আদায়', '1st Shawwal — Festival of breaking the fast'),
    _IslamicDayEvent(12, 9, 'পবিত্র আরাফার দিন', 'Day of Arafah', '৯ জিলহজ্জ — রোজা ও তাকবীরে তাশরীক', '9th Dhul Hijjah — Fasting expiates 2 years of sins'),
    _IslamicDayEvent(12, 10, 'পবিত্র ঈদুল আযহা', 'Eid al-Adha', '১০ জিলহজ্জ — কুরবানির পবিত্র দিন', '10th Dhul Hijjah — Festival of sacrifice'),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  DateTime _nextOccurrence(DateTime today, int targetMonth, int targetDay) {
    for (int i = 0; i <= 360; i++) {
      final candidate = today.add(Duration(days: i));
      final h = computeHijriParts(candidate);
      if (h.month == targetMonth && h.day == targetDay) return candidate;
    }
    return today.add(const Duration(days: 354));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;
    final now = GlobalPrayerService.cityNow();
    final today = DateTime(now.year, now.month, now.day);
    final todayH = computeHijriParts(today);

    final upcoming = _events.map((e) {
      final dt = _nextOccurrence(today, e.hMonth, e.hDay);
      final daysLeft = dt.difference(today).inDays;
      return (event: e, date: dt, daysLeft: daysLeft, hijri: computeHijriParts(dt));
    }).toList()
      ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    final nearest = upcoming.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.tr('ইসলামিক দিন ও তাৎপর্য', 'Islamic Days & Countdown'),
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(99)),
                          child: Text(
                            QalbeLocaleService.tr('আজকের হিজরি তারিখ', 'Today Hijri'),
                            style: qalbeBnStyle(color: const Color(0xFFA5F3FC), fontSize: 11, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${QalbeLocaleService.formatDigits(todayH.day)} ${isBn ? todayH.monthBn : todayH.monthEn} ${QalbeLocaleService.formatDigits(todayH.year)}',
                          style: qalbeBnStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          const Icon(Icons.event_available_rounded, color: Color(0xFFA5F3FC), size: 26),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  QalbeLocaleService.tr('পরবর্তী গুরুত্বপূর্ণ দিন', 'Next Islamic Occasion'),
                                  style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 10.8, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  isBn ? nearest.event.titleBn : nearest.event.titleEn,
                                  style: qalbeBnStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w900),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: QalbePalette.emerald, borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              nearest.daysLeft == 0
                                  ? QalbeLocaleService.tr('আজ!', 'Today!')
                                  : '${QalbeLocaleService.formatDigits(nearest.daysLeft)} ${QalbeLocaleService.tr('দিন বাকি', 'days left')}',
                              style: qalbeBnStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900),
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
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? QalbePalette.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(gradient: QalbePalette.primaryBtnGradient, borderRadius: BorderRadius.circular(11)),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              labelStyle: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800),
              tabs: [
                Tab(text: QalbeLocaleService.tr('সামনে', 'Upcoming')),
                Tab(text: QalbeLocaleService.tr('সারা বছর', 'Yearly')),
                Tab(text: QalbeLocaleService.tr('নিয়মিত আমল', 'Regular Sunnah')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LiveRamadanCountdownBanner(compact: true),
                    ),
                    for (final u in upcoming) _eventCard(u, isDark, isBn),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    for (final e in _events)
                      _eventCard((event: e, date: _nextOccurrence(today, e.hMonth, e.hDay), daysLeft: _nextOccurrence(today, e.hMonth, e.hDay).difference(today).inDays, hijri: computeHijriParts(_nextOccurrence(today, e.hMonth, e.hDay))), isDark, isBn),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    _regularCard(isDark, QalbeLocaleService.tr('প্রতি শুক্রবার (জুমুআহ)', 'Every Friday (Jumu‘ah)'), QalbeLocaleService.tr('সূরা কাহফ তিলাওয়াত, গোসল, সুগন্ধি, আগে মসজিদে গমন ও বেশি বেশি দরুদ শরীফ পাঠ।', 'Read Surah Al-Kahf, Ghusl, apply perfume, arrive early & send abundant Salawat.')),
                    _regularCard(isDark, QalbeLocaleService.tr('প্রতি মাসের ১৩, ১৪, ১৫ তারিখ (আইয়ামে বীয)', '13th, 14th & 15th Hijri (Ayyam al-Beed)'), QalbeLocaleService.tr('প্রতি হিজরি মাসের ১৩–১৫ তারিখে নফল রোজা রাখা সারা বছর রোজা রাখার সমতুল্য সওয়াব (সহীহ বুখারী)।', 'Fasting 3 white days each Hijri month equals fasting the entire year.')),
                    _regularCard(isDark, QalbeLocaleService.tr('সোম ও বৃহস্পতিবারের নফল রোজা', 'Monday & Thursday Fasting'), QalbeLocaleService.tr('সপ্তাহের এই দুই দিন আমলনামা আল্লাহর দরবারে পেশ করা হয়; রাসূল ﷺ রোজা রাখতে ভালোবাসতেন।', 'Deeds are presented on Mondays & Thursdays; the Prophet ﷺ loved fasting on them.')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventCard(({_IslamicDayEvent event, DateTime date, int daysLeft, HijriParts hijri}) u, bool isDark, bool isBn) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: qalbeCardDecoration(isDark),
      child: Row(
        children: [
          Container(
            width: 54,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.20 : 0.09),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: [
                Text(QalbeLocaleService.formatDigits(u.event.hDay), style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue)),
                Text(isBn ? u.hijri.monthBn.split(' ').first : u.hijri.monthEn.split(' ').first, style: qalbeBnStyle(fontSize: 9.8, fontWeight: FontWeight.w800, color: QalbePalette.cyan)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isBn ? u.event.titleBn : u.event.titleEn, style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(isBn ? u.event.subBn : u.event.subEn, style: qalbeBnStyle(fontSize: 11.6, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
                const SizedBox(height: 4),
                Text(
                  '${QalbeLocaleService.formatDigits(u.date.day)}/${QalbeLocaleService.formatDigits(u.date.month)}/${QalbeLocaleService.formatDigits(u.date.year)}',
                  style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w700, color: QalbePalette.emerald),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              u.daysLeft == 0 ? QalbeLocaleService.tr('আজ', 'Today') : '${QalbeLocaleService.formatDigits(u.daysLeft)} ${QalbeLocaleService.tr('দিন', 'd')}',
              style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
            ),
          ),
        ],
      ),
    );
  }

  Widget _regularCard(bool isDark, String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.emerald)),
          const SizedBox(height: 5),
          Text(body, style: qalbeBnStyle(fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}

/// 3) Step-by-Step Hajj & Umrah Guide
class HajjUmrahGuideScreen extends StatelessWidget {
  const HajjUmrahGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = [
      (
        QalbeLocaleService.tr('১. ইহরাম ও তালবিয়াহ (মীকাত)', '1. Ihram & Talbiyah at Miqat'),
        'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لَا شَرِيكَ لَكَ',
        QalbeLocaleService.tr(
          'অর্থ: “আমি হাজির, হে আল্লাহ আমি হাজির! আমি হাজির, আপনার কোনো শরীক নেই, আমি হাজির! নিশ্চয় সকল প্রশংসা, নিয়ামত ও রাজত্ব আপনারই; আপনার কোনো শরীক নেই।”\n\nগোসল, সেলাইবিহীন সাদা ২ টুকরা কাপড় (পুরুষ), সাধারণ শালীন পোশাক (নারী), ওমরাহ/হজ্জের নিয়ত ও উচ্চস্বরে তালবিয়াহ পাঠ।',
          'Meaning: “Here I am at Your service, O Allah! You have no partner; all praise, grace, and dominion belong to You.”\n\nPerform Ghusl, wear Ihram garments, make Niyyah and recite the Talbiyah.',
        ),
      ),
      (
        QalbeLocaleService.tr('২. তাওয়াফ (কাবা শরীফ ৭ চক্কর)', '2. Tawaf (7 Circuits around Ka‘bah)'),
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        QalbeLocaleService.tr(
          'অর্থ: “হে আমাদের রব! আমাদেরকে দুনিয়াতে কল্যাণ দান করুন এবং আখিরাতেও কল্যাণ দান করুন; আর আমাদেরকে জাহান্নামের আযাব থেকে রক্ষা করুন।” (সূরা বাকারা ২:২০১)\n\nহাজরে আসওয়াদ বরাবর থেকে শুরু করে বাম দিকে কাবা রেখে ৭ বার প্রদক্ষিণ ও শেষে মাকামে ইব্রাহীমের পেছনে ২ রাকাত নামাজ ও যমযম পান।',
          'Meaning: “Our Lord, grant us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.” (2:201)\n\nCircle the Ka‘bah 7 times counter-clockwise starting at Hajr al-Aswad, pray 2 Raka‘at at Maqam Ibrahim & drink Zamzam.',
        ),
      ),
      (
        QalbeLocaleService.tr('৩. সাঈ (সাফা ও মারওয়া পাহাড়ে ৭ বার)', '3. Sa‘i (Between Safa & Marwah)'),
        'إِنَّ الصَّفَا وَالْمَرْوَةَ مِن شَعَائِرِ اللَّهِ',
        QalbeLocaleService.tr(
          'অর্থ: “নিশ্চয় সাফা ও মারওয়া পাহাড় আল্লাহর নিদর্শনসমূহের অন্যতম।” (সূরা বাকারা ২:১৫৮)\n\nসাফা থেকে শুরু করে মারওয়ায় গিয়ে শেষ করে মোট ৭ বার হাঁটা (সবুজ বাতি চিহ্নিত অংশে পুরুষদের হালকা দৌড়ানো/রমল)।',
          'Meaning: “Indeed, As-Safa and Al-Marwah are among the symbols of Allah.” (Al-Baqarah 2:158)\n\nWalk 7 laps starting at Safa and ending at Marwah.',
        ),
      ),
      (
        QalbeLocaleService.tr('৪. হলক বা কসর (মাথা মুণ্ডন বা চুল ছাটা)', '4. Halq or Taqsir'),
        '',
        QalbeLocaleService.tr(
          'পুরুষরা সম্পূর্ণ মাথা মুণ্ডন (হলক — অধিক সওয়াব) বা সব দিক থেকে চুল ছোট করবেন; নারীরা আঙুলের এক কর পরিমাণ চুলের আগা কাটবেন। এর মাধ্যমে ওমরাহ সম্পন্ন।',
          'Men shave or trim hair all around; women trim a fingertip length to exit Umrah Ihram.',
        ),
      ),
      (
        QalbeLocaleService.tr('৫. হজ্জের মূল স্তম্ভ: আরাফাহ ও মুযদালিফা', '5. Pillars of Hajj: Arafah & Muzdalifah'),
        'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
        QalbeLocaleService.tr(
          'অর্থ: “আল্লাহ ছাড়া কোনো সত্য উপাস্য নেই, তিনি একক, তাঁর কোনো শরীক নেই; রাজত্ব তাঁরই, প্রশংসাও তাঁরই, এবং তিনি সব কিছুর ওপর সর্বশক্তিমান।” (আরাফার দিনের শ্রেষ্ঠ দোয়া — তিরমিযী)\n\n৮ জিলহজ্জ মিনায় অবস্থান, ৯ জিলহজ্জ সূর্যাস্ত পর্যন্ত আরাফার ময়দানে রোনাজারি ও দোয়া (হজ্জের শ্রেষ্ঠ ফরয), রাতে মুযদালিফায় অবস্থান ও কঙ্কর সংগ্রহ, ১০ জিলহজ্জ জামারাতুল আকাবায় কঙ্কর নিক্ষেপ, কুরবানি, হলক ও তাওয়াফে যিয়ারত।',
          'Meaning: “There is no deity worthy of worship except Allah alone, with no partner; His is the dominion and praise, and He is Omnipotent.” (Best dua of Arafah)\n\nStay at Mina (8th), stand at Arafah (9th till sunset), spend night at Muzdalifah, stone Jamrat (10th), offer sacrifice & Tawaf al-Ifadah.',
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(QalbeLocaleService.tr('হজ ও উমরাহ গাইড', 'Hajj & Umrah Guide'), style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(QalbeLocaleService.tr('ধাপে ধাপে বিশুদ্ধ হজ ও উমরাহ', 'Step-by-Step Hajj & Umrah'), style: qalbeBnStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(QalbeLocaleService.tr('সহীহ সুন্নাহ অনুযায়ী ইহরাম থেকে তাওয়াফে বিদা পর্যন্ত পূর্ণাঙ্গ নিয়ম ও দোয়া', 'Complete Ihram to Tawaf instructions & authentic duas'), style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final s in steps)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(s.$1, style: qalbeBnStyle(fontSize: 14.8, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue))),
                      if (s.$2.isNotEmpty)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: s.$2));
                            QalbeNativeBridge.playSound('click');
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(QalbeLocaleService.t('copied_msg'))));
                          },
                        ),
                    ],
                  ),
                  if (s.$2.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(s.$2, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: qalbeArabicStyle(fontSize: 19)),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(s.$3, style: qalbeBnStyle(fontSize: 13, height: 1.55)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
