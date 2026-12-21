import 'dart:async';
import 'package:flutter/material.dart';
import '../services/azan_manager_service.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

/// Opens a clean bottom sheet to edit a prayer's custom time (offset or exact clock)
/// AND assign its own built-in offline Muezzin voice + alert mode.
Future<void> showPrayerCustomizeSheet(BuildContext context, PrayerWaqt waqt) async {
  final isFivePrayer = const {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'}.contains(waqt.key);
  int offset = GlobalPrayerService.offsetMinutesFor(waqt.key);
  String voiceId = AzanManagerService.perPrayerAzan[waqt.key] ?? AzanManagerService.defaultAzanId;
  String mode = AzanManagerService.perPrayerMode[waqt.key] ?? 'full_azan';
  bool enabled = AzanManagerService.perPrayerEnabled[waqt.key] ?? true;

  // Base astronomical minute (without current offset)
  final baseTotalMin = ((waqt.hour * 60 + waqt.minute - offset) % 1440 + 1440) % 1440;

  String formatAdjusted(int adj) {
    final total = ((baseTotalMin + adj) % 1440 + 1440) % 1440;
    final h = total ~/ 60;
    final m = total % 60;
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final mm = m.toString().padLeft(2, '0');
    final suf = h >= 12 ? 'PM' : 'AM';
    return '${QalbeLocaleService.formatDigits(h12)}:${QalbeLocaleService.formatDigits(mm)} $suf';
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final ink = isDark ? QalbePalette.darkInk : QalbePalette.lightInk;
      final muted = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;

      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final voices = AzanManagerService.allAvailableVoices;
          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.84),
            decoration: BoxDecoration(
              color: isDark ? QalbePalette.darkCard : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(ctx).padding.bottom + 18),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: QalbePalette.primaryBtnGradient,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.edit_calendar_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${waqt.localizedName} · ${QalbeLocaleService.tr('সময় ও আজান এডিট', 'Edit Time & Adhan')}',
                              style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ink),
                            ),
                            Text(
                              QalbeLocaleService.tr(
                                'নিজের মসজিদের সময় অনুযায়ী সমন্বয় ও মুয়াজ্জিন বেছে নিন',
                                'Adjust time to your local mosque & pick Muezzin',
                              ),
                              style: qalbeBnStyle(fontSize: 11.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 1. Live Adjusted Time Card + Clock Picker
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.07),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: QalbePalette.royalBlue.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  QalbeLocaleService.tr('নির্ধারিত সময়', 'Configured Time'),
                                  style: qalbeBnStyle(fontSize: 11.5, color: muted, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  formatAdjusted(offset),
                                  style: qalbeBnStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire,
                                  ),
                                ),
                                Text(
                                  offset == 0
                                      ? QalbeLocaleService.tr('স্বয়ংক্রিয় জ্যোতির্বিজ্ঞান সময়', 'Automatic astronomical time')
                                      : '${offset > 0 ? '+' : ''}${QalbeLocaleService.formatDigits(offset)} ${QalbeLocaleService.tr('মিনিট সমন্বয়', 'min adjustment')}',
                                  style: qalbeBnStyle(fontSize: 11, color: QalbePalette.emerald, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: QalbePalette.royalBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () async {
                                final total = ((baseTotalMin + offset) % 1440 + 1440) % 1440;
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime: TimeOfDay(hour: total ~/ 60, minute: total % 60),
                                );
                                if (picked != null) {
                                  final pickedMin = picked.hour * 60 + picked.minute;
                                  int diff = pickedMin - baseTotalMin;
                                  if (diff > 720) diff -= 1440;
                                  if (diff < -720) diff += 1440;
                                  setModalState(() => offset = diff.clamp(-180, 180));
                                }
                              },
                              icon: const Icon(Icons.access_time_rounded, size: 17),
                              label: Text(
                                QalbeLocaleService.tr('ঘড়ি থেকে দিন', 'Pick Time'),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final delta in const [-10, -5, -1, 0, 1, 5, 10])
                              ActionChip(
                                visualDensity: VisualDensity.compact,
                                backgroundColor: delta == 0
                                    ? QalbePalette.violet.withValues(alpha: 0.14)
                                    : (isDark ? const Color(0xFF13283B) : Colors.white),
                                label: Text(
                                  delta == 0
                                      ? QalbeLocaleService.tr('রিসেট', 'Reset')
                                      : '${delta > 0 ? '+' : ''}${QalbeLocaleService.formatDigits(delta)}m',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: delta == 0 ? QalbePalette.violet : ink,
                                  ),
                                ),
                                onPressed: () {
                                  QalbeNativeBridge.playSound('toggle');
                                  setModalState(() {
                                    offset = delta == 0 ? 0 : (offset + delta).clamp(-180, 180);
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (isFivePrayer) ...[
                    const SizedBox(height: 14),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: enabled,
                      activeThumbColor: QalbePalette.emerald,
                      title: Text(
                        QalbeLocaleService.tr('এই ওয়াক্তে স্বয়ংক্রিয় আজান চালু রাখুন', 'Auto-play Adhan at this prayer'),
                        style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ink),
                      ),
                      onChanged: (v) => setModalState(() => enabled = v),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      QalbeLocaleService.tr('অ্যালার্ট মোড', 'Alert Mode'),
                      style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: muted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in AzanManagerService.alertModes)
                          ChoiceChip(
                            selected: mode == m,
                            selectedColor: QalbePalette.royalBlue,
                            label: Text(
                              AzanManagerService.modeLabel(m),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: mode == m ? Colors.white : ink,
                              ),
                            ),
                            onSelected: (_) => setModalState(() => mode = m),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      QalbeLocaleService.tr('মুয়াজ্জিনের কণ্ঠ বেছে নিন (১০টি বিল্ট-ইন অফলাইন)', 'Choose Muezzin Voice (10 Built-in Offline)'),
                      style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: muted),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 220),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: voices.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                        ),
                        itemBuilder: (_, idx) {
                          final v = voices[idx];
                          final sel = v.id == voiceId;
                          return ListTile(
                            dense: true,
                            selected: sel,
                            selectedTileColor: QalbePalette.emerald.withValues(alpha: isDark ? 0.20 : 0.09),
                            leading: Icon(
                              sel ? Icons.check_circle_rounded : Icons.record_voice_over_rounded,
                              color: sel ? QalbePalette.emerald : QalbePalette.cyan,
                              size: 20,
                            ),
                            title: Text(
                              v.displayTitle,
                              style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w800, color: ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${v.flag} ${v.displayMasjid} · ${v.styleTag}',
                              style: qalbeBnStyle(fontSize: 11, color: muted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              tooltip: QalbeLocaleService.tr('শুনুন', 'Preview'),
                              icon: const Icon(Icons.play_circle_fill_rounded, color: QalbePalette.royalBlue, size: 24),
                              onPressed: () {
                                unawaited(AzanManagerService.preview(v.id, url: v.audioUrl, title: v.displayTitle));
                              },
                            ),
                            onTap: () {
                              QalbeNativeBridge.playSound('toggle');
                              setModalState(() => voiceId = v.id);
                            },
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: QalbePalette.emerald,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      QalbeNativeBridge.playSound('click');
                      await GlobalPrayerService.setPrayerOffset(waqt.key, offset);
                      if (isFivePrayer) {
                        await AzanManagerService.setPrayerAzanEnabled(waqt.key, enabled);
                        await AzanManagerService.setPrayerMode(waqt.key, mode);
                        await AzanManagerService.setPrayerAzan(waqt.key, voiceId);
                      }
                      await AzanManagerService.syncAllPrayerAlarms();
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            backgroundColor: QalbePalette.emerald,
                            content: Text(
                              QalbeLocaleService.tr(
                                '${waqt.localizedName} সময় ও আজান সংরক্ষিত হয়েছে ✓',
                                '${waqt.localizedName} time & Adhan saved ✓',
                              ),
                              style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.check_circle_rounded),
                    label: Text(
                      QalbeLocaleService.tr('সংরক্ষণ করুন ও আজান সক্রিয় করুন', 'Save & Activate Adhan'),
                      style: qalbeBnStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
