import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/offline_library.dart';
import '../services/azan_manager_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/notification_center_sheet.dart';
import '../widgets/prayer_edit_sheet.dart';
import '../widgets/qalbe_components.dart';
import '../services/global_prayer_service.dart';
import 'digital_tasbih_screen.dart';
import 'munajat_duas_screen.dart';
import 'namaz_guide_screen.dart';
import 'world_prayer_settings_screen.dart';
import 'azan_library_screen.dart';
import 'qibla_compass_screen.dart';
import 'ramadan_calendar_screen.dart';
import 'fajr_maghrib_daily_amal_screen.dart';

class _TasbihPreset {
  final String id;
  final String titleBn;
  final String titleEn;
  final String arabic;
  final String meaningBn;
  final String meaningEn;
  final int target;

  const _TasbihPreset(this.id, this.titleBn, this.titleEn, this.arabic, this.meaningBn, this.meaningEn, this.target);

  String get displayTitle => QalbeLocaleService.tr(titleBn, titleEn);
  String get displayMeaning => QalbeLocaleService.tr(meaningBn, meaningEn);
}

class NamazZikrScreen extends StatefulWidget {
  const NamazZikrScreen({super.key});

  @override
  State<NamazZikrScreen> createState() => _NamazZikrScreenState();
}

class _NamazZikrScreenState extends State<NamazZikrScreen> {
  int _presetIdx = 0;
  String _period = 'morning';
  bool _tapPressed = false;
  bool _tasbihAudioOn = true;

  // Per-preset round counter, today's total, and lifetime total
  final Map<String, int> _roundCounts = {};
  final Map<String, int> _todayTotals = {};
  final Map<String, int> _lifetimeTotals = {};
  final Map<String, int> _zikrCounts = {};

  static const List<_TasbihPreset> _presets = [
    _TasbihPreset('subhanallah', 'সুবহানাল্লাহ', 'SubhanAllah', 'سُبْحَانَ اللَّهِ', 'আল্লাহ অতি পবিত্র ও মহান', 'Glory be to Allah', 33),
    _TasbihPreset('alhamdulillah', 'আলহামদুলিল্লাহ', 'Alhamdulillah', 'الْحَمْدُ لِلَّهِ', 'সমস্ত প্রশংসা আল্লাহর জন্য', 'All praise is due to Allah', 33),
    _TasbihPreset('allahuakbar', 'আল্লাহু আকবার', 'Allahu Akbar', 'اللَّهُ أَكْبَرُ', 'আল্লাহ সর্বশ্রেষ্ঠ', 'Allah is the Greatest', 34),
    _TasbihPreset('astaghfirullah', 'আস্তাগফিরুল্লাহ', 'Astaghfirullah', 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ', 'আমি মহান আল্লাহর কাছে ক্ষমা প্রার্থনা করছি', 'I seek forgiveness from Almighty Allah', 100),
    _TasbihPreset('tahlil', 'লা ইলাহা ইল্লাল্লাহ', 'La ilaha illallah', 'لَا إِلَٰهَ إِلَّا اللَّهُ', 'আল্লাহ ছাড়া কোনো সত্য উপাস্য নেই', 'There is no deity worthy of worship except Allah', 100),
    _TasbihPreset('durood', 'দরুদ শরীফ', 'Durood Sharif', 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ', 'হে আল্লাহ! নবী মুহাম্মদ (সা.)-এর ওপর রহমত বর্ষণ করুন', 'O Allah, send blessings upon Prophet Muhammad (PBUH)', 100),
  ];

  String get _todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  _TasbihPreset get _currentPreset => _presets[_presetIdx % _presets.length];
  int get _currentCount => _roundCounts[_currentPreset.id] ?? 0;
  int get _todayGrandTotal => _todayTotals.values.fold(0, (a, b) => a + b);
  int get _lifetimeGrandTotal => _lifetimeTotals.values.fold(0, (a, b) => a + b);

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

    final rounds = <String, int>{};
    final today = <String, int>{};
    final life = <String, int>{};
    for (final pr in _presets) {
      rounds[pr.id] = p.getInt('qalbe_tb_round_${pr.id}') ?? 0;
      today[pr.id] = p.getInt('qalbe_tb_today_${_todayKey}_${pr.id}') ?? 0;
      life[pr.id] = p.getInt('qalbe_tb_life_${pr.id}') ?? 0;
    }

    // Migrate any legacy single counter once if lifetime is empty
    final legacy = p.getInt('qalbe_tasbih_count') ?? 0;
    if (legacy > 0 && life.values.fold(0, (a, b) => a + b) == 0) {
      final idx = (p.getInt('qalbe_tasbih_preset') ?? 0).clamp(0, _presets.length - 1);
      final id = _presets[idx].id;
      rounds[id] = legacy;
      today[id] = legacy;
      life[id] = legacy;
      await p.setInt('qalbe_tb_round_$id', legacy);
      await p.setInt('qalbe_tb_today_${_todayKey}_$id', legacy);
      await p.setInt('qalbe_tb_life_$id', legacy);
    }

    if (!mounted) return;
    setState(() {
      _presetIdx = (p.getInt('qalbe_tasbih_preset') ?? 0).clamp(0, _presets.length - 1);
      _tasbihAudioOn = p.getBool('qalbe_tasbih_audio_on') ?? true;
      _roundCounts
        ..clear()
        ..addAll(rounds);
      _todayTotals
        ..clear()
        ..addAll(today);
      _lifetimeTotals
        ..clear()
        ..addAll(life);
      _zikrCounts
        ..clear()
        ..addAll(counts);
    });
  }

  Future<void> _tapTasbih() async {
    final pr = _currentPreset;
    final nextRound = (_roundCounts[pr.id] ?? 0) + 1;
    final nextToday = (_todayTotals[pr.id] ?? 0) + 1;
    final nextLife = (_lifetimeTotals[pr.id] ?? 0) + 1;
    final hitTarget = nextRound > 0 && nextRound % pr.target == 0;

    QalbeNativeBridge.vibrate(hitTarget ? 'tasbih_complete' : 'tasbih_tick');
    if (_tasbihAudioOn) {
      QalbeNativeBridge.playSound(hitTarget ? 'tasbih_complete' : 'tasbih_bead');
    }

    setState(() {
      _roundCounts[pr.id] = nextRound;
      _todayTotals[pr.id] = nextToday;
      _lifetimeTotals[pr.id] = nextLife;
    });

    final p = await SharedPreferences.getInstance();
    await p.setInt('qalbe_tb_round_${pr.id}', nextRound);
    await p.setInt('qalbe_tb_today_${_todayKey}_${pr.id}', nextToday);
    await p.setInt('qalbe_tb_life_${pr.id}', nextLife);
  }

  Future<void> _resetCurrentRound() async {
    final pr = _currentPreset;
    QalbeNativeBridge.playSound('toggle');
    QalbeNativeBridge.vibrate('tasbih_tick');
    setState(() => _roundCounts[pr.id] = 0);
    final p = await SharedPreferences.getInstance();
    await p.setInt('qalbe_tb_round_${pr.id}', 0);
  }

  Future<void> _toggleTasbihAudio() async {
    final next = !_tasbihAudioOn;
    setState(() => _tasbihAudioOn = next);
    final p = await SharedPreferences.getInstance();
    await p.setBool('qalbe_tasbih_audio_on', next);
    if (next) {
      QalbeNativeBridge.playSound('tasbih_bead');
    }
  }

  Future<void> _incrementZikr(MasnoonZikr z) async {
    final cur = _zikrCounts[z.id] ?? 0;
    final next = cur >= z.targetCount ? 0 : cur + 1;
    final completed = next == z.targetCount;
    QalbeNativeBridge.vibrate(completed ? 'tasbih_complete' : 'tasbih_tick');
    QalbeNativeBridge.playSound(completed ? 'tasbih_complete' : 'tasbih_bead');
    final p = await SharedPreferences.getInstance();
    await p.setInt('qalbe_zikr_${_todayKey}_${z.id}', next);
    if (!mounted) return;
    setState(() => _zikrCounts[z.id] = next);
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    if (Scaffold.maybeOf(context) != null) return content;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      appBar: AppBar(
        title: Text(QalbeLocaleService.t('nav_prayer'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(top: false, child: content),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final preset = _currentPreset;
    final roundVal = _currentCount;
    final cyclePos = roundVal == 0 ? 0 : ((roundVal - 1) % preset.target) + 1;
    final completedRounds = roundVal ~/ preset.target;
    final pct = (cyclePos / preset.target).clamp(0.0, 1.0);
    final visibleZikrs = kMasnoonZikrs.where((z) => z.period == 'both' || z.period == _period).toList();
    return ValueListenableBuilder<int>(
      valueListenable: GlobalPrayerService.notifier,
      builder: (_, __, ___) {
        final localNow = GlobalPrayerService.cityNow();
        final activeCity = GlobalPrayerService.currentCity;
        final fullSched = computeFullDaySchedule(localNow);
        final nextKey = computeNextPrayer(DateTime.now()).key;
        return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: EdgeInsets.fromLTRB(18, 16, 18, MediaQuery.paddingOf(context).bottom + 18),
      children: [
        // 1. Astronomical Prayer Times Dashboard
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(18),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QalbeSectionHeader(
                icon: Icons.mosque_rounded,
                color: QalbePalette.royalBlue,
                title: '${QalbeLocaleService.t('prayer_times')} (${activeCity.displayName})',
                trailingLabel: QalbeLocaleService.tr('রমজান সূচি', 'Ramadan'),
                onTrailingTap: () {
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
                InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => showPrayerCustomizeSheet(context, w),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      gradient: w.key == nextKey ? QalbePalette.primaryBtnGradient : null,
                      color: w.key == nextKey
                          ? null
                          : (isDark ? const Color(0xFF13283B) : const Color(0xFFF5F9FC)),
                      borderRadius: BorderRadius.circular(13),
                      border: w.key == nextKey
                          ? Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.22), width: 2))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          w.key == nextKey
                              ? Icons.notifications_active_rounded
                              : Icons.schedule_rounded,
                          size: 16,
                          color: w.key == nextKey ? Colors.white : QalbePalette.cyan,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.key == 'maghrib'
                                    ? '${w.localizedName} (${QalbeLocaleService.t('prayer_iftar')})'
                                    : w.localizedName,
                                style: qalbeBnStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: w.key == nextKey ? Colors.white : null,
                                ),
                              ),
                              if (const {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'}.contains(w.key))
                                Text(
                                  AzanManagerService.titleForId(
                                    AzanManagerService.perPrayerAzan[w.key] ?? AzanManagerService.defaultAzanId,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 10.6,
                                    height: 1.25,
                                    color: w.key == nextKey
                                        ? Colors.white.withValues(alpha: 0.92)
                                        : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          w.formatted12hPeriodBn,
                          style: qalbeBnStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: w.key == nextKey
                                ? Colors.white
                                : (isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.tune_rounded,
                          size: 16,
                          color: w.key == nextKey
                              ? Colors.white.withValues(alpha: 0.9)
                              : QalbePalette.royalBlue.withValues(alpha: 0.75),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF102A43), const Color(0xFF1E1B4B)]
                        : [const Color(0xFFE0F2FE), const Color(0xFFEDE9FE)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: QalbePalette.violet.withValues(alpha: isDark ? 0.35 : 0.22),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.nights_stay_rounded, size: 16, color: QalbePalette.violet),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            QalbeLocaleService.tr(
                              'তাহাজ্জুদ, ইশরাক ও রাতের শেষ প্রহর (${activeCity.displayName})',
                              'Tahajjud, Ishraq & Night Third (${activeCity.displayName})',
                            ),
                            style: qalbeBnStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : QalbePalette.violet,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF0B1F33) : Colors.white,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  QalbeLocaleService.tr('তাহাজ্জুদ (শেষ প্রহর)', 'Tahajjud (Last 1/3)'),
                                  style: qalbeBnStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: QalbePalette.violet,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${fullSched.tahajjudStart.formatted12hPeriodBn} – ${fullSched.sehriEnd.formatted12hAmPm}',
                                  style: qalbeBnStyle(
                                    fontSize: 11.4,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF0B1F33) : Colors.white,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  QalbeLocaleService.tr('ইশরাক · মধ্যরাত', 'Ishraq · Midnight'),
                                  style: qalbeBnStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: QalbePalette.cyan,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${fullSched.ishraqStart.formatted12hAmPm} · ${fullSched.islamicMidnight.formatted12hAmPm}',
                                  style: qalbeBnStyle(
                                    fontSize: 11.4,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0A1A2B) : Colors.white.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        QalbeLocaleService.tr(
                          '২৪ ঘণ্টার সিরিয়াল: মধ্যরাত (১২-১:৩০ AM) ➔ শেষ রাত·তাহাজ্জুদ (১:৩০-৪ AM) ➔ ভোর (৪-৬ AM) ➔ সকাল (৬-১০ AM) ➔ বেলা (১০-১২ AM) ➔ দুপুর (১২-৩:৩০ PM) ➔ বিকাল (৩:৩০-৫:১০ PM) ➔ সন্ধ্যা (৫:১০-৬:৩০ PM) ➔ রাত (৬:৩০-১০:৩০ PM) ➔ গভীর রাত (১০:৩০-১২ PM)',
                          '24h Order: Midnight ➔ Last Third/Tahajjud ➔ Dawn ➔ Morning ➔ Forenoon ➔ Midday ➔ Afternoon ➔ Evening ➔ Night ➔ Late Night',
                        ),
                        style: qalbeBnStyle(
                          fontSize: 10.2,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepSapphire,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: QalbePrimaryButton(
                      label: QalbeLocaleService.t('qibla_compass'),
                      icon: Icons.explore_rounded,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QalbeSecondaryButton(
                      label: QalbeLocaleService.tr('ওযু ও নামাজ শিক্ষা', 'Wudu & Salah Guide'),
                      icon: Icons.menu_book_rounded,
                      color: QalbePalette.emerald,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NamazGuideScreen()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: QalbeSecondaryButton(
                      label: QalbeLocaleService.tr('দোয়া কুনুত ও মুনাজাত', 'Qunoot & Munajat'),
                      icon: Icons.volunteer_activism_rounded,
                      color: QalbePalette.violet,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MunajatDuasScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QalbeSecondaryButton(
                      label: QalbeLocaleService.t('world_prayer_title'),
                      icon: Icons.public_rounded,
                      color: QalbePalette.cyan,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: QalbeSecondaryButton(
                      label: QalbeLocaleService.t('azan_library_title'),
                      icon: Icons.mosque_rounded,
                      color: QalbePalette.emerald,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AzanLibraryScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QalbeSecondaryButton(
                      label: QalbeLocaleService.t('notifications'),
                      icon: Icons.notifications_active_outlined,
                      color: QalbePalette.royalBlue,
                      onTap: () => showNotificationCenterSheet(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 2. Handcrafted Realistic Digital Tasbih Counter & Per-Zikr Scoreboard
        Container(
          decoration: qalbeCardDecoration(
            isDark,
            accentBorder: QalbePalette.emerald.withValues(alpha: isDark ? 0.45 : 0.32),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Rich Framed Header Banner
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: AnimatedIslamicPatternOverlay(color: Color(0x2CFFFFFF), duration: Duration(seconds: 24)),
                    ),
                    Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
                              ),
                              child: const Icon(Icons.fingerprint_rounded, color: Color(0xFFA5F3FC), size: 22),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    QalbeLocaleService.tr('ডিজিটাল তাসবিহ ও জিকির', 'Digital Tasbih & Dhikr'),
                                    style: qalbeBnStyle(
                                      color: Colors.white,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    QalbeLocaleService.tr('বাস্তব দানার সাউন্ড ইফেক্ট ও স্বয়ংক্রিয় হিসাব', 'Tactile bead sound & automatic daily tally'),
                                    style: qalbeBnStyle(
                                      color: const Color(0xFFCCFBF1),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: _tasbihAudioOn ? QalbeLocaleService.tr('তাসবিহ সাউন্ড বন্ধ করুন', 'Mute Tasbih Sound') : QalbeLocaleService.tr('তাসবিহ সাউন্ড চালু করুন', 'Enable Tasbih Sound'),
                              onPressed: _toggleTasbihAudio,
                              icon: Icon(
                                _tasbihAudioOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                                color: _tasbihAudioOn ? const Color(0xFFA5F3FC) : Colors.white70,
                                size: 21,
                              ),
                            ),
                            IconButton(
                              tooltip: QalbeLocaleService.tr('পূর্ণাঙ্গ ডিজিটাল তাসবিহ পেজ খুলুন', 'Open Full Tasbih Page'),
                              onPressed: () {
                                QalbeNativeBridge.playSound('click');
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const DigitalTasbihScreen()));
                              },
                              icon: const Icon(Icons.open_in_full_rounded, color: Color(0xFFA5F3FC), size: 20),
                            ),
                            IconButton(
                              tooltip: QalbeLocaleService.tr('বর্তমান রাউন্ড রিসেট করুন', 'Reset Current Round'),
                              onPressed: _resetCurrentRound,
                              icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 21),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Live Grand Summary Strip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                          ),
                          child: Row(
                            children: [
                              _statCol(QalbeLocaleService.tr('আজকের মোট', 'Today Total'), '${QalbeLocaleService.formatDigits(_todayGrandTotal)} ${QalbeLocaleService.tr('বার', 'x')}'),
                              _vDivider(),
                              _statCol(QalbeLocaleService.tr('সর্বমোট জিকির', 'Lifetime Dhikr'), '${QalbeLocaleService.formatDigits(_lifetimeGrandTotal)} ${QalbeLocaleService.tr('বার', 'x')}'),
                              _vDivider(),
                              _statCol(QalbeLocaleService.tr('সম্পন্ন রাউন্ড', 'Rounds Done'), '${QalbeLocaleService.formatDigits(completedRounds)} ${QalbeLocaleService.tr('বার', 'x')}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                child: Column(
                  children: [
                    // Per-Zikr Interactive Selector Grid showing exact individual counts!
                    GridView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _presets.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 2.55,
                      ),
                      itemBuilder: (_, i) {
                        final pr = _presets[i];
                        final active = i == _presetIdx;
                        final todayN = _todayTotals[pr.id] ?? 0;
                        final lifeN = _lifetimeTotals[pr.id] ?? 0;
                        return GestureDetector(
                          onTap: () async {
                            QalbeNativeBridge.playSound('click');
                            setState(() => _presetIdx = i);
                            final p = await SharedPreferences.getInstance();
                            await p.setInt('qalbe_tasbih_preset', i);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              gradient: active
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [QalbePalette.emerald, QalbePalette.deepEmerald],
                                    )
                                  : null,
                              color: active
                                  ? null
                                  : (isDark ? const Color(0xFF0E2131) : const Color(0xFFF6FAFC)),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: active
                                  ? [
                                      BoxShadow(
                                        color: QalbePalette.emerald.withValues(alpha: 0.28),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                              border: Border(
                                top: BorderSide(
                                  color: active
                                      ? Colors.white.withValues(alpha: 0.28)
                                      : (isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                                ),
                                left: BorderSide(
                                  color: active
                                      ? QalbePalette.emerald
                                      : (isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                                ),
                                right: BorderSide(
                                  color: active
                                      ? QalbePalette.emerald
                                      : (isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                                ),
                                bottom: BorderSide(
                                  color: active
                                      ? const Color(0xFF034E39)
                                      : (isDark ? QalbePalette.darkBorder : const Color(0xFFCBDCE8)),
                                  width: active ? 2.6 : 1.8,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  pr.displayTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 12.2,
                                    fontWeight: FontWeight.w800,
                                    color: active ? Colors.white : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  QalbeLocaleService.isBengali ? 'আজ: ${QalbeLocaleService.formatDigits(todayN)} · মোট: ${QalbeLocaleService.formatDigits(lifeN)}' : 'Today: $todayN · Total: $lifeN',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 10.3,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? const Color(0xFFA5F3FC)
                                        : (isDark ? QalbePalette.brightCyan : QalbePalette.cyan),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // Framed Active Zikr Calligraphy Plaque
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0A1A28) : const Color(0xFFF8FBF9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: QalbePalette.emerald.withValues(alpha: isDark ? 0.35 : 0.25),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            preset.arabic,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: qalbeArabicStyle(
                              fontSize: 28,
                              height: 1.55,
                              color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepSapphire,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${preset.displayTitle} — ${preset.displayMeaning}',
                            textAlign: TextAlign.center,
                            style: qalbeBnStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w700,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: QalbePalette.gold.withValues(alpha: isDark ? 0.22 : 0.12),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              QalbeLocaleService.isBengali ? 'লক্ষ্য: ${QalbeLocaleService.formatDigits(cyclePos)} / ${QalbeLocaleService.formatDigits(preset.target)} বার · এই জিকির আজ: ${QalbeLocaleService.formatDigits(_todayTotals[preset.id] ?? 0)} বার' : 'Target: $cyclePos / ${preset.target} · Today: ${_todayTotals[preset.id] ?? 0}',
                              style: qalbeBnStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w800,
                                color: isDark ? const Color(0xFFA5F3FC) : const Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Realistic Physical 3D Sculpted Tasbih Bead Ring + Tactile Medallion
                    GestureDetector(
                      onTapDown: (_) => setState(() => _tapPressed = true),
                      onTapUp: (_) {
                        setState(() => _tapPressed = false);
                        _tapTasbih();
                      },
                      onTapCancel: () => setState(() => _tapPressed = false),
                      child: SizedBox(
                        width: 224,
                        height: 224,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Physical 33-Bead Ring Painter
                            CustomPaint(
                              size: const Size(224, 224),
                              painter: _PhysicalTasbihRingPainter(
                                progress: pct,
                                beadIndex: roundVal,
                                isDark: isDark,
                              ),
                            ),
                            // Tactile Sculpted Central Medallion
                            AnimatedScale(
                              scale: _tapPressed ? 0.93 : 1.0,
                              duration: const Duration(milliseconds: 85),
                              curve: Curves.easeOut,
                              child: Container(
                                width: 152,
                                height: 152,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const RadialGradient(
                                    center: Alignment(-0.25, -0.30),
                                    radius: 0.95,
                                    colors: [
                                      Color(0xFF0E9F7E),
                                      Color(0xFF086959),
                                      Color(0xFF073B4C),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: const Color(0xFFD99B26),
                                    width: 3.2,
                                  ),
                                  boxShadow: _tapPressed
                                      ? const []
                                      : const [
                                          BoxShadow(
                                            color: Color(0x45064E3B),
                                            blurRadius: 18,
                                            offset: Offset(0, 8),
                                          ),
                                          BoxShadow(
                                            color: Color(0x22D99B26),
                                            blurRadius: 10,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      QalbeLocaleService.formatDigits(roundVal),
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 44,
                                        fontWeight: FontWeight.w900,
                                        height: 1.05,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        QalbeLocaleService.tr('ট্যাপ করে গুনুন', 'Tap to Count'),
                                        style: qalbeBnStyle(
                                          color: const Color(0xFFA5F3FC),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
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
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // 3. Dedicated Post-Fajr, Post-Maghrib & 24h Daily Sunnah Amal Banner
        GestureDetector(
          onTap: () {
            QalbeNativeBridge.playSound('click');
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FajrMaghribDailyAmalScreen()),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0A3A8A), Color(0xFF0284C7), Color(0xFF0EA5E9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: QalbePalette.royalBlue.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.wb_twilight_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.t('fajr_maghrib_title'),
                        style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        QalbeLocaleService.t('fajr_maghrib_banner_sub'),
                        style: qalbeBnStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.9)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                '${QalbeLocaleService.t('fajr_maghrib_title')} (${QalbeLocaleService.formatDigits(visibleZikrs.length)})',
                style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
              ),
            ),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'morning', label: Text(QalbeLocaleService.t('after_fajr'), style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w700))),
                ButtonSegment(value: 'evening', label: Text(QalbeLocaleService.t('after_maghrib'), style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w700))),
              ],
              selected: {_period},
              onSelectionChanged: (s) {
                QalbeNativeBridge.playSound('toggle');
                setState(() => _period = s.first);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final z in visibleZikrs) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        z.displayTitle,
                        style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: QalbePalette.cyan.withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${QalbeLocaleService.formatDigits(_zikrCounts[z.id] ?? 0)} / ${QalbeLocaleService.formatDigits(z.targetCount)}',
                        style: qalbeBnStyle(
                          color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  z.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: qalbeArabicStyle(
                    fontSize: 22,
                    color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepEmerald,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  z.displayPronunciation,
                  style: qalbeBnStyle(
                    color: QalbePalette.royalBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(z.displayMeaning, style: qalbeBnStyle(fontSize: 13.5, height: 1.55)),
                const SizedBox(height: 12),
                QalbePrimaryButton(
                  label: (_zikrCounts[z.id] ?? 0) >= z.targetCount
                      ? QalbeLocaleService.tr('সম্পন্ন হয়েছে — আলহামদুলিল্লাহ', 'Completed — Alhamdulillah')
                      : QalbeLocaleService.isBengali
                          ? 'পড়েছি (+১) · বাকি ${QalbeLocaleService.formatDigits(z.targetCount - (_zikrCounts[z.id] ?? 0))}'
                          : 'Recited (+1) · Left ${z.targetCount - (_zikrCounts[z.id] ?? 0)}',
                  icon: (_zikrCounts[z.id] ?? 0) >= z.targetCount
                      ? Icons.check_circle_rounded
                      : Icons.touch_app_rounded,
                  gradient: (_zikrCounts[z.id] ?? 0) >= z.targetCount
                      ? QalbePalette.emeraldGradient
                      : QalbePalette.primaryBtnGradient,
                  onTap: () => _incrementZikr(z),
                ),
              ],
            ),
          ),
        ],
      ],
        );
      },
    );
  }

  Widget _statCol(String label, String val) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 10.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            val,
            style: qalbeBnStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() {
    return Container(width: 1, height: 26, color: Colors.white.withValues(alpha: 0.22));
  }
}

class _PhysicalTasbihRingPainter extends CustomPainter {
  final double progress;
  final int beadIndex;
  final bool isDark;

  const _PhysicalTasbihRingPainter({
    required this.progress,
    required this.beadIndex,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringR = size.width / 2 - 14;
    const totalBeads = 33;

    // Subtle prayer-bead cord
    canvas.drawCircle(
      center,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = isDark ? const Color(0x3894B2C9) : const Color(0x450A4D78),
    );

    final activeBead = beadIndex == 0 ? -1 : ((beadIndex - 1) % totalBeads);
    final filledCount = (progress * totalBeads).round();

    for (int i = 0; i < totalBeads; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / totalBeads);
      final pos = Offset(
        center.dx + ringR * math.cos(angle),
        center.dy + ringR * math.sin(angle),
      );
      final isCurrent = i == activeBead;
      final isFilled = i < filledCount;
      final r = isCurrent ? 7.4 : (i % 11 == 0 ? 6.0 : 5.0);

      // Soft physical drop shadow under each bead
      canvas.drawCircle(
        pos.translate(0, 1.8),
        r,
        Paint()..color = Colors.black.withValues(alpha: isDark ? 0.42 : 0.18),
      );

      // 3D spherical bead shading
      final baseColor = isCurrent
          ? const Color(0xFFF59E0B)
          : isFilled
              ? const Color(0xFF059669)
              : (isDark ? const Color(0xFF1F3B52) : const Color(0xFFCBD9E4));
      final highlightColor = isCurrent
          ? const Color(0xFFFEF3C7)
          : isFilled
              ? const Color(0xFF6EE7B7)
              : (isDark ? const Color(0xFF3E617C) : const Color(0xFFF4F8FB));

      final beadPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          radius: 0.9,
          colors: [highlightColor, baseColor],
        ).createShader(Rect.fromCircle(center: pos, radius: r));

      canvas.drawCircle(pos, r, beadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PhysicalTasbihRingPainter old) {
    return old.progress != progress || old.beadIndex != beadIndex || old.isDark != isDark;
  }
}
