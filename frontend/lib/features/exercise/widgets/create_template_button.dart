import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【運動首頁 - 置中「+ 新增計劃」按鈕】
/// 位於頂部標題列下方、樣板卡片列表最上方；點擊後開啟「新增動作頁」。
class CreateTemplateButton extends StatelessWidget {
  const CreateTemplateButton({
    super.key,
    this.label = '新增計劃',
    required this.onPressed,
  });

  /// 按鈕顯示文字（預設「新增計劃」）
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          // 按鈕底色（與「開始訓練」相同的藍色）
          backgroundColor: const Color.fromARGB(255, 31, 134, 236),
          // 按鈕前景／水波紋顏色
          foregroundColor: ExercisePalette.onAccent,
          // 按鈕內距：左右 16、上下 10（決定按鈕可點擊大小）
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          // 按鈕圓角：4（與「開始訓練」一致）
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        icon: const Icon(
          Icons.add,
          // 「+」圖示顏色與大小（預設 20）
          color: ExercisePalette.onAccent,
          size: 20,
        ),
        label: Text(
          label,
          // 按鈕文字顏色、字體大小 16、字重 w600（與「開始訓練」一致）
          style: const TextStyle(
            color: ExercisePalette.onAccent,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
