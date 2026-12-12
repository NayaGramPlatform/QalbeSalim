import 'package:flutter/material.dart';
import '../screens/bookmarks_screen.dart';
import '../screens/islamic_quiz_screen.dart';
import '../screens/qibla_compass_screen.dart';
import '../screens/ramadan_calendar_screen.dart';
import '../screens/islamic_stories_screen.dart';
import '../screens/janazah_guide_screen.dart';
import '../screens/madhhab_guide_screen.dart';
import '../screens/namaz_guide_screen.dart';
import '../screens/digital_tasbih_screen.dart';
import '../screens/munajat_duas_screen.dart';
import '../screens/muslim_day_screen.dart';
import '../screens/surah_reader_screen.dart';
import '../screens/world_prayer_settings_screen.dart';
import '../services/global_prayer_service.dart';
import '../screens/taqwa_shield_screen.dart';
import '../screens/zakat_calculator_screen.dart';
import '../data/content_manifest.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import 'notification_center_sheet.dart';

class QalbeDrawer extends StatelessWidget {
  final int currentTab;
  final bool isDark;
  final bool soundEnabled;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleSound;

  const QalbeDrawer({
    super.key,
    required this.currentTab,
    required this.isDark,
    required this.soundEnabled,
    required this.onSelectTab,
    required this.onToggleTheme,
    required this.onToggleSound,
  });

  @override
  Widget build(BuildContext context) {
    final hijri = '${computeHijriDateBn(GlobalPrayerService.cityNow())} · ${GlobalPrayerService.currentCity.cityBn}';
    return Drawer(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 20,
              18,
              18,
            ),
            decoration: const BoxDecoration(
              gradient: QalbePalette.heroGradient,
              borderRadius: BorderRadius.only(bottomRight: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x99FFFFFF), width: 2),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/qalbe_salim_logo.png',
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onToggleTheme,
                      icon: Icon(
                        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        color: Colors.white,
                      ),
                      tooltip: isDark ? 'লাইট মোড' : 'ডার্ক মোড',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Qalbe Salim',
                      style: qalbeBnStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'قلب سليم',
                      style: qalbeArabicStyle(
                        color: const Color(0xFFFDE68A),
                        fontSize: 18,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Knowledge • Faith • Technology',
                  style: qalbeBnStyle(
                    color: const Color(0xFFBAE6FD),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hijri,
                  style: qalbeBnStyle(
                    color: const Color(0xFFCCFBF1),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                // Live 3-Language Switcher Pill
                ValueListenableBuilder<String>(
                  valueListenable: QalbeLocaleService.langNotifier,
                  builder: (_, lang, __) => Row(
                    children: [
                      _langChip('bn', 'বাংলা', lang == 'bn'),
                      const SizedBox(width: 6),
                      _langChip('en', 'English', lang == 'en'),
                      const SizedBox(width: 6),
                      _langChip('ar', 'العربية', lang == 'ar'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              children: [
                _item(
                  context,
                  icon: Icons.home_rounded,
                  color: QalbePalette.royalBlue,
                  title: QalbeLocaleService.t('nav_home'),
                  selected: currentTab == 0,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(0);
                  },
                ),
                _item(
                  context,
                  icon: Icons.menu_book_rounded,
                  color: QalbePalette.cyan,
                  title: 'কোরআন, হাদিস, ৯৯ নাম ও বিজ্ঞান',
                  selected: currentTab == 1,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(1);
                  },
                ),
                _item(
                  context,
                  icon: Icons.mosque_rounded,
                  color: QalbePalette.emerald,
                  title: 'নামাজ, তাসবিহ ও মাসনূন যিকির',
                  selected: currentTab == 2,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(2);
                  },
                ),
                _item(
                  context,
                  icon: Icons.explore_rounded,
                  color: QalbePalette.gold,
                  title: QalbeLocaleService.t('qibla_compass'),
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
                    );
                  },
                ),
                _item(
                  context,
                  icon: Icons.nights_stay_rounded,
                  color: QalbePalette.violet,
                  title: QalbeLocaleService.t('ramadan_mode'),
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RamadanCalendarScreen()),
                    );
                  },
                ),
                _item(
                  context,
                  icon: Icons.quiz_rounded,
                  color: QalbePalette.skyBlue,
                  title: QalbeLocaleService.t('islamic_quiz'),
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const IslamicQuizScreen()),
                    );
                  },
                ),
                _item(
                  context,
                  icon: Icons.bookmark_rounded,
                  color: const Color(0xFFE11D48),
                  title: QalbeLocaleService.t('bookmarks'),
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                    );
                  },
                ),
                _item(
                  context,
                  icon: Icons.school_rounded,
                  color: QalbePalette.emerald,
                  title: 'ইসলাম শিক্ষা, সন্তানের নাম ও পরিবার',
                  selected: currentTab == 3,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(3);
                  },
                ),
                _item(
                  context,
                  icon: Icons.person_rounded,
                  color: QalbePalette.sapphire,
                  title: 'প্রোফাইল, দোয়া, ডায়েরি ও লক',
                  selected: currentTab == 4,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(4);
                  },
                ),
                _item(
                  context,
                  icon: Icons.menu_book_rounded,
                  color: QalbePalette.royalBlue,
                  title: 'আল-কোরআন (১১৪ সূরা ও ১৮ নামাজ সূরা)',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SurahReaderScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.fingerprint_rounded,
                  color: QalbePalette.emerald,
                  title: 'ডিজিটাল তাসবিহ (পূর্ণাঙ্গ পেজ)',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const DigitalTasbihScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.wb_sunny_rounded,
                  color: QalbePalette.gold,
                  title: 'মুসলিম ডে ড্যাশবোর্ড',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MuslimDayScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.volunteer_activism_rounded,
                  color: const Color(0xFF059669),
                  title: 'দোয়া কুনুত ও মুনাজাত (১৮টি)',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MunajatDuasScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.public_rounded,
                  color: QalbePalette.cyan,
                  title: 'বিশ্ব শহর, টাইমজোন ও হিজরি',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.balance_rounded,
                  color: const Color(0xFF0E7490),
                  title: 'মাজহাব ও ফিকহ গাইড (৪ মাজহাব)',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MadhhabGuideScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.mosque_rounded,
                  color: QalbePalette.emerald,
                  title: 'নামাজ ও ওযু শিক্ষা গাইড',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NamazGuideScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.hourglass_bottom_rounded,
                  color: const Color(0xFFB45309),
                  title: 'জানাজার নামাজ ও কবর যিয়ারত',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const JanazahGuideScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.calculate_rounded,
                  color: QalbePalette.gold,
                  title: 'যাকাত ক্যালকুলেটর (২.৫%)',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ZakatCalculatorScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.auto_stories_rounded,
                  color: QalbePalette.violet,
                  title: 'নবী-রাসূল ও সাহাবীদের জীবনী',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const IslamicStoriesScreen()));
                  },
                ),
                _item(
                  context,
                  icon: Icons.shield_rounded,
                  color: const Color(0xFFE11D48),
                  title: 'জরুরি তাকওয়া শিল্ড',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaqwaShieldScreen(totalVictories: 0, onVictory: () {}),
                      ),
                    );
                  },
                ),
                const Divider(height: 20),
                _item(
                  context,
                  icon: Icons.notifications_active_rounded,
                  color: QalbePalette.royalBlue,
                  title: 'নামাজ ও যিকির নোটিফিকেশন',
                  selected: false,
                  onTap: () {
                    Navigator.pop(context);
                    showNotificationCenterSheet(context);
                  },
                ),
                SwitchListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  secondary: Icon(
                    soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                    color: soundEnabled ? QalbePalette.emerald : QalbePalette.lightMuted,
                  ),
                  title: Text('বাটন ক্লিক সাউন্ড', style: qalbeBnStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  value: soundEnabled,
                  onChanged: (_) => onToggleSound(),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, MediaQuery.of(context).padding.bottom + 12),
            child: Text(
              'v${QalbeBuildManifest.appVersion} · ১০০% অফলাইন · শূন্য ট্র্যাকিং',
              textAlign: TextAlign.center,
              style: qalbeBnStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _langChip(String code, String label, bool active) {
    return InkWell(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        QalbeLocaleService.setLang(code);
      },
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: qalbeBnStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: active ? QalbePalette.deepSapphire : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: ListTile(
        dense: true,
        selected: selected,
        selectedTileColor: color.withValues(alpha: isDark ? 0.20 : 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
        title: Text(
          title,
          style: qalbeBnStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
