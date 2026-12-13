import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/azan_library_screen.dart';
import '../services/azan_manager_service.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

void showNotificationCenterSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _NotificationCenterSheet(),
  );
}

class _NotificationCenterSheet extends StatefulWidget {
  const _NotificationCenterSheet();

  @override
  State<_NotificationCenterSheet> createState() => _NotificationCenterSheetState();
}

class _NotificationCenterSheetState extends State<_NotificationCenterSheet> {
  final Map<String, bool> _prayerToggles = {
    'fajr': true,
    'dhuhr': true,
    'asr': true,
    'maghrib': true,
    'isha': true,
  };
  int _prePrayerMin = 0; // 0 | 5 | 10 | 15 | 30
  bool _quranAlert = false;
  bool _hadithAlert = false;
  bool _tasbihAlert = false;
  bool _ramadanAlerts = false;
  bool _customAlert = false;

  int _quranHour = 21;
  int _quranMinute = 0;
  int _hadithHour = 9;
  int _hadithMinute = 0;
  int _tasbihHour = 17;
  int _tasbihMinute = 30;
  int _customHour = 20;
  int _customMinute = 30;
  String _customTitle = 'Surah Al-Mulk / Tahajjud';
  String _statusMsg = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    await AzanManagerService.init();
    final p = await QalbeNativeBridge.getPrefs();
    final allPr = p.getBool('qalbe_notif_prayers') ?? false;
    if (!mounted) return;
    setState(() {
      for (final k in _prayerToggles.keys) {
        _prayerToggles[k] = p.getBool('qalbe_notif_p_$k') ?? allPr;
      }
      _prePrayerMin = p.getInt('qalbe_notif_pre_min') ?? 0;
      _quranAlert = p.getBool('qalbe_notif_quran') ?? false;
      _hadithAlert = p.getBool('qalbe_notif_hadith') ?? false;
      _tasbihAlert = p.getBool('qalbe_notif_tasbih') ?? false;
      _ramadanAlerts = p.getBool('qalbe_notif_ramadan') ?? false;
      _customAlert = p.getBool('qalbe_notif_custom') ?? false;
      _quranHour = p.getInt('qalbe_notif_quran_h') ?? 21;
      _quranMinute = p.getInt('qalbe_notif_quran_m') ?? 0;
      _hadithHour = p.getInt('qalbe_notif_hadith_h') ?? 9;
      _hadithMinute = p.getInt('qalbe_notif_hadith_m') ?? 0;
      _tasbihHour = p.getInt('qalbe_notif_tasbih_h') ?? 17;
      _tasbihMinute = p.getInt('qalbe_notif_tasbih_m') ?? 30;
      _customHour = p.getInt('qalbe_notif_custom_h') ?? 20;
      _customMinute = p.getInt('qalbe_notif_custom_m') ?? 30;
      _customTitle = p.getString('qalbe_notif_custom_title') ??
          QalbeLocaleService.tr('সূরা মূলক / তাহাজ্জুদ', 'Surah Al-Mulk / Tahajjud');
    });
  }

  String _fmtTime(int h, int m) {
    final suffix = h >= 12 ? 'PM' : 'AM';
    final h12 = (h % 12 == 0) ? 12 : h % 12;
    return '${toBnDigits(h12.toString().padLeft(2, '0'))}:${toBnDigits(m.toString().padLeft(2, '0'))} $suffix';
  }

  Future<void> _syncPrayerAlarms() async {
    final p = await QalbeNativeBridge.getPrefs();
    final today = GlobalPrayerService.cityNow(DateTime.now());
    final waqts = computeDailyPrayers(today);
    final cityName = GlobalPrayerService.currentCity.displayName;
    bool anyOn = false;

    for (int i = 0; i < waqts.length; i++) {
      final w = waqts[i];
      final enabled = _prayerToggles[w.key] ?? false;
      await p.setBool('qalbe_notif_p_${w.key}', enabled);
      final prayerId = 2101 + i;
      final preId = 2151 + i;

      if (enabled) {
        anyOn = true;
        final azanPath = await AzanManagerService.getLocalPathForPrayer(w.key);
        await QalbeNativeBridge.scheduleDailyReminder(
          id: prayerId,
          hour: w.hour,
          minute: w.minute,
          title: '${QalbeLocaleService.t('app_title')} · ${w.localizedName} (${w.formatted12hBn})',
          body: QalbeLocaleService.tr(
            '$cityName — ${w.localizedName} নামাজের ওয়াক্ত হয়েছে। প্রশান্ত হৃদয়ে নামাজ আদায় করুন।',
            '$cityName — It is time for ${w.localizedName} prayer. Prepare your heart for Salah.',
          ),
          azanPath: azanPath,
          channelId: 'qalbe_salim_namaz_channel',
        );

        if (_prePrayerMin > 0) {
          final totalMin = (w.hour * 60 + w.minute - _prePrayerMin + 1440) % 1440;
          await QalbeNativeBridge.scheduleDailyReminder(
            id: preId,
            hour: totalMin ~/ 60,
            minute: totalMin % 60,
            title: '${w.localizedName} · ${toBnDigits(_prePrayerMin)} ${QalbeLocaleService.t('rem_pre_prayer_min')}',
            body: QalbeLocaleService.tr(
              '${w.localizedName} ওয়াক্ত শুরু হতে ${toBnDigits(_prePrayerMin)} মিনিট বাকি। ওজু ও প্রস্তুতি নিন।',
              '${w.localizedName} begins in $_prePrayerMin minutes. Make Wudu and prepare for prayer.',
            ),
            channelId: 'qalbe_salim_pre_prayer_channel',
          );
        } else {
          await QalbeNativeBridge.cancelReminder(preId);
        }
      } else {
        await QalbeNativeBridge.cancelReminder(prayerId);
        await QalbeNativeBridge.cancelReminder(preId);
      }
    }
    await p.setBool('qalbe_notif_prayers', anyOn);
    await p.setInt('qalbe_notif_pre_min', _prePrayerMin);
  }

  Future<void> _togglePrayer(String key, bool v) async {
    QalbeNativeBridge.playSound('toggle');
    setState(() => _prayerToggles[key] = v);
    await _syncPrayerAlarms();
    if (!mounted) return;
    setState(() {
      _statusMsg = QalbeLocaleService.tr(
        '${QalbeLocaleService.prayerName(key)} রিমাইন্ডার আপডেট হয়েছে।',
        '${QalbeLocaleService.prayerName(key)} reminder updated.',
      );
    });
  }

  Future<void> _setPrePrayer(int minutes) async {
    QalbeNativeBridge.playSound('toggle');
    setState(() => _prePrayerMin = minutes);
    await _syncPrayerAlarms();
    if (!mounted) return;
    setState(() {
      _statusMsg = minutes == 0
          ? QalbeLocaleService.tr('ওয়াক্ত-পূর্ব সতর্কতা বন্ধ করা হয়েছে।', 'Pre-prayer alerts disabled.')
          : QalbeLocaleService.tr(
              'প্রতি ওয়াক্তের ${toBnDigits(minutes)} মিনিট আগে সতর্কতা চালু হয়েছে।',
              'Pre-prayer alert set for $minutes min before each enabled prayer.',
            );
    });
  }

  Future<void> _toggleSimple({
    required String prefKey,
    required int id,
    required bool v,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required VoidCallback applyState,
  }) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool(prefKey, v);
    if (v) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: id,
        hour: hour,
        minute: minute,
        title: title,
        body: body,
        channelId: 'qalbe_salim_daily_worship_channel',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(id);
    }
    if (!mounted) return;
    setState(() {
      applyState();
      _statusMsg = v
          ? '$title (${_fmtTime(hour, minute)})'
          : QalbeLocaleService.tr('রিমাইন্ডার বন্ধ করা হয়েছে।', 'Reminder turned off.');
    });
  }

  Future<void> _pickTime({
    required int initH,
    required int initM,
    required String hKey,
    required String mKey,
    required Future<void> Function(int h, int m) onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initH, minute: initM),
    );
    if (picked == null || !mounted) return;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setInt(hKey, picked.hour);
    await p.setInt(mKey, picked.minute);
    await onPicked(picked.hour, picked.minute);
  }

  Future<void> _toggleRamadan(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_ramadan', v);
    if (v) {
      final sched = computeFullDaySchedule(GlobalPrayerService.cityNow(DateTime.now()));
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2401,
        hour: sched.sehriEnd.hour,
        minute: sched.sehriEnd.minute,
        title: QalbeLocaleService.tr('সাহরির শেষ সময় রিমাইন্ডার', 'Sehri End Reminder'),
        body: QalbeLocaleService.tr(
          'সাহরি সম্পন্ন করুন এবং রোজার নিয়ত করুন।',
          'Complete your Sehri and make intention for fasting.',
        ),
        channelId: 'qalbe_salim_namaz_channel',
      );
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2402,
        hour: sched.maghrib.hour,
        minute: sched.maghrib.minute,
        title: QalbeLocaleService.tr('ইফতারের সময় হয়েছে', 'Time for Iftar'),
        body: QalbeLocaleService.tr(
          'বিসমিল্লাহ বলে ইফতার করুন এবং দোয়া পাঠ করুন।',
          'Break your fast with Bismillah and make Dua.',
        ),
        channelId: 'qalbe_salim_namaz_channel',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2401);
      await QalbeNativeBridge.cancelReminder(2402);
    }
    if (!mounted) return;
    setState(() {
      _ramadanAlerts = v;
      _statusMsg = v
          ? QalbeLocaleService.t('rem_ramadan')
          : QalbeLocaleService.tr('রমজান অ্যালার্ট বন্ধ করা হয়েছে।', 'Ramadan alerts disabled.');
    });
  }

  Future<void> _editCustomSchedule() async {
    final titleCtrl = TextEditingController(text: _customTitle);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _customHour, minute: _customMinute),
    );
    if (!mounted) return;
    final nextH = picked?.hour ?? _customHour;
    final nextM = picked?.minute ?? _customMinute;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(QalbeLocaleService.t('rem_custom'), style: qalbeBnStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: titleCtrl,
          decoration: InputDecoration(
            hintText: QalbeLocaleService.tr('যেমন: তাহাজ্জুদ / সূরা মুলক', 'e.g. Tahajjud / Surah Al-Mulk'),
            hintStyle: qalbeBnStyle(fontSize: 13),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(QalbeLocaleService.t('cancel'), style: qalbeBnStyle()),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = titleCtrl.text.trim().isEmpty ? _customTitle : titleCtrl.text.trim();
              final p = await QalbeNativeBridge.getPrefs();
              await p.setInt('qalbe_notif_custom_h', nextH);
              await p.setInt('qalbe_notif_custom_m', nextM);
              await p.setString('qalbe_notif_custom_title', title);
              if (mounted) {
                setState(() {
                  _customHour = nextH;
                  _customMinute = nextM;
                  _customTitle = title;
                });
              }
              if (ctx.mounted) Navigator.pop(ctx);
              await _toggleSimple(
                prefKey: 'qalbe_notif_custom',
                id: 2501,
                v: true,
                hour: nextH,
                minute: nextM,
                title: title,
                body: '${QalbeLocaleService.t('app_title')} · ${QalbeLocaleService.t('rem_custom')}',
                applyState: () => _customAlert = true,
              );
            },
            child: Text(QalbeLocaleService.t('save'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Future<void> _sendTest() async {
    QalbeNativeBridge.vibrate('tasbih_complete');
    final ok = await QalbeNativeBridge.showLocalNotification(
      '${QalbeLocaleService.t('app_title')} · ${QalbeLocaleService.t('rem_center_title')}',
      QalbeLocaleService.tr(
        'আলহামদুলিল্লাহ! আপনার স্মার্ট নামাজ, আযান ও ইবাদত রিমাইন্ডার সঠিকভাবে কাজ করছে। বিস্তারিত দেখতে ট্যাপ করুন।',
        'Alhamdulillah! Your Qalbe Salim Prayer, Azan & Worship reminders are active. Tap to open reminder details.',
      ),
    );
    if (!mounted) return;
    setState(() {
      _statusMsg = ok
          ? QalbeLocaleService.tr(
              'টেস্ট নোটিফিকেশন পাঠানো হয়েছে! উপরে নোটিফিকেশন বার দেখুন।',
              'Test notification sent! Pull down your notification bar to view.',
            )
          : QalbeLocaleService.tr(
              'নোটিফিকেশন অনুমতি (Allow) দিয়ে আবার চেষ্টা করুন।',
              'Please allow notification permission and try again.',
            );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nextPrayer = computeNextPrayer(DateTime.now());

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(18, 12, 18, MediaQuery.of(context).padding.bottom + 18),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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

            // Header
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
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
                        QalbeLocaleService.t('rem_center_title'),
                        style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        '${GlobalPrayerService.currentCity.displayName} (${GlobalPrayerService.currentCity.utcLabel}) · ${QalbeLocaleService.t('rem_center_sub')}',
                        style: qalbeBnStyle(
                          fontSize: 11.2,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Redesigned Blue + White In-App Notification Preview Card
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(colors: [Color(0xFF0E2942), Color(0xFF10344E)])
                    : const LinearGradient(colors: [Color(0xFFF0F8FF), Color(0xFFECFEFF)]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: QalbePalette.royalBlue.withValues(alpha: 0.28)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: QalbePalette.primaryBtnGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${QalbeLocaleService.t('app_title')} · ${nextPrayer.localizedName} (${nextPrayer.timeStr})',
                          style: qalbeBnStyle(
                            fontSize: 12.6,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : QalbePalette.deepSapphire,
                          ),
                        ),
                        Text(
                          '${QalbeLocaleService.t('rem_sound_prefs')}: ${AzanManagerService.titleForId(AzanManagerService.defaultAzanId)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: qalbeBnStyle(
                            fontSize: 11.0,
                            color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AzanLibraryScreen(initialTab: 1)));
                    },
                    child: Text(
                      QalbeLocaleService.t('set_azan_title'),
                      style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w800, color: QalbePalette.royalBlue),
                    ),
                  ),
                ],
              ),
            ),

            if (_statusMsg.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _statusMsg,
                  style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w700, color: QalbePalette.emerald),
                ),
              ),
            ],
            const SizedBox(height: 12),

            // 5 Individual Prayer Reminder Chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _prayerToggles.entries.map((e) {
                return FilterChip(
                  selected: e.value,
                  selectedColor: QalbePalette.royalBlue.withValues(alpha: 0.18),
                  checkmarkColor: QalbePalette.royalBlue,
                  label: Text(
                    QalbeLocaleService.prayerName(e.key),
                    style: qalbeBnStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w800,
                      color: e.value ? QalbePalette.royalBlue : null,
                    ),
                  ),
                  onSelected: (v) => unawaited(_togglePrayer(e.key, v)),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            // Pre-Prayer Alert Selector
            Text(
              QalbeLocaleService.t('rem_pre_prayer'),
              style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [0, 5, 10, 15, 30].map((m) {
                final active = _prePrayerMin == m;
                final lbl = m == 0
                    ? QalbeLocaleService.t('rem_pre_prayer_off')
                    : '${toBnDigits(m)} ${QalbeLocaleService.t('rem_pre_prayer_min')}';
                return ChoiceChip(
                  selected: active,
                  selectedColor: QalbePalette.cyan.withValues(alpha: 0.18),
                  label: Text(lbl, style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800)),
                  onSelected: (_) => unawaited(_setPrePrayer(m)),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),

            // Daily Quran Reminder
            _reminderTile(
              icon: Icons.menu_book_rounded,
              color: QalbePalette.royalBlue,
              title: QalbeLocaleService.t('rem_daily_quran'),
              subtitle: _fmtTime(_quranHour, _quranMinute),
              value: _quranAlert,
              onEditTime: () => _pickTime(
                initH: _quranHour,
                initM: _quranMinute,
                hKey: 'qalbe_notif_quran_h',
                mKey: 'qalbe_notif_quran_m',
                onPicked: (h, m) async {
                  setState(() {
                    _quranHour = h;
                    _quranMinute = m;
                  });
                  if (_quranAlert) {
                    await _toggleSimple(
                      prefKey: 'qalbe_notif_quran',
                      id: 2201,
                      v: true,
                      hour: h,
                      minute: m,
                      title: QalbeLocaleService.t('rem_daily_quran'),
                      body: QalbeLocaleService.tr('আজ অন্তত ১০টি আয়াত অর্থসহ তেলাওয়াত করুন।', 'Read and reflect on at least 10 verses of the Holy Quran today.'),
                      applyState: () => _quranAlert = true,
                    );
                  }
                },
              ),
              onChanged: (v) => _toggleSimple(
                prefKey: 'qalbe_notif_quran',
                id: 2201,
                v: v,
                hour: _quranHour,
                minute: _quranMinute,
                title: QalbeLocaleService.t('rem_daily_quran'),
                body: QalbeLocaleService.tr('আজ অন্তত ১০টি আয়াত অর্থসহ তেলাওয়াত করুন।', 'Read and reflect on at least 10 verses of the Holy Quran today.'),
                applyState: () => _quranAlert = v,
              ),
            ),

            // Daily Hadith Reminder
            _reminderTile(
              icon: Icons.format_quote_rounded,
              color: QalbePalette.emerald,
              title: QalbeLocaleService.t('rem_daily_hadith'),
              subtitle: _fmtTime(_hadithHour, _hadithMinute),
              value: _hadithAlert,
              onEditTime: () => _pickTime(
                initH: _hadithHour,
                initM: _hadithMinute,
                hKey: 'qalbe_notif_hadith_h',
                mKey: 'qalbe_notif_hadith_m',
                onPicked: (h, m) async {
                  setState(() {
                    _hadithHour = h;
                    _hadithMinute = m;
                  });
                  if (_hadithAlert) {
                    await _toggleSimple(
                      prefKey: 'qalbe_notif_hadith',
                      id: 2202,
                      v: true,
                      hour: h,
                      minute: m,
                      title: QalbeLocaleService.t('rem_daily_hadith'),
                      body: QalbeLocaleService.tr('আজকের একটি সহীহ হাদিস পাঠ করুন ও আমল করুন।', 'Read and practice one authentic Sahih Hadith today.'),
                      applyState: () => _hadithAlert = true,
                    );
                  }
                },
              ),
              onChanged: (v) => _toggleSimple(
                prefKey: 'qalbe_notif_hadith',
                id: 2202,
                v: v,
                hour: _hadithHour,
                minute: _hadithMinute,
                title: QalbeLocaleService.t('rem_daily_hadith'),
                body: QalbeLocaleService.tr('আজকের একটি সহীহ হাদিস পাঠ করুন ও আমল করুন।', 'Read and practice one authentic Sahih Hadith today.'),
                applyState: () => _hadithAlert = v,
              ),
            ),

            // Daily Tasbih Reminder
            _reminderTile(
              icon: Icons.fingerprint_rounded,
              color: QalbePalette.cyan,
              title: QalbeLocaleService.t('rem_daily_tasbih'),
              subtitle: _fmtTime(_tasbihHour, _tasbihMinute),
              value: _tasbihAlert,
              onEditTime: () => _pickTime(
                initH: _tasbihHour,
                initM: _tasbihMinute,
                hKey: 'qalbe_notif_tasbih_h',
                mKey: 'qalbe_notif_tasbih_m',
                onPicked: (h, m) async {
                  setState(() {
                    _tasbihHour = h;
                    _tasbihMinute = m;
                  });
                  if (_tasbihAlert) {
                    await _toggleSimple(
                      prefKey: 'qalbe_notif_tasbih',
                      id: 2203,
                      v: true,
                      hour: h,
                      minute: m,
                      title: QalbeLocaleService.t('rem_daily_tasbih'),
                      body: QalbeLocaleService.tr('সুবহানাল্লাহ, আলহামদুলিল্লাহ ও আল্লাহু আকবার যিকির করুন।', 'Take a peaceful moment for SubhanAllah, Alhamdulillah & Allahu Akbar.'),
                      applyState: () => _tasbihAlert = true,
                    );
                  }
                },
              ),
              onChanged: (v) => _toggleSimple(
                prefKey: 'qalbe_notif_tasbih',
                id: 2203,
                v: v,
                hour: _tasbihHour,
                minute: _tasbihMinute,
                title: QalbeLocaleService.t('rem_daily_tasbih'),
                body: QalbeLocaleService.tr('সুবহানাল্লাহ, আলহামদুলিল্লাহ ও আল্লাহু আকবার যিকির করুন।', 'Take a peaceful moment for SubhanAllah, Alhamdulillah & Allahu Akbar.'),
                applyState: () => _tasbihAlert = v,
              ),
            ),

            // Ramadan Sehri & Iftar Alerts
            _reminderTile(
              icon: Icons.nights_stay_rounded,
              color: QalbePalette.violet,
              title: QalbeLocaleService.t('rem_ramadan'),
              subtitle: '${QalbeLocaleService.t('prayer_sehri')} & ${QalbeLocaleService.t('prayer_iftar')}',
              value: _ramadanAlerts,
              onChanged: _toggleRamadan,
            ),

            // Custom Ibadah Reminder
            _reminderTile(
              icon: Icons.edit_calendar_rounded,
              color: QalbePalette.gold,
              title: _customTitle,
              subtitle: '${QalbeLocaleService.t('rem_custom')} · ${_fmtTime(_customHour, _customMinute)}',
              value: _customAlert,
              onEditTime: _editCustomSchedule,
              onChanged: (v) => _toggleSimple(
                prefKey: 'qalbe_notif_custom',
                id: 2501,
                v: v,
                hour: _customHour,
                minute: _customMinute,
                title: _customTitle,
                body: '${QalbeLocaleService.t('app_title')} · ${QalbeLocaleService.t('rem_custom')}',
                applyState: () => _customAlert = v,
              ),
            ),

            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _sendTest,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(
                QalbeLocaleService.t('rem_test_btn'),
                style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: QalbePalette.royalBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reminderTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    VoidCallback? onEditTime,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 19),
      ),
      title: Text(title, style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w800)),
      subtitle: InkWell(
        onTap: onEditTime,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                subtitle,
                style: qalbeBnStyle(fontSize: 11.4, color: QalbePalette.royalBlue, fontWeight: FontWeight.w700),
              ),
            ),
            if (onEditTime != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.access_time_rounded, size: 13, color: QalbePalette.royalBlue),
            ],
          ],
        ),
      ),
      trailing: Switch(
        value: value,
        activeThumbColor: QalbePalette.emerald,
        onChanged: onChanged,
      ),
    );
  }
}
