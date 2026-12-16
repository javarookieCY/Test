import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../database/database_service.dart';
import '../food/nutrients.dart';
import '../theme/diet_palette.dart';
import 'sheet_style.dart';

/// 分頁一：手動輸入。填名稱、每份熱量、份數，存進 meal_foods。
/// (目前先不開放輸入營養素，存成 0；之後要加可以在這裡加欄位)
class ManualEntryTab extends StatefulWidget {
  const ManualEntryTab({super.key, required this.dateKey, required this.mealTitle, required this.onSaved});

  final String dateKey;
  final String mealTitle;
  final VoidCallback onSaved;

  @override
  State<ManualEntryTab> createState() {
    return _ManualEntryTabState();
  }
}

class _ManualEntryTabState extends State<ManualEntryTab> with AutomaticKeepAliveClientMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _calories = TextEditingController();
  final TextEditingController _portion = TextEditingController(text: '1');

  bool _saving = false;

  // 切到別的分頁再切回來時，已經打的字不要不見
  @override
  bool get wantKeepAlive => true;

  // 只允許輸入數字和小數點
  static final List<TextInputFormatter> _decimalOnly = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
  ];

  @override
  void dispose() {
    _name.dispose();
    _calories.dispose();
    _portion.dispose();
    super.dispose();
  }

  /// 必填的數字欄位：要大於 0
  String? _requiredPositive(String? value) {
    final double? number = parseNumber(value ?? '');
    if (number == null) {
      return '請輸入數字';
    }
    if (number <= 0) {
      return '要大於 0';
    }
    return null;
  }

  Future<void> _save() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final String name = _name.text.trim();
    final double caloriesPerPortion = parseNumber(_calories.text)!;
    final double portion = parseNumber(_portion.text)!;

    // 資料庫存的是「已乘上份數」的總量
    final int totalCalories = (caloriesPerPortion * portion).round();

    setState(() {
      _saving = true;
    });
    try {
      await DatabaseService.instance.upsertMealFood(
        widget.dateKey,
        widget.mealTitle,
        name,
        totalCalories,
        portion,
        Nutrients.zero, // 手動輸入目前沒有營養素
      );
      widget.onSaved();
      if (!mounted) {
        return;
      }
      // 存好就清空，方便繼續輸入下一樣
      form.reset();
      _name.clear();
      _calories.clear();
      _portion.text = '1';
      FocusScope.of(context).unfocus();
      showSheetMessage(context, '已加入「$name」到${widget.mealTitle}');
    } catch (e) {
      debugPrint('手動新增餐點失敗: $e');
      if (mounted) {
        showSheetMessage(context, '儲存失敗，請再試一次');
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    const TextStyle inputStyle = TextStyle(color: DietPalette.textPrimary, fontSize: 16);
    const TextInputType decimalKeyboard = TextInputType.numberWithOptions(decimal: true);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: <Widget>[
          TextFormField(
            controller: _name,
            style: inputStyle,
            textInputAction: TextInputAction.next,
            decoration: sheetInputDecoration(label: '食物名稱 *', hint: '例如：雞腿便當'),
            validator: (String? value) {
              if ((value ?? '').trim().isEmpty) {
                return '請輸入食物名稱';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _calories,
                  style: inputStyle,
                  keyboardType: decimalKeyboard,
                  inputFormatters: _decimalOnly,
                  textInputAction: TextInputAction.next,
                  decoration: sheetInputDecoration(label: '每份熱量 *', suffix: 'kcal'),
                  validator: _requiredPositive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _portion,
                  style: inputStyle,
                  keyboardType: decimalKeyboard,
                  inputFormatters: _decimalOnly,
                  textInputAction: TextInputAction.next,
                  decoration: sheetInputDecoration(label: '份數 *', suffix: '份'),
                  validator: _requiredPositive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          SheetPrimaryButton(label: '加入${widget.mealTitle}', icon: Icons.check, busy: _saving, onPressed: _save),
        ],
      ),
    );
  }
}
