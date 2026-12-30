import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../database/database_service.dart';
import '../food/food_item.dart';
import '../food/nutrients.dart';
import '../theme/diet_palette.dart';
import 'past_food_list.dart';
import 'sheet_style.dart';

/// 分頁一：手動輸入。
/// 填名稱、每份熱量、份數(必填)，蛋白質 / 碳水 / 脂肪(選填)，存進 meal_foods。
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

  // 必填欄位
  final TextEditingController _name = TextEditingController();
  final TextEditingController _calories = TextEditingController();
  final TextEditingController _portion = TextEditingController(text: '1');

  // 選填欄位：每份的營養素(克)，沒填就當 0
  final TextEditingController _protein = TextEditingController();
  final TextEditingController _carbs = TextEditingController();
  final TextEditingController _fat = TextEditingController();

  bool _saving = false;

  final FocusNode _nameFocus = FocusNode();
  FoodItem? _pickedFood;

  // 切到別的分頁再切回來時，已經打的字不要不見
  @override
  bool get wantKeepAlive => true;

  // 只允許輸入數字和小數點
  static final List<TextInputFormatter> _decimalOnly = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
  ];

  // 有幾個 controller 就要 dispose 幾個
  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    _calories.dispose();
    _portion.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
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

  /// 選填的數字欄位：空白可以(當 0)，0 也可以(例如雞胸肉的碳水是 0)；
  /// 有填就一定要是數字，擋掉「1.2.3」這種打錯的
  String? _optionalNumber(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return null;
    }
    if (parseNumber(text) == null) {
      return '請輸入數字';
    }
    return null;
  }

  /// 選填欄位的值；沒填就是 0
  double _valueOrZero(TextEditingController controller) {
    final double? number = parseNumber(controller.text);
    if (number == null) {
      return 0;
    }
    return number;
  }

  String _nutrientText(double value) {
    if (value == 0) {
      return '';
    }
    final double rounded = (value * 10).round() / 10;
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toString();
  }

  void _pickPastFood(FoodItem food) {
    _calories.text = food.calories.toString();
    _protein.text = _nutrientText(food.protein);
    _carbs.text = _nutrientText(food.carbs);
    _fat.text = _nutrientText(food.fat);
    FocusScope.of(context).unfocus();
    _pickedFood = food;
  }

  Future<void> _save() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final String name = _name.text.trim();
    final double caloriesPerPortion = parseNumber(_calories.text)!;
    final double portion = parseNumber(_portion.text)!;

    // 資料庫存的是「已乘上份數」的總量：熱量乘，營養素也要乘
    final int totalCalories = (caloriesPerPortion * portion).round();
    double fiber = 0;
    double sodium = 0;
    final FoodItem? pickedFood = _pickedFood;
    if (pickedFood != null && pickedFood.name == name) {
      fiber = pickedFood.fiber;
      sodium = pickedFood.sodium;
    }
    final Nutrients nutrientsPerPortion = Nutrients(
      protein: _valueOrZero(_protein),
      carbs: _valueOrZero(_carbs),
      fat: _valueOrZero(_fat),
      fiber: fiber,
      sodium: sodium,
    );
    final Nutrients totalNutrients = nutrientsPerPortion.scale(portion);

    setState(() {
      _saving = true;
    });

    try {
      await DatabaseService.instance.addMealFood(
        widget.dateKey,
        widget.mealTitle,
        name,
        totalCalories,
        portion,
        totalNutrients,
      );
      widget.onSaved();
      if (!mounted) {
        return;
      }
      // 存好就清空，方便繼續輸入下一樣(營養素也要清，不然下一樣會帶到上一樣的數字)
      form.reset();
      _name.clear();
      _calories.clear();
      _portion.text = '1';
      _protein.clear();
      _carbs.clear();
      _fat.clear();
      _pickedFood = null;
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

  /// 一個選填營養素的輸入框(放在 Row 裡，外面要包 Expanded)
  Widget _nutrientField({
    required TextEditingController controller,
    required String label,
    TextInputAction action = TextInputAction.next,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: DietPalette.textPrimary, fontSize: 16),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: _decimalOnly,
      textInputAction: action,
      decoration: sheetInputDecoration(label: label, suffix: '克'),
      validator: _optionalNumber,
    );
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
          RawAutocomplete<FoodItem>(
            textEditingController: _name,
            focusNode: _nameFocus,
            displayStringForOption: (FoodItem food) {
              return food.name;
            },
            optionsBuilder: (TextEditingValue value) {
              return DatabaseService.instance.searchPastFoods(value.text);
            },
            onSelected: _pickPastFood,
            fieldViewBuilder: (BuildContext context, TextEditingController controller, FocusNode focusNode, VoidCallback onSubmitted) {
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                style: inputStyle,
                textInputAction: TextInputAction.next,
                decoration: sheetInputDecoration(label: '食物名稱 *', hint: '例如：雞腿便當'),
                validator: (String? value) {
                  if ((value ?? '').trim().isEmpty) {
                    return '請輸入食物名稱';
                  }
                  return null;
                },
              );
            },
            optionsViewBuilder: (BuildContext context, AutocompleteOnSelected<FoodItem> onSelected, Iterable<FoodItem> foods) {
              return PastFoodList(foods: foods.toList(), onPick: onSelected);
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
          const SizedBox(height: 24),
          const Text(
            '營養素（選填）',
            style: TextStyle(
              color: DietPalette.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          // 三個框放同一列；Row 裡的輸入框一定要包 Expanded，不然寬度沒有上限會直接報錯
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: _nutrientField(controller: _protein, label: '蛋白質')),
              const SizedBox(width: 12),
              Expanded(child: _nutrientField(controller: _carbs, label: '碳水')),
              const SizedBox(width: 12),
              Expanded(
                child: _nutrientField(controller: _fat, label: '脂肪', action: TextInputAction.done),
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
