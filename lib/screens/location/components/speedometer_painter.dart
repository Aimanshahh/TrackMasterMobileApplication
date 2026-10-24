import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'dart:math' as math;

class SpeedometerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = size.width * 0.116; // scaled stroke width
    final Rect rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      (size.height * 2) - strokeWidth,
    );

    final Paint paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Segment 1 (light pink)
    paint.color = AppColors.kTrackRed;
    canvas.drawArc(rect, math.pi, math.pi * 0.4, false, paint);

    // Segment 2 (medium pink/coral)
    paint.color = AppColors.kSpeedometerMediumPink;
    canvas.drawArc(rect, math.pi * 1.4, math.pi * 0.3, false, paint);

    // Segment 3 (bright red)
    paint.color = AppColors.kPrimary;
    canvas.drawArc(rect, math.pi * 1.7, math.pi * 0.3, false, paint);

    final Offset center = Offset(size.width / 2, size.height);

    // Draw the black pointer needle
    final Paint needlePaint = Paint()
      ..color = AppColors.kBlack.withValues(alpha: 0.87)
      ..strokeWidth = size.width * 0.03 // scaled thickness
      ..strokeCap = StrokeCap.round;

    final double needleLength = size.width * 0.4; // scaled length
    const double angle = -math.pi * 0.18;
    final double endX = center.dx + needleLength * math.cos(angle);
    final double endY = center.dy + needleLength * math.sin(angle);

    canvas.drawLine(center, Offset(endX, endY), needlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
