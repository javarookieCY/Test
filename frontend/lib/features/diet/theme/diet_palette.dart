import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

/// 飲食頁的顏色規範：沿用 App 全域的深灰色系 (ElementColors)，
/// 跟運動頁 (ExercisePalette) 保持同一套視覺。
abstract final class DietPalette {
  static const Color background = ElementColors.background;
  static const Color card = ElementColors.panelBg;
  static const Color cardBorder = Color.fromARGB(255, 70, 70, 70);
  static const Color divider = Color.fromARGB(255, 60, 60, 60);
  static const Color track = Color.fromARGB(255, 64, 64, 64); // 進度條底色

  static const Color accent = ElementColors.calorieRing; // 主色(藍)
  static const Color warning = ElementColors.warning; // 超標用(紅)

  static const Color carbs = ElementColors.carbsBar;
  static const Color protein = ElementColors.proteinBar;
  static const Color fat = ElementColors.fatBar;

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = ElementColors.lightUi;
  static const Color textMuted = Color.fromARGB(255, 158, 158, 158);
}

/// 數字加上千分位，例如 1250 → 1,250
String formatThousands(int value) {
  final bool negative = value < 0;
  final String digits = value.abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final int fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) {
      buffer.write(',');
    }
  }
  if (negative) {
    return '-$buffer';
  }
  return buffer.toString();
}
