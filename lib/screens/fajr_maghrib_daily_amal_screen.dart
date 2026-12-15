import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/daily_sunnah_amal_data.dart';
import '../data/offline_library.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/qalbe_components.dart';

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
          progressLabel: '${toBnDigits(doneZikrs)} / ${toBnDigits(visibleZikrs.length)}',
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
                '${QalbeLocaleService.t('after_fajr')} (${toBnDigits(fajrCount)})',
                Icons.wb_sunny_rounded,
                isDark,
              ),
              const SizedBox(width: 8),
              _periodChip(
                'evening',
                '${QalbeLocaleService.t('after_maghrib')} (${toBnDigits(maghribCount)})',
                Icons.nights_stay_rounded,
                isDark,
              ),
              const SizedBox(width: 8),
              _periodChip(
                'all',
                '${QalbeLocaleService.t('all_adhkar')} (${toBnDigits(kMasnoonZikrs.length)})',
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
                  toBnDigits(orderNum),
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
                      ? '${QalbeLocaleService.t('completed_done')} (${toBnDigits(count)}/${toBnDigits(z.targetCount)})'
                      : '${QalbeLocaleService.t('tap_to_count')} · ${toBnDigits(count)} / ${toBnDigits(z.targetCount)}',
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

  Widget _buildDailyRoutineTab(bool isDark) {
    final total = kDailySunnahRoutine.length;
    final done = _completedDaily.length;
    final ratio = total == 0 ? 0.0 : done / total;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _buildHeroBanner(
          imageAsset: 'assets/images/daily_sunnah_routine_hero.jpg',
          badge: QalbeLocaleService.t('daily_sunnah_badge'),
          title: QalbeLocaleService.t('daily_sunnah_title'),
          subtitle: QalbeLocaleService.t('daily_sunnah_subtitle'),
          progressLabel: '${toBnDigits(done)} / ${toBnDigits(total)}',
          progress: ratio,
        ),
        const SizedBox(height: 14),
        for (final step in kDailySunnahRoutine)
          _buildDailyStepCard(step, isDark),
      ],
    );
  }

  Widget _buildDailyStepCard(DailySunnahStep step, bool isDark) {
    final checked = _completedDaily.contains(step.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(
        isDark,
        accentBorder: checked
            ? QalbePalette.emerald.withValues(alpha: 0.65)
            : QalbePalette.royalBlue.withValues(alpha: 0.22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _toggleDailyStep(step.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: checked ? QalbePalette.emerald : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: checked ? QalbePalette.emerald : QalbePalette.royalBlue,
                      width: 2,
                    ),
                  ),
                  child: checked
                      ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.displayTime,
                      style: qalbeBnStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: QalbePalette.cyan,
                      ),
                    ),
                    Text(
                      step.displayTitle,
                      style: qalbeBnStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                onPressed: () => _copyText('${step.displayTitle}\n\n${step.arabic}\n\n${step.displayPronunciation}\n\n${step.displayMeaning}\n\n(${step.reference})'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F213D) : const Color(0xFFF0F9FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              step.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: qalbeArabicStyle(
                fontSize: 20,
                height: 1.85,
                color: isDark ? const Color(0xFFE0F2FE) : QalbePalette.deepSapphire,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            step.displayPronunciation,
            style: qalbeBnStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            step.displayMeaning,
            style: qalbeBnStyle(
              fontSize: 13,
              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: QalbePalette.violet.withValues(alpha: isDark ? 0.16 : 0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.displayAction,
                  style: qalbeBnStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : QalbePalette.deepSapphire,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.reference,
                  style: qalbeBnStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: QalbePalette.violet,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
