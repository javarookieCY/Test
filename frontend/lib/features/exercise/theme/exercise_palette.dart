import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

/// 【運動頁面 - 全域色彩設定檔】
/// 集中管理運動頁面、樣板詳情頁、編輯頁與新增動作頁的所有顏色；要改整體配色改這裡即可。
abstract final class ExercisePalette {
  /// 頁面整體底色（Scaffold 背景色）
  static const Color background = ElementColors.background;

  /// 樣板卡片與底部彈出選單的底色
  static const Color cardBackground = ElementColors.panelBg;

  /// 次要按鈕／篩選膠囊／動作縮圖／組數輸入框的底色
  static const Color surfaceDim = ElementColors.accentDim;

  /// 「新增動作頁」中，項目被選取反白時整列的底色
  static const Color selectedRow = Color.fromARGB(255, 64, 64, 64);

  /// 「新增動作頁」中，已選中部位篩選按鈕的底色
  static const Color filterPill = ElementColors.accent;

  /// 卡片邊框、縮圖邊框、標題輸入框未聚焦時的邊框顏色
  static const Color cardBorder = ElementColors.panelBorder;

  /// 主強調色（例如「開始訓練」懸浮按鈕底色、「NEW」徽章底色、輸入框聚焦邊框色）
  static const Color accent = ElementColors.lightUi;

  /// 重要操作按鈕藍色（例如「探索」、「紀錄」、「開始訓練」與「新增到我的樣板」按鈕）
  static const Color primaryAction = Color.fromARGB(255, 31, 134, 236);

  /// 主強調色按鈕上面的文字與圖示顏色（例如「開始訓練」按鈕裡的黑字與 `+` 圖示）
  static const Color onAccent = ElementColors.background;

  /// 主要文字與主要圖示顏色（白色，用於頁面標題、動作名稱、卡片標題）
  static const Color textPrimary = Colors.white;

  /// 次要文字與次要圖示顏色（淺灰，用於英文副標、組數標籤、提示文字）
  static const Color textSecondary = ElementColors.lightUi;

  /// 較暗的圖示顏色（灰色，用於鎖頭未鎖定或次要小圖示）
  static const Color iconMuted = Colors.grey;

  /// 警告／危險操作文字顏色（紅色，用於「刪除」按鈕）
  static const Color warning = ElementColors.warning;
}
