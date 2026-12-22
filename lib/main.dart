import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/madhhab_library.dart';
import 'screens/app_lock_screen.dart';
import 'screens/diary_dua_screen.dart';
import 'screens/family_sunnah_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_center_screen.dart';
import 'screens/library_screen.dart';
import 'screens/namaz_zikr_screen.dart';
import 'screens/quran_audio_player_screen.dart';
import 'screens/reminder_detail_screen.dart';
import 'services/bookmark_service.dart';
import 'services/global_prayer_service.dart';
import 'services/locale_service.dart';
import 'services/native_bridge.dart';
import 'services/azan_manager_service.dart';
import 'services/reminder_manager_service.dart';
import 'services/quran_audio_service.dart';
import 'services/tajweed_engine.dart';
import 'theme/qalbe_theme.dart';
import 'widgets/notification_center_sheet.dart';
import 'widgets/islamic_pattern.dart';
import 'widgets/qalbe_drawer.dart';
import 'widgets/qalbe_splash.dart';
import 'widgets/quran_mini_player.dart';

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
  bool _showThemeToggleInHeader = false;
  Timer? _topRightToggleTimer;
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    _initPrefs();
    _notifSub = QalbeNativeBridge.notificationTapStream().listen(_handleNotificationTap);
    _topRightToggleTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (!mounted) return;
      setState(() => _showThemeToggleInHeader = !_showThemeToggleInHeader);
    });
  }

  @override
  void dispose() {
    _topRightToggleTimer?.cancel();
    _notifSub?.cancel();
    QalbeLocaleService.langNotifier.removeListener(_syncHomeWidget);
    GlobalPrayerService.notifier.removeListener(_syncHomeWidget);
    super.dispose();
  }

  Future<void> _syncHomeWidget() async {
    try {
      final now = DateTime.now();
      final local = GlobalPrayerService.cityNow(now);
      final sched = computeFullDaySchedule(local);
      final next = computeNextPrayer(now);
      await QalbeNativeBridge.syncHomeWidget(
        brand: QalbeLocaleService.t('app_title'),
        subtitle: '${GlobalPrayerService.currentCity.displayName} · ${computeHijriDateBn(local)}',
        nextLabel: QalbeLocaleService.t('next_prayer'),
        nextName: next.localizedName,
        nextTime: next.timeStr,
        fajrL: sched.fajr.localizedName,
        fajrT: sched.fajr.formatted12hBn,
        dhuhrL: sched.dhuhr.localizedName,
        dhuhrT: sched.dhuhr.formatted12hBn,
        asrL: sched.asr.localizedName,
        asrT: sched.asr.formatted12hBn,
        maghribL: sched.maghrib.localizedName,
        maghribT: sched.maghrib.formatted12hBn,
        ishaL: sched.isha.localizedName,
        ishaT: sched.isha.formatted12hBn,
      );
    } catch (_) {}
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
    await QalbePlatformPrefs.init();
    await QuranAudioService.init();
    await AzanManagerService.init();
    unawaited(AzanManagerService.syncAllPrayerAlarms());
    await ReminderManagerService.init();
    QalbeLocaleService.langNotifier.addListener(_syncHomeWidget);
    GlobalPrayerService.notifier.addListener(_syncHomeWidget);
    unawaited(_syncHomeWidget());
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
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: isDark ? const Color(0xFF071525) : const Color(0xFFF0F9FF),
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    );
    SystemChrome.setSystemUIOverlayStyle(overlayStyle);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => ValueListenableBuilder<int>(
        valueListenable: QalbePlatformPrefs.notifier,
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
                onFinished: () {
                  if (!mounted) return;
                  setState(() => _showSplash = false);
                  if (!_locked) _flushQueuedNotification();
                },
              )
            : (_locked && _pinHash != null
                ? AppLockScreen(
                    pinHash: _pinHash!,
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
                        extendBody: true,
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
                              Container(
                                width: 42,
                                height: 42,
                                padding: const EdgeInsets.all(2.2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF0284C7), Color(0xFF06B6D4), Color(0xFF059669)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: QalbePalette.cyan.withValues(alpha: isDark ? 0.36 : 0.24),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/qalbe_salim_logo.png',
                                    width: 38,
                                    height: 38,
                                    fit: BoxFit.cover,
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ShaderMask(
                                      blendMode: BlendMode.srcIn,
                                      shaderCallback: (bounds) => LinearGradient(
                                        colors: isDark
                                            ? const [Color(0xFFFFFFFF), Color(0xFF67E8F9), Color(0xFF6EE7B7)]
                                            : const [Color(0xFF0369A1), Color(0xFF0284C7), Color(0xFF059669)],
                                      ).createShader(bounds),
                                      child: Text(
                                        QalbeLocaleService.t('app_title'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: qalbeBnStyle(
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          letterSpacing: 0.2,
                                        ),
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
                                showNotificationCenterSheet(shellCtx);
                              },
                              tooltip: QalbeLocaleService.t('notifications'),
                              icon: Icon(
                                Icons.notifications_active_outlined,
                                color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Tooltip(
                                message: _showThemeToggleInHeader
                                    ? (isDark
                                        ? QalbeLocaleService.tr('লাইট মোড চালু করুন', 'Switch to Light Mode')
                                        : QalbeLocaleService.tr('ডার্ক মোড চালু করুন', 'Switch to Dark Mode'))
                                    : QalbeLocaleService.t('settings_center_title'),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () {
                                    if (_showThemeToggleInHeader) {
                                      unawaited(_toggleTheme());
                                    } else {
                                      QalbeNativeBridge.playSound('click');
                                      Navigator.push(
                                        shellCtx,
                                        MaterialPageRoute(
                                          builder: (_) => PlatformSettingsCenterScreen(
                                            isDarkMode: isDark,
                                            onToggleTheme: _toggleTheme,
                                            onOpenSecurityTab: () => _selectTab(4),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 380),
                                    curve: Curves.easeOutCubic,
                                    width: 40,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      gradient: _showThemeToggleInHeader
                                          ? (isDark
                                              ? const LinearGradient(
                                                  colors: [Color(0xFFF59E0B), Color(0xFF0284C7)],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                )
                                              : const LinearGradient(
                                                  colors: [Color(0xFF0D47A1), Color(0xFF312E81)],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                ))
                                          : QalbePalette.primaryBtnGradient,
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (_showThemeToggleInHeader && isDark
                                                  ? const Color(0xFFF59E0B)
                                                  : const Color(0xFF0284C7))
                                              .withValues(alpha: 0.32),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 420),
                                        transitionBuilder: (child, anim) => ScaleTransition(
                                          scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
                                          child: FadeTransition(opacity: anim, child: child),
                                        ),
                                        child: Icon(
                                          _showThemeToggleInHeader
                                              ? (isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded)
                                              : Icons.settings_rounded,
                                          key: ValueKey<String>(
                                            _showThemeToggleInHeader
                                                ? (isDark ? 'hdr_sun' : 'hdr_moon')
                                                : 'hdr_gear',
                                          ),
                                          size: 19,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        body: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 760),
                            child: IndexedStack(
                              key: ValueKey<String>('qalbe_tabs_${QalbeLocaleService.current}'),
                              index: _tab,
                              children: [
                                HomeScreen(onJumpTab: _selectTab),
                                const LibraryScreen(quranOnly: true),
                                NamazZikrScreen(),
                                FamilySunnahScreen(),
                                DiaryDuaScreen(onLockUpdated: _initPrefs),
                              ],
                            ),
                          ),
                        ),
                        bottomNavigationBar: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isDark
                                  ? [
                                      const Color(0x00071525),
                                      const Color(0xC8071525),
                                      const Color(0xF5071525),
                                    ]
                                  : [
                                      const Color(0x00F0F9FF),
                                      const Color(0xD8E0F2FE),
                                      const Color(0xFAF0F9FF),
                                    ],
                            ),
                          ),
                          child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const QalbeFloatingAudioBar(),
                            SafeArea(
                              top: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: isDark
                                        ? const LinearGradient(
                                            colors: [Color(0xF20D2238), Color(0xF2092038)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : const LinearGradient(
                                            colors: [Color(0xFCFFFFFF), Color(0xFCF0F9FF)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF38BDF8).withValues(alpha: 0.36)
                                          : const Color(0xFF0284C7).withValues(alpha: 0.24),
                                      width: 1.15,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isDark
                                            ? Colors.black.withValues(alpha: 0.50)
                                            : const Color(0xFF0D47A1).withValues(alpha: 0.16),
                                        blurRadius: 22,
                                        offset: const Offset(0, 7),
                                      ),
                                      BoxShadow(
                                        color: const Color(0xFF0284C7).withValues(alpha: isDark ? 0.14 : 0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: AnimatedIslamicPatternOverlay(
                                              color: isDark
                                                  ? const Color(0x2438BDF8)
                                                  : const Color(0x180284C7),
                                              duration: const Duration(seconds: 34),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                                          child: Row(
                                    children: [
                                      _buildNavDockItem(
                                        index: 0,
                                        icon: Icons.home_outlined,
                                        activeIcon: Icons.home_rounded,
                                        label: QalbeLocaleService.t('nav_home'),
                                        color: QalbePalette.royalBlue,
                                        gradient: QalbePalette.primaryBtnGradient,
                                        isDark: isDark,
                                      ),
                                      _buildNavDockItem(
                                        index: 1,
                                        icon: Icons.menu_book_outlined,
                                        activeIcon: Icons.menu_book_rounded,
                                        label: QalbeLocaleService.t('nav_quran'),
                                        color: QalbePalette.cyan,
                                        gradient: QalbePalette.sapphireGradient,
                                        isDark: isDark,
                                      ),
                                      _buildNavDockItem(
                                        index: 2,
                                        icon: Icons.mosque_outlined,
                                        activeIcon: Icons.mosque_rounded,
                                        label: QalbeLocaleService.t('nav_prayer'),
                                        color: QalbePalette.emerald,
                                        gradient: QalbePalette.emeraldGradient,
                                        isDark: isDark,
                                      ),
                                      _buildNavDockItem(
                                        index: 3,
                                        icon: Icons.favorite_outline_rounded,
                                        activeIcon: Icons.favorite_rounded,
                                        label: QalbeLocaleService.t('nav_learn'),
                                        color: QalbePalette.violet,
                                        gradient: QalbePalette.violetBtnGradient,
                                        isDark: isDark,
                                      ),
                                      _buildNavDockItem(
                                        index: 4,
                                        icon: Icons.person_outline_rounded,
                                        activeIcon: Icons.person_rounded,
                                        label: QalbeLocaleService.t('nav_profile'),
                                        color: const Color(0xFF2563EB),
                                        gradient: QalbePalette.primaryBtnGradient,
                                        isDark: isDark,
                                      ),
                                    ],
                                  ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        ),
                      ),
                    ),
                  )),
      ),
      ),
      ),
    );
  }

  Widget _buildNavDockItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Color color,
    required LinearGradient gradient,
    required bool isDark,
  }) {
    final active = _tab == index;
    final activeTint = isDark ? (Color.lerp(color, Colors.white, 0.42) ?? Colors.white) : color;
    final inactiveTint = isDark
        ? (Color.lerp(color, Colors.white, 0.30) ?? color)
        : color.withValues(alpha: 0.88);
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => _selectTab(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            decoration: BoxDecoration(
              gradient: active
                  ? LinearGradient(
                      colors: isDark
                          ? [
                              color.withValues(alpha: 0.34),
                              color.withValues(alpha: 0.18),
                            ]
                          : [
                              color.withValues(alpha: 0.16),
                              color.withValues(alpha: 0.08),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(999),
              border: active
                  ? Border.all(
                      color: color.withValues(alpha: isDark ? 0.52 : 0.30),
                      width: 1.0,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  active ? activeIcon : icon,
                  size: active ? 23 : 21.5,
                  color: active ? activeTint : inactiveTint,
                ),
                const SizedBox(height: 2.5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: qalbeBnStyle(
                      fontSize: active ? 11.2 : 10.6,
                      fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                      color: active ? activeTint : inactiveTint,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
