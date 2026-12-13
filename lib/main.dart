import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/madhhab_library.dart';
import 'screens/app_lock_screen.dart';
import 'screens/diary_dua_screen.dart';
import 'screens/family_sunnah_screen.dart';
import 'screens/home_screen.dart';
import 'screens/language_selector_screen.dart';
import 'screens/library_screen.dart';
import 'screens/namaz_zikr_screen.dart';
import 'screens/quran_audio_player_screen.dart';
import 'screens/reminder_detail_screen.dart';
import 'services/bookmark_service.dart';
import 'services/global_prayer_service.dart';
import 'services/locale_service.dart';
import 'services/native_bridge.dart';
import 'services/quran_audio_service.dart';
import 'services/tajweed_engine.dart';
import 'theme/qalbe_theme.dart';
import 'widgets/notification_center_sheet.dart';
import 'widgets/qalbe_drawer.dart';
import 'widgets/qalbe_splash.dart';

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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final List<int> _tabHistory = <int>[0];
  StreamSubscription<QalbeNotificationPayload>? _notifSub;
  QalbeNotificationPayload? _queuedNotification;

  ThemeMode _themeMode = ThemeMode.light;
  int _tab = 0;
  String? _pinHash;
  bool _locked = false;
  bool _soundEnabled = true;
  bool _showSplash = true;
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    _initPrefs();
    _notifSub = QalbeNativeBridge.notificationTapStream().listen(_handleNotificationTap);
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  Future<void> _initPrefs() async {
    final p = await QalbeNativeBridge.getPrefs();
    final dark = p.getBool('qalbe_dark_mode') ?? false;
    final hash = p.getString('qalbe_pin_hash');
    final soundOn = await QalbeNativeBridge.initSoundPref();
    await QalbeLocaleService.init();
    await QalbeBookmarkService.init();
    await QalbeReadingPrefs.init();
    await GlobalPrayerService.init();
    await QalbeMadhhabService.init();
    await QuranAudioService.init();
    final initialNotif = await QalbeNativeBridge.getInitialNotificationPayload();
    if (!mounted) return;
    setState(() {
      _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      _pinHash = hash;
      _locked = hash != null && hash.isNotEmpty;
      _soundEnabled = soundOn;
      if (initialNotif != null) {
        _queuedNotification = initialNotif;
      }
    });
    if (initialNotif != null && !_showSplash && !_locked) {
      _flushQueuedNotification();
    }
  }

  void _handleNotificationTap(QalbeNotificationPayload payload) {
    if (_showSplash || _locked) {
      _queuedNotification = payload;
      return;
    }
    _openNotificationDestination(payload);
  }

  void _flushQueuedNotification() {
    final p = _queuedNotification;
    if (p == null) return;
    _queuedNotification = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openNotificationDestination(p);
    });
  }

  void _openNotificationDestination(QalbeNotificationPayload payload) {
    final nav = _navKey.currentState;
    if (nav == null) {
      _queuedNotification = payload;
      return;
    }
    if (payload.route == 'audio_player') {
      nav.push(MaterialPageRoute(builder: (_) => const QuranAudioPlayerScreen()));
    } else {
      nav.push(MaterialPageRoute(builder: (_) => ReminderDetailScreen(payload: payload)));
    }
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
    setState(() {
      _tabHistory.remove(idx);
      _tabHistory.add(idx);
      if (_tabHistory.length > 8) {
        _tabHistory.removeAt(0);
      }
      _tab = idx;
    });
  }

  void _handleRootBack() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
      return;
    }
    if (_tabHistory.length > 1) {
      QalbeNativeBridge.playSound('click');
      setState(() {
        _tabHistory.removeLast();
        _tab = _tabHistory.last;
      });
      return;
    }
    if (_tab != 0) {
      QalbeNativeBridge.playSound('click');
      setState(() {
        _tab = 0;
        _tabHistory
          ..clear()
          ..add(0);
      });
      return;
    }
    final now = DateTime.now();
    if (_lastBackPress == null || now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      _messengerKey.currentState?.hideCurrentSnackBar();
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: QalbePalette.deepSapphire,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          content: Text(
            QalbeLocaleService.t('back_exit_hint'),
            style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
      );
      return;
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => MaterialApp(
        title: QalbeLocaleService.t('app_title'),
        navigatorKey: _navKey,
        scaffoldMessengerKey: _messengerKey,
        debugShowCheckedModeBanner: false,
        theme: buildQalbeLightTheme(),
        darkTheme: buildQalbeDarkTheme(),
        themeMode: _themeMode,
        builder: (ctx, child) => Directionality(
          textDirection: QalbeLocaleService.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        ),
        home: _showSplash
            ? QalbeSplashScreen(
                onDone: () {
                  if (!mounted) return;
                  setState(() => _showSplash = false);
                  if (!_locked) _flushQueuedNotification();
                },
              )
            : (_locked && _pinHash != null
                ? AppLockScreen(
                    expectedPinHash: _pinHash!,
                    onUnlocked: () {
                      setState(() => _locked = false);
                      _flushQueuedNotification();
                    },
                  )
                : PopScope(
                    canPop: false,
                    onPopInvokedWithResult: (didPop, _) {
                      if (!didPop) {
                        _handleRootBack();
                      }
                    },
                    child: Builder(
                      builder: (shellCtx) => Scaffold(
                        key: _scaffoldKey,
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
                            tooltip: QalbeLocaleService.tr('মেনু', 'Menu'),
                            onPressed: () {
                              QalbeNativeBridge.playSound('click');
                              _scaffoldKey.currentState?.openDrawer();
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
                                  width: 34,
                                  height: 34,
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
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        QalbeLocaleService.t('tagline'),
                                        maxLines: 1,
                                        style: qalbeBnStyle(
                                          fontSize: 9.6,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                                        ),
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
                                Navigator.push(
                                  shellCtx,
                                  MaterialPageRoute(builder: (_) => const LanguageSelectorScreen()),
                                );
                              },
                              tooltip: QalbeLocaleService.t('language_title'),
                              icon: Icon(
                                Icons.translate_rounded,
                                size: 21,
                                color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                QalbeNativeBridge.playSound('click');
                                showNotificationCenterSheet(shellCtx);
                              },
                              tooltip: QalbeLocaleService.t('notifications'),
                              icon: Icon(
                                Icons.notifications_active_outlined,
                                color: isDark ? QalbePalette.softGold : QalbePalette.gold,
                              ),
                            ),
                            IconButton(
                              onPressed: _toggleSound,
                              tooltip: _soundEnabled
                                  ? QalbeLocaleService.t('sound_on')
                                  : QalbeLocaleService.t('sound_off'),
                              icon: Icon(
                                _soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                                color: _soundEnabled
                                    ? (isDark ? const Color(0xFF6EE7B7) : QalbePalette.emerald)
                                    : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                              ),
                            ),
                            IconButton(
                              onPressed: _toggleTheme,
                              tooltip: isDark
                                  ? QalbeLocaleService.t('light_mode')
                                  : QalbeLocaleService.t('dark_mode'),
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
                  )),
      ),
    );
  }
}
