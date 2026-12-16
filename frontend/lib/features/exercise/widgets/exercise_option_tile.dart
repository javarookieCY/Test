import 'package:flutter/material.dart';

import '../models/exercise_option.dart';
import '../theme/exercise_palette.dart';
import 'exercise_thumbnail.dart';

/// 【新增動作頁 - 單一運動項目列】
/// 顯示左側縮圖 (`ExerciseThumbnail`)、動作中文名/英文名/部位、被選取時整列反白 + 打勾圖示、右側「⋮」選單按鈕。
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
      // 整列背景色：被選取時反白（ExercisePalette.selectedRow），未選取時透明
      color: isSelected ? ExercisePalette.selectedRow : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          // 整列的內距：左 16、上 10、右 6、下 10（調整列高與左右留白改這裡）
          padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
          child: Row(
            children: <Widget>[
              // 左側動作縮圖方框（預設 56x56，詳細大小可至 ExerciseThumbnail 調整）
              ExerciseThumbnail(icon: option.icon),
              // 縮圖框與中間文字區之間的水平間距（預設 16）
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // 動作中文名稱
                    Text(
                      option.name,
                      // 中文名稱字體顏色、大小 16、字重 w500
                      style: const TextStyle(
                        color: ExercisePalette.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    // 中文名與英文名之間的垂直間距（預設 2）
                    const SizedBox(height: 2),
                    // 動作英文副標
                    Text(
                      option.englishName,
                      // 英文副標字體顏色與大小 13
                      style: const TextStyle(
                        color: ExercisePalette.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    // 英文名與部位標籤之間的垂直間距（預設 2）
                    const SizedBox(height: 2),
                    // 肌群部位標籤（胸／背／肩／腿／腹）
                    Text(
                      option.bodyGroup.label,
                      // 部位標籤字體顏色與大小 13
                      style: const TextStyle(
                        color: ExercisePalette.iconMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              // 被選取時顯示右側打勾圖示
              if (isSelected) ...<Widget>[
                const Padding(
                  // 打勾圖示左右留白（預設 6）
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.check,
                    // 打勾圖示顏色與大小（預設 22）
                    color: ExercisePalette.textPrimary,
                    size: 22,
                  ),
                ),
              ],
              // 項目最右側「⋮」選項按鈕
              IconButton(
                onPressed: onMorePressed,
                tooltip: '動作選項',
                icon: const Icon(
                  Icons.more_vert,
                  // 圖示顏色與大小（預設 22）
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
}
