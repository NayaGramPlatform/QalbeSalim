import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/offline_library.dart';
import '../theme/qalbe_theme.dart';
import 'taqwa_shield_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onJumpTab;
  const HomeScreen({super.key, required this.onJumpTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  static const _names = ['ফজর', 'যোহর', 'আসর', 'মাগরিব', 'এশা'];

  int _streakStartMs = DateTime.now().millisecondsSinceEpoch;
  Duration _elapsed = Duration.zero;
  Map<String, bool> _namaz = {for (final k in _keys) k: false};
  String? _nightly;
  int _victories = 0;
  Timer? _ticker;

  String get _todayKey {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _load();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsed = DateTime.now().difference(
          DateTime.fromMillisecondsSinceEpoch(_streakStartMs),
        );
      });
    });
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getInt('streak_start_ms');
    if (saved == null) {
      await p.setInt('streak_start_ms', _streakStartMs);
    } else {
      _streakStartMs = saved;
    }
    if (!mounted) return;
    setState(() {
      _namaz = {for (final k in _keys) k: p.getBool('namaz_${_todayKey}_$k') ?? false};
      _nightly = p.getString('nightly_$_todayKey');
      _victories = p.getInt('taqwa_victories') ?? 0;
      _elapsed = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(_streakStartMs),
      );
    });
  }

  Future<void> _toggleNamaz(String k) async {
    HapticFeedback.selectionClick();
    final p = await SharedPreferences.getInstance();
    final next = !(_namaz[k] ?? false);
    await p.setBool('namaz_${_todayKey}_$k', next);
    setState(() => _namaz[k] = next);
  }

  Future<void> _setNightly(String status) async {
    HapticFeedback.lightImpact();
    final p = await SharedPreferences.getInstance();
    await p.setString('nightly_$_todayKey', status);
    setState(() => _nightly = status);
  }

  Future<void> _resetStreak() async {
    final p = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    await p.setInt('streak_start_ms', now);
    setState(() {
      _streakStartMs = now;
      _elapsed = Duration.zero;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _badgeForDays(int d) {
    if (d >= 30) return '১ মাসের বিজয়ী';
    if (d >= 23) return '২৩ দিনের দৃঢ় পথিক';
    if (d >= 7) return '১ সপ্তাহের যোদ্ধা';
    if (d >= 1) return 'প্রথম পদক্ষেপ';
    return 'নতুন পবিত্র সূচনা';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? QalbePalette.darkCard : QalbePalette.lightCard;
    final borderColor = isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder;
    final days = _elapsed.inDays;
    final hrs = (_elapsed.inHours % 24).toString().padLeft(2, '0');
    final mins = (_elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final dayIdx = DateTime.now().millisecondsSinceEpoch ~/ 86400000;
    final miracle = kQuranMiracles[dayIdx % kQuranMiracles.length];
    final doneNamaz = _namaz.values.where((v) => v).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Flagship Sapphire-Cyan-Emerald Hero Card + Taqwa Shield Button
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: QalbePalette.heroGradient,
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x300B3A75),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Image.asset('assets/images/qalbe_salim_logo.png'),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'সূরা আশ-শুআরা · ২৬:৮৯',
                        style: GoogleFonts.hindSiliguri(
                          color: const Color(0xFF67E8F9),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'প্রশান্ত হৃদয়ের সঙ্গী',
                        style: GoogleFonts.hindSiliguri(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'إِلَّا مَنْ أَتَى اللَّهَ بِقَلْبٍ سَلِيمٍ',
                textAlign: TextAlign.right,
                style: GoogleFonts.amiriQuran(
                  color: Colors.white,
                  fontSize: 28,
                  height: 2.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '“ইল্লা মান আতাল্লাহা বি ক্বালবিন সালীম”',
                style: GoogleFonts.hindSiliguri(
                  color: const Color(0xFF67E8F9),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'সেদিন সফল হবে সে-ই, যে আল্লাহর কাছে প্রশান্ত হৃদয় নিয়ে আসবে।',
                style: GoogleFonts.hindSiliguri(
                  color: const Color(0xFFF0F9FF),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 20),
              // Dominant Focal CTA: Tactile White + Emerald-Blue Icon Taqwa Shield Button
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                elevation: 4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () async {
                    HapticFeedback.heavyImpact();
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TaqwaShieldScreen()),
                    );
                    _load();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: QalbePalette.primaryBtnGradient,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.shield_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'তাকওয়া ঢাল - চাপুন',
                                style: GoogleFonts.hindSiliguri(
                                  color: QalbePalette.lightInk,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '১০ মিনিট টিকে থাকুন · আয়াত, হাদিস ও কবর স্মরণ',
                                style: GoogleFonts.hindSiliguri(
                                  color: QalbePalette.lightMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF4FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            color: QalbePalette.royalBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick-Action Feature Grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.35,
          children: [
            _quickTile('৪১ আয়াত ও হাদিস', Icons.menu_book_rounded, QalbePalette.emerald,
                () => widget.onJumpTab(1), cardColor, borderColor),
            _quickTile('কোরআন মুজিযা', Icons.auto_awesome_rounded, QalbePalette.cyan,
                () => widget.onJumpTab(1), cardColor, borderColor),
            _quickTile('নামাজ ও তাসবিহ', Icons.nights_stay_rounded, QalbePalette.royalBlue,
                () => widget.onJumpTab(2), cardColor, borderColor),
            _quickTile('ডায়েরি ও দোয়া', Icons.lock_rounded, QalbePalette.violet,
                () => widget.onJumpTab(3), cardColor, borderColor),
          ],
        ),
        const SizedBox(height: 16),

        // Live Per-Second Purity Streak Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'পবিত্র দিনের স্ট্রিক কাউন্টার',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFF67E8F9) : QalbePalette.royalBlue,
                    ),
                  ),
                  Text(
                    _badgeForDays(days),
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFC4B5FD) : QalbePalette.violet,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _unitBox(toBnDigits(days.toString().padLeft(2, '0')), 'দিন', QalbePalette.emerald, isDark),
                  const SizedBox(width: 8),
                  _unitBox(toBnDigits(hrs), 'ঘণ্টা', QalbePalette.cyan, isDark),
                  const SizedBox(width: 8),
                  _unitBox(toBnDigits(mins), 'মিনিট', QalbePalette.royalBlue, isDark),
                  const SizedBox(width: 8),
                  _unitBox(toBnDigits(secs), 'সেকেন্ড', QalbePalette.violet, isDark),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '৭ দিন: ১ সপ্তাহের যোদ্ধা · ৩০ দিন: ১ মাসের বিজয়ী',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 11,
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                  ),
                  Text(
                    'বিজয়: ${toBnDigits(_victories)}',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: QalbePalette.emerald,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text(
                'আজকে আপনি কি জিতেছেন?',
                style: GoogleFonts.hindSiliguri(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _nightly == 'won'
                            ? QalbePalette.emerald
                            : (isDark ? const Color(0xFF132A4A) : const Color(0xFFF2F7FC)),
                        foregroundColor: _nightly == 'won'
                            ? Colors.white
                            : (isDark ? Colors.white : QalbePalette.lightInk),
                        elevation: 0,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => _setNightly('won'),
                      child: const Text('হ্যাঁ, আলহামদুলিল্লাহ'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _nightly == 'trying'
                            ? QalbePalette.violet
                            : (isDark ? const Color(0xFF132A4A) : const Color(0xFFF2F7FC)),
                        foregroundColor: _nightly == 'trying'
                            ? Colors.white
                            : (isDark ? Colors.white : QalbePalette.lightInk),
                        elevation: 0,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => _setNightly('trying'),
                      child: const Text('চেষ্টা করছি'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _resetStreak,
                  child: Text(
                    'স্ট্রিক নতুন করে শুরু করুন',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF67E8F9) : QalbePalette.royalBlue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 5-Waqt Namaz Quick Strip
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'আজকের ৫ ওয়াক্ত নামাজ',
                    style: GoogleFonts.hindSiliguri(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${toBnDigits(doneNamaz)} / ৫ ওয়াক্ত',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: QalbePalette.emerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_keys.length, (i) {
                  final k = _keys[i];
                  final done = _namaz[k] ?? false;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _toggleNamaz(k),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: done ? QalbePalette.primaryBtnGradient : null,
                        color: done
                            ? null
                            : (isDark ? const Color(0xFF0A1A30) : const Color(0xFFF3F8FE)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: done ? Colors.transparent : borderColor,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                            size: 18,
                            color: done ? Colors.white : QalbePalette.cyan,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _names[i],
                            style: GoogleFonts.hindSiliguri(
                              color: done
                                  ? Colors.white
                                  : (isDark ? Colors.white : QalbePalette.lightInk),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Morning Quran Miracle Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'সকালের কোরআনের মুজিযা · ${miracle.surahRef}',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: QalbePalette.cyan,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                miracle.titleBn,
                style: GoogleFonts.hindSiliguri(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                miracle.arabic,
                textAlign: TextAlign.right,
                style: GoogleFonts.amiriQuran(
                  fontSize: 23,
                  height: 2.0,
                  color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0A5C48),
                ),
              ),
              const SizedBox(height: 8),
              Text(miracle.meaningBn, style: GoogleFonts.hindSiliguri(fontSize: 14)),
              const SizedBox(height: 8),
              Text(
                miracle.reflectionBn,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 13,
                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickTile(String label, IconData icon, Color color, VoidCallback onTap,
      Color cardColor, Color borderColor) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.hindSiliguri(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unitBox(String value, String label, Color accent, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF09182D) : const Color(0xFFF3F8FE),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : accent,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.hindSiliguri(
                fontSize: 11,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
