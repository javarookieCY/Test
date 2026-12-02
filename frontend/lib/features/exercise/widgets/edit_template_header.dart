import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 編輯模式頂部操作列：左側返回鍵、置中「編輯模式」標題、右側「儲存」按鈕。
class EditTemplateHeader extends StatelessWidget {
  const EditTemplateHeader({
    super.key,
    this.title = '編輯模式',
    required this.onBackPressed,
    required this.onSavePressed,
  });

  final String title;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSavePressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBackPressed,
              tooltip: '返回',
              icon: const Icon(
                Icons.chevron_left,
                color: ExercisePalette.textPrimary,
                size: 28,
              ),
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: ExercisePalette.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onSavePressed,
              style: TextButton.styleFrom(
                foregroundColor: ExercisePalette.textSecondary,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '儲存',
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
