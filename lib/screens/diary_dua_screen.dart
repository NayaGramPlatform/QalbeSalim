import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/content_manifest.dart';
import '../data/offline_library.dart';
import '../services/native_bridge.dart';
import '../services/bookmark_service.dart';
import '../services/locale_service.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'azan_library_screen.dart';
import 'bookmarks_screen.dart';
import 'language_selector_screen.dart';
import 'privacy_transparency_screen.dart';
import 'about_qalbe_salim_screen.dart';
import 'smart_reminder_center_screen.dart';

class DiaryDuaScreen extends StatefulWidget {
  final VoidCallback onLockUpdated;
  const DiaryDuaScreen({super.key, required this.onLockUpdated});

  @override
  State<DiaryDuaScreen> createState() => _DiaryDuaScreenState();
}

class _DiaryDuaScreenState extends State<DiaryDuaScreen> {
  int _tab = 0;
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  List<Map<String, String>> _entries = [];
  bool _hasPin = false;
  bool _screenSecure = false;
  String _pinMsg = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('qalbe_diary_json');
    List<Map<String, String>> list = <Map<String, String>>[];
    if (raw != null && raw.isNotEmpty) {
      try {
        list = (jsonDecode(raw) as List)
            .whereType<Map>()
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')))
            .toList();
      } catch (_) {
        list = <Map<String, String>>[];
      }
    }
    final secure = p.getBool('qalbe_screen_secure') ?? false;
    if (secure) {
      await QalbeNativeBridge.setScreenSecure(true);
    }
    if (!mounted) return;
    setState(() {
      _entries = list;
      _hasPin = (p.getString('qalbe_pin_hash') ?? '').isNotEmpty;
      _screenSecure = secure;
    });
  }

  Future<void> _saveEntry() async {
    final body = _bodyCtrl.text.trim();
    if (body.isEmpty) return;
    QalbeNativeBridge.vibrate('tasbih_tick');
    final now = DateTime.now();
    final entry = {
      'id': '${now.millisecondsSinceEpoch}',
      'date': '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
      'title': _titleCtrl.text.trim().isEmpty ? QalbeLocaleService.tr('আজকের মনের কথা', 'Today\'s Reflection') : _titleCtrl.text.trim(),
      'body': body,
    };
    final updated = [entry, ..._entries];
    final p = await SharedPreferences.getInstance();
    await p.setString('qalbe_diary_json', jsonEncode(updated));
    _titleCtrl.clear();
    QalbeNativeBridge.playSound('complete');
    _bodyCtrl.clear();
    if (!mounted) return;
    setState(() => _entries = updated);
  }

  Future<void> _deleteEntry(String id) async {
    final updated = _entries.where((e) => e['id'] != id).toList();
    final p = await SharedPreferences.getInstance();
    QalbeNativeBridge.playSound('click');
    await p.setString('qalbe_diary_json', jsonEncode(updated));
    if (!mounted) return;
    setState(() => _entries = updated);
  }

  Future<void> _savePin() async {
    final pin = _pinCtrl.text.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      setState(() => _pinMsg = QalbeLocaleService.tr('ঠিক ৪ সংখ্যার ইংরেজি পিন (যেমন 1234) দিন।', 'Please enter a 4-digit numeric PIN (e.g. 1234).'));
      return;
    }
    final digest = sha256.convert(utf8.encode('qalbe_salim_pin::$pin')).toString();
    final p = await SharedPreferences.getInstance();
    await p.setString('qalbe_pin_hash', digest);
    QalbeNativeBridge.playSound('complete');
    _pinCtrl.clear();
    if (!mounted) return;
    setState(() {
      _hasPin = true;
      _pinMsg = QalbeLocaleService.tr('অ্যাপ লক পিন নিরাপদে সংরক্ষিত হয়েছে।', 'App Lock PIN saved securely.');
    });
    widget.onLockUpdated();
  }

  Future<void> _removePin() async {
    final p = await SharedPreferences.getInstance();
    QalbeNativeBridge.playSound('click');
    await p.remove('qalbe_pin_hash');
    if (!mounted) return;
    setState(() {
      _hasPin = false;
      _pinMsg = QalbeLocaleService.tr('অ্যাপ লক বন্ধ করা হয়েছে।', 'App Lock disabled.');
    });
    widget.onLockUpdated();
  }

  Future<void> _toggleScreenSecure(bool enabled) async {
    QalbeNativeBridge.vibrate('tasbih_tick');
    await QalbeNativeBridge.setScreenSecure(enabled);
    final p = await SharedPreferences.getInstance();
    await p.setBool('qalbe_screen_secure', enabled);
    if (!mounted) return;
    setState(() => _screenSecure = enabled);
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    if (Scaffold.maybeOf(context) != null) return content;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      appBar: AppBar(
        title: Text(QalbeLocaleService.t('nav_profile'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(top: false, child: content),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.paddingOf(context).bottom + 18),
      children: [
        // 1. Royal Blue Geometric Profile Hero Header
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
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
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/qalbe_salim_logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Qalbe Salim · قلب سليم',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: qalbeBnStyle(
                                color: Colors.white,
                                fontSize: 17.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              QalbeLocaleService.tr(
                                'প্রোফাইল, ডায়েরি ও ব্যক্তিগত সেটিংস',
                                'Profile, Reflection & Privacy',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: qalbeBnStyle(
                                color: const Color(0xFFE0F2FE),
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                              ),
                              child: Text(
                                'v${QalbeBuildManifest.appVersion} · ${QalbeLocaleService.tr('১০০% অফলাইন ও নিরাপদ', '100% Offline & Private')}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. Large, Well-Aligned 2-Column Profile Menu Grid
        ValueListenableBuilder<List<QalbeBookmark>>(
          valueListenable: QalbeBookmarkService.notifier,
          builder: (_, bmList, __) {
            final cards = [
              (
                icon: Icons.translate_rounded,
                color: QalbePalette.royalBlue,
                title: QalbeLocaleService.tr('অ্যাপের ভাষা', 'App Language'),
                subtitle: '${QalbeLocaleService.activeMeta.flag} ${QalbeLocaleService.activeMeta.nativeName}',
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSelectorScreen()));
                },
              ),
              (
                icon: Icons.mosque_rounded,
                color: QalbePalette.emerald,
                title: QalbeLocaleService.t('azan_library_title'),
                subtitle: QalbeLocaleService.tr('মুয়াজ্জিন ও আযান', 'Muezzin & Azan'),
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AzanLibraryScreen()));
                },
              ),
              (
                icon: Icons.bookmarks_rounded,
                color: QalbePalette.cyan,
                title: QalbeLocaleService.tr('প্রিয় ও বুকমার্ক', 'Saved Bookmarks'),
                subtitle: QalbeLocaleService.tr('${QalbeLocaleService.formatDigits(bmList.length)}টি সংরক্ষিত', '${bmList.length} saved items'),
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksScreen()));
                },
              ),
              (
                icon: Icons.notifications_active_rounded,
                color: QalbePalette.violet,
                title: QalbeLocaleService.tr('অ্যালার্ট ও ৩ সাউন্ড', 'Alerts & 3 Chimes'),
                subtitle: QalbeLocaleService.tr('নামাজ, ওযু ও আমল', 'Prayer & Zikr alarms'),
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SmartReminderCenterScreen()));
                },
              ),
              (
                icon: Icons.verified_user_rounded,
                color: QalbePalette.emerald,
                title: QalbeLocaleService.t('privacy_center_short'),
                subtitle: QalbeLocaleService.tr('প্রাইভেসি ও নিরাপত্তা', 'Zero tracking · Local'),
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyTransparencyScreen()));
                },
              ),
              (
                icon: Icons.star_rounded,
                color: QalbePalette.royalBlue,
                title: QalbeLocaleService.t('about_title'),
                subtitle: QalbeLocaleService.tr('রেটিং, চ্যানেল ও ইমেইল', 'Support & Channels'),
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutQalbeSalimScreen()));
                },
              ),
            ];
            return GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 11,
                crossAxisSpacing: 11,
                mainAxisExtent: 128,
              ),
              itemBuilder: (_, idx) {
                final c = cards[idx];
                return InkWell(
                  onTap: c.onTap,
                  borderRadius: BorderRadius.circular(19),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(19),
                    child: Container(
                      decoration: qalbeCardDecoration(
                        isDark,
                        accentBorder: c.color.withValues(alpha: isDark ? 0.42 : 0.28),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: IslamicGeometricPainter(
                                color: c.color.withValues(alpha: isDark ? 0.11 : 0.065),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(13),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            c.color,
                                            c.color.withValues(alpha: 0.80),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        boxShadow: [
                                          BoxShadow(
                                            color: c.color.withValues(alpha: isDark ? 0.36 : 0.28),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Icon(c.icon, color: Colors.white, size: 24),
                                    ),
                                    const Spacer(),
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: c.color.withValues(alpha: isDark ? 0.22 : 0.11),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 12,
                                        color: c.color,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: qalbeBnStyle(
                                        fontSize: 13.0,
                                        height: 1.22,
                                        fontWeight: FontWeight.w900,
                                        color: isDark ? const Color(0xFFBAE6FD) : c.color,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      c.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: qalbeBnStyle(
                                        fontSize: 10.8,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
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
                );
              },
            );
          },
        ),
        const SizedBox(height: 16),

        // 3. Large Interactive Profile Section Switcher
        Row(
          children: [
            _tabBtn(QalbeLocaleService.t('diary_tab'), Icons.edit_note_rounded, 0, isDark),
            const SizedBox(width: 9),
            _tabBtn(QalbeLocaleService.t('dua_book_tab'), Icons.menu_book_rounded, 1, isDark),
            const SizedBox(width: 9),
            _tabBtn(QalbeLocaleService.t('security_tab'), Icons.shield_rounded, 2, isDark),
          ],
        ),
        const SizedBox(height: 14),

        if (_tab == 0) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
            decoration: qalbeCardDecoration(
              isDark,
              accentBorder: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.42 : 0.25),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: IslamicGeometricPainter(
                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.09 : 0.05),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  QalbeLocaleService.tr('আজকের মনের কথা (১০০% অফলাইন)', 'Private Reflection (100% Offline)'),
                  style: qalbeBnStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                    color: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0D47A1),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(
                    hintText: QalbeLocaleService.t('diary_placeholder_title'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _bodyCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: QalbeLocaleService.t('diary_placeholder_body'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _saveEntry,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(
                    QalbeLocaleService.t('diary_save_btn'),
                    style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: QalbePalette.royalBlue,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
                  ),
                ),
              ],
            ),
            ),
          ),
          const SizedBox(height: 14),
          for (final e in _entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: qalbeCardDecoration(
                    isDark,
                    accentBorder: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.36 : 0.20),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: IslamicGeometricPainter(
                            color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.08 : 0.045),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          e['title'] ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15.2,
                            color: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0D47A1),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _deleteEntry(e['id'] ?? ''),
                        icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Colors.redAccent),
                      ),
                    ],
                  ),
                  Text(QalbeLocaleService.formatDigits(e['date'] ?? ''), style: const TextStyle(fontSize: 11.5, color: QalbePalette.cyan)),
                  const SizedBox(height: 6),
                  Text(e['body'] ?? '', style: const TextStyle(height: 1.5)),
                ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ] else if (_tab == 1) ...[
          for (final d in kEssentialDuas)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${d.categoryLabelBn} · ${d.source}',
                          style: const TextStyle(color: QalbePalette.violet, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: '${d.titleBn}\n${d.arabic}\n${d.meaningBn}'));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(QalbeLocaleService.tr('দোয়া কপি হয়েছে', 'Dua copied'))),
                          );
                        },
                        child: const Icon(Icons.copy_rounded, size: 18, color: QalbePalette.cyan),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(d.titleBn, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text(
                    d.arabic,
                    textAlign: TextAlign.right,
                    style: qalbeArabicStyle(
                      fontSize: 23,
                      color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepEmerald,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(d.pronunciation, style: const TextStyle(color: QalbePalette.cyan, fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(d.meaningBn, style: const TextStyle(height: 1.5)),
                ],
              ),
            ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  QalbeLocaleService.tr('অ্যাপ লক (SHA-256 PIN ও বায়োমেট্রিক)', 'App Lock (SHA-256 PIN & Biometric)'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _pinCtrl,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  decoration: InputDecoration(
                    hintText: QalbeLocaleService.tr('নতুন ৪ সংখ্যার পিন', 'New 4-digit PIN'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _savePin,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: QalbePalette.emerald,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(_hasPin ? QalbeLocaleService.tr('পিন পরিবর্তন', 'Change PIN') : QalbeLocaleService.tr('পিন লক চালু করুন', 'Enable PIN Lock')),
                      ),
                    ),
                    if (_hasPin) ...[
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: _removePin,
                        style: OutlinedButton.styleFrom(minimumSize: const Size(100, 50)),
                        child: Text(QalbeLocaleService.tr('লক বন্ধ', 'Disable')),
                      ),
                    ],
                  ],
                ),
                if (_pinMsg.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_pinMsg, style: const TextStyle(color: QalbePalette.emerald, fontWeight: FontWeight.w700, fontSize: 12.5)),
                ],
                const Divider(height: 26),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _screenSecure,
                  onChanged: _toggleScreenSecure,
                  thumbColor: const WidgetStatePropertyAll(QalbePalette.emerald),
                  title: Text(QalbeLocaleService.tr('স্ক্রিনশট সুরক্ষা (Native Java FLAG_SECURE)', 'Screenshot Protection (FLAG_SECURE)'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(QalbeLocaleService.tr('চালু থাকলে কেউ আপনার ডায়েরির স্ক্রিনশট বা রেকর্ডিং নিতে পারবে না।', 'Blocks screenshots and screen recording of your private diary.'), style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(QalbeLocaleService.tr('অ্যাপ ও ভেরিফাইড ইঞ্জিন তথ্য', 'App & Verified Engine Info'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                const SizedBox(height: 10),
                const Text('Package: ${QalbeBuildManifest.packageId}', style: TextStyle(fontSize: 13)),
                const Text('Version: v${QalbeBuildManifest.appVersion} (Build ${QalbeBuildManifest.buildNumber})', style: TextStyle(fontSize: 13)),
                const Text('Native Core: QalbeNativeEngine.java + Python Audit Engine', style: TextStyle(fontSize: 13)),
                const Text(
                  'Offline Corpus: ${QalbeBuildManifest.totalAyats} Ayats · ${QalbeBuildManifest.totalHadiths} Hadiths · ${QalbeBuildManifest.totalAsmaulHusna} Names',
                  style: TextStyle(fontSize: 13),
                ),
                const Text('SHA-256 Digest: ${QalbeBuildManifest.corpusSha256Short}', style: TextStyle(fontSize: 12, color: QalbePalette.cyan)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _tabBtn(String label, IconData icon, int index, bool isDark) {
    final active = _tab == index;
    final fg = active ? Colors.white : (isDark ? const Color(0xFFBAE6FD) : QalbePalette.royalBlue);
    return Expanded(
      child: GestureDetector(
        onTap: () {
          QalbeNativeBridge.playSound('toggle');
          setState(() => _tab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 62),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.primaryBtnGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              width: active ? 1.5 : 1.2,
              color: active
                  ? QalbePalette.royalBlue
                  : (isDark ? QalbePalette.darkBorder : const Color(0xFFBFDBFE)),
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: QalbePalette.royalBlue.withValues(alpha: 0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : (isDark
                    ? null
                    : [
                        BoxShadow(
                          color: QalbePalette.royalBlue.withValues(alpha: 0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: qalbeBnStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
