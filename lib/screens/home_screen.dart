import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/offline_library.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'qibla_compass_screen.dart';
import 'taqwa_shield_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onJumpTab;
  const HomeScreen({super.key, required this.onJumpTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
  Timer? _clock;
  DateTime _now = DateTime.now();

  String get _todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _load();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final start = p.getInt('qalbe_streak_start') ?? DateTime.now().millisecondsSinceEpoch;
    if (!p.containsKey('qalbe_streak_start')) {
      await p.setInt('qalbe_streak_start', start);
    }
    final map = <String, bool>{};
    for (final k in ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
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
    final p = await SharedPreferences.getInstance();
    await p.setBool('qalbe_namaz_${_todayKey}_$key', next);
    if (!mounted) return;
    setState(() => _namaz[key] = next);
  }

  Future<void> _setNightly(String status) async {
    QalbeNativeBridge.vibrate(status == 'won' ? 'victory' : 'tasbih_tick');
    final p = await SharedPreferences.getInstance();
    await p.setString('qalbe_nightly_$_todayKey', status);
    if (!mounted) return;
    setState(() => _nightlyStatus = status);
  }

  Future<void> _resetStreak() async {
    final p = await SharedPreferences.getInstance();
    final days = ((DateTime.now().millisecondsSinceEpoch - _streakStartMs) ~/ 86400000).clamp(0, 99999);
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
    final p = await SharedPreferences.getInstance();
    final next = _victories + 1;
    await p.setInt('qalbe_victories', next);
    if (mounted) setState(() => _victories = next);
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final elapsedSec = ((_now.millisecondsSinceEpoch - _streakStartMs) ~/ 1000).clamp(0, 999999999);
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

    final dayIdx = _now.millisecondsSinceEpoch ~/ 86400000;
    final miracle = kQuranMiracles[dayIdx % kQuranMiracles.length];
    final dailyAyat = kQuranAyats[dayIdx % kQuranAyats.length];
    final completedNamaz = _namaz.values.where((v) => v).length;
    final nextPrayer = computeNextPrayer(_now);
    final npH = nextPrayer.remaining.inHours.toString().padLeft(2, '0');
    final npM = (nextPrayer.remaining.inMinutes % 60).toString().padLeft(2, '0');
    final npS = (nextPrayer.remaining.inSeconds % 60).toString().padLeft(2, '0');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF0E3A7A), Color(0xFF0D6E7A)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B3A75).withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.mosque_rounded, color: Color(0xFF67E8F9), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'পরবর্তী ওয়াক্ত: ${nextPrayer.nameBn} (${toBnDigits(nextPrayer.timeStr)})',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    const Text(
                      '১০০% অফলাইন · প্রশান্ত হৃদয়ের রুটিন',
                      style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${toBnDigits(npH)}:${toBnDigits(npM)}:${toBnDigits(npS)}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
            child: CustomPaint(
              painter: const IslamicGeometricPainter(),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10),
                            ],
                          ),
                          child: ClipOval(child: Image.asset('assets/images/qalbe_salim_logo.png', fit: BoxFit.cover)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'সূরা আশ-শুআরা · ২৬:৮৯',
                                style: TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Qalbe Salim · প্রশান্ত হৃদয়ের সঙ্গী',
                                style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'إِلَّا مَنْ أَتَى اللَّهَ بِقَلْبٍ سَلِيمٍ',
                      textAlign: TextAlign.right,
                      style: qalbeArabicStyle(color: Colors.white, fontSize: 30, height: 1.95),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '“ইল্লা মান আতাল্লাহা বি ক্বালবিন সালীম”',
                      style: TextStyle(color: Color(0xFF67E8F9), fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'সেদিন সফল হবে সে-ই, যে আল্লাহর কাছে প্রশান্ত ও পবিত্র হৃদয় নিয়ে আসবে।',
                      style: TextStyle(color: Color(0xFFE0F2FE), fontSize: 13.5, height: 1.45),
                    ),
                    const SizedBox(height: 18),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      elevation: 6,
                      shadowColor: Colors.black.withValues(alpha: 0.3),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TaqwaShieldScreen(
                                totalVictories: _victories,
                                onVictory: _recordVictory,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: QalbePalette.primaryBtnGradient,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 26),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'তাকওয়া ঢাল - চাপুন',
                                      style: TextStyle(color: Color(0xFF06204A), fontSize: 19, fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      'তাড়না এলে সাথে সাথে চাপুন · ১০ মিনিটের সুরক্ষা',
                                      style: TextStyle(color: Color(0xFF3B5B78), fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF4FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.arrow_forward_ios_rounded, color: QalbePalette.royalBlue, size: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.15,
          children: [
            _quickTile(
              title: 'কিবলা কম্পাস',
              sub: 'Java সেন্সর · কাবা দিক',
              icon: Icons.explore_rounded,
              colors: const [Color(0xFF059669), Color(0xFF0891B2)],
              isDark: isDark,
              onTap: () {
                QalbeNativeBridge.vibrate('tasbih_tick');
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
                );
              },
            ),
            _quickTile(
              title: '৯৯ নাম ও আয়াত',
              sub: 'আসমাউল হুসনা ও হাদিস',
              icon: Icons.auto_awesome_rounded,
              colors: const [Color(0xFF1D4ED8), Color(0xFF0284C7)],
              isDark: isDark,
              onTap: () {
                QalbeNativeBridge.vibrate('tasbih_tick');
                widget.onJumpTab(1);
              },
            ),
            _quickTile(
              title: 'তাসবিহ ও জিকির',
              sub: 'সকাল-সন্ধ্যার আমল',
              icon: Icons.nights_stay_rounded,
              colors: const [Color(0xFF0891B2), Color(0xFF0E7490)],
              isDark: isDark,
              onTap: () {
                QalbeNativeBridge.vibrate('tasbih_tick');
                widget.onJumpTab(2);
              },
            ),
            _quickTile(
              title: 'নাম, সন্তান ও দাম্পত্য',
              sub: 'কোরআন, হাদিস ও বিজ্ঞান',
              icon: Icons.favorite_rounded,
              colors: const [Color(0xFF6D28D9), Color(0xFF2563EB)],
              isDark: isDark,
              onTap: () {
                QalbeNativeBridge.vibrate('tasbih_tick');
                widget.onJumpTab(3);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.local_fire_department_rounded, color: QalbePalette.emerald, size: 20),
                      SizedBox(width: 6),
                      Text('পবিত্র দিনের স্ট্রিক', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: QalbePalette.violet.withValues(alpha: isDark ? 0.25 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: isDark ? const Color(0xFFC4B5FD) : QalbePalette.violet,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _unitBox(toBnDigits(days.toString().padLeft(2, '0')), 'দিন', QalbePalette.emerald, isDark),
                  const SizedBox(width: 8),
                  _unitBox(toBnDigits(hours.toString().padLeft(2, '0')), 'ঘণ্টা', QalbePalette.cyan, isDark),
                  const SizedBox(width: 8),
                  _unitBox(toBnDigits(mins.toString().padLeft(2, '0')), 'মিনিট', QalbePalette.royalBlue, isDark),
                  const SizedBox(width: 8),
                  _unitBox(toBnDigits(secs.toString().padLeft(2, '0')), 'সেকেন্ড', QalbePalette.violet, isDark),
                ],
              ),
              const SizedBox(height: 14),
              const Text('আজকে আপনি কি জিতেছেন?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _setNightly('won'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        backgroundColor: _nightlyStatus == 'won'
                            ? QalbePalette.emerald
                            : (isDark ? const Color(0xFF102546) : const Color(0xFFEEF5FD)),
                        foregroundColor: _nightlyStatus == 'won'
                            ? Colors.white
                            : (isDark ? Colors.white : QalbePalette.lightInk),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('হ্যাঁ, আলহামদুলিল্লাহ', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _setNightly('trying'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        backgroundColor: _nightlyStatus == 'trying'
                            ? QalbePalette.violet
                            : (isDark ? const Color(0xFF102546) : const Color(0xFFEEF5FD)),
                        foregroundColor: _nightlyStatus == 'trying'
                            ? Colors.white
                            : (isDark ? Colors.white : QalbePalette.lightInk),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('চেষ্টা করছি', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'সর্বোচ্চ: ${toBnDigits(days > _bestDays ? days : _bestDays)} দিন · বিজয়: ${toBnDigits(_victories)}',
                    style: TextStyle(fontSize: 12, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                  ),
                  TextButton(
                    onPressed: _resetStreak,
                    child: const Text('রিসেট', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('আজকের ৫ ওয়াক্ত নামাজ', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(
                        'আদায় হয়েছে: ${toBnDigits(completedNamaz)} / ৫ ওয়াক্ত',
                        style: TextStyle(fontSize: 12, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => widget.onJumpTab(2),
                    child: const Text('তাসবিহ খুলুন', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final item in const [
                    ('fajr', 'ফজর'),
                    ('dhuhr', 'যোহর'),
                    ('asr', 'আসর'),
                    ('maghrib', 'মাগরিব'),
                    ('isha', 'এশা'),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: GestureDetector(
                          onTap: () => _toggleNamaz(item.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              gradient: (_namaz[item.$1] ?? false) ? QalbePalette.primaryBtnGradient : null,
                              color: (_namaz[item.$1] ?? false)
                                  ? null
                                  : (isDark ? const Color(0xFF0E2240) : const Color(0xFFF3F8FF)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: (_namaz[item.$1] ?? false)
                                    ? Colors.transparent
                                    : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  (_namaz[item.$1] ?? false) ? Icons.check_circle_rounded : Icons.circle_outlined,
                                  size: 20,
                                  color: (_namaz[item.$1] ?? false) ? Colors.white : QalbePalette.cyan,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.$2,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: (_namaz[item.$1] ?? false)
                                        ? Colors.white
                                        : (isDark ? Colors.white : QalbePalette.lightInk),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'সকালের কোরআনের মুজিযা · ${miracle.surahRef}',
                    style: const TextStyle(color: QalbePalette.cyan, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: '${miracle.titleBn}\n${miracle.arabic}\n${miracle.meaningBn}'));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('মুজিযা কপি হয়েছে')));
                    },
                    icon: const Icon(Icons.copy_rounded, size: 17, color: QalbePalette.cyan),
                  ),
                ],
              ),
              Text(miracle.titleBn, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  miracle.arabic,
                  textAlign: TextAlign.right,
                  style: qalbeArabicStyle(
                    fontSize: 23,
                    color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepEmerald,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(miracle.meaningBn, style: const TextStyle(fontSize: 13.5, height: 1.5)),
              const SizedBox(height: 6),
              Text(
                miracle.reflectionBn,
                style: TextStyle(fontSize: 13, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'আজকের তাদাব্বুর আয়াত · ${dailyAyat.surah}',
                style: TextStyle(
                  color: isDark ? const Color(0xFFC4B5FD) : QalbePalette.violet,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  dailyAyat.arabic,
                  textAlign: TextAlign.right,
                  style: qalbeArabicStyle(
                    fontSize: 23,
                    color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepEmerald,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(dailyAyat.pronunciation, style: const TextStyle(color: QalbePalette.cyan, fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 4),
              Text(dailyAyat.meaningBn, style: const TextStyle(fontSize: 13.5, height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickTile({
    required String title,
    required String sub,
    required IconData icon,
    required List<Color> colors,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: qalbeCardDecoration(isDark),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: colors.first.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unitBox(String val, String label, Color accent, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0E2240) : const Color(0xFFF3F8FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
        ),
        child: Column(
          children: [
            Text(val, style: TextStyle(color: accent, fontSize: 22, fontWeight: FontWeight.w800)),
            Text(label, style: TextStyle(fontSize: 11, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
          ],
        ),
      ),
    );
  }
}
