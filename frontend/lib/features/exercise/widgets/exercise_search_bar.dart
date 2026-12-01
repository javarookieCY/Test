import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 搜尋列與「重設」按鈕組合元件。
class ExerciseSearchBar extends StatelessWidget {
  const ExerciseSearchBar({
    super.key,
    this.hintText = '搜尋運動',
    this.resetLabel = '重設',
    this.controller,
    required this.onResetPressed,
  });

  final String hintText;
  final String resetLabel;
  final TextEditingController? controller;
  final VoidCallback? onResetPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: ExercisePalette.cardBackground,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: ExercisePalette.cardBorder,
                width: 1,
              ),
            ),
            child: TextField(
              controller: controller,
              style: const TextStyle(
                color: ExercisePalette.textPrimary,
                fontSize: 15,
              ),
              cursorColor: ExercisePalette.accent,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(
                  color: ExercisePalette.textSecondary,
                  fontSize: 15,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: ExercisePalette.textPrimary,
                  size: 22,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: onResetPressed,
          style: TextButton.styleFrom(
            foregroundColor: ExercisePalette.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            resetLabel,
            style: const TextStyle(
              color: ExercisePalette.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
