import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../add_food/sheet_style.dart';
import '../food/meal_item.dart';
import '../theme/diet_palette.dart';

/// 編輯對話框的結果：要嘛儲存新的名稱和熱量，要嘛刪除
class EditFoodResult {
  const EditFoodResult.save({required this.name, required this.calories}) : delete = false;
  const EditFoodResult.delete() : delete = true, name = '', calories = 0;

  final bool delete;
  final String name;
  final int calories;
}

/// 跳出「編輯食物」對話框：可以改名稱、熱量，或刪除。
/// 按取消(或點外面)回傳 null。之後要改其他欄位(份數、營養素)可以在這裡加。
Future<EditFoodResult?> showEditFoodDialog(BuildContext context, MealFoodRecord record) {
  return showDialog<EditFoodResult>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _EditFoodDialog(record: record);
    },
  );
}

class _EditFoodDialog extends StatefulWidget {
  const _EditFoodDialog({required this.record});

  final MealFoodRecord record;

  @override
  State<_EditFoodDialog> createState() {
    return _EditFoodDialogState();
  }
}

class _EditFoodDialogState extends State<_EditFoodDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.record.name);
  late final TextEditingController _calories = TextEditingController(text: '${widget.record.calories}');

  @override
  void dispose() {
    _name.dispose();
    _calories.dispose();
    super.dispose();
  }

  String? get _nameError {
    if (_name.text.trim().isEmpty) {
      return '請輸入食物名稱';
    }
    return null;
  }

  /// 輸入的熱量；不是正整數就回傳 null
  int? get _caloriesValue {
    final int? value = int.tryParse(_calories.text.trim());
    if (value == null || value <= 0) {
      return null;
    }
    return value;
  }

  bool get _canSave {
    return _nameError == null && _caloriesValue != null;
  }

  void _save() {
    final int? calories = _caloriesValue;
    if (!_canSave || calories == null) {
      return;
    }
    Navigator.of(context).pop(EditFoodResult.save(name: _name.text.trim(), calories: calories));
  }

  /// 刪除前再確認一次，避免按錯
  Future<void> _confirmDelete() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext confirmContext) {
        return AlertDialog(
          backgroundColor: DietPalette.card,
          title: Text(
            '刪除「${widget.record.name}」？',
            style: const TextStyle(color: DietPalette.textPrimary, fontSize: 18),
          ),
          content: const Text('刪除後無法復原', style: TextStyle(color: DietPalette.textMuted)),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(confirmContext).pop(false);
              },
              child: const Text('取消', style: TextStyle(color: DietPalette.textSecondary)),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(confirmContext).pop(true);
              },
              style: FilledButton.styleFrom(backgroundColor: DietPalette.warning),
              child: const Text('刪除'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(const EditFoodResult.delete());
    }
  }

  @override
  Widget build(BuildContext context) {
    String? caloriesError;
    if (_caloriesValue == null) {
      caloriesError = '請輸入大於 0 的整數';
    }

    VoidCallback? saveHandler;
    if (_canSave) {
      saveHandler = _save;
    }

    void refresh(String _) {
      setState(() {});
    }

    return AlertDialog(
      backgroundColor: DietPalette.card,
      title: const Text('編輯食物', style: TextStyle(color: DietPalette.textPrimary, fontSize: 18)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _name,
            autofocus: true,
            style: const TextStyle(color: DietPalette.textPrimary, fontSize: 16),
            textInputAction: TextInputAction.next,
            decoration: sheetInputDecoration(label: '食物名稱').copyWith(errorText: _nameError),
            onChanged: refresh,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _calories,
            style: const TextStyle(color: DietPalette.textPrimary, fontSize: 16),
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
            decoration: sheetInputDecoration(label: '熱量', suffix: 'kcal').copyWith(errorText: caloriesError),
            onChanged: refresh,
            onSubmitted: (String _) {
              _save();
            },
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: <Widget>[
        // 刪除放左邊、用紅色，跟儲存分開，避免誤按
        TextButton.icon(
          onPressed: _confirmDelete,
          icon: const Icon(Icons.delete_outline, color: DietPalette.warning, size: 20),
          label: const Text('刪除', style: TextStyle(color: DietPalette.warning)),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('取消', style: TextStyle(color: DietPalette.textSecondary)),
            ),
            const SizedBox(width: 4),
            FilledButton(
              onPressed: saveHandler,
              style: FilledButton.styleFrom(backgroundColor: DietPalette.accent),
              child: const Text('儲存'),
            ),
          ],
        ),
      ],
    );
  }
}
