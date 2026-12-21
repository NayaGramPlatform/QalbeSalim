import 'dart:async';
import 'package:flutter/material.dart';
import '../data/content_manifest.dart';
import '../services/azan_manager_service.dart';
import '../services/global_prayer_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/quran_audio_service.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/notification_center_sheet.dart';
import 'azan_library_screen.dart';
import 'language_selector_screen.dart';
import 'privacy_transparency_screen.dart';
import 'about_qalbe_salim_screen.dart';
import 'world_prayer_settings_screen.dart';

/// Dedicated Platform Settings Center organizing all 11 core configuration areas
/// with clean icons, live descriptions, and real functional controls.
class PlatformSettingsCenterScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback? onOpenSecurityTab;

  const PlatformSettingsCenterScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.onOpenSecurityTab,
  });

  @override
  State<PlatformSettingsCenterScreen> createState() => _PlatformSettingsCenterScreenState();
}

class _PlatformSettingsCenterScreenState extends State<PlatformSettingsCenterScreen> {
  int _quranCacheBytes = 0;
  bool _soundOn = QalbeNativeBridge.isSoundEnabled;
  bool _vibOn = QalbeNativeBridge.isVibrationEnabled;
  bool _screenSecure = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadStats());
  }

  Future<void> _loadStats() async {
    await AzanManagerService.init();
    final qBytes = await QuranAudioService.getTotalCacheBytes();
    final p = await QalbeNativeBridge.getPrefs();
    if (!mounted) return;
    setState(() {
      _quranCacheBytes = qBytes;
      _screenSecure = p.getBool('qalbe_screen_secure') ?? false;
      _soundOn = QalbeNativeBridge.isSoundEnabled;
      _vibOn = QalbeNativeBridge.isVibrationEnabled;
    });
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: QalbePalette.royalBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(msg, style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => ValueListenableBuilder<int>(
        valueListenable: QalbePlatformPrefs.notifier,
        builder: (_, __, ___) => ValueListenableBuilder<int>(
          valueListenable: QalbeReadingPrefs.notifier,
          builder: (_, __, ___) {
            final lang = QalbeLocaleService.activeMeta;
            final city = GlobalPrayerService.currentCity;
            final totalBytes = _quranCacheBytes + AzanManagerService.totalStorageBytes;

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  QalbeLocaleService.t('settings_center_title'),
                  style: qalbeBnStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: isDark ? const Color(0xFF7DD3FC) : QalbePalette.royalBlue,
                  ),
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                children: [
                  // Animated Royal Blue Geometric Settings Hero Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: QalbePlatformPrefs.activeHeroGradient,
                        boxShadow: [
                          BoxShadow(
                            color: QalbePalette.royalBlue.withValues(alpha: 0.28),
                            blurRadius: 18,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          const Positioned.fill(
                            child: AnimatedIslamicPatternOverlay(
                              color: Color(0x36FFFFFF),
                              duration: Duration(seconds: 28),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: const Icon(Icons.tune_rounded, color: Colors.white, size: 26),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            QalbeLocaleService.t('settings_center_title'),
                                            style: qalbeBnStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            QalbeLocaleService.t('settings_center_sub'),
                                            style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.6, height: 1.3),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                                      ),
                                      child: Text(
                                        '${lang.flag} ${lang.nativeName}',
                                        style: qalbeBnStyle(color: Colors.white, fontSize: 11.2, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                                      ),
                                      child: Text(
                                        '📍 ${city.displayName}',
                                        style: qalbeBnStyle(color: Colors.white, fontSize: 11.2, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                                      ),
                                      child: Text(
                                        isDark
                                            ? QalbeLocaleService.tr('🌙 ডার্ক', '🌙 Dark')
                                            : QalbeLocaleService.tr('☀️ লাইট', '☀️ Light'),
                                        style: qalbeBnStyle(color: Colors.white, fontSize: 11.2, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 1. Language & Region
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.public_rounded,
                    color: QalbePalette.royalBlue,
                    title: '1. ${QalbeLocaleService.t('set_lang_title')}',
                    subtitle: '${lang.flag} ${lang.nativeName} · ${city.displayName} (${city.utcLabel})',
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              QalbeNativeBridge.playSound('click');
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSelectorScreen()));
                            },
                            icon: Text(lang.flag, style: const TextStyle(fontSize: 16)),
                            label: Text(
                              QalbeLocaleService.t('language_title'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: QalbePalette.royalBlue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              QalbeNativeBridge.playSound('click');
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()));
                            },
                            icon: const Icon(Icons.location_city_rounded, size: 16),
                            label: Text(
                              city.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: QalbePalette.cyan,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. Appearance & Themes + Home Screen Widget
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.palette_rounded,
                    color: QalbePalette.violet,
                    title: '2. ${QalbeLocaleService.t('set_appearance_title')}',
                    subtitle: QalbeLocaleService.t('set_appearance_sub'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () {
                                  if (isDark) widget.onToggleTheme();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                                  decoration: BoxDecoration(
                                    gradient: !isDark ? QalbePalette.primaryBtnGradient : null,
                                    color: !isDark ? null : QalbePalette.darkSurface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: !isDark
                                          ? Colors.white.withValues(alpha: 0.4)
                                          : QalbePalette.darkBorder,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.light_mode_rounded,
                                        size: 18,
                                        color: !isDark ? Colors.white : const Color(0xFFFCD34D),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          QalbeLocaleService.tr('লাইট মোড', 'Light Mode'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: qalbeBnStyle(
                                            fontSize: 12.2,
                                            fontWeight: FontWeight.w800,
                                            color: !isDark ? Colors.white : Colors.white70,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () {
                                  if (!isDark) widget.onToggleTheme();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                                  decoration: BoxDecoration(
                                    gradient: isDark
                                        ? const LinearGradient(
                                            colors: [Color(0xFF0D47A1), Color(0xFF312E81)],
                                          )
                                        : null,
                                    color: isDark ? null : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF38BDF8).withValues(alpha: 0.5)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.dark_mode_rounded,
                                        size: 18,
                                        color: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0D47A1),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          QalbeLocaleService.tr('ডার্ক মোড', 'Dark Mode'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: qalbeBnStyle(
                                            fontSize: 12.2,
                                            fontWeight: FontWeight.w800,
                                            color: isDark ? Colors.white : const Color(0xFF0D47A1),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _accentChip('blue', QalbeLocaleService.t('theme_accent_blue'), QalbePalette.royalBlue),
                            _accentChip('emerald', QalbeLocaleService.t('theme_accent_emerald'), QalbePalette.emerald),
                            _accentChip('violet', QalbeLocaleService.t('theme_accent_violet'), QalbePalette.violet),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Android Home Screen Prayer Widget Box
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.07),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: QalbePalette.royalBlue.withValues(alpha: 0.24)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.widgets_rounded, color: QalbePalette.royalBlue, size: 22),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          QalbeLocaleService.t('widget_title'),
                                          style: qalbeBnStyle(fontSize: 12.8, fontWeight: FontWeight.w800),
                                        ),
                                        Text(
                                          QalbeLocaleService.t('widget_sub'),
                                          style: qalbeBnStyle(
                                            fontSize: 11,
                                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () async {
                                      QalbeNativeBridge.playSound('click');
                                      final ok = await QalbeNativeBridge.pinHomeWidget(type: 'full_prayer');
                                      _snack(ok
                                          ? QalbeLocaleService.t('widget_pin_ok')
                                          : QalbeLocaleService.t('widget_pin_manual'));
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: QalbePalette.royalBlue,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    child: Text(
                                      QalbeLocaleService.t('widget_pin_btn'),
                                      style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ActionChip(
                                    avatar: const Icon(Icons.schedule_rounded, size: 15, color: QalbePalette.cyan),
                                    label: Text(
                                      QalbeLocaleService.tr('কম্প্যাক্ট ওয়াক্ত (3×1)', 'Compact Next Prayer (3×1)'),
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                                    ),
                                    onPressed: () async {
                                      final ok = await QalbeNativeBridge.pinHomeWidget(type: 'compact_prayer');
                                      _snack(ok ? QalbeLocaleService.t('widget_pin_ok') : QalbeLocaleService.t('widget_pin_manual'));
                                    },
                                  ),
                                  ActionChip(
                                    avatar: const Icon(Icons.menu_book_rounded, size: 15, color: QalbePalette.emerald),
                                    label: Text(
                                      QalbeLocaleService.tr('দৈনিক আয়াত (4×2)', 'Daily Ayat (4×2)'),
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                                    ),
                                    onPressed: () async {
                                      final ok = await QalbeNativeBridge.pinHomeWidget(type: 'daily_ayat');
                                      _snack(ok ? QalbeLocaleService.t('widget_pin_ok') : QalbeLocaleService.t('widget_pin_manual'));
                                    },
                                  ),
                                  ActionChip(
                                    avatar: const Icon(Icons.grid_view_rounded, size: 15, color: QalbePalette.violet),
                                    label: Text(
                                      QalbeLocaleService.tr('কুইক ইবাদত বার (4×1)', 'Quick Ibadah Bar (4×1)'),
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                                    ),
                                    onPressed: () async {
                                      final ok = await QalbeNativeBridge.pinHomeWidget(type: 'quick_ibadah');
                                      _snack(ok ? QalbeLocaleService.t('widget_pin_ok') : QalbeLocaleService.t('widget_pin_manual'));
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 3. Notifications
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.notifications_active_rounded,
                    color: QalbePalette.cyan,
                    title: '3. ${QalbeLocaleService.t('set_notifications_title')}',
                    subtitle: QalbeLocaleService.t('set_notifications_sub'),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(QalbeLocaleService.t('sound_on'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                          value: _soundOn,
                          activeThumbColor: QalbePalette.emerald,
                          onChanged: (v) async {
                            await QalbeNativeBridge.setSoundEnabled(v);
                            if (mounted) setState(() => _soundOn = v);
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(QalbeLocaleService.t('a11y_haptic'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                          value: _vibOn,
                          activeThumbColor: QalbePalette.royalBlue,
                          onChanged: (v) async {
                            await QalbeNativeBridge.setVibrationEnabled(v);
                            if (mounted) setState(() => _vibOn = v);
                          },
                        ),
                      ],
                    ),
                  ),

                  // 4. Prayer Reminders
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.alarm_on_rounded,
                    color: QalbePalette.emerald,
                    title: '4. ${QalbeLocaleService.t('set_prayer_rem_title')}',
                    subtitle: QalbeLocaleService.t('set_prayer_rem_sub'),
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      showNotificationCenterSheet(context);
                    },
                  ),

                  // 5. Quran Audio Settings
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.headphones_rounded,
                    color: QalbePalette.royalBlue,
                    title: '5. ${QalbeLocaleService.t('set_quran_audio_title')}',
                    subtitle: QalbeLocaleService.t('set_quran_audio_sub'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(QalbeLocaleService.t('audio_auto_scroll'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                          value: QalbePlatformPrefs.autoScrollAyah,
                          activeThumbColor: QalbePalette.royalBlue,
                          onChanged: (v) {
                            QalbeNativeBridge.playSound('toggle');
                            unawaited(QalbePlatformPrefs.setAutoScrollAyah(v));
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(QalbeLocaleService.t('audio_tajweed_colors'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                          value: QalbeReadingPrefs.tajweedEnabled,
                          activeThumbColor: QalbePalette.emerald,
                          onChanged: (v) {
                            QalbeNativeBridge.playSound('toggle');
                            unawaited(QalbeReadingPrefs.setTajweed(v));
                          },
                        ),
                      ],
                    ),
                  ),

                  // 6. Azan Settings
                  ValueListenableBuilder<Map<String, int>>(
                    valueListenable: AzanManagerService.downloadedFilesNotifier,
                    builder: (_, files, __) => _sectionCard(
                      isDark: isDark,
                      icon: Icons.mosque_rounded,
                      color: QalbePalette.cyan,
                      title: '6. ${QalbeLocaleService.t('set_azan_title')}',
                      subtitle: '${AzanManagerService.titleForId(AzanManagerService.defaultAzanId)} · ${QalbeLocaleService.formatDigits(files.length)} ${QalbeLocaleService.t('azan_offline_ready')}',
                      onTap: () {
                        QalbeNativeBridge.playSound('click');
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AzanLibraryScreen()));
                      },
                    ),
                  ),

                  // 7. Accessibility
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.accessibility_new_rounded,
                    color: QalbePalette.violet,
                    title: '7. ${QalbeLocaleService.t('set_accessibility_title')}',
                    subtitle: QalbeLocaleService.t('set_accessibility_sub'),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(QalbeLocaleService.t('a11y_high_contrast'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                          value: QalbePlatformPrefs.highContrast,
                          activeThumbColor: QalbePalette.royalBlue,
                          onChanged: (v) => unawaited(QalbePlatformPrefs.setHighContrast(v)),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(QalbeLocaleService.t('a11y_reduce_motion'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                          value: QalbePlatformPrefs.reduceMotion,
                          activeThumbColor: QalbePalette.violet,
                          onChanged: (v) => unawaited(QalbePlatformPrefs.setReduceMotion(v)),
                        ),
                      ],
                    ),
                  ),

                  // 8. Font Size & Reading Preferences (with Live Preview!)
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.format_size_rounded,
                    color: QalbePalette.emerald,
                    title: '8. ${QalbeLocaleService.t('set_reading_title')}',
                    subtitle: QalbeLocaleService.t('set_reading_sub'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(QalbeLocaleService.tr('আরবি ফন্ট', 'Arabic Font'), style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700)),
                            Text('${QalbeLocaleService.formatDigits(QalbeReadingPrefs.arabicSize.round())} pt', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800, color: QalbePalette.royalBlue)),
                          ],
                        ),
                        Slider(
                          min: 18,
                          max: 36,
                          value: QalbeReadingPrefs.arabicSize,
                          activeColor: QalbePalette.royalBlue,
                          onChanged: (v) => unawaited(QalbeReadingPrefs.setArabicSize(v)),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(QalbeLocaleService.tr('অনুবাদ / বাংলা ফন্ট', 'Translation / UI Font'), style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700)),
                            Text('${QalbeLocaleService.formatDigits(QalbeReadingPrefs.bodySize.round())} pt', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800, color: QalbePalette.emerald)),
                          ],
                        ),
                        Slider(
                          min: 12,
                          max: 19,
                          value: QalbeReadingPrefs.bodySize,
                          activeColor: QalbePalette.emerald,
                          onChanged: (v) => unawaited(QalbeReadingPrefs.setBodySize(v)),
                        ),
                        // Live Preview Box
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0A1B2B) : const Color(0xFFF3F8FD),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                QalbeLocaleService.t('reading_preview_label'),
                                style: qalbeBnStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: QalbePalette.cyan),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'إِلَّا مَنْ أَتَى اللَّهَ بِقَلْبٍ سَلِيمٍ',
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: qalbeArabicStyle(fontSize: QalbeReadingPrefs.arabicSize * 0.85, height: 1.8),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                QalbeLocaleService.tr(
                                  'তবে সেই ব্যক্তি ছাড়া, যে আল্লাহর কাছে প্রশান্ত ও পবিত্র হৃদয় নিয়ে আসবে।',
                                  'Except the one who comes to Allah with a sound and peaceful heart.',
                                ),
                                style: qalbeBnStyle(fontSize: QalbeReadingPrefs.bodySize, height: QalbeReadingPrefs.lineSpacing),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 9. Privacy & Security
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.shield_rounded,
                    color: QalbePalette.royalBlue,
                    title: '9. ${QalbeLocaleService.t('set_privacy_title')}',
                    subtitle: QalbeLocaleService.t('set_privacy_sub'),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(QalbeLocaleService.t('screen_secure_title'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                          value: _screenSecure,
                          activeThumbColor: QalbePalette.royalBlue,
                          onChanged: (v) async {
                            await QalbeNativeBridge.setScreenSecure(v);
                            final p = await QalbeNativeBridge.getPrefs();
                            await p.setBool('qalbe_screen_secure', v);
                            if (mounted) setState(() => _screenSecure = v);
                          },
                        ),
                        if (widget.onOpenSecurityTab != null)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onOpenSecurityTab!();
                              },
                              icon: const Icon(Icons.pin_rounded, size: 17),
                              label: Text(QalbeLocaleService.t('app_lock_pin_title'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // 10. Download & Storage
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.sd_storage_rounded,
                    color: QalbePalette.cyan,
                    title: '10. ${QalbeLocaleService.t('set_storage_title')}',
                    subtitle: '${QalbeLocaleService.t('storage_total')}: ${AzanManagerService.formatBytes(totalBytes)}',
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(QalbeLocaleService.t('storage_quran_cache'), style: qalbeBnStyle(fontSize: 12.6)),
                            Text(AzanManagerService.formatBytes(_quranCacheBytes), style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(QalbeLocaleService.t('azan_storage_used'), style: qalbeBnStyle(fontSize: 12.6)),
                            Text(AzanManagerService.formatBytes(AzanManagerService.totalStorageBytes), style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  QalbeNativeBridge.playSound('click');
                                  await QalbeNativeBridge.clearAllQuranAudioCache();
                                  await _loadStats();
                                  _snack(QalbeLocaleService.t('privacy_clear_cache'));
                                },
                                child: Text(QalbeLocaleService.t('privacy_clear_cache'), style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AzanLibraryScreen()));
                                },
                                child: Text(QalbeLocaleService.t('azan_library_title'), style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 11. About Qalbe Salim, Play Store Rating & Official Channels
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.info_rounded,
                    color: QalbePalette.royalBlue,
                    title: '11. ${QalbeLocaleService.t('about_title')}',
                    subtitle: 'v${QalbeBuildManifest.appVersion} (Build ${QalbeBuildManifest.buildNumber}) · Telegram · YouTube · ⭐ Play Store',
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutQalbeSalimScreen()));
                    },
                  ),
                  // 12. Privacy & Transparency Center
                  _sectionCard(
                    isDark: isDark,
                    icon: Icons.verified_user_rounded,
                    color: QalbePalette.emerald,
                    title: '12. ${QalbeLocaleService.t('privacy_center_short')}',
                    subtitle: 'alorpoth.family@gmail.com · ${QalbeLocaleService.t('privacy_zero_tracking_short')}',
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyTransparencyScreen()));
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _accentChip(String key, String label, Color color) {
    final active = QalbePlatformPrefs.accentKey == key;
    return ChoiceChip(
      selected: active,
      selectedColor: color.withValues(alpha: 0.18),
      avatar: CircleAvatar(backgroundColor: color, radius: 7),
      label: Text(label, style: qalbeBnStyle(fontSize: 11.6, fontWeight: FontWeight.w800, color: active ? color : null)),
      onSelected: (_) {
        QalbeNativeBridge.playSound('toggle');
        unawaited(QalbePlatformPrefs.setAccent(key));
      },
    );
  }

  Widget _sectionCard({
    required bool isDark,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    Widget? child,
    VoidCallback? onTap,
  }) {
    final content = Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: qalbeCardDecoration(isDark),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: IslamicGeometricPainter(
                  color: color.withValues(alpha: isDark ? 0.08 : 0.06),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withValues(alpha: isDark ? 0.34 : 0.16),
                            color.withValues(alpha: isDark ? 0.18 : 0.06),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: color.withValues(alpha: isDark ? 0.42 : 0.24),
                        ),
                      ),
                      child: Icon(icon, color: isDark ? Color.lerp(color, Colors.white, 0.3) : color, size: 20),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: qalbeBnStyle(
                              fontSize: 14.4,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Color.lerp(color, Colors.white, 0.5) : color,
                            ),
                          ),
                    Text(
                      subtitle,
                      style: qalbeBnStyle(
                        fontSize: 11.4,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
            ],
          ),
                if (child != null) ...[
                  const SizedBox(height: 10),
                  child,
                ],
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: content);
  }
}
