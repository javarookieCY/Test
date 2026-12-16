import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【新增動作頁 - 頂部「搜尋運動」輸入框 + 右側「重設」按鈕】
/// 位於頂部操作列下方、部位篩選列上方。
class ExerciseSearchBar extends StatelessWidget {
  const ExerciseSearchBar({
    super.key,
    this.hintText = '搜尋運動',
    this.resetLabel = '重設',
    this.controller,
    required this.onResetPressed,
  });

  /// 搜尋框提示文字（預設「搜尋運動」）
  final String hintText;

  /// 右側重設按鈕文字（預設「重設」）
  final String resetLabel;
  final TextEditingController? controller;
  final VoidCallback? onResetPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        // 【新增動作頁 - 膠囊狀搜尋輸入框】
        Expanded(
          child: Container(
            // 搜尋框高度（預設 48）
            height: 48,
            decoration: BoxDecoration(
              // 搜尋框底色
              color: ExercisePalette.cardBackground,
              // 搜尋框圓角（預設 24，高度 48 的一半即正膠囊形）
              borderRadius: BorderRadius.circular(24),
              // 搜尋框外框線：顏色與粗細 1
              border: Border.all(
                color: ExercisePalette.cardBorder,
                width: 1,
              ),
            ),
            child: TextField(
              controller: controller,
              // 輸入中文字的顏色與字體大小（預設 15）
              style: const TextStyle(
                color: ExercisePalette.textPrimary,
                fontSize: 15,
              ),
              cursorColor: ExercisePalette.accent,
              decoration: InputDecoration(
                hintText: hintText,
                // 提示文字「搜尋運動」的顏色與大小（預設 15）
                hintStyle: const TextStyle(
                  color: ExercisePalette.textSecondary,
                  fontSize: 15,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  // 放大鏡圖示顏色與大小（預設 22）
                  color: ExercisePalette.textPrimary,
                  size: 22,
                ),
                border: InputBorder.none,
                // 搜尋框文字上下內距（預設 12，調整文字垂直置中）
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        // 搜尋框與「重設」按鈕之間的水平間距（預設 8）
        const SizedBox(width: 8),
        // 【新增動作頁 - 搜尋列右側「重設」按鈕】
        TextButton(
          onPressed: onResetPressed,
          style: TextButton.styleFrom(
            // 按鈕前景／水波紋顏色
            foregroundColor: ExercisePalette.textSecondary,
            // 按鈕內距：左右 12、上下 12（決定按鈕可點擊大小）
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            // 按鈕圓角：12
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            resetLabel,
            // 「重設」文字顏色、大小 15、字重 w500
            style: const TextStyle(
              color: ExercisePalette.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
