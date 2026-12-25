import 'package:flutter/material.dart';
import '../data/content_manifest.dart';
import '../screens/bookmarks_screen.dart';
import '../screens/digital_tasbih_screen.dart';
import '../screens/islamic_quiz_screen.dart';
import '../screens/islamic_stories_screen.dart';
import '../screens/janazah_guide_screen.dart';
import '../screens/azan_library_screen.dart';
import '../screens/language_selector_screen.dart';
import '../screens/privacy_transparency_screen.dart';
import '../screens/settings_center_screen.dart';
import '../screens/madhhab_guide_screen.dart';
import '../screens/munajat_duas_screen.dart';
import '../screens/muslim_day_screen.dart';
import '../screens/namaz_guide_screen.dart';
import '../screens/qibla_compass_screen.dart';
import '../screens/quran_audio_player_screen.dart';
import '../screens/ramadan_calendar_screen.dart';
import '../screens/surah_reader_screen.dart';
import '../screens/taqwa_shield_screen.dart';
import '../screens/world_prayer_settings_screen.dart';
import '../screens/zakat_calculator_screen.dart';
import '../screens/islamic_calendar_days_screen.dart';
import '../screens/qurbani_fitrah_screen.dart';
import '../screens/roza_masala_screen.dart';
import '../screens/all_features_hub_screen.dart';
import '../screens/youth_guidance_screen.dart';
import '../screens/akhirah_journey_screen.dart';
import '../screens/islamic_knowledge_hub_screen.dart';
import '../screens/qs_documentary_screen.dart';
import '../screens/library_screen.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import 'islamic_pattern.dart';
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
    final hijri = computeHijriDateBn(DateTime.now());
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, lang, __) => Drawer(
        backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
        child: Column(
          children: [
            ClipRect(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
                  ),
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: AnimatedIslamicPatternOverlay(color: Color(0x44FFFFFF), duration: Duration(seconds: 24)),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(18, MediaQuery.of(context).padding.top + 18, 18, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2.2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.90),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.18),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/qalbe_salim_logo.png',
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.t('app_title'),
                              style: qalbeBnStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'قلب سليم',
                              style: qalbeArabicStyle(
                                color: const Color(0xFFA5F3FC),
                                fontSize: 18,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    QalbeLocaleService.t('tagline'),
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
                          const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(
                          color: isDark ? const Color(0x2CFFFFFF) : const Color(0x120284C7),
                        ),
                      ),
                    ),
                  ),
                  ListView(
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
                    icon: Icons.auto_stories_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.t('quran_114_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SurahReaderScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.headphones_rounded,
                    color: QalbePalette.cyan,
                    title: QalbeLocaleService.t('quran_audio_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranAudioPlayerScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.mosque_rounded,
                    color: QalbePalette.cyan,
                    title: QalbeLocaleService.t('azan_library_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AzanLibraryScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.settings_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.t('settings_center_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlatformSettingsCenterScreen(
                            isDarkMode: isDark,
                            onToggleTheme: onToggleTheme,
                          ),
                        ),
                      );
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.verified_user_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.t('privacy_center_short'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyTransparencyScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.fingerprint_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.t('tasbih_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const DigitalTasbihScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.public_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.t('world_prayer_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.explore_rounded,
                    color: QalbePalette.cyan,
                    title: QalbeLocaleService.t('qibla_compass'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const QiblaCompassScreen()));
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
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const RamadanCalendarScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.balance_rounded,
                    color: const Color(0xFF0E7490),
                    title: QalbeLocaleService.t('madhhab_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const MadhhabGuideScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.quiz_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.t('islamic_quiz'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const IslamicQuizScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.wb_sunny_rounded,
                    color: QalbePalette.cyan,
                    title: QalbeLocaleService.t('muslim_day_title'),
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
                    color: QalbePalette.violet,
                    title: QalbeLocaleService.t('munajat_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const MunajatDuasScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.mosque_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.t('namaz_guide_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const NamazGuideScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.auto_awesome_rounded,
                    color: QalbePalette.deepSapphire,
                    title: QalbeLocaleService.t('janazah_title'),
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
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.t('zakat_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ZakatCalculatorScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.psychology_alt_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.tr('যৌবন, চরিত্র ও প্রশ্নোত্তর', 'Youth Guidance & Q&A'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const YouthGuidanceScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.grid_view_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.tr('সব ফিচার ও টুলস', 'All Features Hub'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AllFeaturesHubScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.nights_stay_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.tr('রোজার মাসআলা', 'Fasting Rules'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const RozaMasalaScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.card_giftcard_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.tr('কুরবানি ও ফিতরা', 'Qurbani & Fitrah'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const QurbaniFitrahScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.calendar_month_rounded,
                    color: QalbePalette.cyan,
                    title: QalbeLocaleService.tr('৩-ক্যালেন্ডার (ইংরেজি · হিজরি · বাংলা)', '3-in-1 Calendar'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ThreeInOneCalendarScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.event_available_rounded,
                    color: QalbePalette.violet,
                    title: QalbeLocaleService.tr('ইসলামিক দিন ও কাউন্টডাউন', 'Islamic Days Countdown'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const IslamicDaysScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.flight_takeoff_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.tr('হজ ও উমরাহ গাইড', 'Hajj & Umrah Guide'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const HajjUmrahGuideScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.auto_stories_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.tr('পরকালের যাত্রা (৭ অধ্যায়)', 'Akhirah Journey (7)'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AkhirahJourneyScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.library_books_rounded,
                    color: QalbePalette.emerald,
                    title: QalbeLocaleService.tr('ইসলামিক জ্ঞান-লাইব্রেরি', 'Islamic Knowledge Hub'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const IslamicKnowledgeHubScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.auto_stories_rounded,
                    color: QalbePalette.gold,
                    title: QalbeLocaleService.t('qs_doc_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const QsDocumentaryScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.menu_book_rounded,
                    color: QalbePalette.cyan,
                    title: QalbeLocaleService.tr('সহীহ হাদিস সংকলন', 'Sahih Hadith Library'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen(initialTab: 2)));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.auto_awesome_rounded,
                    color: QalbePalette.violet,
                    title: QalbeLocaleService.tr('আল্লাহর ৯৯ নাম', '99 Names of Allah'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen(initialTab: 3)));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.hourglass_bottom_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.tr('আখিরাত ও জানাজা খুতবা', 'Akhirah & Janazah Khutbahs'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen(initialTab: 4)));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.history_edu_rounded,
                    color: QalbePalette.violet,
                    title: QalbeLocaleService.t('stories_title'),
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const IslamicStoriesScreen()));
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
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.shield_rounded,
                    color: const Color(0xFFE11D48),
                    title: QalbeLocaleService.t('taqwa_shield_title'),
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
                    icon: Icons.translate_rounded,
                    color: QalbePalette.cyan,
                    title: '${QalbeLocaleService.t('language_title')} · ${QalbeLocaleService.currentMeta.nativeName}',
                    selected: false,
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSelectorScreen()));
                    },
                  ),
                  _item(
                    context,
                    icon: Icons.notifications_active_rounded,
                    color: QalbePalette.royalBlue,
                    title: QalbeLocaleService.t('notifications'),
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
                    title: Text(
                      soundEnabled
                          ? QalbeLocaleService.t('sound_on')
                          : QalbeLocaleService.t('sound_off'),
                      style: qalbeBnStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    value: soundEnabled,
                    onChanged: (_) => onToggleSound(),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F2438) : const Color(0xFFF1F7FD),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? QalbePalette.darkBorder : const Color(0xFFD5E6F5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                          size: 20,
                          color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                QalbeLocaleService.tr('থিম মোড', 'Theme'),
                                style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12.8),
                              ),
                              Text(
                                isDark
                                    ? QalbeLocaleService.t('dark_mode')
                                    : QalbeLocaleService.t('light_mode'),
                                style: qalbeBnStyle(
                                  fontSize: 10.6,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (isDark) {
                              QalbeNativeBridge.playSound('toggle');
                              onToggleTheme();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: !isDark ? QalbePalette.primaryBtnGradient : null,
                              color: !isDark ? null : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              QalbeLocaleService.tr('লাইট', 'Light'),
                              style: qalbeBnStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w800,
                                color: !isDark ? Colors.white : QalbePalette.darkMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            if (!isDark) {
                              QalbeNativeBridge.playSound('toggle');
                              onToggleTheme();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: isDark ? QalbePalette.violetBtnGradient : null,
                              color: isDark ? null : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              QalbeLocaleService.tr('ডার্ক', 'Dark'),
                              style: qalbeBnStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : QalbePalette.lightMuted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 6, 16, MediaQuery.of(context).padding.bottom + 12),
              child: Text(
                'v${QalbeBuildManifest.appVersion} · ${QalbeLocaleService.t('privacy_banner')}',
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
