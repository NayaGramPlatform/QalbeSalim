import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/offline_library.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/notification_center_sheet.dart';
import 'qibla_compass_screen.dart';
import 'taqwa_shield_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onJumpTab;

  const HomeScreen({super.key, required this.onJumpTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<DateTime> _clockNotifier = ValueNotifier<DateTime>(DateTime.now());
  Timer? _clock;

  int _streakStartMs = DateTime.now().millisecondsSinceEpoch;
  int _bestDays = 0;
  int _victories = 0;
  String? _nightlyStatus;

  final Map<String, bool> _namaz = {
    'fajr': false,
    'dhuhr': false,
    'asr': false,
    'maghrib': false,
    'isha': false,
  };

  String get _todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _load();
    // Isolated ValueNotifier clock: ZERO full-screen setState rebuilds every second (120fps smooth!)
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        _clockNotifier.value = DateTime.now();
      }
    });
  }

  Future<void> _load() async {
    final p = await QalbeNativeBridge.getPrefs();
    final start = p.getInt('qalbe_streak_start') ?? DateTime.now().millisecondsSinceEpoch;
    if (!p.containsKey('qalbe_streak_start')) {
      await p.setInt('qalbe_streak_start', start);
    }
    final map = <String, bool>{};
    for (final k in const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      map[k] = p.getBool('qalbe_namaz_${_todayKey}_$k') ?? false;
    }
    if (!mounted) return;
    setState(() {
      _streakStartMs = start;
      _bestDays = p.getInt('qalbe_best_days') ?? 0;
      _victories = p.getInt('qalbe_victories') ?? 0;
      _nightlyStatus = p.getString('qalbe_nightly_$_todayKey');
      _namaz.addAll(map);
    });
  }

  Future<void> _toggleNamaz(String key) async {
    QalbeNativeBridge.vibrate('tasbih_tick');
    final next = !(_namaz[key] ?? false);
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_namaz_${_todayKey}_$key', next);
    if (!mounted) return;
    setState(() => _namaz[key] = next);
  }

  Future<void> _setNightly(String status) async {
    QalbeNativeBridge.vibrate(status == 'won' ? 'victory' : 'tasbih_tick');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setString('qalbe_nightly_$_todayKey', status);
    if (!mounted) return;
    setState(() => _nightlyStatus = status);
  }

  Future<void> _resetStreak() async {
    final p = await QalbeNativeBridge.getPrefs();
    final days = ((DateTime.now().millisecondsSinceEpoch - _streakStartMs) ~/ 86400000)
        .clamp(0, 99999);
    final best = days > _bestDays ? days : _bestDays;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await p.setInt('qalbe_best_days', best);
    await p.setInt('qalbe_streak_start', nowMs);
    if (!mounted) return;
    setState(() {
      _bestDays = best;
      _streakStartMs = nowMs;
    });
  }

  Future<void> _recordVictory() async {
    final p = await QalbeNativeBridge.getPrefs();
    final next = _victories + 1;
    await p.setInt('qalbe_victories', next);
    if (mounted) setState(() => _victories = next);
  }

  @override
  void dispose() {
    _clock?.cancel();
    _clockNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = DateTime.now();
    final daySeed = today.year * 366 + today.month * 31 + today.day;
    final dailyAyat = kQuranAyats[daySeed % kQuranAyats.length];
    final dailyHadith = kSahihHadiths[daySeed % kSahihHadiths.length];
    final dailySchedule = computeDailyPrayers(today);
    final completedNamaz = _namaz.values.where((v) => v).length;

    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // 1. Flagship Muslim-Day + Telegram Next-Prayer Hero Banner
        _buildPrayerHeroCard(context, today, dailySchedule),

        const SizedBox(height: 16),

        // 2. Crisp 4x2 Vector Quick-Action Grid
        _buildQuickActionGrid(context, isDark),

        const SizedBox(height: 16),

        // 3. 5-Waqt Daily Namaz Tracker
        _buildNamazTrackerCard(isDark, dailySchedule, completedNamaz),

        const SizedBox(height: 16),

        // 4. Purity Streak & Taqwa Shield Card (isolated 1s ValueListenableBuilder)
        _buildPurityStreakCard(context, isDark),

        const SizedBox(height: 16),

        // 5. Nightly Muhasaba Check-In
        _buildNightlyMuhasabaCard(isDark),

        const SizedBox(height: 16),

        // 6. Daily Quran Ayat
        _buildDailyAyatCard(context, isDark, dailyAyat),

        const SizedBox(height: 14),

        // 7. Daily Sahih Hadith
        _buildDailyHadithCard(context, isDark, dailyHadith),
      ],
    );
  }

  Widget _buildPrayerHeroCard(
    BuildContext context,
    DateTime today,
    List<PrayerWaqt> schedule,
  ) {
    final hijri = computeHijriDateBn(today);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: IslamicGeometricPainter(color: Color(0x18FFFFFF))),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Hijri Date + Notification Shortcut
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 14,
                              color: Color(0xFF99F6E4),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              hijri,
                              style: qalbeBnStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          QalbeNativeBridge.playSound('click');
                          showNotificationCenterSheet(context);
                        },
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: QalbePalette.softGold.withValues(alpha: 0.24),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: QalbePalette.softGold.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.notifications_active_rounded,
                                size: 14,
                                color: Color(0xFFFDE68A),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'রিমাইন্ডার',
                                style: qalbeBnStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Isolated Live Next-Prayer Countdown
                  ValueListenableBuilder<DateTime>(
                    valueListenable: _clockNotifier,
                    builder: (_, now, __) {
                      final next = computeNextPrayer(now);
                      final rem = next.remaining;
                      final hh = rem.inHours.toString().padLeft(2, '0');
                      final mm = (rem.inMinutes % 60).toString().padLeft(2, '0');
                      final ss = (rem.inSeconds % 60).toString().padLeft(2, '0');
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'পরবর্তী ওয়াক্ত · ঢাকা (হানাফি)',
                                  style: qalbeBnStyle(
                                    color: const Color(0xFFCCFBF1),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      next.nameBn,
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      next.timeStr,
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFFDE68A),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'বাকি সময়',
                                  style: qalbeBnStyle(
                                    color: const Color(0xFF99F6E4),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${toBnDigits(hh)}:${toBnDigits(mm)}:${toBnDigits(ss)}',
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  // Inline 5-Waqt Astronomical Prayer Strip
                  ValueListenableBuilder<DateTime>(
                    valueListenable: _clockNotifier,
                    builder: (_, now, __) {
                      final nextName = computeNextPrayer(now).nameBn;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: schedule.map((w) {
                            final isNext = w.nameBn == nextName;
                            return Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                                decoration: BoxDecoration(
                                  color: isNext
                                      ? Colors.white.withValues(alpha: 0.20)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      w.nameBn,
                                      style: qalbeBnStyle(
                                        color: isNext
                                            ? const Color(0xFFFDE68A)
                                            : const Color(0xFFCCFBF1),
                                        fontSize: 11,
                                        fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      w.formatted12hBn,
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionGrid(BuildContext context, bool isDark) {
    final actions = [
      _QuickAction(
        title: 'ক্বিবলা',
        icon: Icons.explore_rounded,
        color: QalbePalette.gold,
        onTap: () {
          QalbeNativeBridge.playSound('click');
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
          );
        },
      ),
      _QuickAction(
        title: 'তাসবিহ',
        icon: Icons.fingerprint_rounded,
        color: QalbePalette.emerald,
        onTap: () => widget.onJumpTab(2),
      ),
      _QuickAction(
        title: 'কোরআন',
        icon: Icons.menu_book_rounded,
        color: QalbePalette.royalBlue,
        onTap: () => widget.onJumpTab(1),
      ),
      _QuickAction(
        title: 'নোটিফিকেশন',
        icon: Icons.notifications_active_rounded,
        color: QalbePalette.skyBlue,
        onTap: () {
          QalbeNativeBridge.playSound('click');
          showNotificationCenterSheet(context);
        },
      ),
      _QuickAction(
        title: 'তাকওয়া শিল্ড',
        icon: Icons.shield_rounded,
        color: QalbePalette.violet,
        onTap: () {
          QalbeNativeBridge.playSound('click');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaqwaShieldScreen(
                totalVictories: _victories,
                onVictory: _recordVictory,
              ),
            ),
          );
        },
      ),
      _QuickAction(
        title: 'নাম ও পরিবার',
        icon: Icons.favorite_rounded,
        color: const Color(0xFFE11D48),
        onTap: () => widget.onJumpTab(3),
      ),
      _QuickAction(
        title: 'গোপন ডায়েরি',
        icon: Icons.lock_rounded,
        color: QalbePalette.cyan,
        onTap: () => widget.onJumpTab(4),
      ),
      _QuickAction(
        title: '৯৯ নাম',
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFFD97706),
        onTap: () => widget.onJumpTab(1),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
        ),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: actions.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 8,
          childAspectRatio: 0.88,
        ),
        itemBuilder: (_, i) {
          final item = actions[i];
          return InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: item.color.withValues(alpha: isDark ? 0.35 : 0.20),
                    ),
                  ),
                  child: Icon(item.icon, color: item.color, size: 24),
                ),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNamazTrackerCard(
    bool isDark,
    List<PrayerWaqt> schedule,
    int completed,
  ) {
    final progress = completed / 5.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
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
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.mosque_rounded, color: QalbePalette.emerald, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'আজকের ৫ ওয়াক্ত নামাজ ট্র্যাকার',
                  style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${toBnDigits(completed)}/৫',
                  style: qalbeBnStyle(
                    color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: isDark ? const Color(0xFF1A3342) : const Color(0xFFE2EFEC),
              valueColor: const AlwaysStoppedAnimation<Color>(QalbePalette.emerald),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: schedule.map((w) {
              final done = _namaz[w.key] ?? false;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    onTap: () => _toggleNamaz(w.key),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      decoration: BoxDecoration(
                        color: done
                            ? QalbePalette.emerald
                            : (isDark ? const Color(0xFF142A37) : const Color(0xFFF3F8F7)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: done
                              ? QalbePalette.emerald
                              : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            size: 20,
                            color: done
                                ? Colors.white
                                : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            w.nameBn,
                            style: qalbeBnStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: done
                                  ? Colors.white
                                  : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPurityStreakCard(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
        ),
      ),
      child: ValueListenableBuilder<DateTime>(
        valueListenable: _clockNotifier,
        builder: (_, now, __) {
          final elapsedSec =
              ((now.millisecondsSinceEpoch - _streakStartMs) ~/ 1000).clamp(0, 999999999);
          final days = elapsedSec ~/ 86400;
          final hours = (elapsedSec % 86400) ~/ 3600;
          final mins = (elapsedSec % 3600) ~/ 60;
          final secs = elapsedSec % 60;
          final badge = days >= 30
              ? '১ মাসের বিজয়ী'
              : days >= 23
                  ? '২৩ দিনের দৃঢ় পথিক'
                  : days >= 7
                      ? '১ সপ্তাহের যোদ্ধা'
                      : days >= 1
                          ? 'প্রথম বিজয়ের পথে'
                          : 'নতুন পবিত্র সূচনা';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.shield_rounded, color: QalbePalette.violet, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'আত্মশুদ্ধি ও তাকওয়া স্ট্রিক',
                          style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '$badge · সর্বোচ্চ ${toBnDigits(_bestDays)} দিন · বিজয় ${toBnDigits(_victories)} বার',
                          style: qalbeBnStyle(
                            fontSize: 11.5,
                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'রিসেট করুন',
                    onPressed: () => _confirmReset(context),
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _timeUnit(isDark, toBnDigits(days), 'দিন'),
                  const SizedBox(width: 8),
                  _timeUnit(isDark, toBnDigits(hours.toString().padLeft(2, '0')), 'ঘণ্টা'),
                  const SizedBox(width: 8),
                  _timeUnit(isDark, toBnDigits(mins.toString().padLeft(2, '0')), 'মিনিট'),
                  const SizedBox(width: 8),
                  _timeUnit(isDark, toBnDigits(secs.toString().padLeft(2, '0')), 'সেকেন্ড'),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    QalbeNativeBridge.vibrate('taqwa_shield');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaqwaShieldScreen(
                          totalVictories: _victories,
                          onVictory: _recordVictory,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: QalbePalette.violet,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.emergency_rounded, size: 19),
                  label: Text(
                    'জরুরি তাকওয়া শিল্ড (গুনাহ থেকে বাঁচুন)',
                    style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _timeUnit(bool isDark, String val, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF142A37) : const Color(0xFFF3F8F7),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              val,
              style: qalbeBnStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: isDark ? QalbePalette.brightCyan : QalbePalette.sapphire,
              ),
            ),
            Text(
              label,
              style: qalbeBnStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNightlyMuhasabaCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bedtime_rounded, color: QalbePalette.cyan, size: 20),
              const SizedBox(width: 8),
              Text(
                'রাতের আত্মসমালোচনা (মুহাসাবা)',
                style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'আজকের দিনটি কি আল্লাহর সন্তুষ্টি ও পবিত্রতায় কাটিয়েছেন?',
            style: qalbeBnStyle(
              fontSize: 13,
              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _setNightly('won'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _nightlyStatus == 'won'
                        ? QalbePalette.emerald.withValues(alpha: 0.16)
                        : null,
                    side: BorderSide(
                      color: _nightlyStatus == 'won'
                          ? QalbePalette.emerald
                          : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.verified_rounded, size: 17, color: QalbePalette.emerald),
                  label: Text(
                    'আলহামদুলিল্লাহ, বিজয়ী',
                    style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _setNightly('tawbah'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _nightlyStatus == 'tawbah'
                        ? QalbePalette.softGold.withValues(alpha: 0.16)
                        : null,
                    side: BorderSide(
                      color: _nightlyStatus == 'tawbah'
                          ? QalbePalette.gold
                          : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.favorite_border_rounded, size: 17, color: QalbePalette.gold),
                  label: Text(
                    'তওবা করছি',
                    style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyAyatCard(BuildContext context, bool isDark, QuranAyat ayat) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: QalbePalette.emerald, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'আজকের কোরআন আয়াত · ${ayat.surah}',
                  style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: 'কপি করুন',
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  Clipboard.setData(
                    ClipboardData(text: '${ayat.arabic}\n${ayat.meaningBn}\n— ${ayat.surah}'),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('আয়াত কপি হয়েছে', style: qalbeBnStyle()),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ayat.arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: qalbeArabicStyle(
              fontSize: 21,
              color: isDark ? const Color(0xFFF0FDF4) : QalbePalette.deepSapphire,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ayat.meaningBn,
            style: qalbeBnStyle(fontSize: 13.5, height: 1.55, fontWeight: FontWeight.w600),
          ),
          if (ayat.lessonBn.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'শিক্ষা: ${ayat.lessonBn}',
                style: qalbeBnStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: isDark ? const Color(0xFFA7F3D0) : QalbePalette.deepEmerald,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailyHadithCard(BuildContext context, bool isDark, SahihHadith hadith) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories_rounded, color: QalbePalette.gold, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'আজকের সহীহ হাদিস · ${hadith.titleBn}',
                  style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          if (hadith.arabic.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              hadith.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: qalbeArabicStyle(fontSize: 18),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            hadith.textBn,
            style: qalbeBnStyle(fontSize: 13.5, height: 1.55),
          ),
          const SizedBox(height: 6),
          Text(
            'সূত্র: ${hadith.source}',
            style: qalbeBnStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? QalbePalette.softGold : QalbePalette.gold,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    QalbeNativeBridge.playSound('click');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('নতুন করে শুরু করবেন?', style: qalbeBnStyle(fontWeight: FontWeight.w800)),
        content: Text(
          'হতাশ হবেন না! আল্লাহর রহমত অসীম। খাঁটি তওবা করে আবার নতুন করে পবিত্রতার যাত্রা শুরু করুন।',
          style: qalbeBnStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('থাক', style: qalbeBnStyle()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _resetStreak();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: QalbePalette.emerald,
              foregroundColor: Colors.white,
            ),
            child: Text('হ্যাঁ, নতুন শুরু', style: qalbeBnStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _QuickAction {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
