import 'package:flutter/material.dart';

import 'exercise_option.dart';

/// 樣板中的單一訓練動作項目（不可變值物件）。
class WorkoutExerciseItem {
  const WorkoutExerciseItem({
    required this.name,
    required this.sets,
    this.categoryLabel,
    this.icon = Icons.fitness_center,
    this.usesWeight = true,
  }) : assert(sets > 0, 'sets must be greater than 0');

  final String name;
  final int sets;
  final String? categoryLabel;
  final IconData icon;
  final bool usesWeight;

  /// 樣板卡片列表用的精簡顯示文字，例如：`平臥划舉 (啞鈴) x1`。
  String get displayLabel => '$name x$sets';

  /// 計劃詳情頁用的顯示文字，例如：`平臥划舉 (啞鈴) x 1`。
  String get detailTitle => '$name x $sets';

  WorkoutExerciseItem copyWith({
    String? name,
    int? sets,
    String? categoryLabel,
    IconData? icon,
    bool? usesWeight,
  }) {
    return WorkoutExerciseItem(
      name: name ?? this.name,
      sets: sets ?? this.sets,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      icon: icon ?? this.icon,
      usesWeight: usesWeight ?? this.usesWeight,
    );
  }
}

/// 訓練樣板資料模型（不可變，封裝內部動作清單）。
class WorkoutTemplate {
  WorkoutTemplate({
    required this.id,
    required this.title,
    required List<WorkoutExerciseItem> exercises,
    this.isNew = false,
  }) : _exercises = List<WorkoutExerciseItem>.unmodifiable(exercises);

  /// 依據使用者挑選的動作清單組裝新的訓練樣板，並自動彙整目標肌群作為標題。
  factory WorkoutTemplate.fromOptions({
    required String id,
    required List<ExerciseOption> options,
    int defaultSets = 3,
    bool isNew = true,
  }) {
    final List<String> groupLabels = <String>[];
    for (final ExerciseOption option in options) {
      final String label = option.bodyGroup.label;
      if (!groupLabels.contains(label)) {
        groupLabels.add(label);
      }
    }

    final String summaryTitle =
        groupLabels.isEmpty ? '自訂計劃' : groupLabels.join(', ');

    final List<WorkoutExerciseItem> items = options
        .map(
          (ExerciseOption option) => WorkoutExerciseItem(
            name: option.name,
            sets: defaultSets,
            categoryLabel: option.bodyGroup.label,
            icon: option.icon,
          ),
        )
        .toList(growable: false);

    return WorkoutTemplate(
      id: id,
      title: summaryTitle,
      exercises: items,
      isNew: isNew,
    );
  }

  final String id;
  final String title;
  final bool isNew;
  final List<WorkoutExerciseItem> _exercises;

  /// 僅提供唯讀清單，防止外部直接改動內部狀態。
  List<WorkoutExerciseItem> get exercises => _exercises;

  WorkoutTemplate copyWith({
    String? id,
    String? title,
    List<WorkoutExerciseItem>? exercises,
    bool? isNew,
  }) {
    return WorkoutTemplate(
      id: id ?? this.id,
      title: title ?? this.title,
      exercises: exercises ?? _exercises,
      isNew: isNew ?? this.isNew,
    );
  }
}
