import 'package:flutter/material.dart';
import 'screens/app_lock_screen.dart';
import 'screens/diary_dua_screen.dart';
import 'screens/family_sunnah_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/namaz_zikr_screen.dart';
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
    return MaterialApp(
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
                      color: isDark ? Colors.white : QalbePalette.sapphire,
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ক্বালবে সালীম',
                            style: qalbeBnStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : QalbePalette.sapphire,
                            ),
                          ),
                          Text(
                            'প্রশান্ত হৃদয়ের অফলাইন সঙ্গী',
                            style: qalbeBnStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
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
                        color: isDark ? const Color(0xFF67E8F9) : QalbePalette.royalBlue,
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
                  indicatorColor: QalbePalette.emerald.withValues(alpha: isDark ? 0.24 : 0.14),
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded, color: QalbePalette.emerald),
                      label: 'হোম',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book_rounded, color: QalbePalette.emerald),
                      label: 'কোরআন',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.nights_stay_outlined),
                      selectedIcon: Icon(Icons.nights_stay_rounded, color: QalbePalette.emerald),
                      label: 'নামাজ',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.favorite_border_rounded),
                      selectedIcon: Icon(Icons.favorite_rounded, color: QalbePalette.emerald),
                      label: 'পরিবার',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.lock_outline_rounded),
                      selectedIcon: Icon(Icons.lock_rounded, color: QalbePalette.emerald),
                      label: 'ডায়েরি',
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
