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
import '../widgets/notification_center_sheet.dart';
import 'azan_library_screen.dart';
import 'bookmarks_screen.dart';
import 'language_selector_screen.dart';
import 'privacy_transparency_screen.dart';
import 'about_qalbe_salim_screen.dart';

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
    return Column(
      children: [
        // Personal Islamic Profile & Quick Settings Banner
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: QalbePalette.heroGradient,
            borderRadius: BorderRadius.all(Radius.circular(22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/images/qalbe_salim_logo.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Qalbe Salim · قلب سليم',
                          style: qalbeBnStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          'Knowledge • Faith • Technology',
                          style: qalbeBnStyle(color: const Color(0xFFBAE6FD), fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InkWell(
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSelectorScreen()));
                    },
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${QalbeLocaleService.activeMeta.flag} ${QalbeLocaleService.activeMeta.nativeName}',
                        style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AzanLibraryScreen()));
                    },
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '🕌 ${QalbeLocaleService.t('azan_library_title')}',
                        style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyTransparencyScreen()));
                    },
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '🛡️ ${QalbeLocaleService.t('privacy_center_short')}',
                        style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutQalbeSalimScreen()));
                    },
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA5F3FC).withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: const Color(0xFFA5F3FC).withValues(alpha: 0.50)),
                      ),
                      child: Text(
                        '⭐ ${QalbeLocaleService.t('about_title')}',
                        style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800, color: const Color(0xFFFFFFFF)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<List<QalbeBookmark>>(
                      valueListenable: QalbeBookmarkService.notifier,
                      builder: (_, list, __) => InkWell(
                        onTap: () {
                          QalbeNativeBridge.playSound('click');
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksScreen()));
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 11),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF059669), Color(0xFF0891B2)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.34)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF059669).withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.bookmarks_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${QalbeLocaleService.tr('প্রিয় তথ্য', 'Saved Info')} (${toBnDigits(list.length)})',
                                    maxLines: 1,
                                    style: qalbeBnStyle(color: Colors.white, fontSize: 12.0, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        QalbeNativeBridge.playSound('click');
                        showNotificationCenterSheet(context);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 11),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.32)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2563EB).withValues(alpha: 0.26),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  QalbeLocaleService.t('notifications'),
                                  maxLines: 1,
                                  style: qalbeBnStyle(color: Colors.white, fontSize: 12.0, fontWeight: FontWeight.w800),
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
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              _tabBtn(QalbeLocaleService.t('diary_tab'), 0, isDark),
              const SizedBox(width: 8),
              _tabBtn(QalbeLocaleService.t('dua_book_tab'), 1, isDark),
              const SizedBox(width: 8),
              _tabBtn(QalbeLocaleService.t('security_tab'), 2, isDark),
            ],
          ),
        ),
        Expanded(
          child: _tab == 0
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: qalbeCardDecoration(isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(QalbeLocaleService.tr('আজকের মনের কথা (১০০% অফলাইন)', 'Private Reflection (100% Offline)'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 15.2)),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _titleCtrl,
                            decoration: InputDecoration(hintText: QalbeLocaleService.t('diary_placeholder_title'), border: const OutlineInputBorder()),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _bodyCtrl,
                            maxLines: 4,
                            decoration: InputDecoration(hintText: QalbeLocaleService.t('diary_placeholder_body'), border: const OutlineInputBorder()),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _saveEntry,
                            icon: const Icon(Icons.save_rounded),
                            label: Text(QalbeLocaleService.t('diary_save_btn'), style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              backgroundColor: QalbePalette.violet,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final e in _entries)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: qalbeCardDecoration(isDark),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(e['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                ),
                                IconButton(
                                  onPressed: () => _deleteEntry(e['id'] ?? ''),
                                  icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Colors.redAccent),
                                ),
                              ],
                            ),
                            Text(toBnDigits(e['date'] ?? ''), style: const TextStyle(fontSize: 11.5, color: QalbePalette.cyan)),
                            const SizedBox(height: 6),
                            Text(e['body'] ?? '', style: const TextStyle(height: 1.5)),
                          ],
                        ),
                      ),
                  ],
                )
              : _tab == 1
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: kEssentialDuas.length,
                      itemBuilder: (_, idx) {
                        final d = kEssentialDuas[idx];
                        return Container(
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
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(QalbeLocaleService.tr('দোয়া কপি হয়েছে', 'Dua copied'))));
                                    },
                                    child: const Icon(Icons.copy_rounded, size: 17, color: QalbePalette.cyan),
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
                        );
                      },
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: qalbeCardDecoration(isDark),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(QalbeLocaleService.tr('অ্যাপ লক (SHA-256 PIN ও বায়োমেট্রিক)', 'App Lock (SHA-256 PIN & Biometric)'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _pinCtrl,
                                keyboardType: TextInputType.number,
                                obscureText: true,
                                maxLength: 4,
                                decoration: InputDecoration(hintText: QalbeLocaleService.tr('নতুন ৪ সংখ্যার পিন', 'New 4-digit PIN'), border: const OutlineInputBorder()),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _savePin,
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(46),
                                        backgroundColor: QalbePalette.emerald,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      ),
                                      child: Text(_hasPin ? QalbeLocaleService.tr('পিন পরিবর্তন', 'Change PIN') : QalbeLocaleService.tr('পিন লক চালু করুন', 'Enable PIN Lock')),
                                    ),
                                  ),
                                  if (_hasPin) ...[
                                    const SizedBox(width: 10),
                                    OutlinedButton(onPressed: _removePin, child: Text(QalbeLocaleService.tr('লক বন্ধ', 'Disable'))),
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
                    ),
        ),
      ],
    );
  }

  Widget _tabBtn(String label, int index, bool isDark) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.violetBtnGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : const Color(0xFFF3F8FF)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: active ? 1.5 : 1.2,
              color: active
                  ? QalbePalette.violet
                  : (isDark ? QalbePalette.darkBorder : const Color(0xFFBBD3EB)),
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: QalbePalette.violet.withValues(alpha: 0.24),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: qalbeBnStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.royalBlue),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
