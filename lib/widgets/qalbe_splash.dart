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
      duration: const Duration(seconds: 28),
    );

    _scaleAnim = Tween<double>(begin: 0.82, end: 1.0).animate(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Zero black, zero yellow, zero red — vibrant Sky-Blue, Ocean Cyan & Emerald!
    final arabicInk = isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1);
    final pillInk = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
    final footerInk = isDark ? const Color(0xFFA5F3FC) : const Color(0xFF0E7490);
    final titleGradient = isDark
        ? const LinearGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFF7DD3FC), Color(0xFF6EE7B7)],
          )
        : const LinearGradient(
            colors: [Color(0xFF0284C7), Color(0xFF0891B2), Color(0xFF059669)],
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Scaffold(
        body: SizedBox.expand(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF064E78),
                        Color(0xFF0E7490),
                        Color(0xFF047857),
                      ],
                    )
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFBAE6FD), // Crisp vivid sky blue (not pale white)
                        Color(0xFFB2F5EA), // Fresh luminous aqua
                        Color(0xFFA7F3D0), // Vibrant serene emerald mint
                      ],
                    ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Centered symmetrical Islamic geometric star watermark (NO side seam)
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _auraCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: _CenteredSplashAuraPainter(
                        rotationRadians: _auraCtrl.value * 2 * math.pi,
                        isDark: isDark,
                      ),
                    ),
                  ),
                ),

                // Perfectly centered content across full screen width
                SafeArea(
                  child: SizedBox.expand(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 12),

                          // Center Brand Emblem & Multilingual Title
                          FadeTransition(
                            opacity: _fadeAnim,
                            child: ScaleTransition(
                              scale: _scaleAnim,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Vibrant gradient ring around circular QS emblem
                                  Container(
                                    width: 204,
                                    height: 204,
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF0284C7),
                                          Color(0xFF06B6D4),
                                          Color(0xFF10B981),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF0284C7)
                                              .withValues(alpha: isDark ? 0.45 : 0.30),
                                          blurRadius: 34,
                                          spreadRadius: 4,
                                          offset: const Offset(0, 10),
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
                                  const SizedBox(height: 26),

                                  // Arabic Title (kept unaltered, rich Sky-Blue)
                                  Text(
                                    'قَلْبٌ سَلِيمٌ',
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.center,
                                    style: qalbeArabicStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w700,
                                      color: arabicInk,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Bengali + English Title (vibrant Cyan-Emerald-Blue gradient, zero black)
                                  ShaderMask(
                                    blendMode: BlendMode.srcIn,
                                    shaderCallback: (bounds) =>
                                        titleGradient.createShader(
                                      Rect.fromLTWH(
                                        0,
                                        0,
                                        bounds.width,
                                        bounds.height,
                                      ),
                                    ),
                                    child: Text(
                                      'ক্বালবে সালীম · Qalbe Salim',
                                      textAlign: TextAlign.center,
                                      style: qalbeBnStyle(
                                        fontSize: 22.5,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // English Tagline Pill (crisp emerald on luminous surface)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.16)
                                          : Colors.white.withValues(alpha: 0.90),
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(
                                        color: isDark
                                            ? const Color(0xFF6EE7B7)
                                                .withValues(alpha: 0.55)
                                            : const Color(0xFF06B6D4)
                                                .withValues(alpha: 0.55),
                                        width: 1.4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF0891B2)
                                              .withValues(alpha: 0.12),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      'Knowledge • Faith • Technology',
                                      textAlign: TextAlign.center,
                                      style: qalbeBnStyle(
                                        fontSize: 12.2,
                                        fontWeight: FontWeight.w800,
                                        color: pillInk,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Bottom Footer + Smooth 3.6s Loading Bar
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 170,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: AnimatedBuilder(
                                    animation: _progressCtrl,
                                    builder: (_, __) => LinearProgressIndicator(
                                      value: _progressCtrl.value,
                                      minHeight: 4.5,
                                      backgroundColor: isDark
                                          ? Colors.white.withValues(alpha: 0.22)
                                          : Colors.white.withValues(alpha: 0.65),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        isDark
                                            ? const Color(0xFF6EE7B7)
                                            : const Color(0xFF0284C7),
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
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: footerInk,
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

/// Symmetrical centered Islamic 8-point star aura painter.
/// Eliminates the off-center vertical arch seam seen on the previous splash.
class _CenteredSplashAuraPainter extends CustomPainter {
  final double rotationRadians;
  final bool isDark;

  const _CenteredSplashAuraPainter({
    required this.rotationRadians,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.42);

    // Soft luminous radial glow centered behind logo
    final glowRadius = math.max(size.width, size.height) * 0.48;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? [
                const Color(0xFF22D3EE).withValues(alpha: 0.24),
                Colors.transparent,
              ]
            : [
                Colors.white.withValues(alpha: 0.58),
                Colors.white.withValues(alpha: 0.0),
              ],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(center, glowRadius, glowPaint);

    // Symmetrical rotating geometric rings
    final ringPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.14)
          : const Color(0xFF0284C7).withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    final starPaint = Paint()
      ..color = isDark
          ? const Color(0xFFA5F3FC).withValues(alpha: 0.14)
          : const Color(0xFF059669).withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(center, size.width * 0.36, ringPaint);
    canvas.drawCircle(center, size.width * 0.46, ringPaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationRadians);
    canvas.translate(-center.dx, -center.dy);
    _drawEightPointStar(canvas, center, size.width * 0.40, starPaint);
    _drawEightPointStar(canvas, center, size.width * 0.30, ringPaint);
    canvas.restore();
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
  bool shouldRepaint(covariant _CenteredSplashAuraPainter oldDelegate) =>
      oldDelegate.rotationRadians != rotationRadians ||
      oldDelegate.isDark != isDark;
}
