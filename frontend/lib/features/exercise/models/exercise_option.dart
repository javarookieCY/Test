import 'package:flutter/material.dart';

/// 訓練動作的五大目標肌群部位。
enum ExerciseBodyGroup {
  chest('胸'),
  back('背'),
  shoulders('肩'),
  legs('腿'),
  abs('腹');

  const ExerciseBodyGroup(this.label);

  final String label;
}

/// 左上部位篩選選單的選項（包含「全部」與五大肌群）。
enum ExerciseGroupFilter {
  all('全部', null),
  chest('胸', ExerciseBodyGroup.chest),
  back('背', ExerciseBodyGroup.back),
  shoulders('肩', ExerciseBodyGroup.shoulders),
  legs('腿', ExerciseBodyGroup.legs),
  abs('腹', ExerciseBodyGroup.abs);

  const ExerciseGroupFilter(this.label, this.bodyGroup);

  final String label;
  final ExerciseBodyGroup? bodyGroup;

  bool matches(ExerciseBodyGroup group) {
    return bodyGroup == null || bodyGroup == group;
  }
}

/// 運動選擇清單中的單一動作選項（不可變值物件）。
class ExerciseOption {
  const ExerciseOption({
    required this.id,
    required this.name,
    required this.englishName,
    required this.bodyGroup,
    required this.icon,
  });

  final String id;
  final String name;
  final String englishName;
  final ExerciseBodyGroup bodyGroup;
  final IconData icon;
}
