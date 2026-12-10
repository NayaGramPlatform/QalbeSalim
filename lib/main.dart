import 'package:flutter/material.dart';
import 'screens/app_lock_screen.dart';
import 'screens/diary_dua_screen.dart';
import 'screens/family_sunnah_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/namaz_zikr_screen.dart';
import 'services/bookmark_service.dart';
import 'services/locale_service.dart';
import 'services/native_bridge.dart';
import 'theme/qalbe_theme.dart';
import 'widgets/notification_center_sheet.dart';
import 'widgets/qalbe_drawer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };
  WidgetsBinding.instance.platformDispatcher.onError = (Object error, StackTrace stack) {
    return true;
  };
  runApp(const QalbeSalimApp());
}

class QalbeSalimApp extends StatefulWidget {
  const QalbeSalimApp({super.key});

  @override
  State<QalbeSalimApp> createState() => _QalbeSalimAppState();
}

class _QalbeSalimAppState extends State<QalbeSalimApp> {
  ThemeMode _themeMode = ThemeMode.light;
  int _tab = 0;
  String? _pinHash;
  bool _locked = false;
  bool _soundEnabled = true;

  @override
  void initState() {
    super.initState();
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    final p = await QalbeNativeBridge.getPrefs();
    final dark = p.getBool('qalbe_dark_mode') ?? false;
    final hash = p.getString('qalbe_pin_hash');
    final soundOn = await QalbeNativeBridge.initSoundPref();
    await QalbeLocaleService.init();
    await QalbeBookmarkService.init();
    if (!mounted) return;
    setState(() {
      _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      _pinHash = hash;
      _locked = hash != null && hash.isNotEmpty;
      _soundEnabled = soundOn;
    });
  }

  Future<void> _toggleTheme() async {
    QalbeNativeBridge.playSound('toggle');
    final nextDark = _themeMode != ThemeMode.dark;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_dark_mode', nextDark);
    if (!mounted) return;
    setState(() => _themeMode = nextDark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> _toggleSound() async {
    final next = !_soundEnabled;
    await QalbeNativeBridge.setSoundEnabled(next);
    if (!mounted) return;
    setState(() => _soundEnabled = next);
  }

  void _selectTab(int idx) {
    if (idx == _tab) return;
    QalbeNativeBridge.playSound('click');
    setState(() => _tab = idx);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => MaterialApp(
        title: 'Qalbe Salim - ক্বালবে সালীম',
        debugShowCheckedModeBanner: false,
        theme: buildQalbeLightTheme(),
        darkTheme: buildQalbeDarkTheme(),
        themeMode: _themeMode,
        home: _locked && _pinHash != null
            ? AppLockScreen(
                pinHash: _pinHash!,
                onUnlocked: () {
                  QalbeNativeBridge.playSound('complete');
                  setState(() => _locked = false);
                },
              )
            : Builder(
                builder: (shellCtx) => Scaffold(
                  drawer: QalbeDrawer(
                    currentTab: _tab,
                    isDark: isDark,
                    soundEnabled: _soundEnabled,
                    onSelectTab: _selectTab,
                    onToggleTheme: _toggleTheme,
                    onToggleSound: _toggleSound,
                  ),
                  appBar: AppBar(
                    elevation: 0,
                    scrolledUnderElevation: 0.5,
                    backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
                    leading: IconButton(
                      tooltip: 'মেনু',
                      onPressed: () {
                        QalbeNativeBridge.playSound('click');
                        Scaffold.of(shellCtx).openDrawer();
                      },
                      icon: Icon(
                        Icons.menu_rounded,
                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                      ),
                    ),
                    titleSpacing: 0,
                    title: Row(
                      children: [
                        ClipOval(
                          child: Image.asset(
                            'assets/images/qalbe_salim_logo.png',
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                QalbeLocaleService.t('app_title'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: qalbeBnStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? Colors.white : QalbePalette.deepSapphire,
                                ),
                              ),
                              Text(
                                QalbeLocaleService.t('tagline'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: qalbeBnStyle(
                                  fontSize: 9.8,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      IconButton(
                        onPressed: () {
                          QalbeNativeBridge.playSound('click');
                          showNotificationCenterSheet(shellCtx);
                        },
                        tooltip: 'নামাজ ও যিকির নোটিফিকেশন',
                        icon: Icon(
                          Icons.notifications_active_outlined,
                          color: isDark ? QalbePalette.softGold : QalbePalette.gold,
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleSound,
                        tooltip: _soundEnabled ? 'ক্লিক সাউন্ড বন্ধ করুন' : 'ক্লিক সাউন্ড চালু করুন',
                        icon: Icon(
                          _soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                          color: _soundEnabled
                              ? (isDark ? const Color(0xFF6EE7B7) : QalbePalette.emerald)
                              : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleTheme,
                        tooltip: isDark ? 'লাইট মোড' : 'ডার্ক মোড',
                        icon: Icon(
                          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                        ),
                      ),
                    ],
                  ),
                  body: IndexedStack(
                    index: _tab,
                    children: [
                      HomeScreen(onJumpTab: _selectTab),
                      const LibraryScreen(),
                      const NamazZikrScreen(),
                      const FamilySunnahScreen(),
                      DiaryDuaScreen(onLockUpdated: _initPrefs),
                    ],
                  ),
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _tab,
                    onDestinationSelected: _selectTab,
                    height: 66,
                    backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
                    indicatorColor: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.14),
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: const Icon(Icons.home_rounded, color: QalbePalette.royalBlue),
                        label: QalbeLocaleService.t('nav_home'),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.menu_book_outlined),
                        selectedIcon: const Icon(Icons.menu_book_rounded, color: QalbePalette.cyan),
                        label: QalbeLocaleService.t('nav_quran'),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.mosque_outlined),
                        selectedIcon: const Icon(Icons.mosque_rounded, color: QalbePalette.emerald),
                        label: QalbeLocaleService.t('nav_prayer'),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.school_outlined),
                        selectedIcon: const Icon(Icons.school_rounded, color: QalbePalette.violet),
                        label: QalbeLocaleService.t('nav_learn'),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.person_outline_rounded),
                        selectedIcon: const Icon(Icons.person_rounded, color: QalbePalette.royalBlue),
                        label: QalbeLocaleService.t('nav_profile'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
