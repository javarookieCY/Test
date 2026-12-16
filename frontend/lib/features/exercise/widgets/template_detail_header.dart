import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【計劃詳情頁 - 頂部操作列】
/// 左側「<」返回鍵、右側「編輯」按鈕、「分享」圖示按鈕、「⋮」更多選項按鈕。
class TemplateDetailHeader extends StatelessWidget {
  const TemplateDetailHeader({
    super.key,
    required this.onBackPressed,
    required this.onEditPressed,
    required this.onSharePressed,
    required this.onMorePressed,
  });

  final VoidCallback? onBackPressed;
  final VoidCallback? onEditPressed;
  final VoidCallback? onSharePressed;
  final VoidCallback? onMorePressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // 整個頂部操作列的高度（預設 52）
      height: 52,
      child: Row(
        children: <Widget>[
          // 【計劃詳情頁 - 頂部左側「返回」按鈕】
          IconButton(
            onPressed: onBackPressed,
            tooltip: '返回',
            icon: const Icon(
              Icons.chevron_left,
              // 返回箭頭顏色與大小（預設 28）
              color: ExercisePalette.textPrimary,
              size: 28,
            ),
          ),
          const Spacer(),
          // 【計劃詳情頁 - 頂部右側「編輯」按鈕】
          TextButton.icon(
            onPressed: onEditPressed,
            style: TextButton.styleFrom(
              // 按鈕前景／水波紋顏色
              foregroundColor: ExercisePalette.textPrimary,
              // 按鈕內距：左右 10、上下 8（調整按鈕可點擊大小）
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              // 按鈕圓角：12
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.edit,
              // 鉛筆圖示顏色與大小（預設 18）
              color: ExercisePalette.textPrimary,
              size: 18,
            ),
            label: const Text(
              '編輯',
              // 文字顏色、大小 15、字重 w500
              style: TextStyle(
                color: ExercisePalette.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // 【計劃詳情頁 - 頂部右側「分享」圖示按鈕】
          IconButton(
            onPressed: onSharePressed,
            tooltip: '分享',
            icon: const Icon(
              Icons.ios_share,
              // 分享圖示顏色與大小（預設 22）
              color: ExercisePalette.textPrimary,
              size: 22,
            ),
          ),
          // 【計劃詳情頁 - 頂部右側「更多選項」按鈕（⋮）】
          IconButton(
            onPressed: onMorePressed,
            tooltip: '更多選項',
            icon: const Icon(
              Icons.more_vert,
              // 更多選項圖示顏色與大小（預設 22）
              color: ExercisePalette.textPrimary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
