import 'package:flutter/material.dart';

import '../food/meal_item.dart';
import '../theme/diet_palette.dart';
import 'meal_section_card.dart';

/// 飲食頁的整個畫面(只負責顯示)：標題 + 各餐卡片(早餐、午餐、晚餐…)。
/// 資料和按鈕要做的事都由外面(DietPage)傳進來，所以要換版面只改這裡，不用動 DietPage 的邏輯。
class DietDashboard extends StatelessWidget {
  const DietDashboard({
    super.key,
    required this.date,
    required this.meals,
    required this.photosByMeal,
    required this.onAddFood,
    this.onEditFood,
  });

  final DateTime date;
  final List<MealItem> meals;
  final Map<String, List<String>> photosByMeal; // key 是餐別名稱，value 是照片路徑
  final ValueChanged<MealItem> onAddFood;
  final void Function(MealItem meal, MealFoodRecord record)? onEditFood; // 點了某餐的某樣食物

  /// 各餐的圖示；新增餐別時在這裡加一行，沒列到的用預設圖示
  static const Map<String, IconData> _mealIcons = <String, IconData>{
    '早餐': Icons.free_breakfast,
    '午餐': Icons.lunch_dining,
    '晚餐': Icons.dinner_dining,
    '宵夜': Icons.nightlight_round,
    '其他餐點': Icons.fastfood,
  };

  static IconData _iconFor(String mealTitle) {
    final IconData? icon = _mealIcons[mealTitle];
    if (icon == null) {
      return Icons.restaurant;
    }
    return icon;
  }

  /// 把「點了哪樣食物」轉成「點了哪一餐的哪樣食物」；沒有 onEditFood 就不能點
  ValueChanged<MealFoodRecord>? _editHandlerFor(MealItem meal) {
    final void Function(MealItem meal, MealFoodRecord record)? onEdit = onEditFood;
    if (onEdit == null) {
      return null;
    }
    return (MealFoodRecord record) {
      onEdit(meal, record);
    };
  }

  static const List<String> _weekdayNames = <String>['一', '二', '三', '四', '五', '六', '日'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DietPalette.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildHeader()),
            ),
            SliverPadding(
              // 底部留空間，避免被 Shell 的圓角和導覽列擋住
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
              sliver: SliverList.separated(
                itemCount: meals.length,
                separatorBuilder: (BuildContext context, int index) {
                  return const SizedBox(height: 12);
                },
                itemBuilder: (BuildContext context, int index) {
                  final MealItem meal = meals[index];
                  return MealSectionCard(
                    key: ValueKey<String>(meal.title),
                    meal: meal,
                    icon: _iconFor(meal.title),
                    photoPaths: photosByMeal[meal.title] ?? const <String>[],
                    onAdd: () {
                      onAddFood(meal);
                    },
                    onEditFood: _editHandlerFor(meal),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 標題列：上面「飲食紀錄」，下面顯示日期(在早餐卡片上方)
  Widget _buildHeader() {
    final String dateText = '${date.month}月${date.day}日 週${_weekdayNames[date.weekday - 1]}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          '飲食紀錄',
          style: TextStyle(
            color: DietPalette.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700
          ),
        ),
        const SizedBox(height: 4),
        Text(
          dateText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: DietPalette.textMuted,
            fontSize: 14,
            fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
          )
        ),
      ],
    );
  }
}
