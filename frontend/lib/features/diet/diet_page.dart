import 'package:flutter/material.dart';

import '../../database/database_service.dart';
import '../../models/food_ref_item.dart';

import 'food/food_item.dart';
import 'food/meal_item.dart';
import 'food/food_search_screen.dart';

import 'dialogs/food_form_dialog.dart';
import 'dialogs/food_library_dialog.dart';
import 'dialogs/log_weight_dialog.dart';

import '../../user/user_profile.dart';

import '../../database/meal_food_edit_db.dart';
import '../../database/meal_photo_db.dart';
import 'dialogs/edit_food_dialog.dart';
import 'add_food/add_food_sheet.dart';
import 'widgets/diet_dashboard.dart';

class DietPage extends StatefulWidget {
  const DietPage({super.key, required this.date});

  final DateTime date; // 要顯示哪一天(跟著首頁選的日期)

  @override
  State<DietPage> createState() {
    return _DietPageState();
  }
}

class _DietPageState extends State<DietPage> {
  // 可以是null 因為有做過問卷 沒做過問卷兩種可能
  UserProfile? _profile;

  // 一餐可能有很多食物, 所以照片路徑才需要List
  // Map<餐點名稱, 照片路徑>
  Map<String, List<String>> _photosByMeal = {};

  final List<MealItem> _mealItems = [
    MealItem(title: '早餐'),
    MealItem(title: '午餐'),
    MealItem(title: '晚餐'),
    MealItem(title: '宵夜'),
    MealItem(title: '其他餐點'),
  ];

  

  /// 把日期轉成資料庫用的字串
  String _dateKey(DateTime date) {
    final String year = date.year.toString();
    final String month = date.month.toString();
    final String day = date.day.toString();
    return '$year-$month-$day';
  }

  /// 可能是 null 的數字；null 就當 0
  double _valueOrZero(double? value) {
    if (value == null) {
      return 0;
    }
    return value;
  }

  

  
  /// 第一次開 App 的個人資料由問卷(Survey)負責填，這裡不再跳出 Onboarding。
  Future<void> _loadProfile() async {
    final UserProfile? profile = await DatabaseService.instance.getUserProfile();
    if (!mounted) {
      return;
    }
    setState(() {
      _profile = profile;
    });
  }

  /// 從 SQLite 讀取指定日期的運動消耗熱量
  /// (注意：目前讀完沒有存起來用，是從舊首頁留下來的)
  Future<void> _loadBurnedForDate(DateTime date) async {
    final String dateKey = _dateKey(date);
    await DatabaseService.instance.getBurnedCaloriesByDate(dateKey);
  }

  /// 從 SQLite 讀取指定日期的所有餐點明細，依餐別放進 _mealItems
  Future<void> _loadMealsForDate(DateTime date) async {
    final String dateKey = _dateKey(date);
    final List<Map<String, dynamic>> mealFoods = await DatabaseService.instance.getMealFoodsByDate(dateKey);
    _loadBurnedForDate(date);

    if (!mounted) {
      return;
    }

    setState(() {
      // 先清空每一餐
      for (final MealItem meal in _mealItems) {
        meal.calories = 0;
        meal.items.clear();
      }

      // 每一筆紀錄放進對應的那一餐
      for (final Map<String, dynamic> row in mealFoods) {
        final String mealTitle = row['meal_title'] as String;
        final String foodName = row['food_name'] as String;
        final int calories = row['calories'] as int;
        final num portionNumber = row['portion'] as num;
        final double portion = portionNumber.toDouble();

        // 找這筆紀錄屬於哪一餐；找不到是 -1
        int mealIndex = -1;
        for (int i = 0; i < _mealItems.length; i++) {
          if (_mealItems[i].title == mealTitle) {
            mealIndex = i;
            break;
          }
        }

        if (mealIndex != -1) {
          final MealFoodRecord record = MealFoodRecord(
            name: foodName,
            calories: calories,
            portion: portion,
          );
          _mealItems[mealIndex].items.add(record);
          _mealItems[mealIndex].calories += calories;
        }
      }
    });
  }

  // ---------- 記錄體重 ----------

  /// 跳出「記錄體重」對話框(在 dialogs/log_weight_dialog.dart)，
  /// 拿到體重後存進資料庫；體重會影響目標(BMR/蛋白質)，所以存完重新載入 profile
  Future<void> _logWeight() async {
    final double? kg = await showLogWeightDialog(context, _profile);
    if (kg == null) {
      return; // 使用者按了取消
    }

    final String today = _dateKey(DateTime.now());
    await DatabaseService.instance.logWeight(today, kg);
    final UserProfile? refreshed = await DatabaseService.instance.getUserProfile();

    if (!mounted) {
      return;
    }
    setState(() {
      _profile = refreshed;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已記錄體重 $kg kg')),
    );
  }

  // ---------- 搜尋食品 ----------

  /// 新增一種食物到餐點庫(搜尋畫面挑好食物時用)
  /// 回傳 true 代表存成功，false 代表存失敗
  Future<bool> _addFoodToLibrary(FoodItem food) async {
    try {
      await DatabaseService.instance.insertFood(food);
      return true;
    } catch (e) {
      debugPrint('新增餐點失敗: $e'); // 印在 debug console，方便你自己抓錯
      return false;
    }
  }

  /// 打開「手動搜尋」畫面：從 TFDA 食品營養庫即時搜尋，挑一筆加進餐點庫。
  /// 數值是每 100 克含量，缺值以 0 帶入。
  void _openFoodSearch() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) {
          return FoodSearchScreen(
            onPick: (FoodRefItem ref) {
              // 說明文字：有分類就在後面加上「（分類）」
              String description = '每 100 克｜來源：食品營養成分資料庫';
              final String? category = ref.category;
              if (category != null) {
                description = '$description（$category）';
              }

              final FoodItem food = FoodItem(
                name: ref.name,
                calories: ref.calories,
                protein: _valueOrZero(ref.protein),
                carbs: _valueOrZero(ref.carbs),
                fat: _valueOrZero(ref.fat),
                fiber: _valueOrZero(ref.fiber),
                sodium: _valueOrZero(ref.sodium),
                description: description,
              );
              return _addFoodToLibrary(food);
            },
          );
        },
      ),
    );
  }

  // ---------- 管理餐點庫 ----------

  /// 打開「管理餐點庫」對話框(在 dialogs/food_library_dialog.dart)。
  /// 裡面按「修改」「新增」會打開表單(dialogs/food_form_dialog.dart)，按「搜尋」會打開搜尋畫面。
  void _openFoodLibrary() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FoodLibraryDialog(
          onEdit: (FoodItem food) {
            showFoodFormDialog(context, food); // 修改模式
          },
          onSearch: () {
            _openFoodSearch();
          },
          onAdd: () {
            showFoodFormDialog(context, null); // 新增模式
          },
        );
      },
    );
  }

  // ---------- 新畫面用的 ----------

  /// 讀取指定日期的餐點照片，依餐別分組
  Future<void> _loadPhotosForDate(DateTime date) async {
    final List<MealPhoto> photos = await DatabaseService.instance.getMealPhotosByDate(_dateKey(date));
    final Map<String, List<String>> grouped = <String, List<String>>{};
    for (final MealPhoto photo in photos) {
      grouped.putIfAbsent(photo.mealTitle, () => <String>[]).add(photo.path);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _photosByMeal = grouped;
    });
  }

  /// 按某一餐的「＋」：從底下滑出新增頁面；有新增 / 刪除東西就重新載入
  Future<void> _onAddFood(MealItem meal) async {
    final DateTime date = widget.date;
    final bool changed = await showAddFoodSheet(
      context,
      dateKey: _dateKey(date),
      mealTitle: meal.title,
    );
    if (!changed || !mounted) {
      return;
    }
    _loadMealsForDate(date);
    _loadPhotosForDate(date);
  }

  /// 點了某餐的某樣食物：跳出對話框，可以改名稱、熱量或刪除；存進資料庫後重新載入
  Future<void> _onEditFood(MealItem meal, MealFoodRecord record) async {
    final EditFoodResult? result = await showEditFoodDialog(context, record);
    if (result == null || !mounted) {
      return; // 按了取消
    }

    final DateTime date = widget.date;
    final String dateKey = _dateKey(date);
    String message;

    if (result.delete) {
      await DatabaseService.instance.deleteMealFood(dateKey, meal.title, record.name);
      message = '已刪除「${record.name}」';
    } else {
      if (result.name == record.name && result.calories == record.calories) {
        return; // 沒有改任何東西
      }
      final MealFoodEditResult editResult = await DatabaseService.instance.updateMealFoodNameAndCalories(
        dateKey,
        meal.title,
        record.name,
        result.name,
        result.calories,
      );
      switch (editResult) {
        case MealFoodEditResult.updated:
          message = '已更新「${result.name}」';
        case MealFoodEditResult.nameTaken:
          message = '${meal.title}已經有「${result.name}」了，請換一個名稱';
        case MealFoodEditResult.notFound:
          message = '找不到這筆紀錄，可能已經被刪除';
      }
    }

    await _loadMealsForDate(date);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------- 生命週期與畫面 ----------

  @override
  void initState() {
    super.initState();

    _loadMealsForDate(widget.date); // 載入這天的餐點紀錄
    _loadPhotosForDate(widget.date); // 載入這天的餐點照片
    _loadProfile(); // 載入個人資料
  }

  /// Shell 傳進來的日期變了(首頁換了日期)：重新載入那天的資料
  @override
  void didUpdateWidget(DietPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      _loadMealsForDate(widget.date);
      _loadPhotosForDate(widget.date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DietDashboard(
      date: widget.date,
      meals: _mealItems,
      photosByMeal: _photosByMeal,
      onAddFood: _onAddFood,
      onEditFood: _onEditFood,
    );
  }
}
