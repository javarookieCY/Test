import 'package:flutter/material.dart';

import '../theme/diet_palette.dart';
import 'dish_classifier.dart';

/// 搜尋框下面的「照片可能是：白飯 65%  炒飯 12%」。
/// 有中文的可以點(拿去搜尋)；只有英文的代表對照表沒有，不能點。
class DishGuessBar extends StatelessWidget {
  const DishGuessBar({
    super.key,
    required this.guesses,
    required this.query,
    required this.onPick,
    required this.onClose,
  });

  /// 最像的那道菜低於這個信心，就提示「不太確定」
  static const double confidentEnough = 0.5;

  /// 空的 = 辨識了但看不出是哪道菜
  final List<DishGuess> guesses;

  /// 目前搜尋框的字；跟某道菜一樣就把那顆框起來
  final String query;

  final ValueChanged<String> onPick;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    const TextStyle headerStyle = TextStyle(
      color: DietPalette.textMuted,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    );

    final List<Widget> lines = <Widget>[const Text('照片可能是', style: headerStyle), const SizedBox(height: 8)];
    if (guesses.isEmpty) {
      lines.add(
        const Text('看不出是哪道菜，請直接搜尋', style: TextStyle(color: DietPalette.textSecondary, fontSize: 14)),
      );
    } else {
      final List<Widget> chips = <Widget>[];
      for (final DishGuess guess in guesses) {
        chips.add(_buildChip(guess));
      }
      lines.add(Wrap(spacing: 8, runSpacing: 8, children: chips));
      if (guesses.first.confidence < confidentEnough) {
        lines.add(const SizedBox(height: 8));
        lines.add(
          const Text('模型不太確定，請以搜尋結果為準', style: TextStyle(color: DietPalette.textMuted, fontSize: 12)),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines),
          ),
          IconButton(
            tooltip: '關閉辨識結果',
            icon: const Icon(Icons.close, size: 18, color: DietPalette.textMuted),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }

  Widget _buildChip(DishGuess guess) {
    final int percent = (guess.confidence * 100).round();
    final bool selected = guess.searchable && guess.name == query;

    VoidCallback? onPressed;
    if (guess.searchable) {
      onPressed = () {
        onPick(guess.name);
      };
    }

    return ActionChip(
      label: Text(
        '${guess.name}  $percent%',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontFeatures: <FontFeature>[FontFeature.tabularFigures()]),
      ),
      labelStyle: TextStyle(color: guess.searchable ? DietPalette.textPrimary : DietPalette.textMuted),
      backgroundColor: DietPalette.background,
      disabledColor: DietPalette.background,
      side: BorderSide(color: selected ? DietPalette.accent : DietPalette.cardBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      onPressed: onPressed,
    );
  }
}
