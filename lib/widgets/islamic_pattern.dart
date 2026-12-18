import 'dart:math' as math;
import 'package:flutter/material.dart';

class IslamicGeometricPainter extends CustomPainter {
  final Color color;
  final double rotationRadians;

  const IslamicGeometricPainter({
    this.color = const Color(0x18FFFFFF),
    this.rotationRadians = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    final center = Offset(size.width * 0.86, size.height * 0.26);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationRadians);
    canvas.translate(-center.dx, -center.dy);
    _drawEightPointStar(canvas, center, 86, paint);
    _drawEightPointStar(canvas, center, 54, paint);
    canvas.drawCircle(center, 106, paint);
    canvas.restore();

    final archPaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()
      ..moveTo(size.width * 0.62, size.height)
      ..lineTo(size.width * 0.62, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.62, size.height * 0.14, size.width * 0.86, size.height * 0.04)
      ..quadraticBezierTo(size.width * 1.1, size.height * 0.14, size.width * 1.1, size.height * 0.45)
      ..lineTo(size.width * 1.1, size.height);
    canvas.drawPath(path, archPaint);
  }

  void _drawEightPointStar(Canvas canvas, Offset center, double radius, Paint paint) {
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
  bool shouldRepaint(covariant IslamicGeometricPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.rotationRadians != rotationRadians;
}

/// Low-CPU, battery-friendly gentle geometric overlay.
/// Wraps in RepaintBoundary and disables animation automatically when system Reduce Motion is enabled.
class AnimatedIslamicPatternOverlay extends StatefulWidget {
  final Color color;
  final Duration duration;

  const AnimatedIslamicPatternOverlay({
    super.key,
    this.color = const Color(0x160284C7),
    this.duration = const Duration(seconds: 48),
  });

  @override
  State<AnimatedIslamicPatternOverlay> createState() => _AnimatedIslamicPatternOverlayState();
}

class _AnimatedIslamicPatternOverlayState extends State<AnimatedIslamicPatternOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduceMotion) {
        _ctrl.repeat();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      return RepaintBoundary(
        child: CustomPaint(
          painter: IslamicGeometricPainter(color: widget.color),
        ),
      );
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          painter: IslamicGeometricPainter(
            color: widget.color,
            rotationRadians: _ctrl.value * 2 * math.pi,
          ),
        ),
      ),
    );
  }
}
