import 'dart:async';
import 'package:flutter/material.dart';
import '../services/azan_manager_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/reminder_manager_service.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'azan_library_screen.dart';

class SmartReminderCenterScreen extends StatefulWidget {
  const SmartReminderCenterScreen({super.key});

  @override
  State<SmartReminderCenterScreen> createState() => _SmartReminderCenterScreenState();
}

class _SmartReminderCenterScreenState extends State<SmartReminderCenterScreen> {
  Map<String, dynamic> _reliability = const {};
  bool _loadingRel = true;

  @override
  void initState() {
    super.initState();
    unawaited(_initAll());
  }

  Future<void> _initAll() async {
    await AzanManagerService.init();
    await ReminderManagerService.init();
    await _refreshReliability();
  }

  Future<void> _refreshReliability() async {
    final info = await QalbeNativeBridge.getDeviceReliabilityInfo();
    if (!mounted) return;
    setState(() {
      _reliability = info;
      _loadingRel = false;
    });
  }

  String _fmtTime(int h, int m) {
    final suffix = h >= 12 ? 'PM' : 'AM';
    final h12 = (h % 12 == 0) ? 12 : h % 12;
    final period = qalbeTimePeriodLocalized(h, m);
    return '$period · ${QalbeLocaleService.formatDigits(h12.toString().padLeft(2, '0'))}:${QalbeLocaleService.formatDigits(m.toString().padLeft(2, '0'))} $suffix';
  }

  String _fmtDate(DateTime d) {
    return '${QalbeLocaleService.formatDigits(d.day.toString().padLeft(2, '0'))}/${QalbeLocaleService.formatDigits(d.month.toString().padLeft(2, '0'))}/${QalbeLocaleService.formatDigits(d.year)}';
  }

  Future<void> _pickTime({
    required int currentH,
    required int currentM,
    required Future<void> Function(int h, int m) onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentH, minute: currentM),
    );
    if (picked == null) return;
    await onSelected(picked.hour, picked.minute);
    await _refreshReliability();
  }

  Future<void> _showCustomDialog({CustomReminder? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    int hour = existing?.hour ?? 20;
    int minute = existing?.minute ?? 30;
    int dayOfWeek = existing?.dayOfWeek ?? 0;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            return AlertDialog(
              backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                existing == null
                    ? QalbeLocaleService.t('rem_add_custom')
                    : QalbeLocaleService.t('rem_edit_custom'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        hintText: QalbeLocaleService.t('rem_title_hint'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteCtrl,
                      decoration: InputDecoration(
                        hintText: QalbeLocaleService.t('rem_note_hint'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay(hour: hour, minute: minute),
                        );
                        if (picked != null) {
                          setDlgState(() {
                            hour = picked.hour;
                            minute = picked.minute;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: QalbePalette.royalBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: QalbePalette.royalBlue.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time_rounded, color: QalbePalette.royalBlue, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              _fmtTime(hour, minute),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: QalbePalette.royalBlue,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.edit_rounded, size: 16, color: QalbePalette.royalBlue),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      QalbeLocaleService.t('rem_repeat_label'),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(QalbeLocaleService.t('rem_repeat_daily')),
                          selected: dayOfWeek == 0,
                          onSelected: (_) => setDlgState(() => dayOfWeek = 0),
                        ),
                        ChoiceChip(
                          label: Text(QalbeLocaleService.t('rem_repeat_friday')),
                          selected: dayOfWeek == 6,
                          onSelected: (_) => setDlgState(() => dayOfWeek = 6),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(QalbeLocaleService.tr('বাতিল', 'Cancel')),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: QalbePalette.royalBlue),
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    Navigator.pop(ctx, true);
                  },
                  child: Text(QalbeLocaleService.tr('সংরক্ষণ', 'Save')),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      if (existing == null) {
        await ReminderManagerService.addCustomReminder(
          title: titleCtrl.text.trim(),
          note: noteCtrl.text.trim(),
          hour: hour,
          minute: minute,
          dayOfWeek: dayOfWeek,
        );
      } else {
        await ReminderManagerService.updateCustomReminder(
          existing.copyWith(
            title: titleCtrl.text.trim(),
            note: noteCtrl.text.trim(),
            hour: hour,
            minute: minute,
            dayOfWeek: dayOfWeek,
          ),
        );
      }
      await _refreshReliability();
    }
    titleCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? QalbePalette.darkInk : QalbePalette.lightInk;
    final muted = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;

    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: QalbePalette.royalBlue,
        foregroundColor: Colors.white,
        onPressed: () => _showCustomDialog(),
        icon: const Icon(Icons.add_alarm_rounded),
        label: Text(
          QalbeLocaleService.t('rem_add_custom'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: ReminderManagerService.versionNotifier,
        builder: (context, _, __) {
          final upcomingDays = ReminderManagerService.upcomingIslamicDays(DateTime.now());
          final enabledPrayerCount = AzanManagerService.perPrayerEnabled.values.where((v) => v).length;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 156,
                pinned: true,
                backgroundColor: QalbePalette.sapphire,
                foregroundColor: Colors.white,
                title: Text(
                  QalbeLocaleService.t('rem_center_title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16.5),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: CustomPaint(
                            painter: IslamicGeometricPainter(color: Color(0x22FFFFFF)),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  QalbeLocaleService.t('rem_center_subtitle'),
                                  style: const TextStyle(
                                    color: Color(0xFFE0F2FE),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // 1. 5 Daily Prayers & Adhan Alerts Bridge Card
                    _SectionHeader(
                      icon: Icons.mosque_rounded,
                      color: QalbePalette.royalBlue,
                      title: QalbeLocaleService.t('rem_cat_prayers'),
                      ink: ink,
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AzanLibraryScreen(initialTab: 2)),
                        );
                        await _refreshReliability();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: qalbeCardDecoration(
                          isDark,
                          accentBorder: QalbePalette.royalBlue.withValues(alpha: 0.28),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: QalbePalette.primaryBtnGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.notifications_active_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    QalbeLocaleService.t('adhan_tab_alerts'),
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ink),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${QalbeLocaleService.formatDigits(enabledPrayerCount)}/5 • ${AzanManagerService.titleForId(AzanManagerService.defaultAzanId)}',
                                    style: TextStyle(fontSize: 12.5, color: muted),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: QalbePalette.royalBlue),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 2. Daily Worship Reminders (Quran, Hadith, Zikr/Tasbih)
                    _SectionHeader(
                      icon: Icons.menu_book_rounded,
                      color: QalbePalette.emerald,
                      title: QalbeLocaleService.t('rem_cat_daily'),
                      ink: ink,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: qalbeCardDecoration(isDark),
                      child: Column(
                        children: [
                          _WorshipSwitchTile(
                            icon: Icons.auto_stories_rounded,
                            color: QalbePalette.emerald,
                            title: QalbeLocaleService.t('rem_quran_title'),
                            subtitle: _fmtTime(
                              ReminderManagerService.quranHour,
                              ReminderManagerService.quranMinute,
                            ),
                            value: ReminderManagerService.quranEnabled,
                            ink: ink,
                            muted: muted,
                            onTapTime: () => _pickTime(
                              currentH: ReminderManagerService.quranHour,
                              currentM: ReminderManagerService.quranMinute,
                              onSelected: (h, m) => ReminderManagerService.setQuranReminder(true, hour: h, minute: m),
                            ),
                            onChanged: (v) async {
                              await ReminderManagerService.setQuranReminder(v);
                              await _refreshReliability();
                            },
                          ),
                          Divider(height: 1, color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          _WorshipSwitchTile(
                            icon: Icons.format_quote_rounded,
                            color: QalbePalette.cyan,
                            title: QalbeLocaleService.t('rem_hadith_title'),
                            subtitle: _fmtTime(
                              ReminderManagerService.hadithHour,
                              ReminderManagerService.hadithMinute,
                            ),
                            value: ReminderManagerService.hadithEnabled,
                            ink: ink,
                            muted: muted,
                            onTapTime: () => _pickTime(
                              currentH: ReminderManagerService.hadithHour,
                              currentM: ReminderManagerService.hadithMinute,
                              onSelected: (h, m) => ReminderManagerService.setHadithReminder(true, hour: h, minute: m),
                            ),
                            onChanged: (v) async {
                              await ReminderManagerService.setHadithReminder(v);
                              await _refreshReliability();
                            },
                          ),
                          Divider(height: 1, color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          _WorshipSwitchTile(
                            icon: Icons.fingerprint_rounded,
                            color: QalbePalette.violet,
                            title: QalbeLocaleService.t('rem_zikr_title'),
                            subtitle: _fmtTime(
                              ReminderManagerService.zikrHour,
                              ReminderManagerService.zikrMinute,
                            ),
                            value: ReminderManagerService.zikrEnabled,
                            ink: ink,
                            muted: muted,
                            onTapTime: () => _pickTime(
                              currentH: ReminderManagerService.zikrHour,
                              currentM: ReminderManagerService.zikrMinute,
                              onSelected: (h, m) => ReminderManagerService.setZikrReminder(true, hour: h, minute: m),
                            ),
                            onChanged: (v) async {
                              await ReminderManagerService.setZikrReminder(v);
                              await _refreshReliability();
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 3. Weekly Jumu'ah (Friday) Reminder
                    _SectionHeader(
                      icon: Icons.event_repeat_rounded,
                      color: QalbePalette.violet,
                      title: QalbeLocaleService.t('rem_cat_jumuah'),
                      ink: ink,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: qalbeCardDecoration(
                        isDark,
                        accentBorder: QalbePalette.violet.withValues(alpha: 0.28),
                      ),
                      child: _WorshipSwitchTile(
                        icon: Icons.stars_rounded,
                        color: QalbePalette.violet,
                        title: QalbeLocaleService.t('rem_jumuah_title'),
                        subtitle:
                            '${QalbeLocaleService.t('rem_repeat_friday')} • ${_fmtTime(ReminderManagerService.jumuahHour, ReminderManagerService.jumuahMinute)}',
                        value: ReminderManagerService.jumuahEnabled,
                        ink: ink,
                        muted: muted,
                        onTapTime: () => _pickTime(
                          currentH: ReminderManagerService.jumuahHour,
                          currentM: ReminderManagerService.jumuahMinute,
                          onSelected: (h, m) => ReminderManagerService.setJumuahReminder(true, hour: h, minute: m),
                        ),
                        onChanged: (v) async {
                          await ReminderManagerService.setJumuahReminder(v);
                          await _refreshReliability();
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 4. Important Islamic Days & Ramadan Alerts
                    _SectionHeader(
                      icon: Icons.nightlight_round,
                      color: QalbePalette.cyan,
                      title: QalbeLocaleService.t('rem_cat_islamic_days'),
                      ink: ink,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: qalbeCardDecoration(isDark),
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: const Icon(Icons.nights_stay_rounded, color: QalbePalette.cyan),
                            title: Text(
                              QalbeLocaleService.t('rem_islamic_days_title'),
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: ink),
                            ),
                            subtitle: Text(
                              '${QalbeLocaleService.t(upcomingDays.first.titleKey)} (${QalbeLocaleService.formatDigits(upcomingDays.first.daysRemaining)} ${QalbeLocaleService.t('rem_days_left')})',
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                            value: ReminderManagerService.islamicDaysEnabled,
                            activeColor: QalbePalette.cyan,
                            onChanged: (v) async {
                              await ReminderManagerService.setIslamicDaysReminder(v);
                              await _refreshReliability();
                            },
                          ),
                          Divider(height: 1, color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          SwitchListTile(
                            secondary: const Icon(Icons.wb_twilight_rounded, color: QalbePalette.cyan),
                            title: Text(
                              '${QalbeLocaleService.t('rem_sehri_title')} & ${QalbeLocaleService.t('rem_iftar_title')}',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: ink),
                            ),
                            value: ReminderManagerService.ramadanEnabled,
                            activeColor: QalbePalette.cyan,
                            onChanged: (v) async {
                              await ReminderManagerService.setRamadanReminder(v);
                              await _refreshReliability();
                            },
                          ),
                          Divider(height: 1, color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: upcomingDays.take(5).map((day) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: QalbePalette.cyan,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          QalbeLocaleService.t(day.titleKey),
                                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ink),
                                        ),
                                      ),
                                      Text(
                                        _fmtDate(day.nextGregorianDate),
                                        style: TextStyle(fontSize: 11.5, color: muted),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: QalbePalette.royalBlue.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          day.daysRemaining == 0
                                              ? QalbeLocaleService.t('rem_today_badge')
                                              : '${QalbeLocaleService.formatDigits(day.daysRemaining)}d',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: QalbePalette.royalBlue,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 5. Custom Reminders (Full CRUD)
                    _SectionHeader(
                      icon: Icons.edit_notifications_rounded,
                      color: QalbePalette.royalBlue,
                      title: QalbeLocaleService.t('rem_cat_custom'),
                      ink: ink,
                    ),
                    const SizedBox(height: 8),
                    if (ReminderManagerService.customReminders.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: qalbeCardDecoration(isDark),
                        child: Row(
                          children: [
                            Icon(Icons.alarm_add_rounded, color: muted),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                QalbeLocaleService.t('rem_custom_empty'),
                                style: TextStyle(color: muted, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...ReminderManagerService.customReminders.map((r) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: qalbeCardDecoration(isDark),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: QalbePalette.royalBlue.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.alarm_rounded, color: QalbePalette.royalBlue, size: 20),
                            ),
                            title: Text(
                              r.title,
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: ink),
                            ),
                            subtitle: Text(
                              '${_fmtTime(r.hour, r.minute)} • ${r.dayOfWeek == 6 ? QalbeLocaleService.t('rem_repeat_friday') : QalbeLocaleService.t('rem_repeat_daily')}${r.note.isNotEmpty ? ' • ${r.note}' : ''}',
                              style: TextStyle(fontSize: 12, color: muted),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 19),
                                  color: QalbePalette.royalBlue,
                                  onPressed: () => _showCustomDialog(existing: r),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 19),
                                  color: Colors.redAccent,
                                  onPressed: () async {
                                    await ReminderManagerService.deleteCustomReminder(r.id);
                                    await _refreshReliability();
                                  },
                                ),
                                Switch(
                                  value: r.enabled,
                                  activeColor: QalbePalette.emerald,
                                  onChanged: (v) async {
                                    await ReminderManagerService.toggleCustomReminder(r.id, v);
                                    await _refreshReliability();
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                    const SizedBox(height: 18),

                    // 6. Test Notification & Reliability Status
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: qalbeCardDecoration(
                        isDark,
                        accentBorder: QalbePalette.emerald.withValues(alpha: 0.3),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.verified_user_rounded, color: QalbePalette.emerald, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  QalbeLocaleService.t('adhan_reliability_title'),
                                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: ink),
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
                          if (!_loadingRel)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _StatusChip(
                                  ok: _reliability['notificationsEnabled'] == true,
                                  label: _reliability['notificationsEnabled'] == true
                                      ? QalbeLocaleService.t('adhan_notif_perm_ok')
                                      : QalbeLocaleService.t('adhan_notif_perm_off'),
                                ),
                                _StatusChip(
                                  ok: _reliability['ignoringBatteryOpt'] == true,
                                  label: _reliability['ignoringBatteryOpt'] == true
                                      ? QalbeLocaleService.t('adhan_battery_ok')
                                      : QalbeLocaleService.t('adhan_battery_restricted'),
                                ),
                                _StatusChip(
                                  ok: true,
                                  label:
                                      '${QalbeLocaleService.t('adhan_active_alarms_label')}: ${QalbeLocaleService.formatDigits(_reliability['activeAlarms'] ?? 0)}',
                                ),
                              ],
                            ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await QalbeNativeBridge.openBatteryOptimizationSettings();
                                },
                                icon: const Icon(Icons.battery_saver_rounded, size: 17),
                                label: Text(QalbeLocaleService.t('adhan_open_battery_btn')),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await QalbeNativeBridge.openAppNotificationSettings();
                                },
                                icon: const Icon(Icons.notifications_outlined, size: 17),
                                label: Text(QalbeLocaleService.t('adhan_open_notif_btn')),
                              ),
                              const SizedBox(width: double.infinity, height: 4),
                              SizedBox(
                                width: double.infinity,
                                child: Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF0E2236) : const Color(0xFFF0F9FF),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: QalbePalette.cyan.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        QalbeLocaleService.tr(
                                          '৩ ধরনের নোটিফিকেশন সাউন্ড (শুনুন ও টেস্ট করুন)',
                                          '3 Notification Chimes (Preview & Test)',
                                        ),
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: ink,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          FilledButton.icon(
                                            style: FilledButton.styleFrom(
                                              backgroundColor: QalbePalette.emerald,
                                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                                            ),
                                            onPressed: () async {
                                              await QalbeNativeBridge.playSound('notif_prayer');
                                              await Future<void>.delayed(const Duration(milliseconds: 380));
                                              await QalbeNativeBridge.showLocalNotification(
                                                QalbeLocaleService.tr('নামাজের সময় অ্যালার্ট', 'Prayer Time Chime'),
                                                QalbeLocaleService.tr('ওয়াক্তের নামাজের স্নিগ্ধ নোটিফিকেশন সাউন্ড।', 'Warm Mosque Chime for daily prayer alerts.'),
                                                route: 'namaz_zikr',
                                                channelId: 'qalbe_salim_namaz_v5',
                                              );
                                            },
                                            icon: const Icon(Icons.mosque_rounded, size: 15),
                                            label: Text(QalbeLocaleService.tr('১. নামাজ সাউন্ড', '1. Prayer Chime')),
                                          ),
                                          FilledButton.icon(
                                            style: FilledButton.styleFrom(
                                              backgroundColor: QalbePalette.cyan,
                                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                                            ),
                                            onPressed: () async {
                                              await QalbeNativeBridge.playSound('notif_pre_prayer');
                                              await Future<void>.delayed(const Duration(milliseconds: 380));
                                              await QalbeNativeBridge.showLocalNotification(
                                                QalbeLocaleService.tr('পূর্ব-প্রস্তুতি রিমাইন্ডার', 'Pre-Prayer Wudu Alert'),
                                                QalbeLocaleService.tr('ওযু ও জামাতের প্রস্তুতির শান্ত সুর।', 'Gentle droplet bell before prayer time.'),
                                                route: 'namaz_zikr',
                                                channelId: 'qalbe_salim_pre_prayer_v5',
                                              );
                                            },
                                            icon: const Icon(Icons.water_drop_rounded, size: 15),
                                            label: Text(QalbeLocaleService.tr('২. প্রস্তুতি সাউন্ড', '2. Pre-Prayer')),
                                          ),
                                          FilledButton.icon(
                                            style: FilledButton.styleFrom(
                                              backgroundColor: QalbePalette.violet,
                                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                                            ),
                                            onPressed: () async {
                                              await QalbeNativeBridge.playSound('notif_worship');
                                              await Future<void>.delayed(const Duration(milliseconds: 380));
                                              await QalbeNativeBridge.showLocalNotification(
                                                QalbeLocaleService.tr('কোরআন, হাদিস ও জুমআ অ্যালার্ট', 'Daily Worship Chime'),
                                                QalbeLocaleService.tr('দৈনিক তেলাওয়াত, যিকির ও জুমআর প্রশান্ত সুর।', 'Serene chime for Quran, Hadith & Jumuah.'),
                                                route: 'reminder_detail',
                                                channelId: 'qalbe_salim_worship_v5',
                                              );
                                            },
                                            icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                                            label: Text(QalbeLocaleService.tr('৩. আমল ও জুমআ', '3. Worship')),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final Color ink;
  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.title,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ink),
          ),
        ),
      ],
    );
  }
}

class _WorshipSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final Color ink;
  final Color muted;
  final VoidCallback onTapTime;
  final ValueChanged<bool> onChanged;

  const _WorshipSwitchTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.ink,
    required this.muted,
    required this.onTapTime,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTapTime,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ink),
      ),
      subtitle: Row(
        children: [
          Icon(Icons.schedule_rounded, size: 13, color: color),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: muted, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      trailing: Switch(
        value: value,
        activeColor: color,
        onChanged: onChanged,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool ok;
  final String label;
  const _StatusChip({required this.ok, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = ok ? QalbePalette.emerald : QalbePalette.violet;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.warning_amber_rounded, size: 14, color: c),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c),
          ),
        ],
      ),
    );
  }
}
