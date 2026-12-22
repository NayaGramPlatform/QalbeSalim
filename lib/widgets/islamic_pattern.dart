import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Ornate, balanced Islamic geometric star-rosette lattice painter.
/// Draws double-layered 8-point stars (Rub el Hizb), delicate inner petals,
/// cardinal diamond accents, and harmonious concentric halo rings with
/// ZERO harsh vertical seams slicing across cards or banners.
class IslamicGeometricPainter extends CustomPainter {
  final Color color;
  final double rotationRadians;

  const IslamicGeometricPainter({
    this.color = const Color(0x3EFFFFFF),
    this.rotationRadians = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final baseAlpha = color.a;
    final mainPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.72;
    final midPaint = Paint()
      ..color = color.withValues(alpha: (baseAlpha * 0.84).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.28;
    final softPaint = Paint()
      ..color = color.withValues(alpha: (baseAlpha * 0.58).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final fillDotPaint = Paint()
      ..color = color.withValues(alpha: (baseAlpha * 0.72).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    // 1. Primary right focal rosette
    final rightCenter = Offset(size.width * 0.87, size.height * 0.36);
    final rightRadius = (math.min(size.width, size.height) * 0.46).clamp(36.0, 112.0);
    _drawOrnateRosette(
      canvas,
      rightCenter,
      rightRadius,
      rotationRadians,
      mainPaint,
      midPaint,
      softPaint,
      fillDotPaint,
    );

    // 2. Harmonious opposite-corner echo rosette
    final leftCenter = Offset(size.width * 0.09, size.height * 0.84);
    final leftRadius = rightRadius * 0.74;
    _drawOrnateRosette(
      canvas,
      leftCenter,
      leftRadius,
      -rotationRadians * 0.70,
      midPaint,
      softPaint,
      softPaint,
      fillDotPaint,
    );

    // 3. Delicate top-left small accent star on wider/taller cards
    if (size.width > 180 && size.height > 92) {
      final accentCenter = Offset(size.width * 0.14, size.height * 0.15);
      final accentR = rightRadius * 0.36;
      canvas.save();
      canvas.translate(accentCenter.dx, accentCenter.dy);
      canvas.rotate(rotationRadians * 0.55 + math.pi / 8);
      canvas.translate(-accentCenter.dx, -accentCenter.dy);
      _drawEightPointStar(canvas, accentCenter, accentR, midPaint);
      canvas.drawCircle(accentCenter, accentR * 0.38, softPaint);
      canvas.restore();
    }
  }

  void _drawOrnateRosette(
    Canvas canvas,
    Offset center,
    double radius,
    double rotation,
    Paint outerPaint,
    Paint innerPaint,
    Paint haloPaint,
    Paint dotPaint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.translate(-center.dx, -center.dy);

    // Outer double 8-point star
    _drawEightPointStar(canvas, center, radius, outerPaint);
    // Offset inner 8-point star (16-point shimmer effect)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 8);
    canvas.translate(-center.dx, -center.dy);
    _drawEightPointStar(canvas, center, radius * 0.74, innerPaint);
    canvas.restore();

    // Inner core star + delicate radial spokes + concentric rings
    _drawEightPointStar(canvas, center, radius * 0.44, innerPaint);
    canvas.drawCircle(center, radius * 1.18, haloPaint);
    canvas.drawCircle(center, radius * 1.02, innerPaint);
    canvas.drawCircle(center, radius * 0.22, outerPaint);

    // 8 delicate compass rays linking core to outer tips
    for (int i = 0; i < 8; i++) {
      final ang = i * (math.pi / 4);
      final innerPt = Offset(
        center.dx + radius * 0.22 * math.cos(ang),
        center.dy + radius * 0.22 * math.sin(ang),
      );
      final outerPt = Offset(
        center.dx + radius * 0.98 * math.cos(ang),
        center.dy + radius * 0.98 * math.sin(ang),
      );
      canvas.drawLine(innerPt, outerPt, haloPaint);
    }

    // 8 cardinal/diagonal jewel dots between star points
    for (int i = 0; i < 8; i++) {
      final ang = i * (math.pi / 4) + math.pi / 8;
      final pt = Offset(
        center.dx + radius * 1.10 * math.cos(ang),
        center.dy + radius * 1.10 * math.sin(ang),
      );
      canvas.drawCircle(pt, 2.35, dotPaint);
    }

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

/// Low-CPU, battery-friendly gentle geometric overlay with smooth rotation + luminous shimmer pulse.
/// Wraps in RepaintBoundary and disables animation automatically when system Reduce Motion is enabled.
class AnimatedIslamicPatternOverlay extends StatefulWidget {
  final Color color;
  final Duration duration;

  const AnimatedIslamicPatternOverlay({
    super.key,
    this.color = const Color(0x3EFFFFFF),
    this.duration = const Duration(seconds: 24),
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
        builder: (_, __) {
          // Gentle calm breathing shimmer (0.82 -> 1.0) paired with slow geometric rotation
          final pulse = 0.82 + 0.18 * (0.5 + 0.5 * math.sin(_ctrl.value * 4 * math.pi));
          final tinted = widget.color.withValues(
            alpha: (widget.color.a * pulse).clamp(0.0, 1.0),
          );
          return CustomPaint(
            painter: IslamicGeometricPainter(
              color: tinted,
              rotationRadians: _ctrl.value * 2 * math.pi,
            ),
          );
        },
      ),
    );
  }
}
