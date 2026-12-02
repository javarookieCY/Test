import 'package:flutter/material.dart';

import '../models/workout_template.dart';
import '../theme/exercise_palette.dart';
import 'exercise_thumbnail.dart';

/// 計劃詳情頁中的單一動作項目列：顯示縮圖、動作名稱與組數、目標肌群標籤。
class TemplateExerciseTile extends StatelessWidget {
  const TemplateExerciseTile({
    super.key,
    required this.item,
    this.onTap,
  });

  final WorkoutExerciseItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String? label = item.categoryLabel;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: <Widget>[
            ExerciseThumbnail(icon: item.icon),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.detailTitle,
                    style: const TextStyle(
                      color: ExercisePalette.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (label != null && label.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      label,
                      style: const TextStyle(
                        color: ExercisePalette.iconMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
