import 'package:flutter/material.dart';

import 'models/workout_template.dart';
import 'theme/exercise_palette.dart';
import 'widgets/template_exercise_tile.dart';

/// 【探索訓練計畫詳情頁 - 整體畫面】
/// 從探索列表點擊單一訓練計畫後進入：顯示返回列、計畫大標題、動作預覽清單，以及底部的藍色「新增到我的樣板」主要按鈕。
class ExplorePlanDetailPage extends StatelessWidget {
  const ExplorePlanDetailPage({
    super.key,
    required this.plan,
  });

  final WorkoutTemplate plan;

  /// 按鈕圓角半徑（預設 6.0，維持克制、不浮誇的小圓角）
  static const double _buttonRadius = 6.0;

  void _addPlanToMyTemplates(BuildContext context) {
    // 產生獨立的樣板 ID 與 NEW 標記，避免重複加入同一個推薦課表時發生 ID 衝突
    final WorkoutTemplate newTemplate = plan.copyWith(
      id: '${plan.id}_${DateTime.now().microsecondsSinceEpoch}',
      isNew: true,
    );
    Navigator.of(context).pop(newTemplate);
  }

  @override
  Widget build(BuildContext context) {
    final List<WorkoutExerciseItem> exercises = plan.exercises;

    return Scaffold(
      // 頁面背景色（沿用運動頁深色底色）
      backgroundColor: ExercisePalette.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 【探索訓練計畫詳情頁 - 頂部返回工具列】
            Padding(
              // 返回按鈕外距：左 4、上 4、右 8、下 0
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: '返回',
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    // 返回圖示顏色與大小（預設 20）
                    color: ExercisePalette.textPrimary,
                    size: 20,
                  ),
                ),
              ),
            ),
            // 【探索訓練計畫詳情頁 - 計畫大標題】
            Padding(
              // 計畫大標題外距：左 20、上 12、右 20、下 14
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Text(
                plan.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                // 大標題樣式：白色、字體大小 28、字重 w700、緊湊字距 -0.5
                style: const TextStyle(
                  color: ExercisePalette.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            // 【探索訓練計畫詳情頁 - 動作預覽清單】
            Expanded(
              child: exercises.isEmpty
                  ? const Center(
                      child: Text(
                        '此訓練計畫尚未包含任何動作。',
                        style: TextStyle(
                          color: ExercisePalette.textSecondary,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      // 列表底部留白 20
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: exercises.length,
                      separatorBuilder: (BuildContext context, int index) {
                        // 動作項目之間的垂直間距（預設 6）
                        return const SizedBox(height: 6);
                      },
                      itemBuilder: (BuildContext context, int index) {
                        return TemplateExerciseTile(
                          item: exercises[index],
                        );
                      },
                    ),
            ),
            // 【探索訓練計畫詳情頁 - 底部操作分隔線與「新增到我的樣板」藍色按鈕】
            const Divider(
              height: 1,
              thickness: 1,
              color: ExercisePalette.cardBorder,
            ),
            Padding(
              // 底部按鈕區塊外距：左右 20、上下 14
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: SizedBox(
                // 按鈕高度（預設 48）
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _addPlanToMyTemplates(context),
                  style: ElevatedButton.styleFrom(
                    // 重要操作按鈕採用藍色（集中於 ExercisePalette.primaryAction）
                    backgroundColor: ExercisePalette.primaryAction,
                    foregroundColor: Colors.white,
                    // 扁平化設計：取消陰影 (elevation: 0)
                    elevation: 0,
                    // 小圓角 6.0，不使用膠囊型圓角
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_buttonRadius),
                    ),
                  ),
                  icon: const Icon(
                    Icons.download_outlined,
                    // 圖示大小 18
                    size: 18,
                  ),
                  label: const Text(
                    '新增到我的樣板',
                    // 按鈕文字樣式：字體大小 15、字重 w600
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
