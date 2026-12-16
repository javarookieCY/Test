import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 【運動首頁 & 計劃詳情頁 - 刪除計劃的底部選單與確認對話框】
/// 點擊樣板卡片或詳情頁右上角「⋮」後跳出底部「刪除」選單，再跳出「確認刪除計劃?」對話框。
/// 使用者確認刪除時回傳 `true`，其餘情況回傳 `false`。
Future<bool> showTemplateDeleteActionsSheet(
  BuildContext context, {
  required String templateTitle,
}) async {
  // 第一層：底部彈出選單（BottomSheet）
  final bool? shouldDelete = await showModalBottomSheet<bool>(
    context: context,
    // 底部選單底色
    backgroundColor: ExercisePalette.cardBackground,
    // 底部選單上方左右兩角的圓角（預設 20）
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          // 選單上下留白（預設 8）
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // 【底部選單 - 「刪除」選項列】
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  // 垃圾桶圖示顏色（警告紅）
                  color: ExercisePalette.warning,
                ),
                title: const Text(
                  '刪除',
                  // 文字顏色（警告紅）、字體大小 16、字重 w600
                  style: TextStyle(
                    color: ExercisePalette.warning,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (shouldDelete != true || !context.mounted) {
    return false;
  }

  // 第二層：「確認刪除計劃?」中央彈出對話框（AlertDialog）
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        // 對話框底色
        backgroundColor: ExercisePalette.cardBackground,
        // 對話框圓角 18 與外框線（顏色、粗細 1）
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(
            color: ExercisePalette.cardBorder,
            width: 1,
          ),
        ),
        title: const Text(
          '確認刪除計劃?',
          // 對話框標題顏色、大小 18、字重 w600
          style: TextStyle(
            color: ExercisePalette.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '確定要刪除「$templateTitle」嗎？此動作無法復原。',
          // 對話框內文顏色與大小 14
          style: const TextStyle(
            color: ExercisePalette.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: <Widget>[
          // 【確認對話框 - 「取消」按鈕】
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              '取消',
              style: TextStyle(color: ExercisePalette.textSecondary),
            ),
          ),
          // 【確認對話框 - 「刪除」按鈕】
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              '刪除',
              style: TextStyle(
                color: ExercisePalette.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    },
  );

  return confirmed ?? false;
}
