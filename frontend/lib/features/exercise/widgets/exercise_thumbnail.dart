import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【共用元件 - 運動動作方形縮圖框】
/// 用於「計劃詳情頁」與「新增動作頁」每一列左側的動作圖示方框。
class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail({
    super.key,
    required this.icon,
    this.size = 56,
    this.iconSize = 28,
  });

  final IconData icon;

  /// 外框寬度與高度（預設 56x56 正方形）
  final double size;

  /// 內部動作圖示的大小（預設 28）
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      // 縮圖框寬度與高度
      width: size,
      height: size,
      decoration: BoxDecoration(
        // 縮圖框底色
        color: ExercisePalette.cardBackground,
        // 縮圖框圓角（預設 12）
        borderRadius: BorderRadius.circular(12),
        // 縮圖框外框線顏色與粗細（預設 1）
        border: Border.all(
          color: ExercisePalette.cardBorder,
          width: 1,
        ),
      ),
      child: Icon(
        icon,
        // 圖示顏色與大小
        color: ExercisePalette.textSecondary,
        size: iconSize,
      ),
    );
  }
}
