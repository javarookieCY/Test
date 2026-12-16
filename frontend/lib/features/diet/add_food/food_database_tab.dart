import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../database/database_service.dart';
import '../../../models/food_ref_item.dart';
import '../food/nutrients.dart';
import '../theme/diet_palette.dart';
import 'sheet_style.dart';

/// 分頁二：從既有的食品營養資料庫(food_ref，每 100 克的數值)搜尋，
/// 點一筆、輸入吃了幾克，就換算熱量和營養素存進 meal_foods。
class FoodDatabaseTab extends StatefulWidget {
  const FoodDatabaseTab({super.key, required this.dateKey, required this.mealTitle, required this.onSaved});

  final String dateKey;
  final String mealTitle;
  final VoidCallback onSaved;

  @override
  State<FoodDatabaseTab> createState() {
    return _FoodDatabaseTabState();
  }
}

class _FoodDatabaseTabState extends State<FoodDatabaseTab> with AutomaticKeepAliveClientMixin {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce; // 停止打字 200 毫秒後才查，避免每打一個字就查一次
  int _requestId = 0; // 防止比較舊的查詢比較晚回來，蓋掉新的結果

  String _query = '';
  List<FoodRefItem> _results = <FoodRefItem>[];
  bool _loading = false;

  static const List<String> _commonFoods = <String>['白飯', '雞蛋', '雞胸', '地瓜', '豆漿', '牛奶', '香蕉', '燕麥'];

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    _onChanged(value);
  }

  void _onChanged(String raw) {
    final String keyword = raw.trim();
    _debounce?.cancel();
    setState(() {
      _query = keyword;
    });

    if (keyword.isEmpty) {
      setState(() {
        _results = <FoodRefItem>[];
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
    });
    _debounce = Timer(const Duration(milliseconds: 200), () {
      _search(keyword);
    });
  }

  Future<void> _search(String keyword) async {
    _requestId = _requestId + 1;
    final int myRequestId = _requestId;

    final List<FoodRefItem> items = await DatabaseService.instance.searchFoodRef(keyword);
    if (!mounted || myRequestId != _requestId) {
      return;
    }
    setState(() {
      _results = items;
      _loading = false;
    });
  }

  /// 點了一筆：問吃了幾克，再存進這一餐
  Future<void> _pick(FoodRefItem item) async {
    final double? grams = await _askGrams(item);
    if (grams == null || !mounted) {
      return;
    }

    final double factor = grams / 100; // 資料庫是每 100 克的數值
    final int calories = (item.calories * factor).round();
    final Nutrients nutrients = Nutrients(
      protein: (item.protein ?? 0) * factor,
      carbs: (item.carbs ?? 0) * factor,
      fat: (item.fat ?? 0) * factor,
      fiber: (item.fiber ?? 0) * factor,
      sodium: (item.sodium ?? 0) * factor,
    );

    try {
      await DatabaseService.instance.upsertMealFood(
        widget.dateKey,
        widget.mealTitle,
        item.name,
        calories,
        factor, // 份數 = 幾個 100 克
        nutrients,
      );
      widget.onSaved();
      if (mounted) {
        showSheetMessage(context, '已加入「${item.name}」${_formatGrams(grams)} 克到${widget.mealTitle}');
      }
    } catch (e) {
      debugPrint('從資料庫新增餐點失敗: $e');
      if (mounted) {
        showSheetMessage(context, '儲存失敗，請再試一次');
      }
    }
  }

  static String _formatGrams(double grams) {
    if (grams == grams.roundToDouble()) {
      return grams.toInt().toString();
    }
    return grams.toStringAsFixed(1);
  }

  /// 跳出對話框問重量(克)，邊打邊顯示換算後的熱量；按取消回傳 null
  Future<double?> _askGrams(FoodRefItem item) {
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

  @override
  Widget build(BuildContext context) {
    super.build(context);

    Widget? clearButton;
    if (_query.isNotEmpty) {
      clearButton = IconButton(
        tooltip: '清除',
        icon: const Icon(Icons.clear),
        onPressed: () {
          _controller.clear();
          _onChanged('');
        },
      );
    }

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: TextField(
            controller: _controller,
            style: const TextStyle(color: DietPalette.textPrimary, fontSize: 16),
            textInputAction: TextInputAction.search,
            decoration: sheetInputDecoration(
              label: '搜尋食物',
              hint: '例如：雞、地瓜、豆漿',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: clearButton,
            ),
            onChanged: _onChanged,
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    // 還沒輸入：顯示常見食材
    if (_query.isEmpty) {
      final List<Widget> chips = <Widget>[];
      for (final String name in _commonFoods) {
        chips.add(
          ActionChip(
            label: Text(name),
            labelStyle: const TextStyle(color: DietPalette.textPrimary),
            backgroundColor: DietPalette.background,
            side: const BorderSide(color: DietPalette.cardBorder),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            onPressed: () {
              _setQuery(name);
            },
          ),
        );
      }
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: <Widget>[
          const Text('常見食材', style: TextStyle(color: DietPalette.textMuted, fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      );
    }

    if (_loading && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: DietPalette.accent));
    }

    if (_results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            '找不到「$_query」\n可以改用「手動輸入」新增',
            textAlign: TextAlign.center,
            style: const TextStyle(color: DietPalette.textMuted, fontSize: 15, height: 1.5),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
      itemCount: _results.length,
      separatorBuilder: (BuildContext context, int index) {
        return const Divider(height: 1, color: DietPalette.divider, indent: 12, endIndent: 12);
      },
      itemBuilder: (BuildContext context, int index) {
        final FoodRefItem item = _results[index];
        return ListTile(
          key: ValueKey<String>(item.refCode),
          minVerticalPadding: 12,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(item.name, style: const TextStyle(color: DietPalette.textPrimary, fontSize: 15)),
          subtitle: Text(
            item.category ?? '每 100 克',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: DietPalette.textMuted, fontSize: 12),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '${item.calories} kcal',
                style: const TextStyle(color: DietPalette.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.add_circle, color: DietPalette.accent, size: 26),
            ],
          ),
          onTap: () {
            _pick(item);
          },
        );
      },
    );
  }
}
