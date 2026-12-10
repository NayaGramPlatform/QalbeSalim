import 'package:flutter/material.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

Future<void> showNotificationCenterSheet(BuildContext context) async {
  QalbeNativeBridge.playSound('click');
  await showModalBottomSheet<void>(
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
  bool _jumuahAlert = false;
  String _statusMsg = '';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final p = await QalbeNativeBridge.getPrefs();
    if (!mounted) return;
    setState(() {
      _namazAlerts = p.getBool('qalbe_notif_namaz') ?? false;
      _zikrAlerts = p.getBool('qalbe_notif_zikr') ?? false;
      _jumuahAlert = p.getBool('qalbe_notif_jumuah') ?? false;
    });
  }

  Future<void> _toggleNamaz(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_namaz', v);
    final prayers = computeDailyPrayers(DateTime.now());
    for (int i = 0; i < prayers.length; i++) {
      final pr = prayers[i];
      if (v) {
        await QalbeNativeBridge.scheduleDailyReminder(
          id: 2100 + i,
          hour: pr.hour,
          minute: pr.minute,
          title: '${pr.nameBn} নামাজের ওয়াক্ত শুরু',
          body: 'আল্লাহু আকবার! সময়মতো ${pr.nameBn} নামাজ আদায় করে হৃদয় প্রশান্ত করুন।',
        );
      } else {
        await QalbeNativeBridge.cancelReminder(2100 + i);
      }
    }
    if (!mounted) return;
    setState(() {
      _namazAlerts = v;
      _statusMsg = v
          ? '৫ ওয়াক্ত নামাজের অফলাইন রিমাইন্ডার চালু হয়েছে।'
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
        body: 'আয়াতুল কুরসি, ৩ কুল ও সুবহানাল্লাহি ওয়া বিহামদিহি পাঠ করে দিন শুরু করুন।',
      );
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2202,
        hour: 17,
        minute: 45,
        title: 'সন্ধ্যার মাসনূন যিকির',
        body: 'সন্ধ্যার দুআ ও ইস্তেগফার পাঠ করে আল্লাহর হেফাজতে থাকুন।',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2201);
      await QalbeNativeBridge.cancelReminder(2202);
    }
    if (!mounted) return;
    setState(() {
      _zikrAlerts = v;
      _statusMsg = v
          ? 'সকাল ও সন্ধ্যার যিকির রিমাইন্ডার চালু হয়েছে।'
          : 'যিকির রিমাইন্ডার বন্ধ করা হয়েছে।';
    });
  }

  Future<void> _toggleJumuah(bool v) async {
    QalbeNativeBridge.playSound('toggle');
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_notif_jumuah', v);
    if (v) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2301,
        hour: 9,
        minute: 30,
        title: 'সূরা কাহাফ ও দরুদ শরীফ',
        body: 'বেশি বেশি দরুদ পাঠ ও কুরআন তিলাওয়াতে বরকত লাভ করুন।',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2301);
    }
    if (!mounted) return;
    setState(() {
      _jumuahAlert = v;
      _statusMsg = v
          ? 'দৈনিক তিলাওয়াত ও দরুদ রিমাইন্ডার চালু হয়েছে।'
          : 'তিলাওয়াত রিমাইন্ডার বন্ধ করা হয়েছে।';
    });
  }

  Future<void> _sendTest() async {
    QalbeNativeBridge.vibrate('tasbih_complete');
    final ok = await QalbeNativeBridge.showLocalNotification(
      'ক্বালবে সালীম — প্রশান্ত হৃদয়',
      'আলহামদুলিল্লাহ! আপনার অফলাইন নামাজ ও যিকির নোটিফিকেশন সঠিকভাবে কাজ করছে।',
    );
    if (!mounted) return;
    setState(() {
      _statusMsg = ok
          ? 'টেস্ট নোটিফিকেশন পাঠানো হয়েছে! উপরে নোটিফিকেশন বার দেখুন।'
          : 'নোটিফিকেশন অনুমতি (Allow) দিয়ে আবার চাপুন।';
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
          const SizedBox(height: 16),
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
                      'অফলাইন নোটিফিকেশন সেন্টার',
                      style: qalbeBnStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'ইন্টারনেট ছাড়াই নামাজ ও যিকির রিমাইন্ডার',
                      style: qalbeBnStyle(
                        fontSize: 12,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.mosque_rounded, color: QalbePalette.emerald),
            title: Text('৫ ওয়াক্ত নামাজ রিমাইন্ডার', style: qalbeBnStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('ফজর, যোহর, আসর, মাগরিব ও এশা', style: qalbeBnStyle(fontSize: 12)),
            value: _namazAlerts,
            onChanged: _toggleNamaz,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.wb_twilight_rounded, color: QalbePalette.gold),
            title: Text('সকাল-সন্ধ্যার মাসনূন যিকির', style: qalbeBnStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('সকাল ৬:১৫ ও বিকাল ৫:৪৫', style: qalbeBnStyle(fontSize: 12)),
            value: _zikrAlerts,
            onChanged: _toggleZikr,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.auto_stories_rounded, color: QalbePalette.cyan),
            title: Text('সকালের কুরআন ও দরুদ স্মরণিকা', style: qalbeBnStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('সকাল ৯:৩০ মিনিটে দৈনিক অনুপ্রেরণা', style: qalbeBnStyle(fontSize: 12)),
            value: _jumuahAlert,
            onChanged: _toggleJumuah,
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
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _sendTest,
              style: ElevatedButton.styleFrom(
                backgroundColor: QalbePalette.royalBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text('টেস্ট নোটিফিকেশন পাঠান', style: qalbeBnStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
