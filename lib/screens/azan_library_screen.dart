import 'dart:async';
import 'package:flutter/material.dart';
import '../data/azan_library.dart';
import '../services/azan_manager_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/qalbe_components.dart';

class AzanLibraryScreen extends StatefulWidget {
  final int initialTab;
  const AzanLibraryScreen({super.key, this.initialTab = 0});

  @override
  State<AzanLibraryScreen> createState() => _AzanLibraryScreenState();
}

class _AzanLibraryScreenState extends State<AzanLibraryScreen> {
  late int _tab;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    unawaited(AzanManagerService.init());
  }

  @override
  void dispose() {
    unawaited(AzanManagerService.stop());
    super.dispose();
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? const Color(0xFFDC2626) : QalbePalette.royalBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(msg, style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _showPrayerAssignSheet(String prayerKey) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = AzanManagerService.perPrayerAzan[prayerKey] ?? AzanManagerService.defaultAzanId;
    final hasCustom = AzanManagerService.isDownloaded(AzanManagerService.customAzanId);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.72),
        decoration: BoxDecoration(
          color: isDark ? QalbePalette.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${QalbeLocaleService.prayerName(prayerKey)} · ${QalbeLocaleService.t('azan_library_title')}',
              textAlign: TextAlign.center,
              style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  if (hasCustom)
                    ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      leading: const Text('🎵', style: TextStyle(fontSize: 22)),
                      title: Text(
                        QalbeLocaleService.t('azan_custom_active'),
                        style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                      ),
                      trailing: Icon(
                        current == AzanManagerService.customAzanId
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: current == AzanManagerService.customAzanId
                            ? QalbePalette.emerald
                            : QalbePalette.lightMuted,
                      ),
                      onTap: () async {
                        QalbeNativeBridge.playSound('toggle');
                        await AzanManagerService.setPrayerAzan(prayerKey, AzanManagerService.customAzanId);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                  ...kAuthenticAzanLibrary.map((track) {
                    final selected = current == track.id;
                    final offline = AzanManagerService.isDownloaded(track.id);
                    return ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      leading: Text(track.flag, style: const TextStyle(fontSize: 22)),
                      title: Text(
                        track.displayTitle,
                        style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${track.displayMasjid}${offline ? " · ${QalbeLocaleService.t('azan_offline_ready')}" : ""}',
                        style: qalbeBnStyle(
                          fontSize: 11.2,
                          color: offline ? QalbePalette.emerald : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                        ),
                      ),
                      trailing: Icon(
                        selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: selected ? QalbePalette.royalBlue : QalbePalette.lightMuted,
                      ),
                      onTap: () async {
                        QalbeNativeBridge.playSound('toggle');
                        await AzanManagerService.setPrayerAzan(prayerKey, track.id);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              QalbeLocaleService.t('azan_library_title'),
              style: qalbeBnStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
            ),
          ),
          body: Column(
            children: [
              // Top Blue + White Branded Hero Strip & Storage Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: ValueListenableBuilder<Map<String, int>>(
                  valueListenable: AzanManagerService.downloadedFilesNotifier,
                  builder: (_, files, __) {
                    return Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        gradient: QalbePlatformPrefs.activeHeroGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      QalbeLocaleService.t('azan_library_title'),
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      QalbeLocaleService.t('azan_library_sub'),
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFE0F2FE),
                                        fontSize: 11.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 11),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Text(
                                    '${QalbeLocaleService.t('azan_storage_used')}: ${AzanManagerService.formatBytes(AzanManagerService.totalStorageBytes)} (${toBnDigits(files.length)})',
                                    style: qalbeBnStyle(
                                      color: Colors.white,
                                      fontSize: 11.2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              if (files.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () async {
                                    QalbeNativeBridge.playSound('click');
                                    await AzanManagerService.clearAllDownloaded();
                                    _snack(QalbeLocaleService.t('azan_clear_all'));
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Text(
                                      QalbeLocaleService.t('clear'),
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFFDE68A),
                                        fontSize: 11.2,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: QalbeSegmentedBar(
                  labels: [
                    QalbeLocaleService.t('azan_tab_library'),
                    QalbeLocaleService.t('azan_tab_custom'),
                  ],
                  selectedIndex: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: _tab == 0 ? _buildLibraryTab(isDark) : _buildPerPrayerTab(isDark),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLibraryTab(bool isDark) {
    final q = _query.trim().toLowerCase();
    final items = q.isEmpty
        ? kAuthenticAzanLibrary
        : kAuthenticAzanLibrary
            .where((a) =>
                a.titleEn.toLowerCase().contains(q) ||
                a.titleBn.toLowerCase().contains(q) ||
                a.masjidEn.toLowerCase().contains(q) ||
                a.styleTag.toLowerCase().contains(q))
            .toList();

    return ValueListenableBuilder<AzanPlaybackState>(
      valueListenable: AzanManagerService.playbackNotifier,
      builder: (_, pb, __) => ValueListenableBuilder<Map<String, int>>(
        valueListenable: AzanManagerService.downloadedFilesNotifier,
        builder: (_, downloaded, __) => ValueListenableBuilder<Map<String, int>>(
          valueListenable: AzanManagerService.downloadProgressNotifier,
          builder: (_, progressMap, __) => ValueListenableBuilder<int>(
            valueListenable: AzanManagerService.configVersionNotifier,
            builder: (_, __, ___) {
              final hasCustom = downloaded.containsKey(AzanManagerService.customAzanId);
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
                children: [
                  // Search Field
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: qalbeBnStyle(fontSize: 13.5),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded, color: QalbePalette.royalBlue, size: 20),
                      hintText: QalbeLocaleService.t('search_placeholder'),
                      hintStyle: qalbeBnStyle(
                        fontSize: 13,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                      filled: true,
                      fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Custom Device Azan Import Card
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: qalbeCardDecoration(
                      isDark,
                      accentBorder: QalbePalette.violet.withValues(alpha: 0.35),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: QalbePalette.violet.withValues(alpha: isDark ? 0.22 : 0.11),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(Icons.audio_file_rounded, color: QalbePalette.violet),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                QalbeLocaleService.t('azan_custom_pick'),
                                style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                hasCustom
                                    ? '${QalbeLocaleService.t('azan_offline_ready')} (${AzanManagerService.formatBytes(downloaded[AzanManagerService.customAzanId] ?? 0)})'
                                    : QalbeLocaleService.t('azan_custom_sub'),
                                style: qalbeBnStyle(
                                  fontSize: 11.2,
                                  color: hasCustom ? QalbePalette.emerald : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hasCustom)
                          IconButton(
                            onPressed: () {
                              QalbeNativeBridge.playSound('click');
                              unawaited(AzanManagerService.preview(AzanManagerService.customAzanId));
                            },
                            icon: Icon(
                              pb.activeId == AzanManagerService.customAzanId && pb.isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: QalbePalette.royalBlue,
                              size: 28,
                            ),
                          ),
                        ElevatedButton(
                          onPressed: () async {
                            QalbeNativeBridge.playSound('click');
                            final ok = await AzanManagerService.pickCustomAzan();
                            if (ok) {
                              _snack(QalbeLocaleService.t('azan_custom_active'));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: QalbePalette.violet,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                          ),
                          child: Text(
                            hasCustom ? QalbeLocaleService.t('azan_default_badge') : '+',
                            style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 10 Authentic Muezzin Cards
                  ...items.map((track) {
                    final isCurrent = pb.activeId == track.id;
                    final isPlaying = isCurrent && pb.isPlaying;
                    final isLoading = isCurrent && pb.isLoading;
                    final isDefault = AzanManagerService.defaultAzanId == track.id;
                    final isOffline = downloaded.containsKey(track.id);
                    final dlPct = progressMap[track.id];
                    final sizeLabel = isOffline
                        ? AzanManagerService.formatBytes(downloaded[track.id] ?? 0)
                        : track.approxSize;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 11),
                      padding: const EdgeInsets.all(14),
                      decoration: qalbeCardDecoration(
                        isDark,
                        accentBorder: (isPlaying || isDefault)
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
                                  color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.20 : 0.09),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Text(track.flag, style: const TextStyle(fontSize: 22)),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      track.displayTitle,
                                      style: qalbeBnStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      track.titleAr,
                                      textDirection: TextDirection.rtl,
                                      style: qalbeArabicStyle(
                                        fontSize: 13.5,
                                        height: 1.5,
                                        color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                                      ),
                                    ),
                                    Text(
                                      '${track.displayMasjid} · $sizeLabel',
                                      style: qalbeBnStyle(
                                        fontSize: 11.2,
                                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: (isOffline ? QalbePalette.emerald : QalbePalette.cyan)
                                      .withValues(alpha: isDark ? 0.22 : 0.11),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isOffline ? QalbeLocaleService.t('azan_offline_ready') : track.styleTag,
                                  style: qalbeBnStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: isOffline ? QalbePalette.emerald : QalbePalette.cyan,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (dlPct != null) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: (dlPct / 100.0).clamp(0.02, 1.0),
                                minHeight: 6,
                                backgroundColor: QalbePalette.royalBlue.withValues(alpha: 0.14),
                                valueColor: const AlwaysStoppedAnimation(QalbePalette.royalBlue),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${QalbeLocaleService.t('azan_downloading')} ${toBnDigits(dlPct)}%',
                              style: qalbeBnStyle(fontSize: 10.8, color: QalbePalette.royalBlue, fontWeight: FontWeight.w700),
                            ),
                          ],

                          const SizedBox(height: 11),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              // Preview / Pause
                              InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () {
                                  QalbeNativeBridge.playSound('click');
                                  unawaited(AzanManagerService.preview(track.id, url: track.audioUrl));
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    gradient: isPlaying ? QalbePalette.emeraldGradient : QalbePalette.primaryBtnGradient,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isLoading)
                                        const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      else
                                        Icon(
                                          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      const SizedBox(width: 5),
                                      Text(
                                        isPlaying ? QalbeLocaleService.t('azan_playing') : QalbeLocaleService.t('azan_preview'),
                                        style: qalbeBnStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Download or Delete
                              if (!isOffline)
                                InkWell(
                                  borderRadius: BorderRadius.circular(11),
                                  onTap: dlPct != null
                                      ? null
                                      : () async {
                                          QalbeNativeBridge.playSound('click');
                                          await AzanManagerService.download(track);
                                        },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: QalbePalette.cyan.withValues(alpha: isDark ? 0.20 : 0.10),
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(color: QalbePalette.cyan.withValues(alpha: 0.35)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.download_rounded, size: 15, color: QalbePalette.cyan),
                                        const SizedBox(width: 4),
                                        Text(
                                          QalbeLocaleService.t('azan_download'),
                                          style: qalbeBnStyle(color: QalbePalette.cyan, fontSize: 11.5, fontWeight: FontWeight.w800),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                InkWell(
                                  borderRadius: BorderRadius.circular(11),
                                  onTap: () async {
                                    QalbeNativeBridge.playSound('click');
                                    await AzanManagerService.deleteAzan(track.id);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDC2626).withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.delete_outline_rounded, size: 15, color: Color(0xFFDC2626)),
                                        const SizedBox(width: 4),
                                        Text(
                                          QalbeLocaleService.t('azan_delete'),
                                          style: qalbeBnStyle(color: const Color(0xFFDC2626), fontSize: 11.5, fontWeight: FontWeight.w800),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              // Set Default
                              InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () async {
                                  QalbeNativeBridge.playSound('toggle');
                                  await AzanManagerService.setDefaultAzan(track.id);
                                  _snack('${track.displayTitle} · ${QalbeLocaleService.t('azan_default_badge')}');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: isDefault
                                        ? QalbePalette.emerald.withValues(alpha: isDark ? 0.24 : 0.13)
                                        : QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.08),
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: (isDefault ? QalbePalette.emerald : QalbePalette.royalBlue)
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isDefault ? Icons.check_circle_rounded : Icons.star_outline_rounded,
                                        size: 15,
                                        color: isDefault ? QalbePalette.emerald : QalbePalette.royalBlue,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isDefault
                                            ? QalbeLocaleService.t('azan_default_badge')
                                            : QalbeLocaleService.t('azan_set_default'),
                                        style: qalbeBnStyle(
                                          color: isDefault ? QalbePalette.emerald : QalbePalette.royalBlue,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),

                  // Attribution Notice
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      QalbeLocaleService.t('azan_attribution_note'),
                      style: qalbeBnStyle(
                        fontSize: 11.4,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPerPrayerTab(bool isDark) {
    final icons = {
      'fajr': Icons.wb_twilight_rounded,
      'dhuhr': Icons.wb_sunny_rounded,
      'asr': Icons.sunny_snowing,
      'maghrib': Icons.nights_stay_outlined,
      'isha': Icons.dark_mode_rounded,
    };
    final colors = {
      'fajr': QalbePalette.cyan,
      'dhuhr': QalbePalette.gold,
      'asr': QalbePalette.royalBlue,
      'maghrib': QalbePalette.violet,
      'isha': QalbePalette.emerald,
    };

    return ValueListenableBuilder<int>(
      valueListenable: AzanManagerService.configVersionNotifier,
      builder: (_, __, ___) => ValueListenableBuilder<AzanPlaybackState>(
        valueListenable: AzanManagerService.playbackNotifier,
        builder: (_, pb, __) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tune_rounded, color: QalbePalette.royalBlue, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      QalbeLocaleService.t('azan_per_prayer_hint'),
                      style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            ...AzanManagerService.prayerKeys.map((pk) {
              final assignedId = AzanManagerService.perPrayerAzan[pk] ?? AzanManagerService.defaultAzanId;
              final enabled = AzanManagerService.perPrayerEnabled[pk] ?? true;
              final c = colors[pk] ?? QalbePalette.royalBlue;
              final isPlayingThis = pb.activeId == assignedId && pb.isPlaying;
              final offline = AzanManagerService.isDownloaded(assignedId);

              return Container(
                margin: const EdgeInsets.only(bottom: 11),
                padding: const EdgeInsets.all(14),
                decoration: qalbeCardDecoration(isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.withValues(alpha: isDark ? 0.22 : 0.11),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icons[pk] ?? Icons.mosque_rounded, color: c, size: 20),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                QalbeLocaleService.prayerName(pk),
                                style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                              ),
                              Text(
                                QalbeLocaleService.t('azan_notif_enabled'),
                                style: qalbeBnStyle(
                                  fontSize: 11.2,
                                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: enabled,
                          activeThumbColor: QalbePalette.emerald,
                          onChanged: (v) {
                            QalbeNativeBridge.playSound('toggle');
                            unawaited(AzanManagerService.setPrayerAzanEnabled(pk, v));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _showPrayerAssignSheet(pk),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0A1B2A) : const Color(0xFFF3F8FC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      AzanManagerService.titleForId(assignedId),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  if (offline)
                                    const Padding(
                                      padding: EdgeInsets.only(right: 6),
                                      child: Icon(Icons.offline_pin_rounded, size: 15, color: QalbePalette.emerald),
                                    ),
                                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          onPressed: () {
                            QalbeNativeBridge.playSound('click');
                            unawaited(AzanManagerService.preview(assignedId));
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.12),
                          ),
                          icon: Icon(
                            isPlayingThis ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: QalbePalette.royalBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
