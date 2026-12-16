import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【新增動作頁 - 頂部操作列】
/// 左側「X」關閉按鈕、置中「新增運動」標題、右側「+」自訂新增動作按鈕。
class AddExerciseHeader extends StatelessWidget {
  const AddExerciseHeader({
    super.key,
    this.title = '新增運動',
    required this.onClosePressed,
    required this.onAddPressed,
  });

  /// 置中標題文字（預設「新增運動」）
  final String title;
  final VoidCallback? onClosePressed;
  final VoidCallback? onAddPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // 整個頂部操作列的高度（預設 52）
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // 【新增動作頁 - 頂部左側「關閉 (X)」按鈕】
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onClosePressed,
              tooltip: '關閉',
              icon: const Icon(
                Icons.close,
                // 關閉圖示顏色與大小（預設 24）
                color: ExercisePalette.textPrimary,
                size: 24,
              ),
            ),
          ),
          // 【新增動作頁 - 頂部置中標題（「新增運動」）】
          Text(
            title,
            // 標題字體顏色、大小 20、字重 w600
            style: const TextStyle(
              color: ExercisePalette.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          // 【新增動作頁 - 頂部右側「+」新增自訂動作按鈕】
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: onAddPressed,
              tooltip: '新增自訂動作',
              icon: const Icon(
                Icons.add,
                // 「+」圖示顏色與大小（預設 26）
                color: ExercisePalette.textPrimary,
                size: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
