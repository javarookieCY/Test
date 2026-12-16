import 'package:flutter/material.dart';

import '../theme/exercise_palette.dart';

/// 單一組數的編輯草稿狀態（重量、次數輸入控制器與鎖定狀態）。
class EditSetDraft {
  EditSetDraft({
    String initialWeight = '10',
    String initialReps = '10',
    this.isLocked = true,
  })  : weightController = TextEditingController(text: initialWeight),
        repsController = TextEditingController(text: initialReps);

  final TextEditingController weightController;
  final TextEditingController repsController;
  bool isLocked;

  void dispose() {
    weightController.dispose();
    repsController.dispose();
  }
}

/// 【計劃編輯頁 - 單一動作編輯區塊】
/// 包含：動作標題列 (`_buildExerciseHeader`)、欄位標頭「組 / kg / 次數」(`_buildColumnLabels`)、每一組輸入列 (`_buildSetRow`)、下方「+ 新增組」按鈕。
class EditExerciseSection extends StatelessWidget {
  const EditExerciseSection({
    super.key,
    required this.exerciseName,
    required this.usesWeight,
    required this.sets,
    required this.onAddSetPressed,
    required this.onToggleLock,
    required this.onMorePressed,
  });

  final String exerciseName;
  final bool usesWeight;
  final List<EditSetDraft> sets;
  final VoidCallback onAddSetPressed;
  final ValueChanged<int> onToggleLock;
  final VoidCallback? onMorePressed;

  /// 左側「組數編號」欄位的固定寬度（預設 32）
  static const double _indexColumnWidth = 32;

  /// 右側「鎖定圖示按鈕」欄位的固定寬度（預設 44）
  static const double _lockColumnWidth = 44;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildExerciseHeader(),
        // 動作標題與欄位標頭之間的間距（預設 6）
        const SizedBox(height: 6),
        _buildColumnLabels(),
        for (int i = 0; i < sets.length; i++) ...<Widget>[
          // 每一組輸入列之間的垂直間距（預設 10）
          const SizedBox(height: 10),
          _buildSetRow(i, sets[i]),
        ],
        // 最後一組與「+ 新增組」按鈕之間的間距（預設 10）
        const SizedBox(height: 10),
        // 【計劃編輯頁 - 「+ 新增組」按鈕】
        Center(
          child: TextButton.icon(
            onPressed: onAddSetPressed,
            style: TextButton.styleFrom(
              // 按鈕前景／水波紋顏色
              foregroundColor: ExercisePalette.accent,
              // 按鈕內距：左右 14、上下 8（決定按鈕可點擊大小）
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              // 按鈕圓角：12
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.add,
              // 「+」圖示顏色與大小（預設 18）
              color: ExercisePalette.accent,
              size: 18,
            ),
            label: const Text(
              '新增組',
              // 按鈕文字顏色、大小 15、字重 w500
              style: TextStyle(
                color: ExercisePalette.accent,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 【計劃編輯頁 - 動作區塊頂部標題列】
  /// 顯示動作名稱與右側「⋮」動作選單按鈕。
  Widget _buildExerciseHeader() {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            exerciseName,
            // 動作名稱字體顏色、大小 16、字重 w600
            style: const TextStyle(
              color: ExercisePalette.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        // 動作右側「⋮」選項按鈕
        IconButton(
          onPressed: onMorePressed,
          tooltip: '動作選項',
          icon: const Icon(
            Icons.more_vert,
            // 圖示顏色與大小（預設 20）
            color: ExercisePalette.textPrimary,
            size: 20,
          ),
        ),
      ],
    );
  }

  /// 【計劃編輯頁 - 「組 / kg / 次數」欄位標頭列】
  Widget _buildColumnLabels() {
    // 欄位標頭文字樣式：次要文字色、字體大小 13、字重 w500
    const TextStyle headerStyle = TextStyle(
      color: ExercisePalette.textSecondary,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );

    return Row(
      children: <Widget>[
        const SizedBox(
          width: _indexColumnWidth,
          child: Center(child: Text('組', style: headerStyle)),
        ),
        // 欄位之間的水平間距（預設 12）
        const SizedBox(width: 12),
        if (usesWeight) ...<Widget>[
          const Expanded(
            child: Center(child: Text('kg', style: headerStyle)),
          ),
          const SizedBox(width: 12),
        ],
        const Expanded(
          child: Center(child: Text('次數', style: headerStyle)),
        ),
        const SizedBox(width: _lockColumnWidth),
      ],
    );
  }

  /// 【計劃編輯頁 - 單一組數輸入列】
  /// 左側組別編號 + 中間重量/次數膠囊輸入框 + 右側鎖定圖示按鈕。
  Widget _buildSetRow(int index, EditSetDraft draft) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: _indexColumnWidth,
          child: Center(
            child: Text(
              '${index + 1}',
              // 組數編號文字樣式：強調色、大小 15、字重 w600
              style: const TextStyle(
                color: ExercisePalette.accent,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        // 編號與輸入框之間的水平間距（預設 12）
        const SizedBox(width: 12),
        if (usesWeight) ...<Widget>[
          Expanded(
            child: _CapsuleNumberField(controller: draft.weightController),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: _CapsuleNumberField(controller: draft.repsController),
        ),
        // 右側「鎖定／解鎖」按鈕
        SizedBox(
          width: _lockColumnWidth,
          child: IconButton(
            onPressed: () => onToggleLock(index),
            tooltip: draft.isLocked ? '解鎖' : '鎖定',
            icon: Icon(
              draft.isLocked ? Icons.lock : Icons.lock_open,
              // 鎖頭圖示顏色與大小（預設 20）
              color: ExercisePalette.iconMuted,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

/// 【計劃編輯頁 - 重量與次數的膠囊狀數字輸入框】
/// 調整輸入框高度、圓角（膠囊程度）、字體大小、邊框顏色與粗細改這裡。
class _CapsuleNumberField extends StatelessWidget {
  const _CapsuleNumberField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // 輸入框高度（預設 44）
      height: 44,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        // 輸入數字的文字顏色、大小 15、字重 w500
        style: const TextStyle(
          color: ExercisePalette.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: ExercisePalette.accent,
        decoration: InputDecoration(
          isDense: true,
          // 輸入框內部留白：左右 12、上下 11
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          // 未聚焦時的邊框：圓角 22（高度 44 的一半即正膠囊形）、邊框粗細 1
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(
              color: ExercisePalette.cardBorder,
              width: 1,
            ),
          ),
          // 點擊輸入聚焦時的邊框：圓角 22、邊框粗細 1.5
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(
              color: ExercisePalette.accent,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
