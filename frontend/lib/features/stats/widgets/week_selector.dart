import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

class WeekSelector extends StatelessWidget {
  const WeekSelector({super.key, required this.weeksAgo, required this.daysOfWeek, required this.onChanged});

  final int weeksAgo;
  final List<DateTime> Function(int weeksAgo) daysOfWeek;
  final ValueChanged<int> onChanged;

  static const double _height = 50;
  static const int _menuWeekCount = 8;

  String _labelFor(int weeks) {
    if (weeks == 0) {
      return '本週';
    }
    if (weeks == 1) {
      return '上週';
    }
    final List<DateTime> days = daysOfWeek(weeks);
    final DateTime first = days.first;
    final DateTime last = days.last;
    return '${first.month}/${first.day} - ${last.month}/${last.day}';
  }

  Widget _buildArrow(IconData icon, String tooltip, VoidCallback? onPressed) {
    return SizedBox(
      width: 60,
      height: _height,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        iconSize: 30,
        color: ElementColors.lightUi,
        disabledColor: Colors.white24,
      ),
    );
  }

  Widget _buildMenu() {
    return PopupMenuButton<int>(
      tooltip: '選擇週次',
      initialValue: weeksAgo,
      position: PopupMenuPosition.under,
      color: ElementColors.panelBg,
      onSelected: onChanged,
      itemBuilder: (BuildContext context) {
        final List<PopupMenuEntry<int>> items = <PopupMenuEntry<int>>[];
        for (int i = 0; i < _menuWeekCount; i++) {
          items.add(
            PopupMenuItem<int>(
              value: i,
              child: Text(_labelFor(i), style: const TextStyle(color: Colors.white, fontSize: 16)),
            ),
          );
        }
        return items;
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(_labelFor(weeksAgo), style: const TextStyle(color: Colors.white, fontSize: 16)),
            ),
            const Icon(Icons.arrow_drop_down, color: ElementColors.lightUi, size: 30),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    VoidCallback? onNext;
    if (weeksAgo > 0) {
      onNext = () {
        onChanged(weeksAgo - 1);
      };
    }

    const Widget line = VerticalDivider(width: 1, thickness: 1, color: ElementColors.panelBorder);

    return Material(
      color: ElementColors.panelBg,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: _height,
        child: Row(
          children: <Widget>[
            _buildArrow(Icons.arrow_left, '前一週', () {
              onChanged(weeksAgo + 1);
            }),
            line,
            Expanded(child: _buildMenu()),
            line,
            _buildArrow(Icons.arrow_right, '後一週', onNext),
          ],
        ),
      ),
    );
  }
}
