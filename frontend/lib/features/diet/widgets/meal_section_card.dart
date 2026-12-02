import 'dart:io';

import 'package:flutter/material.dart';

import '../food/meal_item.dart';
import '../theme/diet_palette.dart';

/// 單一餐別卡片：上面是餐別名稱、總熱量和「＋」按鈕，下面列出這餐吃的食物。
class MealSectionCard extends StatelessWidget {
  const MealSectionCard({
    super.key,
    required this.meal,
    required this.icon,
    required this.onAdd,
    this.photoPaths = const <String>[],
    this.onEditFood,
  });

  final MealItem meal;
  final IconData icon;
  final VoidCallback onAdd;
  final List<String> photoPaths; // 這一餐附的照片(手機上的檔案路徑)
  final ValueChanged<MealFoodRecord>? onEditFood; // 點了某樣食物(沒給就不能點)

  @override
  Widget build(BuildContext context) {
    final bool isEmpty = meal.items.isEmpty;
    final bool hasPhotos = photoPaths.isNotEmpty;

    final List<Widget> children = <Widget>[_buildHeader(isEmpty)];
    if (!isEmpty || hasPhotos) {
      children.add(const Divider(height: 1, thickness: 1, color: DietPalette.divider, indent: 16, endIndent: 16));
    }
    if (!isEmpty) {
      for (final MealFoodRecord record in meal.items) {
        VoidCallback? onTap;
        final ValueChanged<MealFoodRecord>? onEdit = onEditFood;
        if (onEdit != null) {
          onTap = () {
            onEdit(record);
          };
        }
        children.add(_FoodRow(record: record, onTap: onTap));
      }
    }
    if (hasPhotos) {
      children.add(_PhotoStrip(paths: photoPaths));
    }
    if (!isEmpty || hasPhotos) {
      children.add(const SizedBox(height: 12));
    }

    return Container(
      decoration: BoxDecoration(
        color: DietPalette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DietPalette.cardBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _buildHeader(bool isEmpty) {
    String subtitle = '尚未記錄';
    Color iconColor = DietPalette.textMuted;
    Color iconBackground = DietPalette.track;
    if (isEmpty && photoPaths.isNotEmpty) {
      subtitle = '${photoPaths.length} 張照片';
    }
    if (!isEmpty) {
      final int count = meal.items.length;
      subtitle = '$count 樣・${formatThousands(meal.calories)} kcal';
      iconColor = DietPalette.accent;
      iconBackground = DietPalette.accent.withValues(alpha: 0.15);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: iconBackground, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  meal.title,
                  style: const TextStyle(color: DietPalette.textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: DietPalette.textMuted, fontSize: 13)),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: onAdd,
            tooltip: '新增到${meal.title}',
            style: IconButton.styleFrom(
              backgroundColor: DietPalette.accent,
              foregroundColor: Colors.white,
              minimumSize: const Size(44, 44),
            ),
            icon: const Icon(Icons.add, size: 24),
          ),
        ],
      ),
    );
  }
}

/// 一樣食物：名稱、份量、熱量
class _FoodRow extends StatelessWidget {
  const _FoodRow({required this.record, this.onTap});

  final MealFoodRecord record;
  final VoidCallback? onTap;

  /// 份量：整數就不顯示小數點，例如 1 份、1.5 份
  String get _portionText {
    final double portion = record.portion;
    if (portion == portion.roundToDouble()) {
      return '${portion.toInt()} 份';
    }
    // 從資料庫加的份數可能是 1.234 這種，只顯示到小數第一位
    return '${portion.toStringAsFixed(1)} 份';
  }

  @override
  Widget build(BuildContext context) {
    // 可以點的時候，右邊多一個鉛筆圖示，提示使用者可以修改
    final List<Widget> trailing = <Widget>[];
    if (onTap != null) {
      trailing.add(const SizedBox(width: 6));
      trailing.add(const Icon(Icons.edit_outlined, color: DietPalette.textMuted, size: 16));
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    record.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: DietPalette.textPrimary, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(_portionText, style: const TextStyle(color: DietPalette.textMuted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${formatThousands(record.calories)} kcal',
              style: const TextStyle(
                color: DietPalette.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            ...trailing,
          ],
        ),
      ),
    );
  }
}

/// 照片縮圖列：可以左右滑
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.paths});

  final List<String> paths;

  static const double _size = 64;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        height: _size,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: paths.length,
          separatorBuilder: (BuildContext context, int index) {
            return const SizedBox(width: 8);
          },
          itemBuilder: (BuildContext context, int index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                File(paths[index]),
                width: _size,
                height: _size,
                fit: BoxFit.cover,
                cacheWidth: 200,
                errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                  return Container(
                    width: _size,
                    height: _size,
                    color: DietPalette.track,
                    child: const Icon(Icons.broken_image_outlined, color: DietPalette.textMuted, size: 20),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
