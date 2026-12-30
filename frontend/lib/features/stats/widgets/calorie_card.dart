import 'package:flutter/material.dart';

import '../../../utils/constants.dart';
import '../../diet/theme/diet_palette.dart';
import 'calorie_chart_painter.dart';

class CalorieCard extends StatelessWidget {
  const CalorieCard({super.key, required this.days, required this.dailyCalories, required this.targetCalorie});

  final List<DateTime> days;
  final List<int> dailyCalories;
  final int targetCalorie;

  static const double _chartHeight = 150;
  static const List<String> _weekdayNames = <String>['一', '二', '三', '四', '五', '六', '日'];

  int get _total {
    int total = 0;
    for (final int calories in dailyCalories) {
      total = total + calories;
    }
    return total;
  }

  int get _average {
    int recordedDays = 0;
    for (final int calories in dailyCalories) {
      if (calories > 0) {
        recordedDays = recordedDays + 1;
      }
    }
    if (recordedDays == 0) {
      return 0;
    }
    return (_total / recordedDays).round();
  }

  Widget _buildDayLabels() {
    final List<Widget> labels = <Widget>[];
    for (int i = 0; i < days.length; i++) {
      labels.add(
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${_weekdayNames[i]} ${days[i].day}',
              style: const TextStyle(color: DietPalette.textMuted, fontSize: 13),
            ),
          ),
        ),
      );
    }
    return Row(children: labels);
  }

  @override
  Widget build(BuildContext context) {
    const TextStyle mutedStyle = TextStyle(color: DietPalette.textMuted, fontSize: 15);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 20),
      decoration: BoxDecoration(
        color: ElementColors.panelBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('卡路里', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(formatThousands(_total), style: const TextStyle(color: Colors.white, fontSize: 32)),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: <Widget>[
              Text('每天平均: ${formatThousands(_average)}', style: mutedStyle),
              Text('目標值: ${formatThousands(targetCalorie)} kcal', style: mutedStyle),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: _chartHeight,
            child: CustomPaint(
              painter: CalorieChartPainter(dailyCalories: dailyCalories, targetCalorie: targetCalorie),
            ),
          ),
          const SizedBox(height: 10),
          _buildDayLabels(),
        ],
      ),
    );
  }
}
