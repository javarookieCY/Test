import 'exercise_option.dart';

/// 樣板中的單一訓練動作項目（不可變值物件）。
class WorkoutExerciseItem {
  const WorkoutExerciseItem({
    required this.name,
    required this.sets,
  }) : assert(sets > 0, 'sets must be greater than 0');

  final String name;
  final int sets;

  /// 組合畫面顯示用的動作與組數文字。
  String get displayLabel => '$name x$sets';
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
}
