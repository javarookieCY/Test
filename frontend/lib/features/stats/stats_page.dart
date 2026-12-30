import 'package:flutter/material.dart';

import '../../database/database_service.dart';
import '../../user/user_profile.dart';
import '../../utils/constants.dart';
import 'widgets/calorie_card.dart';
import 'widgets/week_selector.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() {
    return _StatsPageState();
  }
}

class _StatsPageState extends State<StatsPage> {
  static const int _defaultTargetCalorie = 2000;

  int _weeksAgo = 0;
  int _targetCalorie = _defaultTargetCalorie;
  List<int> _dailyCalories = <int>[0, 0, 0, 0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    _loadWeek();
  }

  List<DateTime> _daysOfWeek(int weeksAgo) {
    final DateTime now = DateTime.now();
    final int mondayDay = now.day - (now.weekday - 1) - weeksAgo * 7;
    final List<DateTime> days = <DateTime>[];
    for (int i = 0; i < 7; i++) {
      days.add(DateTime(now.year, now.month, mondayDay + i));
    }
    return days;
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  Future<void> _loadWeek() async {
    final int weeksAgo = _weeksAgo;
    final List<String> dateKeys = <String>[];
    for (final DateTime day in _daysOfWeek(weeksAgo)) {
      dateKeys.add(_dateKey(day));
    }

    final UserProfile? profile = await DatabaseService.instance.getUserProfile();
    final List<Map<String, dynamic>> rows = await DatabaseService.instance.getMealFoodsByDates(dateKeys);

    final List<int> dailyCalories = <int>[0, 0, 0, 0, 0, 0, 0];
    for (final Map<String, dynamic> row in rows) {
      final int dayIndex = dateKeys.indexOf(row['date'] as String);
      final int calories = row['calories'] as int;
      dailyCalories[dayIndex] = dailyCalories[dayIndex] + calories;
    }

    if (!mounted || weeksAgo != _weeksAgo) {
      return;
    }
    setState(() {
      _dailyCalories = dailyCalories;
      if (profile != null) {
        _targetCalorie = profile.targets.calories;
      }
    });
  }

  void _changeWeek(int weeksAgo) {
    setState(() {
      _weeksAgo = weeksAgo;
      _dailyCalories = <int>[0, 0, 0, 0, 0, 0, 0];
    });
    _loadWeek();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElementColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
          children: <Widget>[
            WeekSelector(weeksAgo: _weeksAgo, daysOfWeek: _daysOfWeek, onChanged: _changeWeek),
            const SizedBox(height: 16),
            CalorieCard(
              days: _daysOfWeek(_weeksAgo),
              dailyCalories: _dailyCalories,
              targetCalorie: _targetCalorie,
            ),
          ],
        ),
      ),
    );
  }
}
