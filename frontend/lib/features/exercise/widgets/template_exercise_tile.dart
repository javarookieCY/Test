import 'package:flutter/material.dart';

import '../models/workout_template.dart';
import '../theme/exercise_palette.dart';
import 'exercise_thumbnail.dart';

/// 【計劃詳情頁 - 單一動作項目列】
/// 顯示左側動作縮圖方框 (`ExerciseThumbnail`)、動作名稱與組數、下方目標肌群標籤。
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
        // 整列的內距：左右 20、上下 10（調整列高與左右留白改這裡）
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: <Widget>[
            // 左側動作縮圖方框（預設 56x56，詳細大小可至 ExerciseThumbnail 調整）
            ExerciseThumbnail(icon: item.icon),
            // 縮圖框與右側文字區之間的水平間距（預設 16）
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // 動作名稱與組數文字（例如「3 x 滑輪下拉」）
                  Text(
                    item.detailTitle,
                    // 字體顏色、大小 16、字重 w500
                    style: const TextStyle(
                      color: ExercisePalette.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (label != null && label.isNotEmpty) ...<Widget>[
                    // 動作名稱與目標肌群標籤之間的垂直間距（預設 3）
                    const SizedBox(height: 3),
                    // 目標肌群副標（例如「胸」、「背」）
                    Text(
                      label,
                      // 字體顏色與大小 13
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
