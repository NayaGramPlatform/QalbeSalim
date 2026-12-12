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
    _scaleAnim = Tween<double>(begin: 0.78, end: 1.0).animate(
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
    return GestureDetector(
      onTap: _finish,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
          child: Stack(
            children: [
              const Positioned.fill(
                child: CustomPaint(
                  painter: IslamicGeometricPainter(color: Color(0x18FFFFFF)),
                ),
              ),
              Center(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 212,
                          height: 212,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.42),
                              width: 2.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: QalbePalette.brightCyan.withValues(alpha: 0.35),
                                blurRadius: 34,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/qalbe_salim_logo.png',
                              width: 200,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'قَلْبٌ سَلِيمٌ',
                          textDirection: TextDirection.rtl,
                          style: qalbeArabicStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFDE68A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'ক্বালবে সালীম · Qalbe Salim',
                          style: qalbeBnStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Text(
                            'Knowledge • Faith • Technology',
                            style: qalbeBnStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFCCFBF1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 34,
                child: Text(
                  '১০০% অফলাইন · প্রশান্ত হৃদয়ের সঙ্গী',
                  textAlign: TextAlign.center,
                  style: qalbeBnStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.80),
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
