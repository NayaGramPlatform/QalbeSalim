import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Harmonious Islamic geometric watermark painter.
/// Renders balanced 8-point Rub el Hizb stars and soft concentric rings with
/// ZERO harsh vertical seams slicing across cards or hero banners.
class IslamicGeometricPainter extends CustomPainter {
  final Color color;
  final double rotationRadians;

  const IslamicGeometricPainter({
    this.color = const Color(0x22FFFFFF),
    this.rotationRadians = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final mainPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    final softPaint = Paint()
      ..color = color.withValues(alpha: (color.a * 0.65).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Right focal star rosette
    final rightCenter = Offset(size.width * 0.88, size.height * 0.34);
    final rightRadius = (math.min(size.width, size.height) * 0.42).clamp(36.0, 92.0);
    canvas.save();
    canvas.translate(rightCenter.dx, rightCenter.dy);
    canvas.rotate(rotationRadians);
    canvas.translate(-rightCenter.dx, -rightCenter.dy);
    _drawEightPointStar(canvas, rightCenter, rightRadius, mainPaint);
    _drawEightPointStar(canvas, rightCenter, rightRadius * 0.62, softPaint);
    canvas.drawCircle(rightCenter, rightRadius * 1.18, softPaint);
    canvas.restore();

    // Subtle opposite-corner echo rosette for harmonious balance
    final leftCenter = Offset(size.width * 0.08, size.height * 0.86);
    final leftRadius = rightRadius * 0.68;
    canvas.save();
    canvas.translate(leftCenter.dx, leftCenter.dy);
    canvas.rotate(-rotationRadians * 0.7);
    canvas.translate(-leftCenter.dx, -leftCenter.dy);
    _drawEightPointStar(canvas, leftCenter, leftRadius, softPaint);
    canvas.drawCircle(leftCenter, leftRadius * 1.2, softPaint);
    canvas.restore();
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
    this.color = const Color(0x22FFFFFF),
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
