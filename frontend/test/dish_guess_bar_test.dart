import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/diet/add_food/food_database_tab.dart';
import 'package:flutter_application_1/features/diet/recognition/dish_classifier.dart';
import 'package:flutter_application_1/features/diet/recognition/dish_guess_bar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String>> pumpBar(WidgetTester tester, List<DishGuess> guesses, {String query = ''}) async {
    final List<String> picked = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DishGuessBar(guesses: guesses, query: query, onPick: picked.add, onClose: () {}),
        ),
      ),
    );
    return picked;
  }

  testWidgets('有中文的可以點，點了把中文名交出去', (WidgetTester tester) async {
    final List<String> picked = await pumpBar(tester, const <DishGuess>[
      DishGuess(name: '炒飯', confidence: 0.648, searchable: true),
      DishGuess(name: 'Pilaf', confidence: 0.063, searchable: false),
    ]);

    expect(find.text('炒飯  65%'), findsOneWidget);
    await tester.tap(find.text('炒飯  65%'));
    expect(picked, <String>['炒飯']);

    // 只有英文的不能點
    await tester.tap(find.text('Pilaf  6%'));
    expect(picked, <String>['炒飯']);
    expect(find.text('模型不太確定，請以搜尋結果為準'), findsNothing); // 65% 夠確定
  });

  testWidgets('最像的低於 50% 會提示不太確定', (WidgetTester tester) async {
    await pumpBar(tester, const <DishGuess>[DishGuess(name: 'Carrozza', confidence: 0.25, searchable: false)]);
    expect(find.text('模型不太確定，請以搜尋結果為準'), findsOneWidget);
  });

  testWidgets('看不出來：一句話請使用者直接搜尋', (WidgetTester tester) async {
    await pumpBar(tester, const <DishGuess>[]);
    expect(find.text('看不出是哪道菜，請直接搜尋'), findsOneWidget);
  });

  testWidgets('食物資料庫分頁有「用照片找」按鈕', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FoodDatabaseTab(dateKey: '2026-12-16', mealTitle: '午餐', onSaved: () {}),
        ),
      ),
    );
    expect(find.byTooltip('用照片找'), findsOneWidget);
  });
}
