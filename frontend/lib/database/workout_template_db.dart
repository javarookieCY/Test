import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../features/exercise/models/workout_template.dart';
import 'database_service.dart';

/// 訓練樣板相關的兩張表：`workout_templates`、`workout_template_exercises`
extension WorkoutTemplateDb on DatabaseService {
  /// 取得所有訓練樣板，依 `sort_order` 由大到小排列（最新新增的在最上面）。
  Future<List<WorkoutTemplate>> getWorkoutTemplates() async {
    final Database db = await getDatabase;
    final List<Map<String, Object?>> templateRows = await db.query(
      'workout_templates',
      orderBy: 'sort_order DESC, rowid DESC',
    );

    if (templateRows.isEmpty) {
      return <WorkoutTemplate>[];
    }

    final List<Map<String, Object?>> exerciseRows = await db.query(
      'workout_template_exercises',
      orderBy: 'position ASC, id ASC',
    );

    final Map<String, List<WorkoutExerciseItem>> exercisesByTemplateId =
        <String, List<WorkoutExerciseItem>>{};
    for (final Map<String, Object?> row in exerciseRows) {
      final String templateId = row['template_id'] as String;
      exercisesByTemplateId
          .putIfAbsent(templateId, () => <WorkoutExerciseItem>[])
          .add(WorkoutExerciseItem.fromDbMap(row));
    }

    final List<WorkoutTemplate> templates = <WorkoutTemplate>[];
    for (final Map<String, Object?> row in templateRows) {
      final String id = row['id'] as String;
      final List<WorkoutExerciseItem> items =
          exercisesByTemplateId[id] ?? const <WorkoutExerciseItem>[];
      templates.add(WorkoutTemplate.fromDbMap(row, items));
    }
    return templates;
  }

  /// 新增一個訓練樣板及其動作清單，排在列表最上方。
  Future<void> insertWorkoutTemplate(WorkoutTemplate template) async {
    final Database db = await getDatabase;
    await db.transaction((Transaction txn) async {
      final List<Map<String, Object?>> rows = await txn.rawQuery(
        'SELECT COALESCE(MAX(sort_order), 0) AS max_order FROM workout_templates',
      );
      final int maxOrder = (rows.first['max_order'] as int?) ?? 0;
      final int nextOrder = maxOrder + 1;

      await txn.insert(
        'workout_templates',
        template.toDbMap(sortOrder: nextOrder),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (int i = 0; i < template.exercises.length; i++) {
        await txn.insert(
          'workout_template_exercises',
          template.exercises[i].toDbMap(
            templateId: template.id,
            position: i,
          ),
        );
      }
    });
  }

  /// 更新訓練樣板的標題與動作清單，並保留原有的顯示順序。
  Future<void> updateWorkoutTemplate(WorkoutTemplate template) async {
    final Database db = await getDatabase;
    await db.transaction((Transaction txn) async {
      await txn.update(
        'workout_templates',
        <String, Object?>{
          'title': template.title,
          'is_new': template.isNew ? 1 : 0,
        },
        where: 'id = ?',
        whereArgs: <Object?>[template.id],
      );

      await txn.delete(
        'workout_template_exercises',
        where: 'template_id = ?',
        whereArgs: <Object?>[template.id],
      );

      for (int i = 0; i < template.exercises.length; i++) {
        await txn.insert(
          'workout_template_exercises',
          template.exercises[i].toDbMap(
            templateId: template.id,
            position: i,
          ),
        );
      }
    });
  }

  /// 刪除指定訓練樣板及其底下的所有動作項目，回傳刪除的樣板筆數。
  Future<int> deleteWorkoutTemplate(String id) async {
    final Database db = await getDatabase;
    return db.transaction((Transaction txn) async {
      await txn.delete(
        'workout_template_exercises',
        where: 'template_id = ?',
        whereArgs: <Object?>[id],
      );
      return txn.delete(
        'workout_templates',
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    });
  }
}
