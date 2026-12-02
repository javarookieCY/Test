import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 計劃詳情頁頂部操作列：左側返回鍵、右側編輯／分享／更多按鈕。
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
      height: 52,
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBackPressed,
            tooltip: '返回',
            icon: const Icon(
              Icons.chevron_left,
              color: ExercisePalette.textPrimary,
              size: 28,
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: onEditPressed,
            style: TextButton.styleFrom(
              foregroundColor: ExercisePalette.textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.edit,
              color: ExercisePalette.textPrimary,
              size: 18,
            ),
            label: const Text(
              '編輯',
              style: TextStyle(
                color: ExercisePalette.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          IconButton(
            onPressed: onSharePressed,
            tooltip: '分享',
            icon: const Icon(
              Icons.ios_share,
              color: ExercisePalette.textPrimary,
              size: 22,
            ),
          ),
          IconButton(
            onPressed: onMorePressed,
            tooltip: '更多選項',
            icon: const Icon(
              Icons.more_vert,
              color: ExercisePalette.textPrimary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
