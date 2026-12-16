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

  /// 將圖示對應為資料庫可儲存的字串鍵值（保留 const IconData 以支援 tree-shaking）。
  static String iconKeyFromData(IconData icon) {
    if (icon == Icons.sports_gymnastics) {
      return 'sports_gymnastics';
    }
    if (icon == Icons.accessibility_new) {
      return 'accessibility_new';
    }
    if (icon == Icons.directions_run) {
      return 'directions_run';
    }
    if (icon == Icons.self_improvement) {
      return 'self_improvement';
    }
    return 'fitness_center';
  }

  /// 將資料庫儲存的圖示鍵值還原為對應的 const IconData。
  static IconData iconDataFromKey(String? key) {
    switch (key) {
      case 'sports_gymnastics':
        return Icons.sports_gymnastics;
      case 'accessibility_new':
        return Icons.accessibility_new;
      case 'directions_run':
        return Icons.directions_run;
      case 'self_improvement':
        return Icons.self_improvement;
      case 'fitness_center':
      default:
        return Icons.fitness_center;
    }
  }

  /// 轉換為寫入 `workout_template_exercises` 資料表的欄位格式。
  Map<String, Object?> toDbMap({
    required String templateId,
    required int position,
  }) {
    return <String, Object?>{
      'template_id': templateId,
      'position': position,
      'name': name,
      'sets': sets,
      'category_label': categoryLabel,
      'icon_key': iconKeyFromData(icon),
      'uses_weight': usesWeight ? 1 : 0,
    };
  }

  /// 從 `workout_template_exercises` 資料列還原單一訓練動作。
  factory WorkoutExerciseItem.fromDbMap(Map<String, Object?> map) {
    final int rawSets = (map['sets'] as int?) ?? 1;
    final int safeSets = rawSets > 0 ? rawSets : 1;
    final int rawUsesWeight = (map['uses_weight'] as int?) ?? 1;

    return WorkoutExerciseItem(
      name: map['name'] as String,
      sets: safeSets,
      categoryLabel: map['category_label'] as String?,
      icon: iconDataFromKey(map['icon_key'] as String?),
      usesWeight: rawUsesWeight == 1,
    );
  }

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

  /// 從 `workout_templates` 資料列與對應動作清單還原訓練樣板。
  factory WorkoutTemplate.fromDbMap(
    Map<String, Object?> map,
    List<WorkoutExerciseItem> exercises,
  ) {
    return WorkoutTemplate(
      id: map['id'] as String,
      title: map['title'] as String,
      exercises: exercises,
      isNew: ((map['is_new'] as int?) ?? 0) == 1,
    );
  }

  final String id;
  final String title;
  final bool isNew;
  final List<WorkoutExerciseItem> _exercises;

  /// 僅提供唯讀清單，防止外部直接改動內部狀態。
  List<WorkoutExerciseItem> get exercises => _exercises;

  /// 轉換為寫入 `workout_templates` 資料表的欄位格式。
  Map<String, Object?> toDbMap({required int sortOrder}) {
    return <String, Object?>{
      'id': id,
      'title': title,
      'is_new': isNew ? 1 : 0,
      'sort_order': sortOrder,
    };
  }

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

/// 首次初始化資料庫時寫入的預設訓練樣板清單（由上至下依序顯示）。
final List<WorkoutTemplate> kDefaultWorkoutTemplates = <WorkoutTemplate>[
  WorkoutTemplate(
    id: 'chest_shoulder',
    title: '胸, 肩',
    isNew: true,
    exercises: const <WorkoutExerciseItem>[
      WorkoutExerciseItem(
        name: '平臥划舉 (啞鈴)',
        sets: 1,
        categoryLabel: '胸',
        icon: Icons.fitness_center,
      ),
      WorkoutExerciseItem(
        name: '阿諾肩推 (啞鈴)',
        sets: 1,
        categoryLabel: '肩',
        icon: Icons.sports_gymnastics,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'back_biceps',
    title: '背與二頭',
    exercises: const <WorkoutExerciseItem>[
      WorkoutExerciseItem(
        name: '滑輪下拉',
        sets: 3,
        categoryLabel: '背',
        icon: Icons.accessibility_new,
      ),
      WorkoutExerciseItem(
        name: '俯身划船 (槓鈴)',
        sets: 3,
        categoryLabel: '背',
        icon: Icons.accessibility_new,
      ),
      WorkoutExerciseItem(
        name: '二頭彎舉 (啞鈴)',
        sets: 3,
        categoryLabel: '手臂',
        icon: Icons.fitness_center,
      ),
      WorkoutExerciseItem(
        name: '牧師椅彎舉 (啞鈴)',
        sets: 3,
        categoryLabel: '手臂',
        icon: Icons.fitness_center,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'chest_triceps',
    title: '胸與三頭',
    exercises: const <WorkoutExerciseItem>[
      WorkoutExerciseItem(
        name: '臥推 (槓鈴)',
        sets: 3,
        categoryLabel: '胸',
        icon: Icons.fitness_center,
      ),
      WorkoutExerciseItem(
        name: '上斜臥推 (槓鈴)',
        sets: 3,
        categoryLabel: '胸',
        icon: Icons.fitness_center,
      ),
      WorkoutExerciseItem(
        name: '頭顱粉碎者 (啞鈴)',
        sets: 3,
        categoryLabel: '手臂',
        icon: Icons.fitness_center,
      ),
      WorkoutExerciseItem(
        name: '三頭肌下壓 (滑輪)',
        sets: 3,
        categoryLabel: '手臂',
        icon: Icons.fitness_center,
      ),
    ],
  ),
];
