// 手動輸入分頁：營養素選填，存進資料庫時要乘上份數。
// 用真的 SQLite(開在記憶體)，不會碰到 App 自己的 meals.db。
import 'package:flutter/material.dart';
import 'package:flutter_application_1/database/database_service.dart';
import 'package:flutter_application_1/features/diet/add_food/manual_entry_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _date = '2026-12-16';
const String _meal = '午餐';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // food_ref 首次載入要讀 asset
  final DatabaseService db = DatabaseService.instance;

  setUp(() => db.openForTest(inMemoryDatabasePath));

  Future<void> pumpTab(WidgetTester tester, VoidCallback onSaved) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ManualEntryTab(dateKey: _date, mealTitle: _meal, onSaved: onSaved),
        ),
      ),
    );
  }

  Finder field(String label) {
    return find.widgetWithText(TextFormField, label);
  }

  /// 按「加入」，等真的 SQLite 寫完(widget 測試的時間是假的，要用 runAsync 讓真的 IO 跑)
  Future<void> tapSaveAndWait(WidgetTester tester, bool Function() saved) async {
    await tester.tap(find.text('加入$_meal'));
    for (int i = 0; i < 100 && !saved(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
    await tester.pump();
  }

  Future<Map<String, dynamic>> onlyRow(WidgetTester tester) async {
    final List<Map<String, dynamic>>? rows = await tester.runAsync(() => db.getMealFoodsByDate(_date));
    expect(rows, hasLength(1));
    return rows!.single;
  }

  testWidgets('營養素有填：熱量和營養素都乘上份數存進資料庫，存完欄位清空', (WidgetTester tester) async {
    bool saved = false;
    await pumpTab(tester, () => saved = true);

    await tester.enterText(field('食物名稱 *'), '雞腿便當');
    await tester.enterText(field('每份熱量 *'), '750');
    await tester.enterText(field('份數 *'), '2');
    await tester.enterText(field('蛋白質'), '35');
    await tester.enterText(field('碳水'), '90');
    await tester.enterText(field('脂肪'), '25.5');
    await tapSaveAndWait(tester, () => saved);

    expect(saved, isTrue);
    final Map<String, dynamic> row = await onlyRow(tester);
    expect(row['food_name'], '雞腿便當');
    expect(row['calories'], 1500);
    expect(row['protein'], 70);
    expect(row['carbs'], 180);
    expect(row['fat'], 51);
    expect(row['fiber'], 0);

    for (final String label in <String>['蛋白質', '碳水', '脂肪']) {
      final TextFormField input = tester.widget<TextFormField>(field(label));
      expect(input.controller!.text, isEmpty, reason: '$label 存完要清空');
    }
  });

  testWidgets('營養素沒填也能存，存成 0', (WidgetTester tester) async {
    bool saved = false;
    await pumpTab(tester, () => saved = true);

    await tester.enterText(field('食物名稱 *'), '珍珠奶茶');
    await tester.enterText(field('每份熱量 *'), '650');
    await tapSaveAndWait(tester, () => saved);

    expect(saved, isTrue);
    final Map<String, dynamic> row = await onlyRow(tester);
    expect(row['calories'], 650);
    expect(row['protein'], 0);
    expect(row['carbs'], 0);
    expect(row['fat'], 0);
  });

  testWidgets('營養素填 0 可以存(雞胸肉的碳水就是 0)', (WidgetTester tester) async {
    bool saved = false;
    await pumpTab(tester, () => saved = true);

    await tester.enterText(field('食物名稱 *'), '雞胸肉');
    await tester.enterText(field('每份熱量 *'), '165');
    await tester.enterText(field('蛋白質'), '31');
    await tester.enterText(field('碳水'), '0');
    await tapSaveAndWait(tester, () => saved);

    expect(saved, isTrue);
    final Map<String, dynamic> row = await onlyRow(tester);
    expect(row['protein'], 31);
    expect(row['carbs'], 0);
  });

  testWidgets('營養素打錯(不是數字)：擋下來，不存', (WidgetTester tester) async {
    bool saved = false;
    await pumpTab(tester, () => saved = true);

    await tester.enterText(field('食物名稱 *'), '雞胸肉');
    await tester.enterText(field('每份熱量 *'), '165');
    await tester.enterText(field('蛋白質'), '3.1.2');
    await tester.tap(find.text('加入$_meal'));
    await tester.pump();

    expect(find.text('請輸入數字'), findsOneWidget);
    expect(saved, isFalse);
    final List<Map<String, dynamic>>? rows = await tester.runAsync(() => db.getMealFoodsByDate(_date));
    expect(rows, isEmpty);
  });
}
