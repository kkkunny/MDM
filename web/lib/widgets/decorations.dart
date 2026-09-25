import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 柔和的山丘/云朵/嫩芽装饰（近似设计稿，纯矢量无图片资源）
class SoftScene extends StatelessWidget {
  final bool showClouds;
  final bool showSprout;

  const SoftScene({super.key, this.showClouds = true, this.showSprout = true});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SoftScenePainter(showClouds: showClouds, showSprout: showSprout),
      child: const SizedBox.expand(),
    );
  }
}

class _SoftScenePainter extends CustomPainter {
  final bool showClouds;
  final bool showSprout;

  _SoftScenePainter({required this.showClouds, required this.showSprout});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (showClouds) {
      final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
      _drawCloud(canvas, Offset(w * 0.14, h * 0.20), w * 0.085, cloudPaint);
      _drawCloud(canvas, Offset(w * 0.84, h * 0.12), w * 0.065, cloudPaint);
      _drawCloud(canvas, Offset(w * 0.66, h * 0.34), w * 0.045, cloudPaint);
    }

    final backHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.70)
      ..quadraticBezierTo(w * 0.26, h * 0.40, w * 0.54, h * 0.68)
      ..quadraticBezierTo(w * 0.78, h * 0.90, w, h * 0.62)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()..color = const Color(0xFF9CC8F0).withValues(alpha: 0.30),
    );

    final frontHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.34, h * 0.60, w * 0.66, h * 0.86)
      ..quadraticBezierTo(w * 0.86, h * 1.0, w, h * 0.84)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      frontHill,
      Paint()..color = const Color(0xFF7BD8A8).withValues(alpha: 0.34),
    );

    if (showSprout) {
      final stemPaint = Paint()
        ..color = const Color(0xFF6FCF97)
        ..strokeWidth = math.max(1.6, w * 0.008)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final base = Offset(w * 0.30, h * 0.98);
      final top = Offset(w * 0.31, h * 0.48);
      final stem = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(w * 0.27, h * 0.72, top.dx, top.dy);
      canvas.drawPath(stem, stemPaint);
      _drawLeaf(canvas, top, -1, w * 0.075, h * 0.17);
      _drawLeaf(canvas, Offset(w * 0.30, h * 0.66), 1, w * 0.062, h * 0.13);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double radius, Paint paint) {
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center.translate(radius * 0.9, radius * 0.18), radius * 0.72, paint);
    canvas.drawCircle(center.translate(-radius * 0.9, radius * 0.2), radius * 0.66, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, radius * 0.45),
          width: radius * 2.6,
          height: radius * 1.1,
        ),
        Radius.circular(radius),
      ),
      paint,
    );
  }

  void _drawLeaf(Canvas canvas, Offset origin, double direction, double width, double height) {
    final leaf = Path()
      ..moveTo(origin.dx, origin.dy)
      ..quadraticBezierTo(
        origin.dx + width * direction,
        origin.dy - height * 0.45,
        origin.dx + width * direction,
        origin.dy - height,
      )
      ..quadraticBezierTo(
        origin.dx + width * 0.1 * direction,
        origin.dy - height * 0.55,
        origin.dx,
        origin.dy,
      )
      ..close();
    canvas.drawPath(leaf, Paint()..color = const Color(0xFF6FCF97).withValues(alpha: 0.8));
  }

  @override
  bool shouldRepaint(covariant _SoftScenePainter oldDelegate) =>
      oldDelegate.showClouds != showClouds || oldDelegate.showSprout != showSprout;
}
