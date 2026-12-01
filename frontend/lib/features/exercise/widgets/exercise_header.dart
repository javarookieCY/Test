import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 運動頁面頂部標題列：置中標題與右側「探索」按鈕。
class ExerciseHeader extends StatelessWidget {
  const ExerciseHeader({
    super.key,
    this.title = '我的樣板',
    this.exploreLabel = '探索',
    required this.onExplorePressed,
  });

  final String title;
  final String exploreLabel;
  final VoidCallback? onExplorePressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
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
            child: TextButton.icon(
              onPressed: onExplorePressed,
              style: TextButton.styleFrom(
                foregroundColor: ExercisePalette.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(
                Icons.explore,
                color: ExercisePalette.accent,
                size: 20,
              ),
              label: Text(
                exploreLabel,
                style: const TextStyle(
                  color: ExercisePalette.textPrimary,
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
