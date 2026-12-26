import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';

/// Custom-drawn lunar phase indicator matching the current Hijri day.
class CrescentBadge extends StatelessWidget {
  const CrescentBadge({
    super.key,
    required this.day,
    required this.monthLength,
    this.size = 44,
    this.litColor,
    this.shadowColor,
    this.borderColor,
  });

  final int day;
  final int monthLength;
  final double size;
  final Color? litColor;
  final Color? shadowColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final resolvedLit = litColor ?? palette.heroGold;
    final resolvedShadow = shadowColor ?? palette.heroEnd;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MoonPhasePainter(
          day: day,
          monthLength: monthLength,
          litColor: resolvedLit,
          shadowColor: resolvedShadow,
          borderColor: borderColor ?? resolvedLit.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}

class _MoonPhasePainter extends CustomPainter {
  _MoonPhasePainter({
    required this.day,
    required this.monthLength,
    required this.litColor,
    required this.shadowColor,
    required this.borderColor,
  });

  final int day;
  final int monthLength;
  final Color litColor;
  final Color shadowColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 1.5;

    final darkPaint = Paint()..color = shadowColor;
    final lightPaint = Paint()..color = litColor;
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    canvas.save();
    canvas.clipPath(clipPath);

    // Base dark disc
    canvas.drawCircle(center, radius, darkPaint);

    final safeLength = monthLength <= 0 ? 30 : monthLength;
    final phase = ((day - 1) / safeLength).clamp(0.0, 1.0);
    // cos(2*pi*phase): +1 at new moon, 0 at quarters, -1 at full moon
    final terminatorX = math.cos(2 * math.pi * phase) * radius;
    final isWaxing = phase <= 0.5;

    // Draw lit half-circle (right side when waxing, left side when waning)
    final litPath = Path();
    if (isWaxing) {
      litPath.arcTo(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi,
        false,
      );
    } else {
      litPath.arcTo(
        Rect.fromCircle(center: center, radius: radius),
        math.pi / 2,
        math.pi,
        false,
      );
    }
    litPath.close();
    canvas.drawPath(litPath, lightPaint);

    // Draw elliptical terminator overlay
    final ovalRect = Rect.fromCenter(
      center: center,
      width: terminatorX.abs() * 2,
      height: radius * 2,
    );
    final useLightOval = (isWaxing && terminatorX < 0) ||
        (!isWaxing && terminatorX < 0);
    canvas.drawOval(ovalRect, useLightOval ? lightPaint : darkPaint);

    canvas.restore();

    canvas.drawCircle(center, radius, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _MoonPhasePainter oldDelegate) {
    return oldDelegate.day != day ||
        oldDelegate.monthLength != monthLength ||
        oldDelegate.litColor != litColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.borderColor != borderColor;
  }
}
