import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/daily_sunnah_amal_data.dart';
import '../data/offline_library.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/qalbe_components.dart';
import 'ruqyah_shariyyah_screen.dart';

class FajrMaghribDailyAmalScreen extends StatefulWidget {
  final int initialTab; // 0 = Post-Fajr & Post-Maghrib Adhkar, 1 = 24h Daily Sunnah Routine
  const FajrMaghribDailyAmalScreen({super.key, this.initialTab = 0});

  @override
  State<FajrMaghribDailyAmalScreen> createState() => _FajrMaghribDailyAmalScreenState();
}

class _FajrMaghribDailyAmalScreenState extends State<FajrMaghribDailyAmalScreen> {
  late int _tabIndex;
  String _periodFilter = 'morning'; // 'morning' (Post-Fajr first!), 'evening' (Post-Maghrib), 'all'
  final Map<String, int> _zikrCounts = {};
  final Set<String> _completedDaily = {};
  int _dailySubTab = 0; // 0: Today's Sunnah Checklist (85), 1: Key Duas, 2: Virtues
  int _sunnahRange = 0; // 0: All (85), 1: 1-30, 2: 31-60, 3: 61-85
  final Set<String> _expandedDailyIds = {'day_01_wake'};

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab.clamp(0, 1);
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _todayKey;
    final loadedZikr = <String, int>{};
    for (final z in kMasnoonZikrs) {
      loadedZikr[z.id] = prefs.getInt('fm_zikr_${key}_${z.id}') ?? 0;
    }
    final savedDaily = prefs.getStringList('daily_sunnah_done_$key') ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _zikrCounts
        ..clear()
        ..addAll(loadedZikr);
      _completedDaily
        ..clear()
        ..addAll(savedDaily);
    });
  }

  Future<void> _tapZikr(MasnoonZikr z) async {
    final cur = _zikrCounts[z.id] ?? 0;
    final next = cur >= z.targetCount ? z.targetCount : cur + 1;
    QalbeNativeBridge.vibrate(next == z.targetCount ? 'heavy' : 'light');
    QalbeNativeBridge.playSound(next == z.targetCount ? 'complete' : 'tap');
    setState(() => _zikrCounts[z.id] = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('fm_zikr_${_todayKey}_${z.id}', next);
  }

  Future<void> _resetZikr(MasnoonZikr z) async {
    QalbeNativeBridge.playSound('toggle');
    setState(() => _zikrCounts[z.id] = 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('fm_zikr_${_todayKey}_${z.id}', 0);
  }

  Future<void> _toggleDailyStep(String id) async {
    QalbeNativeBridge.vibrate('light');
    QalbeNativeBridge.playSound('toggle');
    setState(() {
      if (_completedDaily.contains(id)) {
        _completedDaily.remove(id);
      } else {
        _completedDaily.add(id);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('daily_sunnah_done_$_todayKey', _completedDaily.toList());
  }

  void _copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    QalbeNativeBridge.vibrate('light');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(QalbeLocaleService.t('copied_msg')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fajrCount = kMasnoonZikrs.where((z) => z.period == 'morning' || z.period == 'both').length;
    final maghribCount = kMasnoonZikrs.where((z) => z.period == 'evening' || z.period == 'both').length;

    final visibleZikrs = kMasnoonZikrs.where((z) {
      if (_periodFilter == 'all') return true;
      return z.period == 'both' || z.period == _periodFilter;
    }).toList();

    final doneZikrs = visibleZikrs.where((z) => (_zikrCounts[z.id] ?? 0) >= z.targetCount).length;

    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          QalbeLocaleService.t('fajr_maghrib_title'),
          style: qalbeBnStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : QalbePalette.deepSapphire,
          ),
        ),
      ),
      body: Column(
        children: [
          // Top Mode Switcher: Post-Fajr/Maghrib Adhkar vs 24h Daily Sunnah Routine
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? QalbePalette.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _topTabBtn(
                      index: 0,
                      icon: Icons.wb_twilight_rounded,
                      label: QalbeLocaleService.t('fajr_maghrib_tab'),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _topTabBtn(
                      index: 1,
                      icon: Icons.schedule_rounded,
                      label: QalbeLocaleService.t('daily_sunnah_tab'),
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _tabIndex == 0
                ? _buildFajrMaghribTab(isDark, visibleZikrs, doneZikrs, fajrCount, maghribCount)
                : _buildDailyRoutineTab(isDark),
          ),
        ],
      ),
    );
  }

  Widget _topTabBtn({
    required int index,
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    final active = _tabIndex == index;
    return GestureDetector(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        setState(() => _tabIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(colors: [QalbePalette.royalBlue, QalbePalette.skyBlue])
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: active
                  ? Colors.white
                  : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: qalbeBnStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: active
                      ? Colors.white
                      : (isDark ? QalbePalette.darkInk : QalbePalette.deepSapphire),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner({
    required String imageAsset,
    required String badge,
    required String title,
    required String subtitle,
    required String progressLabel,
    required double progress,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.asset(
              imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [QalbePalette.deepSapphire, QalbePalette.royalBlue, QalbePalette.cyan],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0A2463).withValues(alpha: 0.20),
                    const Color(0xFF0A2463).withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    badge,
                    style: qalbeBnStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: qalbeBnStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF34D399)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      progressLabel,
                      style: qalbeBnStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFA7F3D0),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFajrMaghribTab(
    bool isDark,
    List<MasnoonZikr> visibleZikrs,
    int doneZikrs,
    int fajrCount,
    int maghribCount,
  ) {
    final ratio = visibleZikrs.isEmpty ? 0.0 : doneZikrs / visibleZikrs.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _buildHeroBanner(
          imageAsset: 'assets/images/fajr_maghrib_adhkar_hero.jpg',
          badge: QalbeLocaleService.t('fajr_maghrib_badge'),
          title: QalbeLocaleService.t('fajr_maghrib_title'),
          subtitle: QalbeLocaleService.t('fajr_maghrib_subtitle'),
          progressLabel: '${QalbeLocaleService.formatDigits(doneZikrs)} / ${QalbeLocaleService.formatDigits(visibleZikrs.length)}',
          progress: ratio,
        ),
        const SizedBox(height: 14),
        // Ordered cleanly starting with Post-Fajr -> Post-Maghrib -> All 28
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _periodChip(
                'morning',
                '${QalbeLocaleService.t('after_fajr')} (${QalbeLocaleService.formatDigits(fajrCount)})',
                Icons.wb_sunny_rounded,
                isDark,
              ),
              const SizedBox(width: 8),
              _periodChip(
                'evening',
                '${QalbeLocaleService.t('after_maghrib')} (${QalbeLocaleService.formatDigits(maghribCount)})',
                Icons.nights_stay_rounded,
                isDark,
              ),
              const SizedBox(width: 8),
              _periodChip(
                'all',
                '${QalbeLocaleService.t('all_adhkar')} (${QalbeLocaleService.formatDigits(kMasnoonZikrs.length)})',
                Icons.auto_awesome_rounded,
                isDark,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (int idx = 0; idx < visibleZikrs.length; idx++)
          _buildZikrCard(visibleZikrs[idx], idx + 1, isDark),
      ],
    );
  }

  Widget _periodChip(String val, String label, IconData icon, bool isDark) {
    final active = _periodFilter == val;
    return GestureDetector(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        setState(() => _periodFilter = val);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: active
              ? QalbePalette.royalBlue
              : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active
                ? QalbePalette.royalBlue
                : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: active ? Colors.white : QalbePalette.royalBlue,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: qalbeBnStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: active
                    ? Colors.white
                    : (isDark ? Colors.white : QalbePalette.deepSapphire),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZikrCard(MasnoonZikr z, int orderNum, bool isDark) {
    final count = _zikrCounts[z.id] ?? 0;
    final completed = count >= z.targetCount;
    final timeTag = z.period == 'morning'
        ? QalbeLocaleService.t('after_fajr')
        : (z.period == 'evening'
            ? QalbeLocaleService.t('after_maghrib')
            : QalbeLocaleService.t('fajr_and_maghrib'));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(
        isDark,
        accentBorder: completed
            ? QalbePalette.emerald.withValues(alpha: 0.6)
            : QalbePalette.skyBlue.withValues(alpha: 0.28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: (completed ? QalbePalette.emerald : QalbePalette.royalBlue)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  QalbeLocaleService.formatDigits(orderNum),
                  style: qalbeBnStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: completed ? QalbePalette.emerald : QalbePalette.royalBlue,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      z.displayTitle,
                      style: qalbeBnStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeTag,
                      style: qalbeBnStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: z.period == 'evening' ? QalbePalette.violet : QalbePalette.cyan,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                onPressed: () => _copyText('${z.displayTitle}\n\n${z.arabic}\n\n${z.displayPronunciation}\n\n${z.displayMeaning}'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0F213D)
                  : const Color(0xFFF0F9FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              z.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: qalbeArabicStyle(
                fontSize: 22,
                height: 1.9,
                color: isDark ? const Color(0xFFE0F2FE) : QalbePalette.deepSapphire,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            z.displayPronunciation,
            style: qalbeBnStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            z.displayMeaning,
            style: qalbeBnStyle(
              fontSize: 13.5,
              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified_rounded, size: 15, color: QalbePalette.emerald),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    z.displayVirtue,
                    style: qalbeBnStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: QalbePrimaryButton(
                  label: completed
                      ? '${QalbeLocaleService.t('completed_done')} (${QalbeLocaleService.formatDigits(count)}/${QalbeLocaleService.formatDigits(z.targetCount)})'
                      : '${QalbeLocaleService.t('tap_to_count')} · ${QalbeLocaleService.formatDigits(count)} / ${QalbeLocaleService.formatDigits(z.targetCount)}',
                  icon: completed ? Icons.check_circle_rounded : Icons.touch_app_rounded,
                  onTap: () => _tapZikr(z),
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: QalbeLocaleService.t('reset_label'),
                  onPressed: () => _resetZikr(z),
                  style: IconButton.styleFrom(
                    backgroundColor: isDark ? QalbePalette.darkCard : const Color(0xFFF1F5F9),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  List<DailySunnahStep> _filteredDailySunnahSteps() {
    if (_sunnahRange == 1) return kDailySunnahRoutine.take(30).toList();
    if (_sunnahRange == 2) return kDailySunnahRoutine.skip(30).take(30).toList();
    if (_sunnahRange == 3) return kDailySunnahRoutine.skip(60).toList();
    return kDailySunnahRoutine;
  }

  Widget _buildDailyRoutineTab(bool isDark) {
    final total = kDailySunnahRoutine.length;
    final doneCount = _completedDaily.length;
    final progress = total == 0 ? 0.0 : (doneCount / total).clamp(0.0, 1.0);
    final isBn = QalbeLocaleService.isBengali;

    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _buildHeroBanner(
          imageAsset: 'assets/images/daily_sunnah_routine_hero.jpg',
          badge: QalbeLocaleService.t('daily_sunnah_badge'),
          title: QalbeLocaleService.t('daily_sunnah_hero_title'),
          subtitle: QalbeLocaleService.t('daily_sunnah_hero_sub'),
          progressLabel: '${QalbeLocaleService.t('daily_sunnah_progress_label')}: ${QalbeLocaleService.formatDigits(doneCount)}/${QalbeLocaleService.formatDigits(total)}',
          progress: total == 0 ? 0.0 : doneCount / total,
        ),
        const SizedBox(height: 12),

        // 1-tap Ruqyah Shar'iyyah Banner Card
        InkWell(
          onTap: () {
            QalbeNativeBridge.playSound('click');
            Navigator.push(context, MaterialPageRoute(builder: (_) => const RuqyahShariyyahScreen()));
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF065F46), Color(0xFF0E7490)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.health_and_safety_rounded, color: Color(0xFFFFFFFF), size: 22),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.t('ruqyah_title'),
                        style: qalbeBnStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        QalbeLocaleService.t('ruqyah_sub'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11.4, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 15),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 3 Crisp Sub-Tabs: Today's Sunnah (30) | Key Duas | Virtues
        Row(
          children: [
            _dailySubTabBtn(0, isBn ? 'আজকের সুন্নাহ (${QalbeLocaleService.formatDigits(total)})' : 'Sunnah ($total)', isDark),
            const SizedBox(width: 7),
            _dailySubTabBtn(1, isBn ? 'দোয়াসমূহ' : 'Duas', isDark),
            const SizedBox(width: 7),
            _dailySubTabBtn(2, isBn ? 'ফজিলত' : 'Virtues', isDark),
          ],
        ),
        const SizedBox(height: 12),

        if (_dailySubTab == 0) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wb_sunny_rounded, color: QalbePalette.emerald, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        QalbeLocaleService.t('daily_sunnah_progress_label'),
                        style: qalbeBnStyle(fontSize: 13.4, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      '${QalbeLocaleService.formatDigits((progress * 100).round())}%',
                      style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: QalbePalette.emerald.withValues(alpha: 0.14),
                    valueColor: const AlwaysStoppedAnimation<Color>(QalbePalette.emerald),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in <MapEntry<int, String>>[
                  MapEntry(0, isBn ? 'সব (${QalbeLocaleService.formatDigits(total)})' : 'All ($total)'),
                  MapEntry(1, isBn ? '১–৩০ · মূল রুটিন' : '1–30 · Core Routine'),
                  MapEntry(2, isBn ? '৩১–৬০ · ইবাদত ও আদব' : '31–60 · Worship & Adab'),
                  MapEntry(3, isBn ? '৬১–৮৫ · সামাজিক ও রাত' : '61–85 · Social & Night'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        QalbeNativeBridge.playSound('click');
                        setState(() => _sunnahRange = item.key);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: _sunnahRange == item.key
                              ? QalbePalette.emerald
                              : (isDark ? const Color(0xFF13223D) : Colors.white),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _sunnahRange == item.key
                                ? QalbePalette.emerald
                                : QalbePalette.emerald.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          item.value,
                          style: qalbeBnStyle(
                            fontSize: 11.6,
                            fontWeight: FontWeight.w800,
                            color: _sunnahRange == item.key
                                ? Colors.white
                                : (isDark ? const Color(0xFFD1FAE5) : const Color(0xFF065F46)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final step in _filteredDailySunnahSteps()) _buildDailyStepCard(step, isDark),
        ] else if (_dailySubTab == 1) ...[
          for (final step in kDailySunnahRoutine.where((s) => s.arabic.isNotEmpty))
            Container(
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.all(15),
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.displayTitle,
                          style: qalbeBnStyle(fontSize: 14.2, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: '${step.arabic}\n${step.displayMeaning}\n(${step.reference})'));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: QalbePalette.emerald,
                              content: Text(QalbeLocaleService.t('copied_to_clipboard')),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 17, color: QalbePalette.emerald),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    step.arabic,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.7),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: QalbePalette.cyan.withValues(alpha: isDark ? 0.14 : 0.08),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(step.displayPronunciation, style: qalbeBnStyle(fontSize: 12.4, fontWeight: FontWeight.w700, height: 1.45)),
                  ),
                  const SizedBox(height: 6),
                  Text(step.displayMeaning, style: qalbeBnStyle(fontSize: 12.6, height: 1.45)),
                  const SizedBox(height: 5),
                  Text(step.reference, style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: QalbePalette.emerald)),
                ],
              ),
            ),
        ] else ...[
          _virtueCard(
            isDark: isDark,
            icon: Icons.favorite_rounded,
            color: QalbePalette.emerald,
            title: isBn ? 'সুন্নাহ অনুসরণ আল্লাহর ভালোবাসা পাওয়ার পথ' : 'Following the Sunnah Brings Allah’s Love',
            arabic: 'قُلْ إِنْ كُنْتُمْ تُحِبُّونَ اللَّهَ فَاتَّبِعُونِي يُحْبِبْكُمُ اللَّهُ وَيَغْفِرْ لَكُمْ ذُنُوبَكُمْ',
            body: isBn
                ? 'বলুন, তোমরা যদি আল্লাহকে ভালোবাসো, তবে আমার অনুসরণ করো; তাহলে আল্লাহ তোমাদের ভালোবাসবেন এবং তোমাদের গুনাহ ক্ষমা করবেন। (সূরা আলে-ইমরান ৩:৩১)'
                : 'Say: If you truly love Allah, then follow me; Allah will love you and forgive your sins. (Surah Al-Imran 3:31)',
          ),
          _virtueCard(
            isDark: isDark,
            icon: Icons.auto_awesome_rounded,
            color: QalbePalette.royalBlue,
            title: isBn ? 'প্রতিদিনের ছোট সুন্নাহও ইবাদতে রূপ নেয়' : 'Everyday Habits Become Acts of Worship',
            arabic: 'مَنْ أَحْيَا سُنَّةً مِنْ سُنَّتِي فَقَدْ أَحَبَّنِي',
            body: isBn
                ? 'অর্থ: “যে ব্যক্তি আমার কোনো একটি সুন্নাহ জীবিত করল, সে যেন আমাকেই ভালোবাসল।” (তিরমিযী ২৬৭৮)\n\nখাওয়া, পান করা, ঘুমানো, পোশাক পরা ও সালাম দেওয়ার মতো দৈনন্দিন কাজগুলো সুন্নাহর নিয়তে করলে সারাদিন সওয়াব লেখা হতে থাকে।'
                : 'Meaning: “Whoever revives one of my Sunnah practices truly loves me.”\n\nTurning daily habits — waking, eating, smiling, greeting, and sleeping — into Sunnah fills all 24 hours with reward.',
          ),
          _virtueCard(
            isDark: isDark,
            icon: Icons.shield_rounded,
            color: QalbePalette.violet,
            title: isBn ? 'ফিতনা ও বিদআত থেকে মুক্তির নিরাপদ আশ্রয়' : 'Safe Refuge from Confusion & Innovation',
            arabic: 'عَلَيْكُمْ بِسُنَّتِي وَسُنَّةِ الْخُلَفَاءِ الرَّاشِدِينَ الْمَهْدِيِّينَ',
            body: isBn
                ? 'অর্থ: “তোমাদের ওপর আবশ্যক হলো আমার সুন্নাহ এবং আমার হিদায়াতপ্রাপ্ত খোলাফায়ে রাশেদীনের সুন্নাহকে আঁকড়ে ধরা।” (আবু দাউদ ৪৬০৭)\n\nযুগ যতই বদলাক, রাসূলুল্লাহ ﷺ-এর সহীহ সুন্নাহ আঁকড়ে ধরলে দুনিয়ায় মানসিক প্রশান্তি ও আখিরাতে নাজাত নিশ্চিত হয়।'
                : 'Meaning: “Adhere firmly to my Sunnah and the Sunnah of the rightly guided Caliphs.” (Abu Dawud 4607)\n\nHolding firmly to the authentic Sunnah brings peace of heart in this life and salvation in the Hereafter.',
          ),
        ],
      ],
    );
  }

  Widget _dailySubTabBtn(int idx, String label, bool isDark) {
    final active = _dailySubTab == idx;
    return Expanded(
      child: InkWell(
        onTap: () {
          QalbeNativeBridge.playSound('click');
          setState(() => _dailySubTab = idx);
        },
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? QalbePalette.emerald : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              width: active ? 1.5 : 1.2,
              color: active
                  ? QalbePalette.emerald
                  : (isDark ? QalbePalette.darkBorder : const Color(0xFFBBD3EB)),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: qalbeBnStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.emerald),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _virtueCard({
    required bool isDark,
    required IconData icon,
    required Color color,
    required String title,
    required String arabic,
    required String body,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: color))),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.16 : 0.07),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, height: 1.65),
            ),
          ),
          const SizedBox(height: 9),
          Text(body, style: qalbeBnStyle(fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildDailyStepCard(DailySunnahStep step, bool isDark) {
    final done = _completedDaily.contains(step.id);
    final expanded = _expandedDailyIds.contains(step.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: done
              ? QalbePalette.emerald
              : (isDark ? QalbePalette.darkBorder : const Color(0xFFD5E4F2)),
          width: done ? 1.5 : 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              QalbeNativeBridge.playSound('click');
              setState(() {
                if (expanded) {
                  _expandedDailyIds.remove(step.id);
                } else {
                  _expandedDailyIds.add(step.id);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleDailyStep(step.id),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: done ? QalbePalette.emerald : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: done ? QalbePalette.emerald : QalbePalette.lightMuted,
                          width: 1.8,
                        ),
                      ),
                      child: done ? const Icon(Icons.check_rounded, size: 17, color: Colors.white) : null,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.displayTime,
                          style: qalbeBnStyle(
                            fontSize: 10.8,
                            fontWeight: FontWeight.w800,
                            color: done ? QalbePalette.emerald : QalbePalette.royalBlue,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.displayTitle,
                          style: qalbeBnStyle(
                            fontSize: 13.8,
                            fontWeight: FontWeight.w800,
                          ).copyWith(
                            decoration: done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: QalbePalette.royalBlue,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 10),
                  if (step.arabic.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.07),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(
                        step.arabic,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          height: 1.7,
                          color: isDark ? Colors.white : const Color(0xFF0A3A66),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (step.displayPronunciation.isNotEmpty) ...[
                    Text(
                      step.displayPronunciation,
                      style: qalbeBnStyle(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w700,
                        color: QalbePalette.cyan,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 5),
                  ],
                  Text(step.displayMeaning, style: qalbeBnStyle(fontSize: 12.8, height: 1.48)),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.07),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '✦ ${step.displayAction}',
                      style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.reference,
                          style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: QalbePalette.emerald.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          QalbeLocaleService.isBengali ? 'সহীহ' : 'Sahih',
                          style: qalbeBnStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
