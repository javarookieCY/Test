import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 右下角懸浮的「+ 開始訓練」按鈕。
class StartWorkoutFab extends StatelessWidget {
  const StartWorkoutFab({
    super.key,
    this.label = '開始訓練',
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  static const double _borderRadius = 18;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ExercisePalette.accent,
      elevation: 4,
      borderRadius: BorderRadius.circular(_borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.add,
                color: ExercisePalette.onAccent,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: ExercisePalette.onAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
