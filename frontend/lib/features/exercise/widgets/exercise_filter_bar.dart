import 'package:flutter/material.dart';

import '../models/exercise_option.dart';
import '../theme/exercise_palette.dart';

/// 【新增動作頁 - 雙欄篩選列】
/// 左側為「肌群部位」下拉選單（全部／胸／背／肩／腿／腹），右側為「器材」篩選按鈕。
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

  /// 右側按鈕文字（預設「器材」）
  final String equipmentLabel;
  final VoidCallback? onEquipmentPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        // 【新增動作頁 - 左側「肌群部位」下拉選單按鈕】
        Expanded(
          child: PopupMenuButton<ExerciseGroupFilter>(
            initialValue: selectedGroup,
            onSelected: onGroupSelected,
            // 下拉選單展開後的底色
            color: ExercisePalette.cardBackground,
            // 下拉選單展開後的圓角 12 與外框線（粗細 1）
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
                        // 下拉選項文字顏色與大小（預設 15）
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
        // 左右兩個篩選按鈕之間的水平間距（預設 12）
        const SizedBox(width: 12),
        // 【新增動作頁 - 右側「器材」篩選按鈕】
        Expanded(
          child: Material(
            color: Colors.transparent,
            // 點擊水波紋裁切圓角（預設 12，與下方 _FilterPill 圓角一致）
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

/// 【新增動作頁 - 篩選按鈕外觀元件】
/// 調整「部位」與「器材」兩顆篩選按鈕的高度、底色、圓角、邊框、字體大小改這裡。
class _FilterPill extends StatelessWidget {
  const _FilterPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      // 篩選按鈕高度（預設 44）
      height: 44,
      // 按鈕內部左右留白（預設 16）
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        // 按鈕底色
        color: ExercisePalette.filterPill,
        // 按鈕圓角（預設 12）
        borderRadius: BorderRadius.circular(12),
        // 按鈕外框線：顏色與粗細 1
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
              // 按鈕文字顏色、大小 15、字重 w500
              style: const TextStyle(
                color: ExercisePalette.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(
            Icons.arrow_drop_down,
            // 右側下拉小箭頭顏色與大小（預設 22）
            color: ExercisePalette.textPrimary,
            size: 22,
          ),
        ],
      ),
    );
  }
}
