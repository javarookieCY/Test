import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/features/exercise/exercise_page.dart';
import 'package:flutter_application_1/features/exercise/explore_plan_detail_page.dart';
import 'package:flutter_application_1/features/exercise/explore_plans_page.dart';
import 'package:flutter_application_1/features/exercise/models/explore_plan.dart';
import 'package:flutter_application_1/features/exercise/models/workout_template.dart';
import 'package:flutter_application_1/features/exercise/theme/exercise_palette.dart';

void main() {
  testWidgets(
    'ExplorePlansPage displays categories, plans, and dark exercise theme',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ExplorePlansPage(),
        ),
      );

      final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, ExercisePalette.background);

      expect(find.text('探索訓練計畫'), findsOneWidget);
      expect(find.text('新手 3 天'), findsOneWidget);
      expect(find.text('胸與三頭'), findsOneWidget);
      expect(find.text('背與二頭'), findsOneWidget);
      expect(find.text('腿 推 拉'), findsOneWidget);
      expect(find.text('全身'), findsOneWidget);
    },
  );

  testWidgets(
    'ExplorePlanDetailPage renders exercises and blue primary action button with small radius',
    (WidgetTester tester) async {
      final WorkoutTemplate samplePlan = kExplorePlanCategories.first.plans.first;

      await tester.pumpWidget(
        MaterialApp(
          home: ExplorePlanDetailPage(plan: samplePlan),
        ),
      );

      expect(find.text('胸與三頭'), findsOneWidget);
      expect(find.text('胸推 (機器) x 3'), findsOneWidget);
      expect(find.text('伏地挺身 x 3'), findsOneWidget);
      expect(find.text('三頭肌下壓 (滑輪) x 3'), findsOneWidget);

      final Finder textFinder = find.text('新增到我的樣板');
      expect(textFinder, findsOneWidget);

      final Finder buttonFinder = find.ancestor(
        of: textFinder,
        matching: find.bySubtype<ElevatedButton>(),
      );
      expect(buttonFinder, findsOneWidget);

      final ElevatedButton button = tester.widget<ElevatedButton>(buttonFinder);
      final ButtonStyle? style = button.style;
      expect(
        style?.backgroundColor?.resolve(<WidgetState>{}),
        ExercisePalette.primaryAction,
      );
      expect(style?.elevation?.resolve(<WidgetState>{}), 0);
      final OutlinedBorder? shape = style?.shape?.resolve(<WidgetState>{});
      expect(shape, isA<RoundedRectangleBorder>());
      expect(
        (shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(6.0),
      );
    },
  );

  testWidgets(
    'Tapping Explore on ExercisePage navigates to ExplorePlansPage and adds selected plan',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ExercisePage(
            templates: <WorkoutTemplate>[],
          ),
        ),
      );

      expect(
        find.text('尚未建立訓練計劃，點擊上方「新增計劃」開始建立。'),
        findsOneWidget,
      );

      await tester.tap(find.text('探索'));
      await tester.pumpAndSettle();

      expect(find.text('探索訓練計畫'), findsOneWidget);

      await tester.tap(find.text('胸與三頭'));
      await tester.pumpAndSettle();

      expect(find.text('胸推 (機器) x 3'), findsOneWidget);
      expect(find.text('新增到我的樣板'), findsOneWidget);

      await tester.tap(find.text('新增到我的樣板'));
      await tester.pumpAndSettle();

      // Back on ExercisePage with the newly added template
      expect(find.text('探索訓練計畫'), findsNothing);
      expect(find.text('胸與三頭'), findsOneWidget);
      expect(find.text('New!'), findsOneWidget);
      expect(find.text('已新增「胸與三頭」到我的樣板'), findsOneWidget);
    },
  );
}
