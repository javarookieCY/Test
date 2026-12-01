import 'package:flutter/material.dart';

import '../models/exercise_option.dart';
import '../theme/exercise_palette.dart';

/// 單一運動動作項目列：支援選取反白、打勾提示與右側選單按鈕。
class ExerciseOptionTile extends StatelessWidget {
  const ExerciseOptionTile({
    super.key,
    required this.option,
    this.isSelected = false,
    required this.onTap,
    required this.onMorePressed,
  });

  final ExerciseOption option;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onMorePressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? ExercisePalette.selectedRow : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
          child: Row(
            children: <Widget>[
              _buildThumbnail(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      option.name,
                      style: const TextStyle(
                        color: ExercisePalette.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.englishName,
                      style: const TextStyle(
                        color: ExercisePalette.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.bodyGroup.label,
                      style: const TextStyle(
                        color: ExercisePalette.iconMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected) ...<Widget>[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.check,
                    color: ExercisePalette.textPrimary,
                    size: 22,
                  ),
                ),
              ],
              IconButton(
                onPressed: onMorePressed,
                tooltip: '動作選項',
                icon: const Icon(
                  Icons.more_vert,
                  color: ExercisePalette.iconMuted,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: ExercisePalette.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ExercisePalette.cardBorder,
          width: 1,
        ),
      ),
      child: Icon(
        option.icon,
        color: ExercisePalette.textSecondary,
        size: 28,
      ),
    );
  }
}
