import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/qalbe_theme.dart';
import 'islamic_pattern.dart';

class QalbeSplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const QalbeSplashScreen({super.key, required this.onFinished});

  @override
  State<QalbeSplashScreen> createState() => _QalbeSplashScreenState();
}

class _QalbeSplashScreenState extends State<QalbeSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    _timer = Timer(const Duration(milliseconds: 1250), _finish);
  }

  void _finish() {
    if (_done) return;
    _done = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final arabicInk = isDark ? const Color(0xFFA5F3FC) : const Color(0xFF0284C7);
    final pillInk = isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0F4C5C);
    final footerInk = isDark ? Colors.white.withValues(alpha: 0.85) : const Color(0xFF155E75);

    return GestureDetector(
      onTap: _finish,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? QalbePalette.heroGradient
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF0F9FF),
                      Color(0xFFECFEFF),
                      Color(0xFFECFDF5),
                    ],
                  ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedIslamicPatternOverlay(
                  color: isDark ? const Color(0x18FFFFFF) : const Color(0x180284C7),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    children: [
                      const Spacer(),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: ScaleTransition(
                          scale: _scaleAnim,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 196,
                                height: 196,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.14)
                                      : Colors.white,
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.42)
                                        : const Color(0xFFBAE6FD),
                                    width: 2.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: QalbePalette.skyBlue.withValues(alpha: isDark ? 0.35 : 0.18),
                                      blurRadius: 30,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/qalbe_salim_logo.png',
                                    width: 184,
                                    height: 184,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                'قَلْبٌ سَلِيمٌ',
                                textDirection: TextDirection.rtl,
                                style: qalbeArabicStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: arabicInk,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'ক্বালবে সালীম · Qalbe Salim',
                                textAlign: TextAlign.center,
                                style: qalbeBnStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                  color: primaryInk,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.16)
                                      : Colors.white.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.28)
                                        : const Color(0xFFA7F3D0),
                                  ),
                                ),
                                child: Text(
                                  'Knowledge • Faith • Technology',
                                  style: qalbeBnStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: pillInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          '১০০% অফলাইন · প্রশান্ত হৃদয়ের সঙ্গী',
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: footerInk,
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
      ),
    );
  }
}
