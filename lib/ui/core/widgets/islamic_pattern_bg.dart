import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';

/// Subtle geometric 8-point Islamic star pattern painted locally with zero assets.
class IslamicPatternBackground extends StatelessWidget {
  const IslamicPatternBackground({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.gradientColors,
    this.patternColor,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final List<Color>? gradientColors;
  final Color? patternColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colors = gradientColors ?? [palette.heroStart, palette.heroEnd];

    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: colors,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _GeometricPatternPainter(
                color: patternColor ?? Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GeometricPatternPainter extends CustomPainter {
  _GeometricPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const spacing = 54.0;
    const starRadius = 19.0;

    for (var y = -spacing; y < size.height + spacing; y += spacing) {
      for (var x = -spacing; x < size.width + spacing; x += spacing) {
        final offsetX = ((y ~/ spacing).isOdd) ? x + spacing / 2 : x;
        _drawEightPointStar(canvas, Offset(offsetX, y), starRadius, paint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path1 = Path();
    final path2 = Path();
    for (var i = 0; i < 4; i++) {
      final a1 = (i * math.pi / 2);
      final a2 = a1 + math.pi / 4;
      final p1 = Offset(
        center.dx + radius * math.cos(a1),
        center.dy + radius * math.sin(a1),
      );
      final p2 = Offset(
        center.dx + radius * math.cos(a2),
        center.dy + radius * math.sin(a2),
      );
      if (i == 0) {
        path1.moveTo(p1.dx, p1.dy);
        path2.moveTo(p2.dx, p2.dy);
      } else {
        path1.lineTo(p1.dx, p1.dy);
        path2.lineTo(p2.dx, p2.dy);
      }
    }
    path1.close();
    path2.close();
    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant _GeometricPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
