import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 新增運動頁面頂部列：左側關閉鈕、置中標題、右側自訂新增鈕。
class AddExerciseHeader extends StatelessWidget {
  const AddExerciseHeader({
    super.key,
    this.title = '新增運動',
    required this.onClosePressed,
    required this.onAddPressed,
  });

  final String title;
  final VoidCallback? onClosePressed;
  final VoidCallback? onAddPressed;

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
              onPressed: onClosePressed,
              tooltip: '關閉',
              icon: const Icon(
                Icons.close,
                color: ExercisePalette.textPrimary,
                size: 24,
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
            child: IconButton(
              onPressed: onAddPressed,
              tooltip: '新增自訂動作',
              icon: const Icon(
                Icons.add,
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
