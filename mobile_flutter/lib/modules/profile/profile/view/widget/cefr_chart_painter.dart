import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/languages.dart';

/// Level (0..6) over time: a band per CEFR level, a dot per test.
class CefrChartPainter extends CustomPainter {
  CefrChartPainter(
      {required this.points,
      required this.lp,
      required this.line,
      required this.grid,
      required this.label});
  final List<double> points; // 0..6
  final Lp lp;
  final Color line;
  final Color grid;
  final Color label;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 30.0;
    final w = size.width - left - 8;
    final h = size.height - 8;
    double yOf(double v) => 4 + h - (v / 6) * h;
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    // Level bands with labels (LTR chart).
    for (var i = 0; i < cefrLevels.length; i++) {
      final y = yOf(i + 0.5);
      canvas.drawLine(Offset(left, yOf(i.toDouble())),
          Offset(left + w, yOf(i.toDouble())), gridPaint);
      final (c, _) = lp.cefr(cefrLevels[i]);
      final tp = TextPainter(
        text: TextSpan(
            text: cefrLevels[i],
            style: TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w700, color: c)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }
    final xs = [
      for (var i = 0; i < points.length; i++)
        left + (points.length == 1 ? w / 2 : w * i / (points.length - 1))
    ];
    if (points.length > 1) {
      final path = Path()..moveTo(xs[0], yOf(points[0]));
      for (var i = 1; i < points.length; i++) {
        path.lineTo(xs[i], yOf(points[i]));
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = line
            ..strokeWidth = 2.5
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round);
    }
    for (var i = 0; i < points.length; i++) {
      final (c, _) = lp.cefr(cefrLevels[points[i].floor().clamp(0, 5)]);
      canvas.drawCircle(Offset(xs[i], yOf(points[i])), 5.5, Paint()..color = c);
      canvas.drawCircle(
          Offset(xs[i], yOf(points[i])),
          5.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }
  }

  @override
  bool shouldRepaint(CefrChartPainter old) =>
      old.points != points || old.line != line;
}
