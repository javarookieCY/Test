import 'package:flutter/material.dart';

import '../food/food_item.dart';
import '../theme/diet_palette.dart';

class PastFoodList extends StatelessWidget {
  const PastFoodList({super.key, required this.foods, required this.onPick});

  final List<FoodItem> foods;
  final ValueChanged<FoodItem> onPick;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (final FoodItem food in foods) {
      rows.add(
        ListTile(
          dense: true,
          leading: const Icon(Icons.history, color: DietPalette.textMuted, size: 20),
          title: Text(
            food.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: DietPalette.textPrimary, fontSize: 15),
          ),
          trailing: Text(
            '每份 ${food.calories} kcal',
            style: const TextStyle(color: DietPalette.textSecondary, fontSize: 13),
          ),
          onTap: () {
            onPick(food);
          },
        ),
      );
    }

    return Align(
      alignment: Alignment.topLeft,
      child: Material(
        color: DietPalette.card,
        elevation: 8,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: DietPalette.cardBorder),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: ListView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            children: rows,
          ),
        ),
      ),
    );
  }
}
