import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/app_lock_screen.dart';
import 'screens/diary_dua_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/namaz_zikr_screen.dart';
import 'theme/qalbe_theme.dart';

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

  @override
  void initState() {
    super.initState();
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    final p = await SharedPreferences.getInstance();
    final dark = p.getBool('qalbe_dark_mode') ?? false;
    final hash = p.getString('qalbe_pin_hash');
    if (!mounted) return;
    setState(() {
      _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      _pinHash = hash;
      _locked = hash != null && hash.isNotEmpty;
    });
  }

  Future<void> _toggleTheme() async {
    final nextDark = _themeMode != ThemeMode.dark;
    final p = await SharedPreferences.getInstance();
    await p.setBool('qalbe_dark_mode', nextDark);
    setState(() => _themeMode = nextDark ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qalbe Salim - ক্বালবে সালীম',
      debugShowCheckedModeBanner: false,
      theme: buildQalbeLightTheme(),
      darkTheme: buildQalbeDarkTheme(),
      themeMode: _themeMode,
      home: _locked && _pinHash != null
          ? AppLockScreen(
              pinHash: _pinHash!,
              onUnlocked: () => setState(() => _locked = false),
            )
          : Scaffold(
              appBar: AppBar(
                elevation: 0,
                backgroundColor: _themeMode == ThemeMode.dark
                    ? QalbePalette.darkCard
                    : Colors.white,
                title: Row(
                  children: [
                    Image.asset(
                      'assets/images/qalbe_salim_logo.png',
                      width: 34,
                      height: 34,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'ক্বালবে সালীম',
                      style: qalbeBnStyle(
                        fontWeight: FontWeight.w700,
                        color: _themeMode == ThemeMode.dark
                            ? Colors.white
                            : QalbePalette.sapphire,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: _toggleTheme,
                    icon: Icon(
                      _themeMode == ThemeMode.dark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: _themeMode == ThemeMode.dark
                          ? const Color(0xFF67E8F9)
                          : QalbePalette.royalBlue,
                    ),
                  ),
                ],
              ),
              body: IndexedStack(
                index: _tab,
                children: [
                  HomeScreen(onJumpTab: (idx) => setState(() => _tab = idx)),
                  const LibraryScreen(),
                  const NamazZikrScreen(),
                  DiaryDuaScreen(onLockUpdated: _initPrefs),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (idx) => setState(() => _tab = idx),
                backgroundColor: _themeMode == ThemeMode.dark
                    ? QalbePalette.darkCard
                    : Colors.white,
                indicatorColor: const Color(0x220891B2),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home_rounded), label: 'হোম'),
                  NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'কোরআন ও হাদিস'),
                  NavigationDestination(icon: Icon(Icons.nights_stay_rounded), label: 'নামাজ ও তাসবিহ'),
                  NavigationDestination(icon: Icon(Icons.lock_rounded), label: 'ডায়েরি ও দোয়া'),
                ],
              ),
            ),
    );
  }
}
