import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【運動首頁 - 頂部標題列】
/// 畫面最上方一排：左側「紀錄」按鈕、中間「我的訓練計劃」標題、右側「探索」按鈕。
class ExerciseHeader extends StatelessWidget {
  const ExerciseHeader({
    super.key,
    this.title = '我的訓練計劃',
    this.exploreLabel = '探索',
    required this.onExplorePressed,
  });

  /// 中間標題文字（預設「我的訓練計劃」）
  final String title;

  /// 右側按鈕文字（預設「探索」）
  final String exploreLabel;
  final VoidCallback? onExplorePressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // 整個頂部標題列的高度（預設 52）
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // 【運動首頁 - 頂部中間標題文字（「我的訓練計劃」）】
          Text(
            title,
            // 標題字體顏色、大小 20、字重 w600（半粗體）
            style: const TextStyle(
              color: ExercisePalette.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          // 【運動首頁 - 頂部左側「紀錄」按鈕】
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: (){},
              style: TextButton.styleFrom(
                // 按鈕底色（與「開始訓練」相同的藍色）
                backgroundColor: const Color.fromARGB(255, 31, 134, 236),
                // 按鈕水波紋／前景顏色
                foregroundColor: ExercisePalette.onAccent,
                // 按鈕內距：左右 12、上下 8（調整按鈕可點擊範圍大小）
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                // 按鈕圓角：4（與「開始訓練」一致）
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              icon: const Icon(
                Icons.record_voice_over,
                // 圖示顏色與大小（預設 20）
                color: ExercisePalette.onAccent,
                size: 20,
              ),
              label: Text(
                "紀錄",
                // 按鈕文字顏色、大小 16、字重 w600（與「開始訓練」一致）
                style: const TextStyle(
                  color: ExercisePalette.onAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          
          // 【運動首頁 - 頂部右側「探索」按鈕】
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onExplorePressed,
              style: TextButton.styleFrom(
                // 按鈕底色（與「開始訓練」相同的藍色）
                backgroundColor: const Color.fromARGB(255, 31, 134, 236),
                // 按鈕水波紋／前景顏色
                foregroundColor: ExercisePalette.onAccent,
                // 按鈕內距：左右 12、上下 8（調整按鈕可點擊範圍大小）
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                // 按鈕圓角：4（與「開始訓練」一致）
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              icon: const Icon(
                Icons.explore,
                // 圖示顏色與大小（預設 20）
                color: ExercisePalette.onAccent,
                size: 20,
              ),
              label: Text(
                exploreLabel,
                // 按鈕文字顏色、大小 16、字重 w600（與「開始訓練」一致）
                style: const TextStyle(
                  color: ExercisePalette.onAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
