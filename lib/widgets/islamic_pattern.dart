import 'dart:math' as math;
import 'package:flutter/material.dart';

class IslamicGeometricPainter extends CustomPainter {
  final Color color;
  const IslamicGeometricPainter({this.color = const Color(0x18FFFFFF)});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    final center = Offset(size.width * 0.86, size.height * 0.24);
    _drawEightPointStar(canvas, center, 86, paint);
    _drawEightPointStar(canvas, center, 56, paint);
    canvas.drawCircle(center, 108, paint);

    final archPaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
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
  bool shouldRepaint(covariant IslamicGeometricPainter oldDelegate) => oldDelegate.color != color;
}
