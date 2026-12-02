import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

/// 運動樣板頁面的視覺色彩規範，沿用 App 全域灰色系 (`ElementColors`)。
abstract final class ExercisePalette {
  static const Color background = ElementColors.background;
  static const Color cardBackground = ElementColors.panelBg;
  static const Color surfaceDim = ElementColors.accentDim;
  static const Color selectedRow = Color.fromARGB(255, 64, 64, 64);
  static const Color filterPill = ElementColors.accent;
  static const Color cardBorder = ElementColors.panelBorder;
  static const Color accent = ElementColors.lightUi;
  static const Color onAccent = ElementColors.background;
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = ElementColors.lightUi;
  static const Color iconMuted = Colors.grey;
  static const Color warning = ElementColors.warning;
}
