import 'dart:ui' show FontFeature;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/azan_library.dart';
import '../services/azan_manager_service.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/prayer_edit_sheet.dart';
import '../widgets/islamic_pattern.dart';
import 'smart_reminder_center_screen.dart';
import 'world_prayer_settings_screen.dart';

class AzanLibraryScreen extends StatefulWidget {
  final int initialTab;
  const AzanLibraryScreen({super.key, this.initialTab = 0});

  @override
  State<AzanLibraryScreen> createState() => _AzanLibraryScreenState();
}

class _AzanLibraryScreenState extends State<AzanLibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  bool _detectingLoc = false;
  Map<String, dynamic> _reliability = const {};

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    );
    unawaited(_initAll());
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  Future<void> _initAll() async {
    await AzanManagerService.init();
    await _refreshReliability();
  }

  Future<void> _refreshReliability() async {
    final info = await QalbeNativeBridge.getDeviceReliabilityInfo();
    if (!mounted) return;
    setState(() => _reliability = info);
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleDetectLocation() async {
    if (_detectingLoc) return;
    setState(() => _detectingLoc = true);
    try {
      final res = await QalbeNativeBridge.detectCoarseLocation();
      if (!mounted) return;
      if (res['granted'] == true && res['found'] == true) {
        final lat = (res['lat'] as num).toDouble();
        final lon = (res['lon'] as num).toDouble();
        final city = await GlobalPrayerService.selectNearestByCoordinates(lat, lon);
        await AzanManagerService.syncAllPrayerAlarms();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${QalbeLocaleService.t('adhan_location_detected')}: ${city.displayName}')),
        );
      } else if (res['requested'] == true) {
        final tzCity = GlobalPrayerService.detectCityByDeviceTimezone();
        await GlobalPrayerService.selectCity(tzCity, autoMethod: true);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(QalbeLocaleService.t('adhan_location_perm_prompt'))),
        );
      } else {
        final tzCity = GlobalPrayerService.detectCityByDeviceTimezone();
        await GlobalPrayerService.selectCity(tzCity, autoMethod: true);
        await AzanManagerService.syncAllPrayerAlarms();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${QalbeLocaleService.t('adhan_location_tz_fallback')}: ${tzCity.displayName}')),
        );
      }
    } finally {
      if (mounted) setState(() => _detectingLoc = false);
    }
  }

  String _formatCountdown(Duration d) {
    final safe = d.isNegative ? Duration.zero : d;
    final h = safe.inHours.toString().padLeft(2, '0');
    final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '${QalbeLocaleService.formatDigits(h)}:${QalbeLocaleService.formatDigits(m)}:${QalbeLocaleService.formatDigits(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? QalbePalette.darkInk : QalbePalette.lightInk;
    final muted = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;

    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerScrolled) => [
          SliverAppBar(
            expandedHeight: 190,
            pinned: true,
            floating: false,
            backgroundColor: QalbePalette.sapphire,
            foregroundColor: Colors.white,
            title: Text(
              QalbeLocaleService.t('adhan_hub_title'),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16.5,
              ),
            ),
            actions: [
              IconButton(
                tooltip: QalbeLocaleService.t('rem_center_title'),
                icon: const Icon(Icons.notifications_active_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SmartReminderCenterScreen()),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(color: Color(0x3CFFFFFF)),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 52, 18, 56),
                        child: ValueListenableBuilder<int>(
                          valueListenable: GlobalPrayerService.notifier,
                          builder: (_, __, ___) {
                            final next = computeNextPrayer(_now);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  QalbeLocaleService.t('adhan_hub_subtitle'),
                                  style: const TextStyle(
                                    color: Color(0xFFE0F2FE),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _HeaderBadge(
                                      icon: Icons.location_on_rounded,
                                      text: GlobalPrayerService.currentCity.displayName,
                                    ),
                                    _HeaderBadge(
                                      icon: Icons.schedule_rounded,
                                      text: '${next.localizedName} • ${_formatCountdown(next.remaining)}',
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: QalbePalette.brightCyan,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xCCFFFFFF),
              labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
              tabs: [
                Tab(text: QalbeLocaleService.t('adhan_tab_voices')),
                Tab(text: QalbeLocaleService.t('adhan_tab_prayers')),
                Tab(text: QalbeLocaleService.t('adhan_tab_alerts')),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildVoicesTab(isDark, ink, muted),
            _buildPrayerTimesTab(isDark, ink, muted),
            _buildSmartAlertsTab(isDark, ink, muted),
          ],
        ),
      ),
    );
  }

  // ===================== TAB 1: ADHAN VOICES + ADVANCED AUDIO PLAYER =====================
  Widget _buildVoicesTab(bool isDark, Color ink, Color muted) {
    return ValueListenableBuilder<AzanPlaybackState>(
      valueListenable: AzanManagerService.playbackNotifier,
      builder: (context, playback, _) {
        return ValueListenableBuilder<Map<String, int>>(
          valueListenable: AzanManagerService.downloadedFilesNotifier,
          builder: (context, downloaded, _) {
            return ValueListenableBuilder<Map<String, int>>(
              valueListenable: AzanManagerService.downloadProgressNotifier,
              builder: (context, progressMap, _) {
                return ValueListenableBuilder<int>(
                  valueListenable: AzanManagerService.configVersionNotifier,
                  builder: (context, _, __) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Advanced Audio Player Deck
                        _buildAudioPlayerDeck(isDark, ink, muted, playback),
                        const SizedBox(height: 12),

                        // Post-Adhan Dua & Fajr Special Phrase Card
                        _buildAdhanDuaCard(isDark, ink, muted),
                        const SizedBox(height: 12),

                        // Honest Audio Attribution Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.09),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: QalbePalette.emerald.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, color: QalbePalette.emerald, size: 17),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  QalbeLocaleService.t('adhan_license_badge'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Custom Authorized Audio Import Card
                        _buildCustomAudioCard(isDark, ink, muted, playback, downloaded),
                        const SizedBox(height: 14),

                        // 10 Authentic Public Islamic Adhan Voices
                        ...kAuthenticAzanLibrary.map((track) {
                          final isDef = AzanManagerService.defaultAzanId == track.id;
                          final isDl = downloaded.containsKey(track.id);
                          final dlPct = progressMap[track.id];
                          final isPlaying = playback.activeId == track.id && playback.isPlaying;
                          final isLoading = playback.activeId == track.id && playback.isLoading;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 11),
                            padding: const EdgeInsets.all(14),
                            decoration: qalbeCardDecoration(
                              isDark,
                              accentBorder: isDef
                                  ? QalbePalette.royalBlue.withValues(alpha: 0.55)
                                  : null,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        gradient: isDef
                                            ? QalbePalette.primaryBtnGradient
                                            : LinearGradient(
                                                colors: [
                                                  QalbePalette.royalBlue.withValues(alpha: 0.14),
                                                  QalbePalette.cyan.withValues(alpha: 0.14),
                                                ],
                                              ),
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                      child: Text(track.flag, style: const TextStyle(fontSize: 21)),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            track.displayTitle,
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              color: ink,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            track.titleAr,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: QalbePalette.royalBlue,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${track.displayMasjid} • ${track.approxSize}',
                                            style: TextStyle(fontSize: 11.5, color: muted),
                                          ),
                                          Text(
                                            track.sourceCredit,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: muted.withValues(alpha: 0.85),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 11),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    // Play / Pause Preview
                                    FilledButton.icon(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: isPlaying
                                            ? QalbePalette.violet
                                            : QalbePalette.royalBlue,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: () {
                                        unawaited(AzanManagerService.preview(
                                          track.id,
                                          url: track.audioUrl,
                                          title: track.displayTitle,
                                        ));
                                      },
                                      icon: isLoading
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Icon(
                                              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                              size: 17,
                                            ),
                                      label: Text(
                                        isPlaying
                                            ? QalbeLocaleService.tr('বিরতি', 'Pause')
                                            : QalbeLocaleService.tr('শুনুন', 'Play'),
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                      ),
                                    ),

                                    // Download / Progress / Delete Offline
                                    if (dlPct != null)
                                      OutlinedButton.icon(
                                        onPressed: null,
                                        icon: const SizedBox(
                                          width: 13,
                                          height: 13,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        ),
                                        label: Text('${QalbeLocaleService.formatDigits(dlPct)}%'),
                                      )
                                    else if (AzanManagerService.isBundledVoice(track.id))
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.12),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.45)),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.offline_pin_rounded, size: 15, color: QalbePalette.emerald),
                                            const SizedBox(width: 5),
                                            Text(
                                              QalbeLocaleService.tr('বিল্ট-ইন অফলাইন ✓', 'Built-in Offline ✓'),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                color: QalbePalette.emerald,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else if (isDl)
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: QalbePalette.emerald,
                                          side: const BorderSide(color: QalbePalette.emerald),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        onPressed: () async {
                                          await AzanManagerService.deleteAzan(track.id);
                                        },
                                        icon: const Icon(Icons.offline_pin_rounded, size: 16),
                                        label: Text(
                                          QalbeLocaleService.tr('কাস্টম অফলাইন ✓', 'Custom Offline ✓'),
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                        ),
                                      )
                                    else
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        onPressed: () {
                                          unawaited(AzanManagerService.download(track));
                                        },
                                        icon: const Icon(Icons.download_rounded, size: 16),
                                        label: Text(
                                          QalbeLocaleService.tr('ডাউনলোড', 'Download'),
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                        ),
                                      ),

                                    // Set Default
                                    if (isDef)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: QalbePalette.emerald.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          QalbeLocaleService.tr('ডিফল্ট সক্রিয়', 'Default Active'),
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: QalbePalette.emerald,
                                          ),
                                        ),
                                      )
                                    else
                                      TextButton.icon(
                                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                                        onPressed: () async {
                                          await AzanManagerService.setDefaultAzan(track.id);
                                          await AzanManagerService.syncAllPrayerAlarms();
                                        },
                                        icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                                        label: Text(
                                          QalbeLocaleService.tr('ডিফল্ট করুন', 'Set Default'),
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),

                        // Storage Footer
                        if (AzanManagerService.totalStorageBytes > 0)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.all(14),
                            decoration: qalbeCardDecoration(isDark),
                            child: Row(
                              children: [
                                const Icon(Icons.storage_rounded, color: QalbePalette.cyan, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${QalbeLocaleService.tr('অফলাইন আজান ক্যাশ', 'Offline Adhan Cache')}: ${AzanManagerService.formatBytes(AzanManagerService.totalStorageBytes)}',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: ink),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    await AzanManagerService.clearAllDownloaded();
                                  },
                                  child: Text(
                                    QalbeLocaleService.tr('মুছুন', 'Clear'),
                                    style: const TextStyle(color: Colors.redAccent),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildAudioPlayerDeck(
    bool isDark,
    Color ink,
    Color muted,
    AzanPlaybackState playback,
  ) {
    final activeTitle = playback.activeId.isNotEmpty
        ? AzanManagerService.titleForId(playback.activeId)
        : AzanManagerService.titleForId(AzanManagerService.defaultAzanId);
    final maxMs = playback.durationMs > 0 ? playback.durationMs : 1;
    final curMs = playback.positionMs.clamp(0, maxMs);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  colors: [Color(0xFF0A2E5C), Color(0xFF0369A1), Color(0xFF0E4A6B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0284C7).withValues(alpha: isDark ? 0.28 : 0.26),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: IslamicGeometricPainter(color: Color(0x2EFFFFFF)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/qalbe_salim_logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  playback.isPlaying ? Icons.graphic_eq_rounded : Icons.mosque_rounded,
                                  size: 13.5,
                                  color: const Color(0xFFBAE6FD),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    QalbeLocaleService.t('adhan_player_title'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.2,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFBAE6FD),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              activeTitle,
                              style: const TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (playback.isOffline)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: const Color(0xFF6EE7B7).withValues(alpha: 0.6)),
                          ),
                          child: Text(
                            QalbeLocaleService.tr('অফলাইন', 'OFFLINE'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (playback.errorCode != null && playback.errorCode!.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7F1D1D).withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFCA5A5).withValues(alpha: 0.6)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              playback.errorCode == 'NO_INTERNET'
                                  ? QalbeLocaleService.tr(
                                      'ইন্টারনেট সংযোগ নেই — অনলাইন হয়ে ডাউনলোড করলে অফলাইনেও বাজবে।',
                                      'No internet connection — download once online for offline playback.',
                                    )
                                  : QalbeLocaleService.tr(
                                      'অডিও লোড হতে সমস্যা হয়েছে — আবার ট্যাপ করুন অথবা ডাউনলোড করে শুনুন।',
                                      'Audio stream hiccup — tap Play again or Download for offline playback.',
                                    ),
                              style: const TextStyle(fontSize: 11.4, color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  // Glowing Progress Timeline Container
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
                    ),
                    child: Column(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 6,
                            activeTrackColor: const Color(0xFF7DD3FC),
                            inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
                            thumbColor: Colors.white,
                            overlayColor: Colors.white.withValues(alpha: 0.22),
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, elevation: 3),
                            trackShape: const RoundedRectSliderTrackShape(),
                          ),
                          child: Slider(
                            value: curMs.toDouble(),
                            min: 0,
                            max: maxMs.toDouble(),
                            onChanged: playback.durationMs > 0
                                ? (v) => unawaited(AzanManagerService.seekTo(v.round()))
                                : null,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                QalbeLocaleService.formatDigits(AzanManagerService.formatDuration(playback.positionMs)),
                                style: const TextStyle(
                                  fontSize: 10.8,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  QalbeLocaleService.t('adhan_player_lockscreen'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.2,
                                    color: Color(0xFFE0F2FE),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                QalbeLocaleService.formatDigits(AzanManagerService.formatDuration(playback.durationMs)),
                                style: const TextStyle(
                                  fontSize: 10.8,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Playback Transport Controls + Repeat
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: AzanManagerService.loopingNotifier,
                        builder: (_, loop, __) => Container(
                          decoration: BoxDecoration(
                            color: loop
                                ? Colors.white.withValues(alpha: 0.28)
                                : Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: loop ? Colors.white : Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: IconButton(
                            tooltip: QalbeLocaleService.t('adhan_player_repeat'),
                            icon: Icon(
                              Icons.repeat_rounded,
                              color: loop ? Colors.white : const Color(0xFFBAE6FD),
                            ),
                            onPressed: () => unawaited(AzanManagerService.setLooping(!loop)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0D47A1),
                          elevation: 4,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                        ),
                        onPressed: () {
                          final targetId = playback.activeId.isNotEmpty
                              ? playback.activeId
                              : AzanManagerService.defaultAzanId;
                          unawaited(AzanManagerService.preview(targetId));
                        },
                        icon: playback.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0D47A1)),
                                ),
                              )
                            : Icon(
                                playback.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                size: 24,
                              ),
                        label: Text(
                          playback.isLoading
                              ? QalbeLocaleService.tr('লোড হচ্ছে…', 'Loading…')
                              : playback.isPlaying
                                  ? QalbeLocaleService.tr('বিরতি', 'Pause')
                                  : playback.isPaused
                                      ? QalbeLocaleService.tr('চালু করুন', 'Resume')
                                      : QalbeLocaleService.tr('আজান শুনুন', 'Play Adhan'),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                        ),
                        child: IconButton(
                          tooltip: QalbeLocaleService.tr('বন্ধ', 'Stop'),
                          onPressed: (playback.hasActiveTrack || playback.isPlaying || playback.isLoading)
                              ? () => unawaited(AzanManagerService.stop())
                              : null,
                          icon: const Icon(Icons.stop_rounded, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Volume Slider
                  ValueListenableBuilder<double>(
                    valueListenable: AzanManagerService.volumeNotifier,
                    builder: (_, vol, __) => Row(
                      children: [
                        Icon(
                          vol == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          QalbeLocaleService.t('adhan_player_volume'),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFFE0F2FE)),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              activeTrackColor: const Color(0xFFBAE6FD),
                              inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
                              thumbColor: Colors.white,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            ),
                            child: Slider(
                              value: vol,
                              min: 0.0,
                              max: 1.0,
                              onChanged: (v) => unawaited(AzanManagerService.setVolume(v)),
                            ),
                          ),
                        ),
                        Text(
                          '${QalbeLocaleService.formatDigits((vol * 100).round())}%',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdhanDuaCard(bool isDark, Color ink, Color muted) {
    const duaArabic =
        'اللَّهُمَّ رَبَّ هَٰذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ';
    final duaTranslit = QalbeLocaleService.tr(
      'আল্লাহুম্মা রব্বা হাযিহিদ দাওয়াতিৎ তাম্মাহ, ওয়াস সালাতিল কা-ইমাহ, আতি মুহাম্মাদানিল ওয়াসীলাতা ওয়াল ফাদীলাহ, ওয়াবআছহু মাকামাম মাহমূদানিল্লাযী ওয়াআত্তাহ।',
      'Allahumma Rabba hadhihid-da‘watit-tammah, was-salatil-qa’imah, ati Muhammadanil-wasilata wal-fadilah, wab‘ath-hu maqaman mahmudanil-ladhi wa‘adtah.',
    );
    final duaMeaning = QalbeLocaleService.tr(
      'হে আল্লাহ! এই পরিপূর্ণ আহ্বান ও প্রতিষ্ঠিত নামাজের রব, আপনি মুহাম্মদ (সা.)-কে ওয়াসীলা ও সর্বোচ্চ মর্যাদা দান করুন এবং তাঁকে সেই প্রশংসিত স্থানে অধিষ্ঠিত করুন, যার ওয়াদা আপনি করেছেন।',
      'O Allah, Lord of this perfect call and established prayer, grant Muhammad the intercession and favor, and raise him to the praised station You have promised him.',
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: qalbeCardDecoration(
          isDark,
          accentBorder: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.45 : 0.30),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: IslamicGeometricPainter(
                  color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.09 : 0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: QalbePalette.primaryBtnGradient,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.tr('আজানের পরের মাসনুন দোয়া', 'Post-Adhan Sunnah Dua'),
                              style: TextStyle(
                                fontSize: 13.8,
                                fontWeight: FontWeight.w900,
                                color: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0D47A1),
                              ),
                            ),
                            Text(
                              QalbeLocaleService.tr('সহীহ বুখারী ৬১৪', 'Sahih al-Bukhari 614'),
                              style: TextStyle(fontSize: 10.8, fontWeight: FontWeight.w700, color: muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0D47A1),
                        ),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: '$duaArabic\n\n$duaTranslit\n\n$duaMeaning\n(${QalbeLocaleService.tr('সহীহ বুখারী ৬১৪', 'Sahih al-Bukhari 614')})'),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(QalbeLocaleService.tr('আজানের দোয়া কপি হয়েছে', 'Post-Adhan Dua copied')),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      duaArabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: qalbeArabicStyle(
                        fontSize: 21,
                        height: 1.8,
                        color: isDark ? const Color(0xFFE0F2FE) : const Color(0xFF0B2545),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    duaTranslit,
                    style: qalbeBnStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFF7DD3FC) : QalbePalette.sapphire,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    duaMeaning,
                    style: qalbeBnStyle(fontSize: 12.0, color: ink, height: 1.48),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(
                      color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.09),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.30)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          QalbeLocaleService.tr(
                            'ফজরের আজানের বিশেষ বাক্য (সহীহ মুসলিম ৩৮২ · আবু দাউদ ৫০০)',
                            'Special Fajr Adhan Phrase (Sahih Muslim 382 · Abu Dawud 500)',
                          ),
                          style: TextStyle(
                            fontSize: 10.6,
                            fontWeight: FontWeight.w800,
                            color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ',
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: qalbeArabicStyle(
                            fontSize: 18,
                            color: isDark ? Colors.white : QalbePalette.deepEmerald,
                          ),
                        ),
                        Text(
                          QalbeLocaleService.tr(
                            'অর্থ: ঘুমের চেয়ে নামাজ উত্তম। (আজানের জবাবে মুয়াজ্জিনের সাথে একই বাক্য বলা সহীহ মুসলিম ৩৮৩-এর সাধারণ বর্ণনায় অন্তর্ভুক্ত)',
                            'Meaning: Prayer is better than sleep.',
                          ),
                          style: qalbeBnStyle(fontSize: 11.2, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAudioCard(
    bool isDark,
    Color ink,
    Color muted,
    AzanPlaybackState playback,
    Map<String, int> downloaded,
  ) {
    final hasCustom = downloaded.containsKey(AzanManagerService.customAzanId);
    final isPlaying = playback.activeId == AzanManagerService.customAzanId && playback.isPlaying;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: qalbeCardDecoration(
        isDark,
        accentBorder: QalbePalette.violet.withValues(alpha: 0.3),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: QalbePalette.violetBtnGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.library_music_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  QalbeLocaleService.tr('নিজস্ব অনুমোদিত আজান অডিও', 'Import Authorized Custom Adhan'),
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ink),
                ),
                Text(
                  hasCustom
                      ? QalbeLocaleService.tr('কাস্টম অডিও সংরক্ষিত (অফলাইন)', 'Custom audio saved offline')
                      : QalbeLocaleService.tr('ফোন থেকে MP3/M4A আজান যুক্ত করুন', 'Select MP3/M4A audio from your device'),
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
              ],
            ),
          ),
          if (hasCustom)
            IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                color: QalbePalette.violet,
                size: 30,
              ),
              onPressed: () {
                unawaited(AzanManagerService.preview(
                  AzanManagerService.customAzanId,
                  title: QalbeLocaleService.t('azan_custom_active'),
                ));
              },
            ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: QalbePalette.violet,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () async {
              final ok = await AzanManagerService.pickCustomAzan();
              if (ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(QalbeLocaleService.tr(
                      'কাস্টম আজান সফলভাবে যুক্ত হয়েছে!',
                      'Custom Adhan audio imported!',
                    )),
                  ),
                );
              }
            },
            child: Text(
              QalbeLocaleService.tr('যুক্ত করুন', 'Import'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== TAB 2: SMART PRAYER TIMES =====================
  Widget _buildPrayerTimesTab(bool isDark, Color ink, Color muted) {
    return ValueListenableBuilder<int>(
      valueListenable: GlobalPrayerService.notifier,
      builder: (context, _, __) {
        final cityNow = GlobalPrayerService.cityNow(_now);
        final sched = computeFullDaySchedule(cityNow);
        final next = computeNextPrayer(_now);
        final hijri = computeHijriDateBn(cityNow);
        final city = GlobalPrayerService.currentCity;

        final rows = <({String key, String label, String time, IconData icon, bool highlight})>[
          (
            key: 'sehri',
            label: QalbeLocaleService.t('sehri_end'),
            time: sched.sehriEnd.formatted12hPeriodBn,
            icon: Icons.nightlight_round,
            highlight: false,
          ),
          (
            key: 'fajr',
            label: sched.fajr.localizedName,
            time: sched.fajr.formatted12hPeriodBn,
            icon: Icons.wb_twilight_rounded,
            highlight: next.key == 'fajr',
          ),
          (
            key: 'sunrise',
            label: QalbeLocaleService.t('sunrise'),
            time: sched.sunrise.formatted12hPeriodBn,
            icon: Icons.wb_sunny_outlined,
            highlight: false,
          ),
          (
            key: 'dhuhr',
            label: sched.dhuhr.localizedName,
            time: sched.dhuhr.formatted12hPeriodBn,
            icon: Icons.wb_sunny_rounded,
            highlight: next.key == 'dhuhr',
          ),
          (
            key: 'asr',
            label: sched.asr.localizedName,
            time: sched.asr.formatted12hPeriodBn,
            icon: Icons.sunny_snowing,
            highlight: next.key == 'asr',
          ),
          (
            key: 'maghrib',
            label: sched.maghrib.localizedName,
            time: sched.maghrib.formatted12hPeriodBn,
            icon: Icons.nights_stay_outlined,
            highlight: next.key == 'maghrib',
          ),
          (
            key: 'isha',
            label: sched.isha.localizedName,
            time: sched.isha.formatted12hPeriodBn,
            icon: Icons.bedtime_rounded,
            highlight: next.key == 'isha',
          ),
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          physics: const BouncingScrollPhysics(),
          children: [
            // Live Countdown + Location + Timezone Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: QalbePalette.sapphireGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.public_rounded, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${city.displayLabelBn} • ${city.utcLabel}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hijri,
                    style: const TextStyle(
                      color: Color(0xFFE0F2FE),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            QalbeLocaleService.t('next_prayer'),
                            style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 11.5),
                          ),
                          Text(
                            '${next.localizedName} (${next.timeStr})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _formatCountdown(next.remaining),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: QalbePalette.deepSapphire,
                          ),
                          onPressed: _detectingLoc ? null : _handleDetectLocation,
                          icon: _detectingLoc
                              ? const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.my_location_rounded, size: 17),
                          label: Text(
                            QalbeLocaleService.t('adhan_detect_location'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()),
                            );
                          },
                          icon: const Icon(Icons.location_city_rounded, size: 17),
                          label: Text(
                            QalbeLocaleService.t('adhan_manual_city'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 5 Daily Prayers + Sehri + Sunrise Card
            Container(
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                children: rows.map((r) {
                  final waqtObj = switch (r.key) {
                    'sehri' => sched.sehriEnd,
                    'fajr' => sched.fajr,
                    'sunrise' => sched.sunrise,
                    'dhuhr' => sched.dhuhr,
                    'asr' => sched.asr,
                    'maghrib' => sched.maghrib,
                    _ => sched.isha,
                  };
                  return InkWell(
                    onTap: () => showPrayerCustomizeSheet(context, waqtObj),
                    child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: r.highlight
                          ? QalbePalette.royalBlue.withValues(alpha: isDark ? 0.22 : 0.1)
                          : Colors.transparent,
                      border: Border(
                        bottom: BorderSide(
                          color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                          width: 0.7,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          r.icon,
                          size: 20,
                          color: r.highlight ? QalbePalette.royalBlue : muted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            r.label,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: r.highlight ? FontWeight.w900 : FontWeight.w700,
                              color: r.highlight ? QalbePalette.royalBlue : ink,
                            ),
                          ),
                        ),
                        Text(
                          r.time,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: r.highlight ? QalbePalette.royalBlue : ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.tune_rounded, size: 17, color: QalbePalette.royalBlue.withValues(alpha: 0.75)),
                      ],
                    ),
                  ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            // Calculation Method + Hanafi/Shafi'i Asr + Hijri Adjustment Card
            Container(
              padding: const EdgeInsets.all(15),
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    QalbeLocaleService.t('adhan_asr_madhhab'),
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ink),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(QalbeLocaleService.t('adhan_hanafi')),
                        selected: GlobalPrayerService.hanafiAsr,
                        onSelected: (_) async {
                          await GlobalPrayerService.setHanafiAsr(true);
                          await AzanManagerService.syncAllPrayerAlarms();
                        },
                      ),
                      ChoiceChip(
                        label: Text(QalbeLocaleService.t('adhan_shafii')),
                        selected: !GlobalPrayerService.hanafiAsr,
                        onSelected: (_) async {
                          await GlobalPrayerService.setHanafiAsr(false);
                          await AzanManagerService.syncAllPrayerAlarms();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    QalbeLocaleService.t('adhan_calc_method'),
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ink),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<PrayerCalcMethod>(
                    value: GlobalPrayerService.method,
                    isExpanded: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      isDense: true,
                    ),
                    items: PrayerCalcMethod.values
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                GlobalPrayerService.localizedMethodName(m),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ))
                        .toList(),
                    onChanged: (m) async {
                      if (m == null) return;
                      await GlobalPrayerService.setMethod(m);
                      await AzanManagerService.syncAllPrayerAlarms();
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${QalbeLocaleService.t('adhan_hijri_adjust')} (${GlobalPrayerService.hijriDayOffset >= 0 ? '+' : ''}${QalbeLocaleService.formatDigits(GlobalPrayerService.hijriDayOffset)})',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ink),
                        ),
                      ),
                      IconButton.outlined(
                        visualDensity: VisualDensity.compact,
                        onPressed: GlobalPrayerService.hijriDayOffset > -2
                            ? () => GlobalPrayerService.setHijriOffset(GlobalPrayerService.hijriDayOffset - 1)
                            : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      const SizedBox(width: 6),
                      IconButton.outlined(
                        visualDensity: VisualDensity.compact,
                        onPressed: GlobalPrayerService.hijriDayOffset < 2
                            ? () => GlobalPrayerService.setHijriOffset(GlobalPrayerService.hijriDayOffset + 1)
                            : null,
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ===================== TAB 3: SMART ADHAN NOTIFICATIONS & RELIABILITY =====================
  Widget _buildSmartAlertsTab(bool isDark, Color ink, Color muted) {
    return ValueListenableBuilder<int>(
      valueListenable: AzanManagerService.configVersionNotifier,
      builder: (context, _, __) {
        final voiceIds = <String>[
          ...kAuthenticAzanLibrary.map((e) => e.id),
          if (AzanManagerService.isDownloaded(AzanManagerService.customAzanId))
            AzanManagerService.customAzanId,
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          physics: const BouncingScrollPhysics(),
          children: [
            // Pre-Prayer Reminder Selector
            Container(
              padding: const EdgeInsets.all(14),
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    QalbeLocaleService.t('adhan_pre_prayer_label'),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [0, 5, 10, 15, 30].map((min) {
                      return ChoiceChip(
                        label: Text(
                          min == 0
                              ? QalbeLocaleService.t('adhan_pre_off')
                              : '${QalbeLocaleService.formatDigits(min)} ${QalbeLocaleService.t('adhan_min_before')}',
                        ),
                        selected: AzanManagerService.prePrayerMinutes == min,
                        onSelected: (_) async {
                          await AzanManagerService.setPrePrayerMinutes(min);
                          await AzanManagerService.syncAllPrayerAlarms();
                          await _refreshReliability();
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Per-Prayer Alert Cards (Fajr, Dhuhr, Asr, Maghrib, Isha)
            ...AzanManagerService.prayerKeys.map((pKey) {
              final enabled = AzanManagerService.perPrayerEnabled[pKey] ?? true;
              final mode = AzanManagerService.perPrayerMode[pKey] ?? 'full_azan';
              final voiceId = AzanManagerService.perPrayerAzan[pKey] ?? AzanManagerService.defaultAzanId;
              final safeVoiceId = voiceIds.contains(voiceId) ? voiceId : voiceIds.first;

              return Container(
                margin: const EdgeInsets.only(bottom: 11),
                padding: const EdgeInsets.all(14),
                decoration: qalbeCardDecoration(
                  isDark,
                  accentBorder: enabled ? QalbePalette.royalBlue.withValues(alpha: 0.25) : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: (enabled ? QalbePalette.royalBlue : muted).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            enabled ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
                            color: enabled ? QalbePalette.royalBlue : muted,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            QalbeLocaleService.prayerName(pKey),
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ink),
                          ),
                        ),
                        Switch(
                          value: enabled,
                          activeColor: QalbePalette.emerald,
                          onChanged: (v) async {
                            await AzanManagerService.setPrayerAzanEnabled(pKey, v);
                            await AzanManagerService.syncAllPrayerAlarms();
                            await _refreshReliability();
                          },
                        ),
                      ],
                    ),
                    if (enabled) ...[
                      const SizedBox(height: 8),
                      Text(
                        QalbeLocaleService.t('adhan_mode_label'),
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: muted),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: AzanManagerService.alertModes.map((m) {
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              AzanManagerService.modeLabel(m),
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            selected: mode == m,
                            onSelected: (_) async {
                              await AzanManagerService.setPrayerMode(pKey, m);
                              await AzanManagerService.syncAllPrayerAlarms();
                              await _refreshReliability();
                            },
                          );
                        }).toList(),
                      ),
                      if (mode == 'full_azan' || mode == 'short_azan') ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: safeVoiceId,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                ),
                                items: voiceIds
                                    .map((id) => DropdownMenuItem(
                                          value: id,
                                          child: Text(
                                            AzanManagerService.titleForId(id),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12.5),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (val) async {
                                  if (val == null) return;
                                  await AzanManagerService.setPrayerAzan(pKey, val);
                                  await AzanManagerService.syncAllPrayerAlarms();
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            IconButton.filledTonal(
                              onPressed: () => unawaited(AzanManagerService.preview(safeVoiceId)),
                              icon: const Icon(Icons.play_arrow_rounded, size: 20),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              );
            }),

            // Sync All Alarms CTA
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: QalbePalette.royalBlue,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final count = await AzanManagerService.syncAllPrayerAlarms();
                await _refreshReliability();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${QalbeLocaleService.t('adhan_alarms_synced')} (${QalbeLocaleService.formatDigits(count)})'),
                  ),
                );
              },
              icon: const Icon(Icons.sync_rounded),
              label: Text(
                QalbeLocaleService.t('adhan_sync_alarms_btn'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),

            const SizedBox(height: 16),

            // Android 12-16 Battery Optimization & Notification Permission Reliability Card
            Container(
              padding: const EdgeInsets.all(15),
              decoration: qalbeCardDecoration(
                isDark,
                accentBorder: QalbePalette.cyan.withValues(alpha: 0.35),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.health_and_safety_rounded, color: QalbePalette.cyan, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          QalbeLocaleService.t('adhan_reliability_title'),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    QalbeLocaleService.t('adhan_reliability_desc'),
                    style: TextStyle(fontSize: 12, color: muted, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MiniStatusPill(
                        ok: _reliability['notificationsEnabled'] != false,
                        text: _reliability['notificationsEnabled'] != false
                            ? QalbeLocaleService.t('adhan_notif_perm_ok')
                            : QalbeLocaleService.t('adhan_notif_perm_off'),
                      ),
                      _MiniStatusPill(
                        ok: _reliability['ignoringBatteryOpt'] == true,
                        text: _reliability['ignoringBatteryOpt'] == true
                            ? QalbeLocaleService.t('adhan_battery_ok')
                            : QalbeLocaleService.t('adhan_battery_restricted'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await QalbeNativeBridge.openBatteryOptimizationSettings();
                          },
                          icon: const Icon(Icons.battery_saver_rounded, size: 17),
                          label: Text(
                            QalbeLocaleService.t('adhan_open_battery_btn'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await QalbeNativeBridge.openAppNotificationSettings();
                          },
                          icon: const Icon(Icons.notifications_outlined, size: 17),
                          label: Text(
                            QalbeLocaleService.t('adhan_open_notif_btn'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  const _HeaderBadge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _MiniStatusPill extends StatelessWidget {
  final bool ok;
  final String text;
  const _MiniStatusPill({required this.ok, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = ok ? QalbePalette.emerald : QalbePalette.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c),
      ),
    );
  }
}
