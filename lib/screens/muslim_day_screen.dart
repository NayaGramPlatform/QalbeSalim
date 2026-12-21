import 'dart:async';
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../data/offline_library.dart';
import '../services/global_prayer_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/notification_center_sheet.dart';
import 'digital_tasbih_screen.dart';
import 'munajat_duas_screen.dart';
import 'surah_reader_screen.dart';
import 'world_prayer_settings_screen.dart';

class _IslamicEvent {
  final String hijriLabel;
  final String titleBn;
  final String detailBn;
  final IconData icon;
  final Color color;

  const _IslamicEvent({
    required this.hijriLabel,
    required this.titleBn,
    required this.detailBn,
    required this.icon,
    required this.color,
  });
}

const List<_IslamicEvent> kIslamicEvents = [
  _IslamicEvent(
    hijriLabel: '১ রমজান',
    titleBn: 'পবিত্র মাহে রমজান',
    detailBn: 'ফরজ সিয়াম, তারাবিহ ও কোরআন নাযিলের বরকতময় মাস। (সূরা বাকারা ২:১৮৫)',
    icon: Icons.nights_stay_rounded,
    color: QalbePalette.emerald,
  ),
  _IslamicEvent(
    hijriLabel: 'রমজানের শেষ দশকের বিজোড় রাত',
    titleBn: 'লাইলাতুল কদর',
    detailBn: 'হাজার মাসের চেয়েও উত্তম মহিমান্বিত রজনী। (সূরা কদর ৯৭:৩)',
    icon: Icons.auto_awesome_rounded,
    color: QalbePalette.violet,
  ),
  _IslamicEvent(
    hijriLabel: '১ শাওয়াল',
    titleBn: 'ঈদুল ফিতর',
    detailBn: 'সিয়াম সাধনা শেষে ফিতরা আদায় ও আনন্দের ঈদ। (সহীহ বুখারী ৯৫২)',
    icon: Icons.celebration_rounded,
    color: QalbePalette.royalBlue,
  ),
  _IslamicEvent(
    hijriLabel: '৯ জিলহজ',
    titleBn: 'আরাফার দিন (সিয়াম)',
    detailBn: 'আরাফার দিনের রোজা পূর্ববর্তী ও পরবর্তী দুই বছরের গুনাহ মাফ করে। (সহীহ মুসলিম ১১৬২)',
    icon: Icons.wb_sunny_rounded,
    color: QalbePalette.gold,
  ),
  _IslamicEvent(
    hijriLabel: '১০ জিলহজ',
    titleBn: 'ঈদুল আযহা ও কুরবানি',
    detailBn: 'হযরত ইবরাহীম (আ.)-এর ত্যাগের স্মরণে ঈদ ও কুরবানি। (সূরা কাওসার ১০৮:২)',
    icon: Icons.mosque_rounded,
    color: QalbePalette.cyan,
  ),
  _IslamicEvent(
    hijriLabel: '১০ মুহাররম',
    titleBn: 'পবিত্র আশুরা',
    detailBn: 'আশুরার রোজা বিগত এক বছরের সগীরা গুনাহ মোচন করে। (সহীহ মুসলিম ১১৬২)',
    icon: Icons.star_rounded,
    color: QalbePalette.sapphire,
  ),
];

class MuslimDayScreen extends StatefulWidget {
  const MuslimDayScreen({super.key});

  @override
  State<MuslimDayScreen> createState() => _MuslimDayScreenState();
}

class _MuslimDayScreenState extends State<MuslimDayScreen> {
  final ValueNotifier<DateTime> _clock = ValueNotifier<DateTime>(DateTime.now());
  Timer? _timer;
  int _todayTasbihTotal = 0;

  static const List<(String, String)> _amalItems = [
    ('fajr', 'ফজরের নামাজ জামাতে / সময়মতো আদায়'),
    ('dhuhr', 'যোহরের নামাজ আদায়'),
    ('asr', 'আসরের নামাজ আদায়'),
    ('maghrib', 'মাগরিবের নামাজ আদায়'),
    ('isha', 'এশার নামাজ ও বিতর আদায়'),
    ('quran', 'দৈনিক কুরআন তিলাওয়াত'),
    ('azkar', 'সকাল ও সন্ধ্যার মাসনূন যিকির'),
    ('durood', 'নবী (সা.)-এর ওপর দরূদ শরীফ পাঠ'),
    ('sadaqah', 'সাদাকাহ / পিতা-মাতা ও মানুষের খেদমত'),
  ];

  final Map<String, bool> _amalDone = {};

  String get _todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _loadProgress();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _clock.value = DateTime.now();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clock.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final p = await QalbeNativeBridge.getPrefs();
    final map = <String, bool>{};
    for (final item in _amalItems) {
      map[item.$1] = p.getBool('qalbe_muslimday_${_todayKey}_${item.$1}') ?? false;
    }
    final tasbih = p.getInt('qalbe_tasbih_today_total_$_todayKey') ?? 0;
    if (!mounted) return;
    setState(() {
      _amalDone
        ..clear()
        ..addAll(map);
      _todayTasbihTotal = tasbih;
    });
  }

  Future<void> _toggleAmal(String key) async {
    QalbeNativeBridge.playSound('toggle');
    final next = !(_amalDone[key] ?? false);
    setState(() => _amalDone[key] = next);
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_muslimday_${_todayKey}_$key', next);
  }

  String _formatGregorianBn(DateTime dt) {
    const months = [
      'জানুয়ারি',
      'ফেব্রুয়ারি',
      'মার্চ',
      'এপ্রিল',
      'মে',
      'জুন',
      'জুলাই',
      'আগস্ট',
      'সেপ্টেম্বর',
      'অক্টোবর',
      'নভেম্বর',
      'ডিসেম্বর',
    ];
    return '${QalbeLocaleService.formatDigits(dt.day)} ${months[dt.month - 1]} ${QalbeLocaleService.formatDigits(dt.year)}';
  }

  String _formatCountdown(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${QalbeLocaleService.formatDigits(h.toString().padLeft(2, '0'))}:${QalbeLocaleService.formatDigits(m.toString().padLeft(2, '0'))}:${QalbeLocaleService.formatDigits(s.toString().padLeft(2, '0'))}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doneCount = _amalDone.values.where((v) => v).length;
    final totalAmal = _amalItems.length;
    final pct = totalAmal == 0 ? 0.0 : doneCount / totalAmal;

    return ValueListenableBuilder<int>(
      valueListenable: GlobalPrayerService.notifier,
      builder: (_, __, ___) {
        final localNow = GlobalPrayerService.cityNow();
        final city = GlobalPrayerService.currentCity;
        final hijri = computeHijriDateBn(localNow);
        final daySeed = localNow.year * 366 + localNow.month * 31 + localNow.day;
        final dailyAyat = kQuranAyats[daySeed % kQuranAyats.length];
        final dailyHadith = kSahihHadiths[daySeed % kSahihHadiths.length];
        final dailyDua = kEssentialDuas[daySeed % kEssentialDuas.length];
        final dailyZikr = kMasnoonZikrs[daySeed % kMasnoonZikrs.length];

        return Scaffold(
          appBar: AppBar(
            title: Text(
              QalbeLocaleService.t('muslim_day_title'),
              style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
            ),
            actions: [
              IconButton(
                tooltip: QalbeLocaleService.tr('শহর ও হিজরি সেটিংস', 'City & Hijri Settings'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()),
                ),
                icon: const Icon(Icons.public_rounded, color: QalbePalette.cyan),
              ),
              IconButton(
                tooltip: QalbeLocaleService.tr('স্মার্ট নোটিফিকেশন', 'Smart Notifications'),
                onPressed: () => showNotificationCenterSheet(context),
                icon: const Icon(Icons.notifications_active_outlined, color: QalbePalette.gold),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              // 1. Today's Islamic Date, Next Prayer & Personal Progress Hero
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(painter: IslamicGeometricPainter(color: Color(0x18FFFFFF))),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hijri,
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFA5F3FC),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      '${_formatGregorianBn(localNow)} · ${city.displayLabelBn}',
                                      style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.8),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${QalbeLocaleService.formatDigits((pct * 100).round())}%',
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 7,
                              backgroundColor: Colors.white.withValues(alpha: 0.18),
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF34D399)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'আজকের আমল: ${QalbeLocaleService.formatDigits(doneCount)}/${QalbeLocaleService.formatDigits(totalAmal)}',
                                style: qalbeBnStyle(color: Colors.white, fontSize: 11.8, fontWeight: FontWeight.w700),
                              ),
                              const Spacer(),
                              Text(
                                'আজকের তাসবিহ: ${QalbeLocaleService.formatDigits(_todayTasbihTotal)} বার',
                                style: qalbeBnStyle(
                                  color: const Color(0xFFCCFBF1),
                                  fontSize: 11.8,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<DateTime>(
                            valueListenable: _clock,
                            builder: (_, now, __) {
                              final next = computeNextPrayer(now);
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.mosque_rounded, color: Color(0xFFA5F3FC), size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'পরবর্তী নামাজ: ${next.nameBn} (${next.timeStr})',
                                        style: qalbeBnStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    Text(
                                      _formatCountdown(next.remaining),
                                      style: qalbeBnStyle(
                                        color: const Color(0xFF6EE7B7),
                                        fontSize: 12.8,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Daily Amal Tracker
              _cardWrapper(
                isDark: isDark,
                title: QalbeLocaleService.tr('দৈনিক আমল ট্র্যাকার', 'Daily Amal Tracker'),
                icon: Icons.task_alt_rounded,
                accent: QalbePalette.emerald,
                child: Column(
                  children: _amalItems.map((item) {
                    final checked = _amalDone[item.$1] ?? false;
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: QalbePalette.emerald,
                      title: Text(
                        item.$2,
                        style: qalbeBnStyle(
                          fontSize: 13,
                          fontWeight: checked ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      value: checked,
                      onChanged: (_) => _toggleAmal(item.$1),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Daily Quran Ayah
              _cardWrapper(
                isDark: isDark,
                title: QalbeLocaleService.t('ayah_of_day'),
                icon: Icons.menu_book_rounded,
                accent: QalbePalette.royalBlue,
                trailing: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SurahReaderScreen(startInAll114: true)),
                  ),
                  child: Text(QalbeLocaleService.tr('১১৪ সূরা', '114 Surahs'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      dailyAyat.arabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: qalbeArabicStyle(fontSize: 22, height: 1.9),
                    ),
                    const SizedBox(height: 8),
                    Text(dailyAyat.meaningBn, style: qalbeBnStyle(fontSize: 13.2, height: 1.5)),
                    const SizedBox(height: 6),
                    Text(
                      'সূত্র: ${dailyAyat.surah}',
                      style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w700, color: QalbePalette.royalBlue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 4. Daily Sahih Hadith
              _cardWrapper(
                isDark: isDark,
                title: QalbeLocaleService.t('hadith_of_day'),
                icon: Icons.auto_stories_rounded,
                accent: QalbePalette.cyan,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      dailyHadith.arabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: qalbeArabicStyle(fontSize: 20, height: 1.85),
                    ),
                    const SizedBox(height: 8),
                    Text(dailyHadith.textBn, style: qalbeBnStyle(fontSize: 13.2, height: 1.55)),
                    const SizedBox(height: 6),
                    Text(
                      'সূত্র: ${dailyHadith.source}',
                      style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w700, color: QalbePalette.cyan),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 5. Daily Dua & Daily Dhikr Quick Cards
              _cardWrapper(
                isDark: isDark,
                title: QalbeLocaleService.t('dua_of_day'),
                icon: Icons.volunteer_activism_rounded,
                accent: QalbePalette.violet,
                trailing: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MunajatDuasScreen()),
                  ),
                  child: Text(QalbeLocaleService.tr('১৮টি মুনাজাত', '18 Munajat Duas'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(dailyDua.titleBn, style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                    const SizedBox(height: 6),
                    Text(
                      dailyDua.arabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: qalbeArabicStyle(fontSize: 21, height: 1.85),
                    ),
                    const SizedBox(height: 6),
                    Text(dailyDua.meaningBn, style: qalbeBnStyle(fontSize: 13, height: 1.5)),
                    const SizedBox(height: 5),
                    Text(
                      'সূত্র: ${dailyDua.source}',
                      style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w700, color: QalbePalette.violet),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              _cardWrapper(
                isDark: isDark,
                title: QalbeLocaleService.tr('আজকের যিকির ও তাসবিহ', 'Daily Dhikr & Tasbih'),
                icon: Icons.radio_button_checked_rounded,
                accent: QalbePalette.emerald,
                trailing: TextButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DigitalTasbihScreen()),
                    );
                    _loadProgress();
                  },
                  child: Text(QalbeLocaleService.tr('তাসবিহ খুলুন', 'Open Tasbih'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(dailyZikr.titleBn, style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                    const SizedBox(height: 6),
                    Text(
                      dailyZikr.arabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: qalbeArabicStyle(fontSize: 21, height: 1.85),
                    ),
                    const SizedBox(height: 6),
                    Text(dailyZikr.meaningBn, style: qalbeBnStyle(fontSize: 13, height: 1.5)),
                    const SizedBox(height: 5),
                    Text(
                      'ফজিলত: ${dailyZikr.virtueBn}',
                      style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w700, color: QalbePalette.emerald),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 6. Islamic Events Calendar
              _cardWrapper(
                isDark: isDark,
                title: QalbeLocaleService.tr('গুরুত্বপূর্ণ ইসলামী দিবসসমূহ', 'Important Islamic Days'),
                icon: Icons.event_available_rounded,
                accent: QalbePalette.gold,
                child: Column(
                  children: kIslamicEvents.map((ev) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF102437) : const Color(0xFFF6FAFD),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: ev.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(ev.icon, color: ev.color, size: 19),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${ev.titleBn} · ${ev.hijriLabel}',
                                    style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ev.detailBn,
                                    style: qalbeBnStyle(
                                      fontSize: 11.5,
                                      height: 1.4,
                                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _cardWrapper({
    required bool isDark,
    required String title,
    required IconData icon,
    required Color accent,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? QalbePalette.darkBorder : const Color(0xFFD8E5F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900)),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
