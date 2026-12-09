import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/offline_library.dart';
import '../theme/qalbe_theme.dart';

class DiaryDuaScreen extends StatefulWidget {
  final VoidCallback onLockUpdated;
  const DiaryDuaScreen({super.key, required this.onLockUpdated});

  @override
  State<DiaryDuaScreen> createState() => _DiaryDuaScreenState();
}

class _DiaryDuaScreenState extends State<DiaryDuaScreen> {
  int _tab = 0; // 0 = Diary, 1 = Duas, 2 = App Lock
  final _noteCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  List<Map<String, String>> _entries = [];
  bool _hasPin = false;
  String _pinStatus = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('qalbe_diary_entries');
    final list = <Map<String, String>>[];
    if (raw != null) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final item in decoded) {
        final m = Map<String, dynamic>.from(item as Map);
        list.add({
          'date': (m['date'] ?? '').toString(),
          'body': (m['body'] ?? '').toString(),
        });
      }
    }
    if (!mounted) return;
    setState(() {
      _entries = list;
      _hasPin = (p.getString('qalbe_pin_hash') ?? '').isNotEmpty;
    });
  }

  Future<void> _addDiary() async {
    final txt = _noteCtrl.text.trim();
    if (txt.isEmpty) return;
    final n = DateTime.now();
    final dateStr = '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    final next = [
      {'date': dateStr, 'body': txt},
      ..._entries,
    ];
    final p = await SharedPreferences.getInstance();
    await p.setString('qalbe_diary_entries', jsonEncode(next));
    _noteCtrl.clear();
    setState(() => _entries = next);
  }

  Future<void> _deleteDiary(int index) async {
    final next = [..._entries]..removeAt(index);
    final p = await SharedPreferences.getInstance();
    await p.setString('qalbe_diary_entries', jsonEncode(next));
    setState(() => _entries = next);
  }

  Future<void> _savePin() async {
    final pin = _pinCtrl.text.trim();
    if (pin.length != 4 || int.tryParse(pin) == null) {
      setState(() => _pinStatus = 'ঠিক ৪ সংখ্যার ইংরেজি পিন দিন (যেমন: 1234)');
      return;
    }
    final hash = sha256.convert(utf8.encode('qalbe_salim_pin::$pin')).toString();
    final p = await SharedPreferences.getInstance();
    await p.setString('qalbe_pin_hash', hash);
    _pinCtrl.clear();
    setState(() {
      _hasPin = true;
      _pinStatus = 'অ্যাপ লক পিন ফোনে নিরাপদে সংরক্ষিত হয়েছে।';
    });
    widget.onLockUpdated();
  }

  Future<void> _removePin() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('qalbe_pin_hash');
    setState(() {
      _hasPin = false;
      _pinStatus = 'অ্যাপ লক বন্ধ করা হয়েছে।';
    });
    widget.onLockUpdated();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? QalbePalette.darkCard : QalbePalette.lightCard;
    final borderColor = isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              _tabBtn('গোপন ডায়েরি', 0, isDark),
              const SizedBox(width: 8),
              _tabBtn('দোয়ার লিস্ট', 1, isDark),
              const SizedBox(width: 8),
              _tabBtn('অ্যাপ লক', 2, isDark),
            ],
          ),
        ),
        Expanded(
          child: _tab == 0
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'আজকের মনের কথা (শুধু আপনার ফোনেই থাকবে)',
                            style: GoogleFonts.hindSiliguri(
                              fontWeight: FontWeight.w700,
                              color: QalbePalette.violet,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _noteCtrl,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              hintText: 'নিশ্চিন্তে মনের কথা লিখুন...',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: QalbePalette.violet,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _addDiary,
                            child: const Text('ফোনে গোপনে সংরক্ষণ করুন'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...List.generate(_entries.length, (i) {
                      final e = _entries[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  toBnDigits(e['date'] ?? ''),
                                  style: GoogleFonts.hindSiliguri(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: QalbePalette.cyan,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                  onPressed: () => _deleteDiary(i),
                                ),
                              ],
                            ),
                            Text(e['body'] ?? '', style: GoogleFonts.hindSiliguri(fontSize: 14)),
                          ],
                        ),
                      );
                    }),
                  ],
                )
              : _tab == 1
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: kEssentialDuas.length,
                      itemBuilder: (_, i) {
                        final d = kEssentialDuas[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${d.categoryLabelBn} · ${d.source}',
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: QalbePalette.violet,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                d.titleBn,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                d.arabic,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.amiriQuran(
                                  fontSize: 22,
                                  height: 2.0,
                                  color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0A5C48),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                d.pronunciation,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: QalbePalette.cyan,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(d.meaningBn, style: GoogleFonts.hindSiliguri(fontSize: 14)),
                            ],
                          ),
                        );
                      },
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'অ্যাপ লক (PIN ও ফিঙ্গারপ্রিন্ট)',
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'পিন চালু থাকলে আপনার ডায়েরি ও স্ট্রিক অন্য কেউ দেখতে পারবে না।',
                                style: GoogleFonts.hindSiliguri(fontSize: 13),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _pinCtrl,
                                keyboardType: TextInputType.number,
                                obscureText: true,
                                maxLength: 4,
                                decoration: const InputDecoration(
                                  hintText: '৪ সংখ্যার পিন দিন',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: QalbePalette.royalBlue,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(46),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: _savePin,
                                child: Text(_hasPin ? 'পিন পরিবর্তন করুন' : 'পিন লক চালু করুন'),
                              ),
                              if (_hasPin) ...[
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: _removePin,
                                  child: const Text('লক বন্ধ করুন'),
                                ),
                              ],
                              if (_pinStatus.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  _pinStatus,
                                  style: GoogleFonts.hindSiliguri(
                                    color: QalbePalette.emerald,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _tabBtn(String label, int idx, bool isDark) {
    final active = _tab == idx;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _tab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.violetBtnGradient : null,
            color: active
                ? null
                : (isDark ? QalbePalette.darkCard : QalbePalette.lightCard),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.hindSiliguri(
              color: active
                  ? Colors.white
                  : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
