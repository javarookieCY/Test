import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_service.dart';

/// 修改餐點的結果
enum MealFoodEditResult {
  updated, // 改好了
  notFound, // 找不到那筆(可能已經被刪掉)
  nameTaken, // 同一天同一餐已經有這個名字的食物
}

/// 修改已經記錄的餐點。用 extension 加到 DatabaseService 上(跟 food_db.dart 同樣的寫法)，
/// 不動原本的 upsertMealFood。刪除直接用原本的 deleteMealFood。
extension MealFoodEditDb on DatabaseService {
  /// 只改某天某餐某樣食物的熱量，其他欄位(份數、營養素)保持不變。
  /// 回傳改到幾筆(正常是 1；0 代表找不到那筆)。
  Future<int> updateMealFoodCalories(String date, String mealTitle, String foodName, int calories) async {
    final Database db = await getDatabase;
    return db.update(
      'meal_foods',
      <String, Object?>{'calories': calories},
      where: 'date = ? AND meal_title = ? AND food_name = ?',
      whereArgs: <Object?>[date, mealTitle, foodName],
    );
  }

  /// 改某天某餐某樣食物的名稱和熱量，其他欄位(份數、營養素)保持不變。
  /// meal_foods 規定同一天同一餐不能有同名的食物，所以新名字已經存在就不改，回傳 nameTaken。
  Future<MealFoodEditResult> updateMealFoodNameAndCalories(
    String date,
    String mealTitle,
    String oldName,
    String newName,
    int calories,
  ) async {
    final Database db = await getDatabase;

    if (newName != oldName) {
      final List<Map<String, Object?>> existing = await db.query(
        'meal_foods',
        columns: <String>['id'],
        where: 'date = ? AND meal_title = ? AND food_name = ?',
        whereArgs: <Object?>[date, mealTitle, newName],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        return MealFoodEditResult.nameTaken;
      }
    }

    final int count = await db.update(
      'meal_foods',
      <String, Object?>{'food_name': newName, 'calories': calories},
      where: 'date = ? AND meal_title = ? AND food_name = ?',
      whereArgs: <Object?>[date, mealTitle, oldName],
    );
    if (count == 0) {
      return MealFoodEditResult.notFound;
    }
    return MealFoodEditResult.updated;
  }
}
