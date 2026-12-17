import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../theme/qalbe_theme.dart';
import 'global_prayer_service.dart';
import 'locale_service.dart';
import 'native_bridge.dart';

class CustomReminder {
  final int id;
  final String title;
  final String note;
  final int hour;
  final int minute;
  final bool enabled;
  /// 0 = Daily, 1 = Sun, 2 = Mon, 3 = Tue, 4 = Wed, 5 = Thu, 6 = Fri, 7 = Sat (Java Calendar.DAY_OF_WEEK)
  final int dayOfWeek;

  const CustomReminder({
    required this.id,
    required this.title,
    this.note = '',
    required this.hour,
    required this.minute,
    this.enabled = true,
    this.dayOfWeek = 0,
  });

  CustomReminder copyWith({
    int? id,
    String? title,
    String? note,
    int? hour,
    int? minute,
    bool? enabled,
    int? dayOfWeek,
  }) {
    return CustomReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
        'dayOfWeek': dayOfWeek,
      };

  factory CustomReminder.fromJson(Map<String, dynamic> m) {
    return CustomReminder(
      id: (m['id'] as num?)?.toInt() ?? 3001,
      title: m['title']?.toString() ?? '',
      note: m['note']?.toString() ?? '',
      hour: ((m['hour'] as num?)?.toInt() ?? 20).clamp(0, 23),
      minute: ((m['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      enabled: m['enabled'] != false,
      dayOfWeek: ((m['dayOfWeek'] as num?)?.toInt() ?? 0).clamp(0, 7),
    );
  }
}

class IslamicSpecialDay {
  final String id;
  final String titleKey;
  final int hijriMonth;
  final int hijriDay;
  final DateTime nextGregorianDate;
  final int daysRemaining;

  const IslamicSpecialDay({
    required this.id,
    required this.titleKey,
    required this.hijriMonth,
    required this.hijriDay,
    required this.nextGregorianDate,
    required this.daysRemaining,
  });
}

class ReminderManagerService {
  static const String _customListKey = 'qalbe_custom_reminders_v2';
  static final ValueNotifier<int> versionNotifier = ValueNotifier<int>(0);

  // Built-in Worship Reminder States
  static bool quranEnabled = false;
  static int quranHour = 21;
  static int quranMinute = 0;

  static bool hadithEnabled = false;
  static int hadithHour = 9;
  static int hadithMinute = 0;

  static bool zikrEnabled = false;
  static int zikrHour = 17;
  static int zikrMinute = 30;

  // Weekly Jumu'ah (Friday = Java Calendar.FRIDAY = 6)
  static bool jumuahEnabled = true;
  static int jumuahHour = 11;
  static int jumuahMinute = 30;

  // Ramadan Sehri & Iftar
  static bool ramadanEnabled = false;

  // Important Islamic Days Morning Alert
  static bool islamicDaysEnabled = false;

  // User-defined Custom Reminders (Full CRUD)
  static List<CustomReminder> customReminders = <CustomReminder>[];

  static bool _loaded = false;

  static Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      quranEnabled = p.getBool('qalbe_notif_quran') ?? false;
      quranHour = p.getInt('qalbe_notif_quran_h') ?? 21;
      quranMinute = p.getInt('qalbe_notif_quran_m') ?? 0;

      hadithEnabled = p.getBool('qalbe_notif_hadith') ?? false;
      hadithHour = p.getInt('qalbe_notif_hadith_h') ?? 9;
      hadithMinute = p.getInt('qalbe_notif_hadith_m') ?? 0;

      zikrEnabled = p.getBool('qalbe_notif_tasbih') ?? false;
      zikrHour = p.getInt('qalbe_notif_tasbih_h') ?? 17;
      zikrMinute = p.getInt('qalbe_notif_tasbih_m') ?? 30;

      jumuahEnabled = p.getBool('qalbe_notif_jumuah') ?? true;
      jumuahHour = p.getInt('qalbe_notif_jumuah_h') ?? 11;
      jumuahMinute = p.getInt('qalbe_notif_jumuah_m') ?? 30;

      ramadanEnabled = p.getBool('qalbe_notif_ramadan') ?? false;
      islamicDaysEnabled = p.getBool('qalbe_notif_islamic_days') ?? false;

      final rawJson = p.getString(_customListKey);
      if (rawJson != null && rawJson.isNotEmpty) {
        final decoded = jsonDecode(rawJson);
        if (decoded is List) {
          customReminders = decoded
              .whereType<Map>()
              .map((e) => CustomReminder.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      } else {
        // Migrate legacy single custom reminder if present
        final legacyOn = p.getBool('qalbe_notif_custom') ?? false;
        final legacyTitle = p.getString('qalbe_notif_custom_title');
        if (legacyTitle != null && legacyTitle.trim().isNotEmpty) {
          customReminders = [
            CustomReminder(
              id: 3001,
              title: legacyTitle.trim(),
              hour: p.getInt('qalbe_notif_custom_h') ?? 20,
              minute: p.getInt('qalbe_notif_custom_m') ?? 30,
              enabled: legacyOn,
            ),
          ];
          await _saveCustomList();
        }
      }
    } catch (_) {}
    versionNotifier.value++;
  }

  static Future<void> _saveCustomList() async {
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString(
        _customListKey,
        jsonEncode(customReminders.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
    versionNotifier.value++;
  }

  static Future<void> setQuranReminder(bool enabled, {int? hour, int? minute}) async {
    quranEnabled = enabled;
    if (hour != null) quranHour = hour.clamp(0, 23);
    if (minute != null) quranMinute = minute.clamp(0, 59);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_notif_quran', quranEnabled);
      await p.setInt('qalbe_notif_quran_h', quranHour);
      await p.setInt('qalbe_notif_quran_m', quranMinute);
    } catch (_) {}
    if (quranEnabled) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2201,
        hour: quranHour,
        minute: quranMinute,
        title: QalbeLocaleService.t('rem_quran_title'),
        body: QalbeLocaleService.t('rem_quran_body'),
        route: 'quran_daily',
        channelId: 'qalbe_salim_worship_v2',
        mode: 'vibration',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2201);
    }
    versionNotifier.value++;
  }

  static Future<void> setHadithReminder(bool enabled, {int? hour, int? minute}) async {
    hadithEnabled = enabled;
    if (hour != null) hadithHour = hour.clamp(0, 23);
    if (minute != null) hadithMinute = minute.clamp(0, 59);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_notif_hadith', hadithEnabled);
      await p.setInt('qalbe_notif_hadith_h', hadithHour);
      await p.setInt('qalbe_notif_hadith_m', hadithMinute);
    } catch (_) {}
    if (hadithEnabled) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2202,
        hour: hadithHour,
        minute: hadithMinute,
        title: QalbeLocaleService.t('rem_hadith_title'),
        body: QalbeLocaleService.t('rem_hadith_body'),
        route: 'hadith_daily',
        channelId: 'qalbe_salim_worship_v2',
        mode: 'vibration',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2202);
    }
    versionNotifier.value++;
  }

  static Future<void> setZikrReminder(bool enabled, {int? hour, int? minute}) async {
    zikrEnabled = enabled;
    if (hour != null) zikrHour = hour.clamp(0, 23);
    if (minute != null) zikrMinute = minute.clamp(0, 59);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_notif_tasbih', zikrEnabled);
      await p.setInt('qalbe_notif_tasbih_h', zikrHour);
      await p.setInt('qalbe_notif_tasbih_m', zikrMinute);
    } catch (_) {}
    if (zikrEnabled) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2203,
        hour: zikrHour,
        minute: zikrMinute,
        title: QalbeLocaleService.t('rem_zikr_title'),
        body: QalbeLocaleService.t('rem_zikr_body'),
        route: 'tasbih_daily',
        channelId: 'qalbe_salim_worship_v2',
        mode: 'vibration',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2203);
    }
    versionNotifier.value++;
  }

  /// Weekly Friday (Jumu'ah) reminder — Java Calendar.FRIDAY == 6
  static Future<void> setJumuahReminder(bool enabled, {int? hour, int? minute}) async {
    jumuahEnabled = enabled;
    if (hour != null) jumuahHour = hour.clamp(0, 23);
    if (minute != null) jumuahMinute = minute.clamp(0, 59);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_notif_jumuah', jumuahEnabled);
      await p.setInt('qalbe_notif_jumuah_h', jumuahHour);
      await p.setInt('qalbe_notif_jumuah_m', jumuahMinute);
    } catch (_) {}
    if (jumuahEnabled) {
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2301,
        hour: jumuahHour,
        minute: jumuahMinute,
        title: QalbeLocaleService.t('rem_jumuah_title'),
        body: QalbeLocaleService.t('rem_jumuah_body'),
        route: 'jumuah_weekly',
        channelId: 'qalbe_salim_worship_v2',
        mode: 'vibration',
        dayOfWeek: 6, // Calendar.FRIDAY
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2301);
    }
    versionNotifier.value++;
  }

  static Future<void> setRamadanReminder(bool enabled) async {
    ramadanEnabled = enabled;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_notif_ramadan', ramadanEnabled);
    } catch (_) {}
    if (ramadanEnabled) {
      final sched = computeFullDaySchedule(GlobalPrayerService.cityNow(DateTime.now()));
      final city = GlobalPrayerService.currentCity.displayName;
      final sehriMin = (sched.sehriEnd.hour * 60 + sched.sehriEnd.minute - 30 + 1440) % 1440;
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2401,
        hour: sehriMin ~/ 60,
        minute: sehriMin % 60,
        title: QalbeLocaleService.t('rem_sehri_title'),
        body: '$city • ${sched.sehriEnd.formatted12hBn}',
        route: 'ramadan_sehri',
        channelId: 'qalbe_salim_worship_v2',
        mode: 'vibration',
      );
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2402,
        hour: sched.maghrib.hour,
        minute: sched.maghrib.minute,
        title: QalbeLocaleService.t('rem_iftar_title'),
        body: '$city • ${sched.maghrib.formatted12hBn}',
        route: 'ramadan_iftar',
        channelId: 'qalbe_salim_worship_v2',
        mode: 'vibration',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2401);
      await QalbeNativeBridge.cancelReminder(2402);
    }
    versionNotifier.value++;
  }

  static Future<void> setIslamicDaysReminder(bool enabled) async {
    islamicDaysEnabled = enabled;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setBool('qalbe_notif_islamic_days', islamicDaysEnabled);
    } catch (_) {}
    if (islamicDaysEnabled) {
      final nextDay = upcomingIslamicDays(DateTime.now()).first;
      await QalbeNativeBridge.scheduleDailyReminder(
        id: 2501,
        hour: 8,
        minute: 0,
        title: QalbeLocaleService.t('rem_islamic_days_title'),
        body: '${QalbeLocaleService.t(nextDay.titleKey)} • ${nextDay.daysRemaining} ${QalbeLocaleService.t('rem_days_left')}',
        route: 'islamic_days',
        channelId: 'qalbe_salim_worship_v2',
        mode: 'vibration',
      );
    } else {
      await QalbeNativeBridge.cancelReminder(2501);
    }
    versionNotifier.value++;
  }

  // ---- Custom Reminders CRUD ----

  static Future<CustomReminder> addCustomReminder({
    required String title,
    String note = '',
    required int hour,
    required int minute,
    int dayOfWeek = 0,
  }) async {
    int nextId = 3001;
    for (final r in customReminders) {
      if (r.id >= nextId) nextId = r.id + 1;
    }
    final item = CustomReminder(
      id: nextId,
      title: title.trim(),
      note: note.trim(),
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
      enabled: true,
      dayOfWeek: dayOfWeek.clamp(0, 7),
    );
    customReminders = [...customReminders, item];
    await _saveCustomList();
    await _scheduleCustom(item);
    return item;
  }

  static Future<void> updateCustomReminder(CustomReminder updated) async {
    customReminders = customReminders.map((r) => r.id == updated.id ? updated : r).toList();
    await _saveCustomList();
    if (updated.enabled) {
      await _scheduleCustom(updated);
    } else {
      await QalbeNativeBridge.cancelReminder(updated.id);
    }
  }

  static Future<void> toggleCustomReminder(int id, bool enabled) async {
    final idx = customReminders.indexWhere((r) => r.id == id);
    if (idx < 0) return;
    final updated = customReminders[idx].copyWith(enabled: enabled);
    await updateCustomReminder(updated);
  }

  static Future<void> deleteCustomReminder(int id) async {
    customReminders = customReminders.where((r) => r.id != id).toList();
    await _saveCustomList();
    await QalbeNativeBridge.cancelReminder(id);
  }

  static Future<void> _scheduleCustom(CustomReminder r) async {
    await QalbeNativeBridge.scheduleDailyReminder(
      id: r.id,
      hour: r.hour,
      minute: r.minute,
      title: r.title,
      body: r.note.isNotEmpty ? r.note : QalbeLocaleService.t('rem_custom_default_body'),
      route: 'custom_reminder',
      channelId: 'qalbe_salim_worship_v2',
      mode: 'vibration',
      dayOfWeek: r.dayOfWeek,
    );
  }

  /// Computes exact upcoming Islamic special occasions using the app's offline Tabular Hijri engine.
  static List<IslamicSpecialDay> upcomingIslamicDays(DateTime now, {int? dayOffset}) {
    final int offset = dayOffset ?? GlobalPrayerService.hijriDayOffset;
    final DateTime base = DateTime(now.year, now.month, now.day);

    const targets = <Map<String, Object>>[
      {'id': 'ramadan_start', 'key': 'islamic_day_ramadan', 'm': 9, 'd': 1},
      {'id': 'laylatul_qadr', 'key': 'islamic_day_qadr', 'm': 9, 'd': 27},
      {'id': 'eid_fitr', 'key': 'islamic_day_eid_fitr', 'm': 10, 'd': 1},
      {'id': 'arafah', 'key': 'islamic_day_arafah', 'm': 12, 'd': 9},
      {'id': 'eid_adha', 'key': 'islamic_day_eid_adha', 'm': 12, 'd': 10},
      {'id': 'new_year', 'key': 'islamic_day_new_year', 'm': 1, 'd': 1},
      {'id': 'ashura', 'key': 'islamic_day_ashura', 'm': 1, 'd': 10},
    ];

    final found = <String, IslamicSpecialDay>{};
    for (int delta = 0; delta <= 360 && found.length < targets.length; delta++) {
      final probe = base.add(Duration(days: delta));
      final hm = _hijriMonthDay(probe.add(Duration(days: offset)));
      for (final t in targets) {
        final id = t['id'] as String;
        if (found.containsKey(id)) continue;
        if (hm.$1 == t['m'] && hm.$2 == t['d']) {
          found[id] = IslamicSpecialDay(
            id: id,
            titleKey: t['key'] as String,
            hijriMonth: t['m'] as int,
            hijriDay: t['d'] as int,
            nextGregorianDate: probe,
            daysRemaining: delta,
          );
        }
      }
    }

    final list = found.values.toList()
      ..sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));
    return list;
  }

  static (int, int) _hijriMonthDay(DateTime date) {
    int day = date.day;
    int month = date.month;
    int year = date.year;
    if (month < 3) {
      year -= 1;
      month += 12;
    }
    final int a = year ~/ 100;
    final int b = 2 - a + (a ~/ 4);
    final int jd = (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() +
        day +
        b -
        1524;
    int l = jd - 1948440 + 10632;
    final int n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final int j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final int hMonth = (24 * l) ~/ 709;
    final int hDay = l - (709 * hMonth) ~/ 24;
    return (hMonth, hDay);
  }
}
