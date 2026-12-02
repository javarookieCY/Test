import 'package:flutter/material.dart';

import '../theme/diet_palette.dart';
import 'food_database_tab.dart';
import 'manual_entry_tab.dart';
import 'photo_tab.dart';

/// 從底下滑出「新增到某一餐」的頁面(佔螢幕 90%，上面兩角是圓的)。
/// 裡面有三個分頁：手動輸入、食物資料庫、相簿照片。
///
/// 回傳 true 代表使用者有新增 / 刪除東西，呼叫的人要重新載入那天的資料。
Future<bool> showAddFoodSheet(BuildContext context, {required String dateKey, required String mealTitle}) async {
  bool changed = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // 允許超過半個螢幕高
    useSafeArea: true,
    backgroundColor: Colors.transparent, // 圓角由 AddFoodSheet 自己畫
    builder: (BuildContext sheetContext) {
      return FractionallySizedBox(
        heightFactor: 0.9,
        child: AddFoodSheet(
          dateKey: dateKey,
          mealTitle: mealTitle,
          onChanged: () {
            changed = true;
          },
        ),
      );
    },
  );

  return changed;
}

class AddFoodSheet extends StatelessWidget {
  const AddFoodSheet({super.key, required this.dateKey, required this.mealTitle, required this.onChanged});

  final String dateKey;
  final String mealTitle;
  final VoidCallback onChanged;

  static const double _radius = 24;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(_radius)),
      // 自己的 ScaffoldMessenger：提示訊息(SnackBar)才會出現在這個頁面裡，不會被擋在後面
      child: ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: DietPalette.card,
          body: DefaultTabController(
            length: 3,
            child: Column(
              children: <Widget>[
                _buildHandle(),
                _buildHeader(context),
                const TabBar(
                  labelColor: DietPalette.textPrimary,
                  unselectedLabelColor: DietPalette.textMuted,
                  indicatorColor: DietPalette.accent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: DietPalette.divider,
                  labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  tabs: <Widget>[
                    Tab(icon: Icon(Icons.edit_note), text: '手動輸入'),
                    Tab(icon: Icon(Icons.manage_search), text: '食物資料庫'),
                    Tab(icon: Icon(Icons.photo_library_outlined), text: '相簿照片'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: <Widget>[
                      ManualEntryTab(dateKey: dateKey, mealTitle: mealTitle, onSaved: onChanged),
                      FoodDatabaseTab(dateKey: dateKey, mealTitle: mealTitle, onSaved: onChanged),
                      PhotoTab(dateKey: dateKey, mealTitle: mealTitle, onChanged: onChanged),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 最上面的小橫條：提示使用者可以往下拉關閉
  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(color: DietPalette.textMuted, borderRadius: BorderRadius.circular(2)),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              '新增到$mealTitle',
              style: const TextStyle(color: DietPalette.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: '關閉',
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close, color: DietPalette.textSecondary),
          ),
        ],
      ),
    );
  }
}
