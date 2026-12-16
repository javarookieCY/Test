import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【新增動作頁 - 底部置中多選確認懸浮按鈕】
/// 勾選至少一個動作後出現；顯示「+」圖示與右側圓形已選數量徽章。
class AddSelectionFab extends StatelessWidget {
  const AddSelectionFab({
    super.key,
    required this.selectedCount,
    required this.onPressed,
  }) : assert(selectedCount > 0, 'selectedCount must be greater than 0');

  final int selectedCount;
  final VoidCallback? onPressed;

  /// 按鈕四個角的圓角半徑（預設 18）
  static const double _borderRadius = 18;

  @override
  Widget build(BuildContext context) {
    return Material(
      // 按鈕底色（淺灰白強調色）
      color: ExercisePalette.accent,
      // 按鈕陰影高度（預設 6）
      elevation: 6,
      // 按鈕圓角（改上方 _borderRadius 即可）
      borderRadius: BorderRadius.circular(_borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          // 按鈕內部留白：左右 20、上下 12（決定按鈕整體寬高大小）
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.add,
                // 「+」圖示顏色與大小（預設 24）
                color: ExercisePalette.onAccent,
                size: 24,
              ),
              // 「+」圖示與右側數量圓圈之間的水平間距（預設 12）
              const SizedBox(width: 12),
              // 右側顯示已選數量的圓形徽章
              Container(
                // 圓形徽章寬度與高度（預設 28x28）
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  // 圓圈底色
                  color: ExercisePalette.onAccent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$selectedCount',
                  // 數量數字的顏色、大小 13、字重 w600
                  style: const TextStyle(
                    color: ExercisePalette.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
