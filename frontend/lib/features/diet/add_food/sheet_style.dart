import 'package:flutter/material.dart';

import '../theme/diet_palette.dart';

/// 新增餐點頁面裡共用的樣式

/// 深色輸入框的外觀；label 一直顯示在框上，不會只靠 placeholder
InputDecoration sheetInputDecoration({
  required String label,
  String? hint,
  String? suffix,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixText: suffix,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: DietPalette.background,
    labelStyle: const TextStyle(color: DietPalette.textMuted),
    floatingLabelStyle: const TextStyle(color: DietPalette.accent),
    hintStyle: const TextStyle(color: Colors.white38),
    suffixStyle: const TextStyle(color: DietPalette.textMuted),
    prefixIconColor: DietPalette.textMuted,
    suffixIconColor: DietPalette.textMuted,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: DietPalette.cardBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: DietPalette.cardBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: DietPalette.accent, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: DietPalette.warning),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: DietPalette.warning, width: 1.5),
    ),
  );
}

/// 主要按鈕(藍底白字、滿版寬)；busy = true 時顯示轉圈圈並且不能按
class SheetPrimaryButton extends StatelessWidget {
  const SheetPrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    VoidCallback? handler = onPressed;
    Widget iconWidget = Icon(icon);
    if (busy) {
      handler = null;
      iconWidget = const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }

    return SizedBox(
      height: 52,
      child: FilledButton.icon(
        onPressed: handler,
        style: FilledButton.styleFrom(
          backgroundColor: DietPalette.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: DietPalette.accent.withValues(alpha: 0.5),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        icon: iconWidget,
        label: Text(label),
      ),
    );
  }
}

/// 在新增頁面裡跳出提示訊息
void showSheetMessage(BuildContext context, String message) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
  );
}

/// 文字轉數字；空白或亂打就回傳 null
double? parseNumber(String text) {
  return double.tryParse(text.trim());
}
