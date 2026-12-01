import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 底部置中的多選確認新增按鈕：顯示「+」圖示與已選項目數量徽章。
class AddSelectionFab extends StatelessWidget {
  const AddSelectionFab({
    super.key,
    required this.selectedCount,
    required this.onPressed,
  }) : assert(selectedCount > 0, 'selectedCount must be greater than 0');

  final int selectedCount;
  final VoidCallback? onPressed;

  static const double _borderRadius = 18;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ExercisePalette.accent,
      elevation: 6,
      borderRadius: BorderRadius.circular(_borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.add,
                color: ExercisePalette.onAccent,
                size: 24,
              ),
              const SizedBox(width: 12),
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: ExercisePalette.onAccent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$selectedCount',
                  style: const TextStyle(
                    color: ExercisePalette.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
