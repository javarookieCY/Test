import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/food_ref_item.dart';
import '../theme/diet_palette.dart';
import 'sheet_style.dart';

Future<double?> showAskGramsDialog(BuildContext context, FoodRefItem item) {
  final TextEditingController gramsController = TextEditingController(text: '100');

  return showDialog<double>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          final double? grams = parseNumber(gramsController.text);
          String preview = '請輸入大於 0 的重量';
          bool valid = false;
          if (grams != null && grams > 0) {
            valid = true;
            final int kcal = (item.calories * grams / 100).round();
            preview = '約 ${formatThousands(kcal)} kcal';
          }

          VoidCallback? confirm;
          if (valid) {
            confirm = () {
              Navigator.of(dialogContext).pop(grams);
            };
          }

          return AlertDialog(
            backgroundColor: DietPalette.card,
            title: Text(item.name, style: const TextStyle(color: DietPalette.textPrimary, fontSize: 18)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '每 100 克 ${item.calories} kcal',
                  style: const TextStyle(color: DietPalette.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: gramsController,
                  autofocus: true,
                  style: const TextStyle(color: DietPalette.textPrimary, fontSize: 16),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: sheetInputDecoration(label: '吃了多少', suffix: '克'),
                  onChanged: (String _) {
                    setDialogState(() {});
                  },
                  onSubmitted: (String _) {
                    confirm?.call();
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  preview,
                  style: const TextStyle(color: DietPalette.accent, fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('取消', style: TextStyle(color: DietPalette.textSecondary)),
              ),
              FilledButton(
                onPressed: confirm,
                style: FilledButton.styleFrom(backgroundColor: DietPalette.accent),
                child: const Text('加入'),
              ),
            ],
          );
        },
      );
    },
  ).whenComplete(gramsController.dispose);
}
