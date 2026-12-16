import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【運動首頁 & 計劃詳情頁 - 右下角「+ 開始訓練」懸浮按鈕】
/// 固定懸浮在畫面右下角；要改按鈕底色、陰影、圓角、內距或文字大小改這裡。
class StartWorkoutFab extends StatelessWidget {
  const StartWorkoutFab({
    super.key,
    this.label = '開始訓練',
    required this.onPressed,
  });

  /// 按鈕顯示文字（預設「開始訓練」）
  final String label;
  final VoidCallback? onPressed;

  /// 按鈕四個角的圓角半徑（預設 18）
  static const double _borderRadius = 4;

  @override
  Widget build(BuildContext context) {
    return Material(
      // 按鈕底色（淺灰白強調色）
      color: const Color.fromARGB(255, 31, 134, 236),
      // 按鈕陰影高度（預設 4，數字越大陰影越明顯）
      elevation: 4,
      // 按鈕圓角（修改上方 _borderRadius 即可）
      borderRadius: BorderRadius.circular(_borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          // 按鈕內部留白：左右 20、上下 16（決定按鈕整體寬高大小）
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.add,
                // 「+」圖示顏色與大小（預設 22）
                color: ExercisePalette.onAccent,
                size: 22,
              ),
              // 圖示與文字之間的水平間距（預設 8）
              const SizedBox(width: 8),
              Text(
                label,
                // 按鈕文字顏色、大小 16、字重 w600
                style: const TextStyle(
                  color: ExercisePalette.onAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
