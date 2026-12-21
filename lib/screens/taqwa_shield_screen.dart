import 'dart:async';
import '../services/locale_service.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/offline_library.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class TaqwaShieldScreen extends StatefulWidget {
  final int totalVictories;
  final VoidCallback onVictory;
  const TaqwaShieldScreen({
    super.key,
    required this.totalVictories,
    required this.onVictory,
  });

  @override
  State<TaqwaShieldScreen> createState() => _TaqwaShieldScreenState();
}

class _TaqwaShieldScreenState extends State<TaqwaShieldScreen> {
  static const int _totalSec = 600;
  int _secondsLeft = _totalSec;
  bool _running = true;
  bool _completed = false;
  int _seed = Random().nextInt(1000);
  int _breathTick = 0;
  final List<bool> _sunnahDone = [false, false, false];
  Timer? _timer;

  static const _sunnahSteps = [
    'অজু করুন অথবা চোখে-মুখে ঠান্ডা পানি দিন',
    'অবস্থান বদলান — বসা থাকলে উঠে দাঁড়ান',
    'পড়ুন: আউজুবিল্লাহি মিনাশ শাইতানির রাজীম',
  ];

  @override
  void initState() {
    super.initState();
    QalbeNativeBridge.vibrate('taqwa_shield');
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!_running || _completed) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        QalbeNativeBridge.vibrate('victory');
        widget.onVictory();
        if (mounted) {
          setState(() {
            _secondsLeft = 0;
            _running = false;
            _completed = true;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _secondsLeft--;
            _breathTick = (_breathTick + 1) % 14;
          });
        }
      }
    });
  }

  String get _breathInstruction {
    if (_breathTick < 4) return 'ধীরে শ্বাস নিন (৪ সে.)';
    if (_breathTick < 8) return 'শ্বাস ধরে রাখুন ও ইস্তিগফার (৪ সে.)';
    return 'ধীরে শ্বাস ছাড়ুন · শান্ত হোন (৬ সে.)';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taqwaAyats = kQuranAyats
        .where((a) => a.category == 'taqwa' || a.category == 'heart' || a.category == 'hereafter')
        .toList();
    final ayat = taqwaAyats[_seed % taqwaAyats.length];
    final hadith = kSahihHadiths[_seed % kSahihHadiths.length];
    final grave = kGraveReminders[_seed % kGraveReminders.length];

    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');
    final progress = 1.0 - (_secondsLeft / _totalSec);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: QalbePalette.shieldBgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        gradient: QalbePalette.primaryBtnGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: QalbePalette.brightCyan.withValues(alpha: 0.35),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'তাকওয়া ঢাল',
                            style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'মোট বিজয়: ${QalbeLocaleService.formatDigits(widget.totalVictories)} বার · নিরাপদ আশ্রয়',
                            style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.12)),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_completed)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFF34D399).withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: const BoxDecoration(
                            gradient: QalbePalette.primaryBtnGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 46),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'আলহামদুলিল্লাহ! আজকের একটা ‘না’ হতে পারে আপনার জীবনের সবচেয়ে বড় জয়!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, height: 1.4),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'আপনি প্রবৃত্তির তাড়না পেরিয়ে টিকে থেকেছেন। দুই রাকাত শুকরানা নফল নামাজ পড়ুন অথবা শান্তভাবে ঠান্ডা পানি পান করুন।',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFE0F2FE), fontSize: 14, height: 1.6),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: QalbePalette.emerald,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            child: Text(QalbeLocaleService.tr('হোম স্ক্রিনে ফিরুন', 'Return Home'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          '১০ মিনিট টিকে থাকুন, ইচ্ছাটা চলে যাবে ইনশাআল্লাহ',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: 176,
                          height: 176,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: progress.clamp(0.0, 1.0),
                                strokeWidth: 10,
                                strokeCap: StrokeCap.round,
                                backgroundColor: Colors.white.withValues(alpha: 0.14),
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22D3EE)),
                              ),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${QalbeLocaleService.formatDigits(mins)}:${QalbeLocaleService.formatDigits(secs)}',
                                      style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _running ? _breathInstruction : 'বিরতিতে আছে',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 11, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  QalbeNativeBridge.vibrate('tasbih_tick');
                                  setState(() => _running = !_running);
                                },
                                icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
                                label: Text(_running ? QalbeLocaleService.tr('বিরতি', 'Pause') : QalbeLocaleService.tr('চালু', 'Start'), style: const TextStyle(color: Colors.white)),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  QalbeNativeBridge.vibrate('victory');
                                  widget.onVictory();
                                  setState(() {
                                    _running = false;
                                    _secondsLeft = 0;
                                    _completed = true;
                                  });
                                },
                                icon: const Icon(Icons.check_circle_rounded),
                                label: Text(QalbeLocaleService.tr('আমি জিতেছি', 'I Stayed Strong')),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  backgroundColor: QalbePalette.emerald,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E3A53).withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: QalbePalette.brightCyan.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'তাৎক্ষণিক ৩টি সুন্নাহ পদক্ষেপ',
                          style: TextStyle(color: Color(0xFF67E8F9), fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        for (int i = 0; i < _sunnahSteps.length; i++)
                          InkWell(
                            onTap: () {
                              QalbeNativeBridge.vibrate('tasbih_tick');
                              setState(() => _sunnahDone[i] = !_sunnahDone[i]);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    _sunnahDone[i] ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                    color: _sunnahDone[i] ? const Color(0xFF34D399) : Colors.white60,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _sunnahSteps[i],
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        decoration: _sunnahDone[i] ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _shieldCard(
                    title: '${QalbeLocaleService.tr('কোরআনের আয়াত', 'Quran Verse')} · ${ayat.surah}',
                    titleColor: const Color(0xFF67E8F9),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: '${ayat.arabic}\n${ayat.meaningBn} (${ayat.surah})'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(QalbeLocaleService.tr('আয়াত কপি হয়েছে', 'Verse copied'))),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, color: Colors.white70, size: 18),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            QalbeNativeBridge.vibrate('tasbih_tick');
                            setState(() => _seed++);
                          },
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 16),
                          label: Text(QalbeLocaleService.tr('পরবর্তী', 'Next'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          ayat.arabic,
                          textAlign: TextAlign.right,
                          style: qalbeArabicStyle(color: Colors.white, fontSize: 25, height: 2.0),
                        ),
                        const SizedBox(height: 8),
                        Text(ayat.pronunciation, style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(ayat.meaningBn, style: const TextStyle(color: Color(0xFFE0F2FE), height: 1.55)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _shieldCard(
                    title: '${QalbeLocaleService.tr('সহিহ হাদিস', 'Sahih Hadith')} · ${hadith.source}',
                    titleColor: const Color(0xFF7DD3FC),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hadith.titleBn, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 6),
                        Text(hadith.textBn, style: const TextStyle(color: Color(0xFFE0F2FE), height: 1.55)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _shieldCard(
                    title: 'কবরের কথা স্মরণ · ${grave.titleBn}',
                    titleColor: const Color(0xFFC4B5FD),
                    bgColor: const Color(0xFF2E1065).withValues(alpha: 0.55),
                    child: Text(
                      '${grave.bodyBn}\n\n${grave.closingBn}',
                      style: const TextStyle(color: Color(0xFFEDE9FE), height: 1.55),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _shieldCard({
    required String title,
    required Color titleColor,
    required Widget child,
    Widget? trailing,
    Color? bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor ?? Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: TextStyle(color: titleColor, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
