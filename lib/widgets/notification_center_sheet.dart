import 'package:flutter/material.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

void showNotificationCenterSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _NotificationCenterSheet(),
  );
}

class _NotificationCenterSheet extends StatefulWidget {
  const _NotificationCenterSheet();

  @override
  State<_NotificationCenterSheet> createState() => _NotificationCenterSheetState();
}

class _NotificationCenterSheetState extends State<_NotificationCenterSheet> {
  bool _namazAlerts = false;
  bool _zikrAlerts = false;
  bool _quranAlert = false;
  bool _ramadanAlerts = false;
  bool _customAlert = false;

  int _quranHour = 9;
  int _quranMinute = 30;
  int _customHour = 21;
  int _customMinute = 0;
  String _customTitle = 'রাতের সূরা মুলক ও ইস্তিগফার';
  String _statusMsg = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await QalbeNativeBridge.getPrefs();
    if (!mounted) return;
    setState(() {
      _namazAlerts = p.getBool('qalbe_notif_namaz') ?? false;
      _zikrAlerts = p.getBool('qalbe_notif_zikr') ?? false;
      _quranAlert = p.getBool('qalbe_notif_jumuah') ?? false;
      _ramadanAlerts = p.getBool('qalbe_notif_ramadan') ?? false;
      _customAlert = p.getBool('qalbe_notif_custom') ?? false;
      _quranHour = p.getInt('qalbe_notif_quran_h') ?? 9;
      _quranMinute = p.getInt('qalbe_notif_quran_m') ?? 30;
      _customHour = p.getInt('qalbe_notif_custom_h') ?? 21;
      _customMinute = p.getInt('qalbe_notif_custom_m') ?? 0;
      _customTitle = p.getString('qalbe_notif_custom_title') ?? 'রাতের সূরা মুলক ও ইস্তিগফার';
    });
  }

  String _fmtTime(int h, int m) {
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final suffix = h >= 12 ? 'PM' : 'AM';
    return '${toBnDigits(h12)}:${toBnDigits(m.toString().padLeft(2, '0'))} $suffix';
  }

  Future<void> _toggleNamaz(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_namaz', v);
    if (v) {
      final sched = computeFullDaySchedule(GlobalPrayerService.cityNow());
      final city = GlobalPrayerService.currentCity.cityBn;
      final list = sched.fiveWaqts;
      for (int i = 0; i < list.length; i++) {
        final w = list[i];
        await QalbeNativeBridge.scheduleDailyReminder(
          id: 2101 + i,
          hour: w.hour,
          minute: w.minute,
          title: '${w.nameBn} নামাজের ওয়াক্ত ($city)',
          body: 'হাইয়্যা আলাস সালাহ — ${w.nameBn} নামাজ আদায় করুন।',
        );
      }
    } else {
      for (int i = 0; i < 5; i++) {
        await QalbeNativeBridge.cancelReminder(2101 + i);
      }
    }
    if (!mounted) return;
    setState(() {
      _namazAlerts = v;
      _statusMsg = v
          ? '${GlobalPrayerService.currentCity.cityBn}-এর ৫ ওয়াক্ত নামাজ রিমাইন্ডার চালু হয়েছে।'
          : 'নামাজ রিমাইন্ডার বন্ধ করা হয়েছে।';
    });
  }

  Future<void> _toggleZikr(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_zikr', v);
    if (v) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2201,
        hour: 6,
        minute: 15,
        title: 'সকালের মাসনূন যিকির',
        body: 'আয়াতুল কুরসি, ৩ কুল ও সুবহানাল্লাহি ওয়া বিহামদিহি পাঠ করুন।',
      );
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2202,
        hour: 17,
        minute: 45,
        title: 'সন্ধ্যার মাসনূন যিকির',
        body: 'সন্ধ্যার দোয়া ও ইস্তিগফার পাঠ করে আল্লাহর হেফাজতে থাকুন।',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2201);
      await QalbeNativeBridge.cancelReminder(2202);
    }
    if (!mounted) return;
    setState(() {
      _zikrAlerts = v;
      _statusMsg = v ? 'সকাল ও সন্ধ্যার যিকির রিমাইন্ডার চালু হয়েছে।' : 'যিকির রিমাইন্ডার বন্ধ করা হয়েছে।';
    });
  }

  Future<void> _toggleQuran(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_jumuah', v);
    if (v) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2301,
        hour: _quranHour,
        minute: _quranMinute,
        title: 'দৈনিক কুরআন তিলাওয়াত রিমাইন্ডার',
        body: 'অন্তত কয়েক আয়াত কুরআন তিলাওয়াত ও অর্থ অনুধাবন করুন।',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2301);
    }
    if (!mounted) return;
    setState(() {
      _quranAlert = v;
      _statusMsg = v
          ? 'দৈনিক কুরআন রিমাইন্ডার (${_fmtTime(_quranHour, _quranMinute)}) চালু হয়েছে।'
          : 'কুরআন রিমাইন্ডার বন্ধ করা হয়েছে।';
    });
  }

  Future<void> _toggleRamadan(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_ramadan', v);
    if (v) {
      final sched = computeFullDaySchedule(GlobalPrayerService.cityNow());
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2401,
        hour: sched.sehriEnd.hour,
        minute: sched.sehriEnd.minute,
        title: 'সাহরির শেষ সময় রিমাইন্ডার',
        body: 'সাহরি সম্পন্ন করুন এবং রোজার নিয়ত করুন।',
      );
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2402,
        hour: sched.maghrib.hour,
        minute: sched.maghrib.minute,
        title: 'ইফতারের সময় হয়েছে',
        body: 'বিসমিল্লাহ বলে ইফতার করুন এবং দোয়া পাঠ করুন।',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2401);
      await QalbeNativeBridge.cancelReminder(2402);
    }
    if (!mounted) return;
    setState(() {
      _ramadanAlerts = v;
      _statusMsg = v ? 'সাহরি ও ইফতারের রমজান রিমাইন্ডার চালু হয়েছে।' : 'রমজান রিমাইন্ডার বন্ধ করা হয়েছে।';
    });
  }

  Future<void> _toggleCustom(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_custom', v);
    if (v) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2501,
        hour: _customHour,
        minute: _customMinute,
        title: _customTitle,
        body: 'ক্বালবে সালীম — আপনার নির্ধারিত কাস্টম ইবাদত রিমাইন্ডার।',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2501);
    }
    if (!mounted) return;
    setState(() {
      _customAlert = v;
      _statusMsg = v
          ? 'কাস্টম রিমাইন্ডার (${_fmtTime(_customHour, _customMinute)}) চালু হয়েছে।'
          : 'কাস্টম রিমাইন্ডার বন্ধ করা হয়েছে।';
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

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('কাস্টম রিমাইন্ডার শিরোনাম', style: qalbeBnStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: titleCtrl,
          decoration: InputDecoration(
            hintText: 'যেমন: তাহাজ্জুদ / সূরা মুলক / তাসবিহ',
            hintStyle: qalbeBnStyle(fontSize: 13),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('বাতিল', style: qalbeBnStyle())),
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
              await _toggleCustom(true);
            },
            child: Text('সেভ করুন', style: qalbeBnStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickQuranTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _quranHour, minute: _quranMinute),
    );
    if (picked == null || !mounted) return;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setInt('qalbe_notif_quran_h', picked.hour);
    await p.setInt('qalbe_notif_quran_m', picked.minute);
    setState(() {
      _quranHour = picked.hour;
      _quranMinute = picked.minute;
    });
    if (_quranAlert) {
      await _toggleQuran(true);
    }
  }

  Future<void> _sendTest() async {
    QalbeNativeBridge.vibrate('tasbih_complete');
    final ok = await QalbeNativeBridge.showLocalNotification(
      '${QalbeLocaleService.t('app_title')} — ${QalbeLocaleService.t('app_subtitle')}',
      '${QalbeLocaleService.tr('আলহামদুলিল্লাহ! আপনার স্মার্ট নামাজ ও ইবাদত নোটিফিকেশন সঠিকভাবে কাজ করছে। বিস্তারিত দেখতে এখানে ট্যাপ করুন।', 'Alhamdulillah! Your Qalbe Salim Prayer & Worship reminders are working properly. Tap to open reminder details.')}',
    );
    if (!mounted) return;
    setState(() {
      _statusMsg = ok
          ? QalbeLocaleService.tr('টেস্ট নোটিফিকেশন পাঠানো হয়েছে! উপরে নোটিফিকেশন বার দেখে ট্যাপ করুন।', 'Test reminder sent! Pull down notification shade and tap it to view details.')
          : QalbeLocaleService.tr('নোটিফিকেশন অনুমতি (Allow) দিয়ে আবার চাপুন।', 'Please allow notification permission and tap again.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(99),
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
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.notifications_active_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(QalbeLocaleService.t('notifications'), style: qalbeBnStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
                      Text(
                        '${GlobalPrayerService.currentCity.displayLabelBn} · ${QalbeLocaleService.t('notifications_sub')}',
                        style: qalbeBnStyle(
                          fontSize: 11.5,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.mosque_rounded, color: QalbePalette.emerald),
              title: Text(QalbeLocaleService.tr('৫ ওয়াক্ত নামাজ রিমাইন্ডার', '5 Daily Prayer Reminders'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              subtitle: Text(QalbeLocaleService.tr('নির্বাচিত শহরের আসল ওয়াক্ত অনুযায়ী', 'Calculated for your selected city'), style: qalbeBnStyle(fontSize: 11.5)),
              value: _namazAlerts,
              onChanged: _toggleNamaz,
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.auto_stories_rounded, color: QalbePalette.cyan),
              title: Text(QalbeLocaleService.tr('দৈনিক কুরআন রিমাইন্ডার', 'Daily Quran Reminder'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              subtitle: GestureDetector(
                onTap: _pickQuranTime,
                child: Text(
                  'সময়: ${_fmtTime(_quranHour, _quranMinute)} (বদলাতে ট্যাপ করুন)',
                  style: qalbeBnStyle(fontSize: 11.5, color: QalbePalette.royalBlue, fontWeight: FontWeight.w700),
                ),
              ),
              value: _quranAlert,
              onChanged: _toggleQuran,
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.wb_twilight_rounded, color: QalbePalette.gold),
              title: Text(QalbeLocaleService.tr('দৈনিক যিকির রিমাইন্ডার', 'Daily Morning & Evening Zikr'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              subtitle: Text(QalbeLocaleService.tr('সকাল ৬:১৫ ও বিকাল ৫:৪৫ (সকাল-সন্ধ্যা আযকার)', '6:15 AM & 5:45 PM Adhkar'), style: qalbeBnStyle(fontSize: 11.5)),
              value: _zikrAlerts,
              onChanged: _toggleZikr,
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.nights_stay_rounded, color: QalbePalette.violet),
              title: Text(QalbeLocaleService.tr('রমজান (সাহরি ও ইফতার) রিমাইন্ডার', 'Ramadan (Suhoor & Iftar) Alerts'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              subtitle: Text(QalbeLocaleService.tr('সাহরির শেষ সময় ও মাগরিব/ইফতার অ্যালার্ট', 'Suhoor end & Maghrib Iftar alerts'), style: qalbeBnStyle(fontSize: 11.5)),
              value: _ramadanAlerts,
              onChanged: _toggleRamadan,
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.alarm_add_rounded, color: QalbePalette.royalBlue),
              title: Text('কাস্টম রিমাইন্ডার: $_customTitle',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              subtitle: GestureDetector(
                onTap: _editCustomSchedule,
                child: Text(
                  'সময়: ${_fmtTime(_customHour, _customMinute)} (কাস্টমাইজ করুন)',
                  style: qalbeBnStyle(fontSize: 11.5, color: QalbePalette.royalBlue, fontWeight: FontWeight.w700),
                ),
              ),
              value: _customAlert,
              onChanged: _toggleCustom,
            ),
            if (_statusMsg.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _statusMsg,
                  style: qalbeBnStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _sendTest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: QalbePalette.royalBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: Text(QalbeLocaleService.t('test_notification'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
