import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/qalbe_theme.dart';

class QalbeSplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const QalbeSplashScreen({super.key, required this.onFinished});

  @override
  State<QalbeSplashScreen> createState() => _QalbeSplashScreenState();
}

class _QalbeSplashScreenState extends State<QalbeSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _progressCtrl;
  late final AnimationController _auraCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  Timer? _timer;
  bool _done = false;

  static const Duration _splashDuration = Duration(milliseconds: 3600);

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressCtrl = AnimationController(
      vsync: this,
      duration: _splashDuration,
    );
    _auraCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 32),
    );

    _scaleAnim = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(parent: _introCtrl, curve: Curves.easeOutBack),
    );
    _fadeAnim = CurvedAnimation(parent: _introCtrl, curve: Curves.easeOut);

    _introCtrl.forward();
    _progressCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduceMotion) {
        _auraCtrl.repeat();
      }
    });

    _timer = Timer(_splashDuration, _finish);
  }

  void _finish() {
    if (_done) return;
    _done = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _introCtrl.dispose();
    _progressCtrl.dispose();
    _auraCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rich Royal Blue -> Ocean Blue -> Vibrant Sky-Cyan (matching reference card).
    // Crisp white & luminous aqua text — ZERO black, ZERO yellow, ZERO red, ZERO faded wash!
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Scaffold(
        body: SizedBox.expand(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0D47A1), // Deep vivid royal blue
                  Color(0xFF0284C7), // Rich ocean blue
                  Color(0xFF00A3E0), // Luminous vibrant sky-cyan
                ],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Crisp symmetrical Islamic geometric star lattice centered behind emblem
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _auraCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: _SplashRoyalGeoPainter(
                        rotationRadians: _auraCtrl.value * 2 * math.pi,
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  child: SizedBox.expand(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 26,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 12),

                          // Perfectly Centered Emblem & BN/EN/AR Brand Title
                          FadeTransition(
                            opacity: _fadeAnim,
                            child: ScaleTransition(
                              scale: _scaleAnim,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 204,
                                    height: 204,
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.20),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.72),
                                        width: 2.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF062A63)
                                              .withValues(alpha: 0.34),
                                          blurRadius: 34,
                                          spreadRadius: 4,
                                          offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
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
                                  ),
                                  const SizedBox(height: 28),

                                  // Arabic Title (luminous aqua-white)
                                  Text(
                                    'قَلْبٌ سَلِيمٌ',
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.center,
                                    style: qalbeArabicStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFE0F7FF),
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Bengali + English Brand Title (crisp white)
                                  Text(
                                    'ক্বালবে সালীম · Qalbe Salim',
                                    textAlign: TextAlign.center,
                                    style: qalbeBnStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // Tagline Pill (translucent glass over royal blue)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.50),
                                        width: 1.3,
                                      ),
                                    ),
                                    child: Text(
                                      'Knowledge • Faith • Technology',
                                      textAlign: TextAlign.center,
                                      style: qalbeBnStyle(
                                        fontSize: 12.2,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Bottom Animated Progress Bar & Tagline
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 176,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: AnimatedBuilder(
                                    animation: _progressCtrl,
                                    builder: (_, __) => LinearProgressIndicator(
                                      value: _progressCtrl.value,
                                      minHeight: 4.5,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.26),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                '১০০% অফলাইন · প্রশান্ত হৃদয়ের সঙ্গী',
                                textAlign: TextAlign.center,
                                style: qalbeBnStyle(
                                  fontSize: 13.2,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFE0F2FE),
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                          ),
                        ],
                      ),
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

/// Symmetrical luminous Islamic geometric star & halo pattern on Royal Blue.
class _SplashRoyalGeoPainter extends CustomPainter {
  final double rotationRadians;

  const _SplashRoyalGeoPainter({required this.rotationRadians});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.41);

    // Radiant inner sky-cyan halo behind the emblem
    final haloRadius = math.max(size.width, size.height) * 0.46;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.24),
          const Color(0xFF38BDF8).withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: haloRadius));
    canvas.drawCircle(center, haloRadius, haloPaint);

    // Crisp luminous white geometric rings
    final ringOuter = Paint()
      ..color = Colors.white.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final ringInner = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final starMain = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35;

    canvas.drawCircle(center, size.width * 0.37, ringOuter);
    canvas.drawCircle(center, size.width * 0.48, ringInner);
    canvas.drawCircle(center, size.width * 0.59, ringInner);

    // Central rotating 8-point & 12-point Islamic stars
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationRadians);
    canvas.translate(-center.dx, -center.dy);
    _drawEightPointStar(canvas, center, size.width * 0.42, starMain);
    _drawEightPointStar(canvas, center, size.width * 0.31, ringOuter);
    canvas.restore();

    // Subtle corner rosettes for cohesive luxury polish
    final topLeft = Offset(size.width * 0.12, size.height * 0.12);
    final bottomRight = Offset(size.width * 0.88, size.height * 0.88);
    _drawEightPointStar(canvas, topLeft, size.width * 0.18, ringInner);
    _drawEightPointStar(canvas, bottomRight, size.width * 0.18, ringInner);
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    for (int sq = 0; sq < 2; sq++) {
      final rot = sq * (math.pi / 4);
      final path = Path();
      for (int i = 0; i < 4; i++) {
        final angle = rot + i * (math.pi / 2);
        final pt = Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashRoyalGeoPainter oldDelegate) =>
      oldDelegate.rotationRadians != rotationRadians;
}
