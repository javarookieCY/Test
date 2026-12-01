import 'package:flutter/material.dart';

import '../models/exercise_option.dart';
import '../theme/exercise_palette.dart';

/// 雙欄篩選列：左側為肌群部位下拉選單（胸/背/肩/腿/腹/全部），右側為器材按鈕占位。
class ExerciseFilterBar extends StatelessWidget {
  const ExerciseFilterBar({
    super.key,
    required this.selectedGroup,
    required this.onGroupSelected,
    this.equipmentLabel = '器材',
    required this.onEquipmentPressed,
  });

  final ExerciseGroupFilter selectedGroup;
  final ValueChanged<ExerciseGroupFilter> onGroupSelected;
  final String equipmentLabel;
  final VoidCallback? onEquipmentPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: PopupMenuButton<ExerciseGroupFilter>(
            initialValue: selectedGroup,
            onSelected: onGroupSelected,
            color: ExercisePalette.cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(
                color: ExercisePalette.cardBorder,
                width: 1,
              ),
            ),
            itemBuilder: (BuildContext context) {
              return ExerciseGroupFilter.values
                  .map(
                    (ExerciseGroupFilter filter) => PopupMenuItem<ExerciseGroupFilter>(
                      value: filter,
                      child: Text(
                        filter.label,
                        style: const TextStyle(
                          color: ExercisePalette.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false);
            },
            child: _FilterPill(label: selectedGroup.label),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onEquipmentPressed,
              child: _FilterPill(label: equipmentLabel),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: ExercisePalette.filterPill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ExercisePalette.cardBorder,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ExercisePalette.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(
            Icons.arrow_drop_down,
            color: ExercisePalette.textPrimary,
            size: 22,
          ),
        ],
      ),
    );
  }
}
