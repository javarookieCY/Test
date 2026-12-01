import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 置中的「+ 創建樣板」按鈕元件。
class CreateTemplateButton extends StatelessWidget {
  const CreateTemplateButton({
    super.key,
    this.label = '新增計劃',
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: ExercisePalette.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(
          Icons.add,
          color: ExercisePalette.textPrimary,
          size: 20,
        ),
        label: Text(
          label,
          style: const TextStyle(
            color: ExercisePalette.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
