import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/database/database_service.dart';
import 'package:flutter_application_1/features/exercise/add_exercise_page.dart';
import 'package:flutter_application_1/features/exercise/edit_template_page.dart';
import 'package:flutter_application_1/features/exercise/exercise_page.dart';
import 'package:flutter_application_1/features/exercise/models/exercise_option.dart';
import 'package:flutter_application_1/features/exercise/models/workout_template.dart';
import 'package:flutter_application_1/features/exercise/template_detail_page.dart';
import 'package:flutter_application_1/features/exercise/theme/exercise_palette.dart';
import 'package:flutter_application_1/features/exercise/widgets/add_selection_fab.dart';
import 'package:flutter_application_1/features/exercise/widgets/exercise_option_tile.dart';
import 'package:flutter_application_1/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('WorkoutTemplate encapsulates exercises as an unmodifiable list', () {
    final List<WorkoutExerciseItem> source = <WorkoutExerciseItem>[
      const WorkoutExerciseItem(name: '深蹲 (槓鈴)', sets: 3),
    ];
    final WorkoutTemplate template = WorkoutTemplate(
      id: 'leg_day',
      title: '腿部訓練',
      exercises: source,
    );

    source.add(const WorkoutExerciseItem(name: '硬舉', sets: 2));

    expect(template.exercises.length, 1);
    expect(
      () => template.exercises.add(const WorkoutExerciseItem(name: '弓箭步', sets: 2)),
      throwsUnsupportedError,
    );
  });

  test('WorkoutTemplate.fromOptions builds summary title, category labels, and exercise items', () {
    final WorkoutTemplate template = WorkoutTemplate.fromOptions(
      id: 'custom_1',
      options: const <ExerciseOption>[
        ExerciseOption(
          id: 'chest_1',
          name: '槓鈴臥推',
          englishName: 'Barbell Bench Press',
          bodyGroup: ExerciseBodyGroup.chest,
          icon: Icons.fitness_center,
        ),
        ExerciseOption(
          id: 'chest_2',
          name: '上斜啞鈴臥推',
          englishName: 'Incline Dumbbell Press',
          bodyGroup: ExerciseBodyGroup.chest,
          icon: Icons.fitness_center,
        ),
        ExerciseOption(
          id: 'abs_1',
          name: '捲腹',
          englishName: 'Crunch',
          bodyGroup: ExerciseBodyGroup.abs,
          icon: Icons.self_improvement,
        ),
      ],
    );

    expect(template.title, '胸, 腹');
    expect(template.isNew, isTrue);
    expect(template.exercises.map((WorkoutExerciseItem e) => e.displayLabel), <String>[
      '槓鈴臥推 x3',
      '上斜啞鈴臥推 x3',
      '捲腹 x3',
    ]);
    expect(template.exercises.map((WorkoutExerciseItem e) => e.categoryLabel), <String?>[
      '胸',
      '胸',
      '腹',
    ]);
  });

  test('ExerciseGroupFilter only exposes all and the 5 requested body groups', () {
    expect(
      ExerciseGroupFilter.values.map((ExerciseGroupFilter f) => f.label).toList(),
      <String>['全部', '胸', '背', '肩', '腿', '腹'],
    );
  });

  testWidgets('ExercisePage uses app gray palette and renders all controls', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExercisePage(templates: kDefaultWorkoutTemplates),
      ),
    );

    final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, ElementColors.background);

    final Card firstCard = tester.widget<Card>(find.byType(Card).first);
    expect(firstCard.color, ElementColors.panelBg);

    expect(find.text('我的樣板'), findsOneWidget);
    expect(find.text('探索'), findsOneWidget);
    expect(find.text('新增計劃'), findsOneWidget);
    expect(find.text('開始訓練'), findsOneWidget);

    expect(find.text('New!'), findsOneWidget);
    expect(find.text('胸, 肩'), findsOneWidget);
    expect(find.text('背與二頭'), findsOneWidget);
    expect(find.text('胸與三頭'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsNWidgets(3));
  });

  testWidgets('ExercisePage middle section scrolls vertically while header and FAB stay fixed', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExercisePage(templates: kDefaultWorkoutTemplates),
      ),
    );

    final double headerTopBefore = tester.getTopLeft(find.text('我的樣板')).dy;
    final double fabTopBefore = tester.getTopLeft(find.text('開始訓練')).dy;
    final double cardTopBefore = tester.getTopLeft(find.text('胸, 肩')).dy;

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
    await tester.pump();

    final double headerTopAfter = tester.getTopLeft(find.text('我的樣板')).dy;
    final double fabTopAfter = tester.getTopLeft(find.text('開始訓練')).dy;
    final double cardTopAfter = tester.getTopLeft(find.text('胸, 肩')).dy;

    expect(headerTopAfter, headerTopBefore);
    expect(fabTopAfter, fabTopBefore);
    expect(cardTopAfter, lessThan(cardTopBefore));
  });

  testWidgets('Selecting exercises highlights rows, shows FAB, and creates a new plan on ExercisePage', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExercisePage(templates: kDefaultWorkoutTemplates),
      ),
    );

    await tester.tap(find.text('新增計劃'));
    await tester.pumpAndSettle();

    expect(find.byType(AddExercisePage), findsOneWidget);
    expect(find.byType(AddSelectionFab), findsNothing);

    await tester.tap(find.text('全部'));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<ExerciseGroupFilter>), findsNWidgets(6));
    await tester.tap(find.byType(PopupMenuItem<ExerciseGroupFilter>).at(2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('滑輪下拉'));
    await tester.pump();
    await tester.tap(find.text('俯身划船 (槓鈴)'));
    await tester.pump();

    final Finder selectedTileFinder = find.ancestor(
      of: find.text('滑輪下拉'),
      matching: find.byType(ExerciseOptionTile),
    );
    final Material selectedMaterial = tester.widget<Material>(
      find.descendant(of: selectedTileFinder, matching: find.byType(Material)).first,
    );
    expect(selectedMaterial.color, ExercisePalette.selectedRow);
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    expect(find.byType(AddSelectionFab), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byType(AddSelectionFab));
    await tester.pumpAndSettle();

    expect(find.byType(AddExercisePage), findsNothing);
    expect(find.text('背'), findsOneWidget);
    expect(find.text('滑輪下拉 x3'), findsNWidgets(2));
    expect(find.text('俯身划船 (槓鈴) x3'), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.text('胸與三頭'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('胸與三頭'), findsOneWidget);
  });

  testWidgets('TemplateDetailPage supports EditTemplatePage and delete confirmation flow', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExercisePage(templates: kDefaultWorkoutTemplates),
      ),
    );

    await tester.tap(find.text('胸, 肩'));
    await tester.pumpAndSettle();

    expect(find.byType(TemplateDetailPage), findsOneWidget);
    expect(find.text('平臥划舉 (啞鈴) x 1'), findsOneWidget);

    // 進入編輯模式並新增一組 + 修改標題
    await tester.tap(find.text('編輯'));
    await tester.pumpAndSettle();

    expect(find.byType(EditTemplatePage), findsOneWidget);
    expect(find.text('編輯模式'), findsOneWidget);
    expect(find.text('儲存'), findsOneWidget);
    expect(find.text('新增筆記'), findsOneWidget);
    expect(find.text('組'), findsNWidgets(2));
    expect(find.text('kg'), findsNWidgets(2));
    expect(find.text('次數'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).first, '胸肩強化');
    await tester.tap(find.text('新增組').first);
    await tester.pump();
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();

    expect(find.byType(EditTemplatePage), findsNothing);
    expect(find.text('胸肩強化'), findsOneWidget);
    expect(find.text('平臥划舉 (啞鈴) x 2'), findsOneWidget);

    // 更多動作 -> 刪除 -> 確認刪除計劃?
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('刪除'), findsOneWidget);

    await tester.tap(find.text('刪除'));
    await tester.pumpAndSettle();
    expect(find.text('確認刪除計劃?'), findsOneWidget);

    await tester.tap(find.text('刪除').last);
    await tester.pumpAndSettle();

    expect(find.byType(TemplateDetailPage), findsNothing);
    expect(find.text('胸肩強化'), findsNothing);
    expect(find.text('背與二頭'), findsOneWidget);
  });

  testWidgets('WorkoutTemplateCard more button opens delete action and confirmation dialog', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExercisePage(templates: kDefaultWorkoutTemplates),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    expect(find.text('刪除'), findsOneWidget);

    await tester.tap(find.text('刪除'));
    await tester.pumpAndSettle();
    expect(find.text('確認刪除計劃?'), findsOneWidget);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('胸, 肩'), findsOneWidget);
  });

  testWidgets('ExercisePage persists newly created training plan in SQLite across restart', (WidgetTester tester) async {
    final Directory tempDir = await Directory.systemTemp.createTemp('exercise_page_sqlite');
    final String dbPath = p.join(tempDir.path, 'exercise_test.db');
    final DatabaseService db = DatabaseService.instance;

    await tester.runAsync(() async {
      await db.openForTest(dbPath);
    });

    addTearDown(() async {
      await tester.runAsync(() async {
        await db.openForTest(inMemoryDatabasePath);
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: ExercisePage(),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('胸, 肩'), findsOneWidget);

    await tester.tap(find.text('新增計劃'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('槓鈴深蹲'));
    await tester.pump();
    await tester.tap(find.byType(AddSelectionFab));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('腿'), findsOneWidget);
    expect(find.text('槓鈴深蹲 x3'), findsOneWidget);

    // 模擬重啟 App：重新開啟同一份 SQLite 檔案並建立全新的 ExercisePage
    await tester.runAsync(() async {
      await db.openForTest(inMemoryDatabasePath);
      await db.openForTest(dbPath);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: ExercisePage(key: UniqueKey()),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('腿'), findsOneWidget);
    expect(find.text('槓鈴深蹲 x3'), findsOneWidget);
  });
}
