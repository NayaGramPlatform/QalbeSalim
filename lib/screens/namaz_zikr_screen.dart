import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/offline_library.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/notification_center_sheet.dart';
import '../widgets/qalbe_components.dart';
import 'qibla_compass_screen.dart';
import 'ramadan_calendar_screen.dart';

class NamazZikrScreen extends StatefulWidget {
  const NamazZikrScreen({super.key});

  @override
  State<NamazZikrScreen> createState() => _NamazZikrScreenState();
}

class _NamazZikrScreenState extends State<NamazZikrScreen> {
  int _tasbihCount = 0;
  int _presetIdx = 0;
  String _period = 'morning';
  final Map<String, int> _zikrCounts = {};

  static const _presets = [
    ('সুবহানাল্লাহ', 'سُبْحَانَ اللَّهِ', 33),
    ('আলহামদুলিল্লাহ', 'الْحَمْدُ لِلَّهِ', 33),
    ('আল্লাহু আকবার', 'اللَّهُ أَكْبَرُ', 34),
    ('আস্তাগফিরুল্লাহ', 'أَسْتَغْفِرُ اللَّهَ', 100),
    ('লা ইলাহা ইল্লাল্লাহ', 'لَا إِلَٰهَ إِلَّا اللَّهُ', 100),
  ];

  String get _todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final counts = <String, int>{};
    for (final z in kMasnoonZikrs) {
      counts[z.id] = p.getInt('qalbe_zikr_${_todayKey}_${z.id}') ?? 0;
    }
    if (!mounted) return;
    setState(() {
      _tasbihCount = p.getInt('qalbe_tasbih_count') ?? 0;
      _presetIdx = p.getInt('qalbe_tasbih_preset') ?? 0;
      _zikrCounts.addAll(counts);
    });
  }

  Future<void> _tapTasbih() async {
    final preset = _presets[_presetIdx % _presets.length];
    final next = _tasbihCount + 1;
    QalbeNativeBridge.vibrate(next == preset.$3 ? 'tasbih_complete' : 'tasbih_tick');
    final p = await SharedPreferences.getInstance();
    await p.setInt('qalbe_tasbih_count', next);
    if (!mounted) return;
    setState(() => _tasbihCount = next);
  }

  Future<void> _resetTasbih() async {
    QalbeNativeBridge.vibrate('tasbih_tick');
    final p = await SharedPreferences.getInstance();
    await p.setInt('qalbe_tasbih_count', 0);
    if (!mounted) return;
    setState(() => _tasbihCount = 0);
  }

  Future<void> _incrementZikr(MasnoonZikr z) async {
    final cur = _zikrCounts[z.id] ?? 0;
    final next = cur >= z.targetCount ? 0 : cur + 1;
    QalbeNativeBridge.vibrate(next == z.targetCount ? 'tasbih_complete' : 'tasbih_tick');
    final p = await SharedPreferences.getInstance();
    await p.setInt('qalbe_zikr_${_todayKey}_${z.id}', next);
    if (!mounted) return;
    setState(() => _zikrCounts[z.id] = next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final preset = _presets[_presetIdx % _presets.length];
    final pct = (_tasbihCount / preset.$3).clamp(0.0, 1.0);
    final visibleZikrs = kMasnoonZikrs.where((z) => z.period == 'both' || z.period == _period).toList();

    final fullSched = computeFullDaySchedule(DateTime.now());
    final nextWaqt = computeNextPrayer(DateTime.now()).nameBn;

    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Elegant Astronomical Prayer Times Dashboard
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QalbeSectionHeader(
                icon: Icons.mosque_rounded,
                color: QalbePalette.royalBlue,
                title: 'আজকের নামাজের সময়সূচি (ঢাকা)',
                trailingLabel: 'রমজান মোড',
                onTrailingTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RamadanCalendarScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              for (final w in [
                fullSched.sehriEnd,
                fullSched.fajr,
                fullSched.sunrise,
                fullSched.dhuhr,
                fullSched.asr,
                fullSched.maghrib,
                fullSched.isha,
              ])
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: w.nameBn == nextWaqt ? QalbePalette.primaryBtnGradient : null,
                    color: w.nameBn == nextWaqt
                        ? null
                        : (isDark ? const Color(0xFF13283B) : const Color(0xFFF5F9FC)),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        w.nameBn == nextWaqt
                            ? Icons.notifications_active_rounded
                            : Icons.schedule_rounded,
                        size: 16,
                        color: w.nameBn == nextWaqt ? Colors.white : QalbePalette.cyan,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          w.key == 'maghrib' ? '${w.nameBn} (ইফতার)' : w.nameBn,
                          style: qalbeBnStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: w.nameBn == nextWaqt ? Colors.white : null,
                          ),
                        ),
                      ),
                      Text(
                        w.formatted12hBn,
                        style: qalbeBnStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: w.nameBn == nextWaqt
                              ? const Color(0xFFFDE68A)
                              : (isDark ? QalbePalette.brightCyan : QalbePalette.sapphire),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              QalbeSecondaryButton(
                label: 'নামাজ ও যিকির নোটিফিকেশন সেটিংস',
                icon: Icons.notifications_active_outlined,
                color: QalbePalette.emerald,
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  showNotificationCenterSheet(context);
                },
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  QalbeNativeBridge.vibrate('tasbih_tick');
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: QalbePalette.primaryBtnGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.explore_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('কিবলা কম্পাস', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  QalbeNativeBridge.vibrate('tasbih_tick');
                  final ok = await QalbeNativeBridge.showLocalNotification(
                    'ক্বালবে সালীম · নামাজের রিমাইন্ডার',
                    'অজু করে প্রশান্ত হৃদয়ে নামাজ ও জিকির আদায় করুন।',
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ok
                          ? 'নেটিভ নামাজ নোটিফিকেশন পাঠানো হয়েছে'
                          : 'নোটিফিকেশন চালু করতে অ্যাপ পারমিশন দিন'),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: QalbePalette.sapphireGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_active_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('নামাজ এলার্ট', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ডিজিটাল তাসবিহ কাউন্টার', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  TextButton.icon(
                    onPressed: _resetTasbih,
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('রিসেট'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < _presets.length; i++)
                    ChoiceChip(
                      label: Text(_presets[i].$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      selected: i == _presetIdx,
                      selectedColor: QalbePalette.royalBlue,
                      labelStyle: TextStyle(
                        color: i == _presetIdx ? Colors.white : (isDark ? Colors.white : QalbePalette.lightInk),
                      ),
                      onSelected: (_) async {
                        final p = await SharedPreferences.getInstance();
                        await p.setInt('qalbe_tasbih_preset', i);
                        QalbeNativeBridge.playSound('click');
                        await p.setInt('qalbe_tasbih_count', 0);
                        if (!mounted) return;
                        setState(() {
                          _presetIdx = i;
                          _tasbihCount = 0;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                preset.$2,
                style: qalbeArabicStyle(
                  fontSize: 30,
                  color: isDark ? const Color(0xFF67E8F9) : QalbePalette.deepEmerald,
                ),
              ),
              Text(
                '${preset.$1} · লক্ষ্য ${toBnDigits(preset.$3)} বার',
                style: const TextStyle(color: QalbePalette.cyan, fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: _tapTasbih,
                child: SizedBox(
                  width: 178,
                  height: 178,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: pct,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor: isDark ? const Color(0xFF152E54) : const Color(0xFFDCEBFA),
                        valueColor: const AlwaysStoppedAnimation<Color>(QalbePalette.emerald),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: QalbePalette.heroGradient,
                            boxShadow: [
                              BoxShadow(
                                color: QalbePalette.cyan.withValues(alpha: 0.38),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                toBnDigits(_tasbihCount),
                                style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w800),
                              ),
                              const Text('ট্যাপ করে গুনুন', style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(
              child: Text('সকাল-সন্ধ্যার মাসনুন জিকির', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
            ),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'morning', label: Text('সকাল')),
                ButtonSegment(value: 'evening', label: Text('সন্ধ্যা')),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final z in visibleZikrs) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(z.titleBn, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                    Text(
                      '${toBnDigits(_zikrCounts[z.id] ?? 0)} / ${toBnDigits(z.targetCount)}',
                      style: const TextStyle(color: QalbePalette.cyan, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  z.arabic,
                  textAlign: TextAlign.right,
                  style: qalbeArabicStyle(
                    fontSize: 22,
                    color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepEmerald,
                  ),
                ),
                const SizedBox(height: 6),
                Text(z.pronunciation, style: const TextStyle(color: QalbePalette.royalBlue, fontWeight: FontWeight.w600, fontSize: 12.5)),
                const SizedBox(height: 4),
                Text(z.meaningBn, style: const TextStyle(fontSize: 13, height: 1.45)),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _incrementZikr(z),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: (_zikrCounts[z.id] ?? 0) >= z.targetCount ? QalbePalette.emerald : QalbePalette.royalBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    (_zikrCounts[z.id] ?? 0) >= z.targetCount
                        ? 'সম্পন্ন হয়েছে — আলহামদুলিল্লাহ'
                        : 'পড়েছি (+১) · বাকি ${toBnDigits(z.targetCount - (_zikrCounts[z.id] ?? 0))}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
