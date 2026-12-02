import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 顯示計劃的「更多動作」底部選單（含刪除按鈕），點擊刪除後再跳出「確認刪除計劃?」對話框。
/// 使用者確認刪除時回傳 `true`，其餘情況回傳 `false`。
Future<bool> showTemplateDeleteActionsSheet(
  BuildContext context, {
  required String templateTitle,
}) async {
  final bool? shouldDelete = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: ExercisePalette.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: ExercisePalette.warning,
                ),
                title: const Text(
                  '刪除',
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

  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: ExercisePalette.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(
            color: ExercisePalette.cardBorder,
            width: 1,
          ),
        ),
        title: const Text(
          '確認刪除計劃?',
          style: TextStyle(
            color: ExercisePalette.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '確定要刪除「$templateTitle」嗎？此動作無法復原。',
          style: const TextStyle(
            color: ExercisePalette.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              '取消',
              style: TextStyle(color: ExercisePalette.textSecondary),
            ),
          ),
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
