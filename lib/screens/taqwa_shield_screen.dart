import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/offline_library.dart';
import '../theme/qalbe_theme.dart';

class TaqwaShieldScreen extends StatefulWidget {
  const TaqwaShieldScreen({super.key});

  @override
  State<TaqwaShieldScreen> createState() => _TaqwaShieldScreenState();
}

class _TaqwaShieldScreenState extends State<TaqwaShieldScreen> {
  static const int _totalSec = 10 * 60;
  int _remainingSec = _totalSec;
  bool _running = true;
  bool _completed = false;
  int _seed = Random().nextInt(1000);
  int _victories = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _loadVictories();
    _startTimer();
  }

  Future<void> _loadVictories() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _victories = p.getInt('taqwa_victories') ?? 0);
  }

  Future<void> _recordVictory() async {
    final p = await SharedPreferences.getInstance();
    final next = (p.getInt('taqwa_victories') ?? 0) + 1;
    await p.setInt('taqwa_victories', next);
    if (!mounted) return;
    setState(() => _victories = next);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!_running) return;
      if (_remainingSec <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        _recordVictory();
        setState(() {
          _remainingSec = 0;
          _running = false;
          _completed = true;
        });
      } else {
        setState(() => _remainingSec--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ayat = kQuranAyats[_seed % kQuranAyats.length];
    final hadith = kSahihHadiths[_seed % kSahihHadiths.length];
    final grave = kGraveReminders[_seed % kGraveReminders.length];
    final progress = 1.0 - (_remainingSec / _totalSec);
    final mins = (_remainingSec ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSec % 60).toString().padLeft(2, '0');

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF071832), Color(0xFF0B2648), Color(0xFF083B44)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: QalbePalette.primaryBtnGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.shield_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'তাকওয়া ঢাল',
                            style: GoogleFonts.hindSiliguri(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'মোট বিজয়: ${toBnDigits(_victories)} বার · সম্পূর্ণ অফলাইন',
                            style: GoogleFonts.hindSiliguri(
                              color: const Color(0xFFBAE6FD),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _completed
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: QalbePalette.primaryBtnGradient,
                                ),
                                child: const Icon(Icons.verified_rounded,
                                    color: Colors.white, size: 46),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                "আলহামদুলিল্লাহ! আজকের একটা 'না' হতে পারে আপনার জীবনের সবচেয়ে বড় জয়!",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.hindSiliguri(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'ঠান্ডা পানি দিয়ে অজু করুন অথবা দু’রাকাত শুকরানা নফল নামাজ পড়ুন।',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.hindSiliguri(
                                  color: const Color(0xFFCBD5E1),
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 28),
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: QalbePalette.emerald,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    'হোম স্ক্রিনে ফিরুন',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
                        children: [
                          Text(
                            '১০ মিনিট টিকে থাকুন, ইচ্ছাটা চলে যাবে ইনশাআল্লাহ',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.hindSiliguri(
                              color: const Color(0xFF67E8F9),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Center(
                            child: SizedBox(
                              width: 174,
                              height: 174,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CircularProgressIndicator(
                                    value: progress,
                                    strokeWidth: 9,
                                    backgroundColor: const Color(0x24FFFFFF),
                                    valueColor: const AlwaysStoppedAnimation(
                                      Color(0xFF22D3EE),
                                    ),
                                  ),
                                  Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${toBnDigits(mins)}:${toBnDigits(secs)}',
                                          style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontSize: 34,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          _running ? 'ইস্তিগফার পড়ুন' : 'বিরতি',
                                          style: GoogleFonts.hindSiliguri(
                                            color: const Color(0xFFBAE6FD),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: Color(0x40FFFFFF)),
                                    minimumSize: const Size.fromHeight(46),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _running = !_running);
                                  },
                                  icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                                  label: Text(_running ? 'বিরতি' : 'চালু'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF67E8F9),
                                    side: const BorderSide(color: Color(0x40FFFFFF)),
                                    minimumSize: const Size.fromHeight(46),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _seed++);
                                  },
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('পরবর্তী আয়াত'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: QalbePalette.emerald,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                HapticFeedback.heavyImpact();
                                _timer?.cancel();
                                _recordVictory();
                                setState(() {
                                  _remainingSec = 0;
                                  _running = false;
                                  _completed = true;
                                });
                              },
                              icon: const Icon(Icons.check_circle_outline_rounded),
                              label: Text(
                                'তাড়না কেটে গেছে — আমি জিতেছি',
                                style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _glassCard(
                            label: 'কোরআনের আয়াত · ${ayat.surah}',
                            labelColor: const Color(0xFF67E8F9),
                            arabic: ayat.arabic,
                            subtitle: ayat.pronunciation,
                            body: ayat.meaningBn,
                          ),
                          const SizedBox(height: 12),
                          _glassCard(
                            label: 'সহিহ হাদিস · ${hadith.source}',
                            labelColor: const Color(0xFF93C5FD),
                            title: hadith.titleBn,
                            body: hadith.textBn,
                          ),
                          const SizedBox(height: 12),
                          _glassCard(
                            label: 'কবরের কথা স্মরণ',
                            labelColor: const Color(0xFFC4B5FD),
                            title: grave.titleBn,
                            body: '${grave.bodyBn}\n\n${grave.closingBn}',
                            tint: const Color(0x3D4C1D95),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassCard({
    required String label,
    required Color labelColor,
    String? title,
    String? arabic,
    String? subtitle,
    required String body,
    Color tint = const Color(0x18FFFFFF),
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x28FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: GoogleFonts.hindSiliguri(
              color: labelColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (title != null) ...[
            const SizedBox(height: 6),
            Text(
              title,
              style: GoogleFonts.hindSiliguri(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (arabic != null) ...[
            const SizedBox(height: 10),
            Text(
              arabic,
              textAlign: TextAlign.right,
              style: GoogleFonts.amiriQuran(
                color: Colors.white,
                fontSize: 24,
                height: 2.0,
              ),
            ),
          ],
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.hindSiliguri(
                color: const Color(0xFF6EE7B7),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            body,
            style: GoogleFonts.hindSiliguri(
              color: const Color(0xFFF1F5F9),
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
