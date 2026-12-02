import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_service.dart';

/// 一張附在某天某餐的照片(照片檔存在手機裡，資料庫只記路徑)
class MealPhoto {
  const MealPhoto({required this.id, required this.date, required this.mealTitle, required this.path});

  final int id;
  final String date; // 例如 2026-12-2(跟 meal_foods 一樣不補零)
  final String mealTitle; // 早餐、午餐…
  final String path; // 照片檔在手機上的完整路徑

  factory MealPhoto.fromMap(Map<String, Object?> map) {
    return MealPhoto(
      id: map['id'] as int,
      date: map['date'] as String,
      mealTitle: map['meal_title'] as String,
      path: map['path'] as String,
    );
  }
}

/// 餐點照片的讀寫。用 extension 加到 DatabaseService 上(跟 food_db.dart 同樣的寫法)。
///
/// 表格用 CREATE TABLE IF NOT EXISTS 在第一次使用時才建立，
/// 所以不用改 migrations.dart、也不用升資料庫版本，舊的資料完全不受影響。
extension MealPhotoDb on DatabaseService {
  // 已經建好表格的是哪一個資料庫(重新開啟資料庫時要再檢查一次，例如測試換成記憶體資料庫)
  static Database? _readyFor;

  Future<Database> _photoDb() async {
    final Database db = await getDatabase;
    if (!identical(_readyFor, db)) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS meal_photos (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT NOT NULL,
          meal_title TEXT NOT NULL,
          path TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      _readyFor = db;
    }
    return db;
  }

  /// 新增一張照片紀錄，回傳新的 id
  Future<int> insertMealPhoto(String date, String mealTitle, String path) async {
    final Database db = await _photoDb();
    final int id = await db.insert('meal_photos', <String, Object?>{
      'date': date,
      'meal_title': mealTitle,
      'path': path,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    return id;
  }

  /// 某一天的所有照片(依加入順序)
  Future<List<MealPhoto>> getMealPhotosByDate(String date) async {
    final Database db = await _photoDb();
    final List<Map<String, Object?>> rows = await db.query(
      'meal_photos',
      where: 'date = ?',
      whereArgs: <Object?>[date],
      orderBy: 'created_at ASC',
    );
    final List<MealPhoto> photos = <MealPhoto>[];
    for (final Map<String, Object?> row in rows) {
      photos.add(MealPhoto.fromMap(row));
    }
    return photos;
  }

  /// 刪除一張照片紀錄(照片檔本身由呼叫的人負責刪)
  Future<int> deleteMealPhoto(int id) async {
    final Database db = await _photoDb();
    return db.delete('meal_photos', where: 'id = ?', whereArgs: <Object?>[id]);
  }
}
