import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 運動項目的統一灰階圖示縮圖框，供動作選單與計劃詳情共用。
class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail({
    super.key,
    required this.icon,
    this.size = 56,
    this.iconSize = 28,
  });

  final IconData icon;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ExercisePalette.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ExercisePalette.cardBorder,
          width: 1,
        ),
      ),
      child: Icon(
        icon,
        color: ExercisePalette.textSecondary,
        size: iconSize,
      ),
    );
  }
}
