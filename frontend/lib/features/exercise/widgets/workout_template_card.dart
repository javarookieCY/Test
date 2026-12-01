import 'package:flutter/material.dart';

import '../models/workout_template.dart';
import '../theme/exercise_palette.dart';

/// 單一訓練樣板卡片：顯示 New! 標籤、樣板標題、選單按鈕與訓練動作清單。
class WorkoutTemplateCard extends StatelessWidget {
  const WorkoutTemplateCard({
    super.key,
    required this.template,
    required this.onTap,
    required this.onMorePressed,
  });

  final WorkoutTemplate template;
  final VoidCallback? onTap;
  final VoidCallback? onMorePressed;

  static const double _cardRadius = 18;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: ExercisePalette.cardBackground,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
        side: const BorderSide(
          color: ExercisePalette.cardBorder,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildCardHeader(),
              const SizedBox(height: 10),
              _buildExerciseList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Row(
            children: <Widget>[
              if (template.isNew) ...<Widget>[
                const Text(
                  'New!',
                  style: TextStyle(
                    color: ExercisePalette.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  template.title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExercisePalette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onMorePressed,
          tooltip: '樣板選項',
          icon: const Icon(
            Icons.more_vert,
            color: ExercisePalette.iconMuted,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: template.exercises
          .map(
            (WorkoutExerciseItem item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                item.displayLabel,
                style: const TextStyle(
                  color: ExercisePalette.textSecondary,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}
