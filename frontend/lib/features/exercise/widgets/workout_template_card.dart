import 'package:flutter/material.dart';

import '../models/workout_template.dart';
import '../theme/exercise_palette.dart';

/// 【運動首頁 - 單一訓練樣板卡片】
/// 顯示卡片外框、New! 標籤、樣板標題、右側「⋮」選單按鈕與下方訓練動作清單。
class WorkoutTemplateCard extends StatelessWidget {
  const WorkoutTemplateCard({
    super.key,
    required this.template,
    required this.onTap,
    required this.onMorePressed,
  });

  final WorkoutTemplate template;
  final VoidCallback? onTap;
  final VoidCallback? onMorePressed;

  /// 卡片四個角的圓角半徑（預設 4，與「開始訓練」一致）
  static const double _cardRadius = 4;

  @override
  Widget build(BuildContext context) {
    return Card(
      // 卡片背景底色
      color: ExercisePalette.cardBackground,
      // 卡片陰影高度（預設 0，扁平化設計）
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        // 卡片圓角（改上方 _cardRadius 即可）
        borderRadius: BorderRadius.circular(_cardRadius),
        // 卡片外框線：顏色與粗細（預設 1）
        side: const BorderSide(
          color: ExercisePalette.cardBorder,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          // 卡片內容內距：左 20、上 16、右 8、下 20（調整卡片內部留白改這裡）
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildCardHeader(),
              // 卡片標題列與下方動作清單之間的間距（預設 10）
              const SizedBox(height: 10),
              _buildExerciseList(),
            ],
          ),
        ),
      ),
    );
  }

  /// 【樣板卡片 - 頂部標題列】
  /// 包含「New!」標籤、樣板標題文字、右側「⋮」更多按鈕。
  Widget _buildCardHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Row(
            children: <Widget>[
              if (template.isNew) ...<Widget>[
                // 「New!」標籤文字樣式：強調色、字體大小 13、字重 w700
                const Text(
                  'New!',
                  style: TextStyle(
                    color: ExercisePalette.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                // 「New!」與標題之間的水平間距（預設 10）
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  template.title,
                  overflow: TextOverflow.ellipsis,
                  // 卡片標題文字樣式：白色、字體大小 18、字重 w600
                  style: const TextStyle(
                    color: ExercisePalette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        // 卡片右上角「⋮」選項按鈕
        IconButton(
          onPressed: onMorePressed,
          tooltip: '樣板選項',
          icon: const Icon(
            Icons.more_vert,
            // 圖示顏色與大小（預設 22）
            color: ExercisePalette.iconMuted,
            size: 22,
          ),
        ),
      ],
    );
  }

  /// 【樣板卡片 - 動作清單區】
  /// 顯示該樣板包含的每個動作與組數摘要。
  Widget _buildExerciseList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: template.exercises
          .map(
            (WorkoutExerciseItem item) => Padding(
              // 每一行動作文字下方的間距（預設 4）
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                item.displayLabel,
                // 動作清單文字樣式：次要文字色、字體大小 15、行高 1.35
                style: const TextStyle(
                  color: ExercisePalette.textSecondary,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}
