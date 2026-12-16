import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【計劃編輯頁 - 頂部操作列】
/// 左側「<」返回鍵、置中「編輯模式」標題、右側「儲存」按鈕。
class EditTemplateHeader extends StatelessWidget {
  const EditTemplateHeader({
    super.key,
    this.title = '編輯模式',
    required this.onBackPressed,
    required this.onSavePressed,
  });

  /// 置中標題文字（預設「編輯模式」）
  final String title;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSavePressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // 頂部操作列高度（預設 52）
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // 【計劃編輯頁 - 頂部左側「返回」按鈕】
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBackPressed,
              tooltip: '返回',
              icon: const Icon(
                Icons.chevron_left,
                // 返回箭頭顏色與大小（預設 28）
                color: ExercisePalette.textPrimary,
                size: 28,
              ),
            ),
          ),
          // 【計劃編輯頁 - 頂部置中標題（「編輯模式」）】
          Text(
            title,
            // 標題文字顏色、大小 20、字重 w600
            style: const TextStyle(
              color: ExercisePalette.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          // 【計劃編輯頁 - 頂部右側「儲存」按鈕】
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onSavePressed,
              style: TextButton.styleFrom(
                // 按鈕前景／水波紋顏色
                foregroundColor: ExercisePalette.textSecondary,
                // 按鈕內距：左右 14、上下 8（調整按鈕可點擊大小）
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                // 按鈕圓角：12
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '儲存',
                // 按鈕文字顏色、大小 15、字重 w500
                style: TextStyle(
                  color: ExercisePalette.textSecondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
