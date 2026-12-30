import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

class CalorieChartPainter extends CustomPainter {
  const CalorieChartPainter({required this.dailyCalories, required this.targetCalorie});

  final List<int> dailyCalories;
  final int targetCalorie;

  static const Color _gridColor = Color.fromARGB(255, 82, 82, 82);
  static const double _barWidthRatio = 0.5;
  static const double _dashWidth = 6;
  static const double _dashGap = 3;

  int get _maxValue {
    int maxValue = targetCalorie;
    for (final int calories in dailyCalories) {
      if (calories > maxValue) {
        maxValue = calories;
      }
    }
    return maxValue;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double columnWidth = size.width / dailyCalories.length;
    _drawGrid(canvas, size, columnWidth);

    final int maxValue = _maxValue;
    if (maxValue <= 0) {
      return;
    }
    _drawBars(canvas, size, columnWidth, maxValue);
    _drawTargetLine(canvas, size, maxValue);
  }

  void _drawGrid(Canvas canvas, Size size, double columnWidth) {
    final Paint gridPaint = Paint();
    gridPaint.color = _gridColor;
    gridPaint.strokeWidth = 1;

    for (int i = 0; i <= 2; i++) {
      final double y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (int i = 1; i < dailyCalories.length; i++) {
      final double x = columnWidth * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
  }

  void _drawBars(Canvas canvas, Size size, double columnWidth, int maxValue) {
    final Paint barPaint = Paint();
    barPaint.color = ElementColors.calorieRing;

    final double barWidth = columnWidth * _barWidthRatio;
    for (int i = 0; i < dailyCalories.length; i++) {
      final double barHeight = size.height * dailyCalories[i] / maxValue;
      final double left = columnWidth * i + (columnWidth - barWidth) / 2;
      final double top = size.height - barHeight;
      canvas.drawRect(Rect.fromLTWH(left, top, barWidth, barHeight), barPaint);
    }
  }

  void _drawTargetLine(Canvas canvas, Size size, int maxValue) {
    final Paint linePaint = Paint();
    linePaint.color = Colors.white;
    linePaint.strokeWidth = 2;

    final double y = size.height - size.height * targetCalorie / maxValue;
    double x = 0;
    while (x < size.width) {
      double dashEnd = x + _dashWidth;
      if (dashEnd > size.width) {
        dashEnd = size.width;
      }
      canvas.drawLine(Offset(x, y), Offset(dashEnd, y), linePaint);
      x = x + _dashWidth + _dashGap;
    }
  }

  @override
  bool shouldRepaint(CalorieChartPainter oldDelegate) {
    return oldDelegate.dailyCalories != dailyCalories || oldDelegate.targetCalorie != targetCalorie;
  }
}
