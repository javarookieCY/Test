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

/// 編輯模式中單一動作的區塊：動作標題、欄位標頭、組數列與「+ 新增組」按鈕。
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

  static const double _indexColumnWidth = 32;
  static const double _lockColumnWidth = 44;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildExerciseHeader(),
        const SizedBox(height: 6),
        _buildColumnLabels(),
        for (int i = 0; i < sets.length; i++) ...<Widget>[
          const SizedBox(height: 10),
          _buildSetRow(i, sets[i]),
        ],
        const SizedBox(height: 10),
        Center(
          child: TextButton.icon(
            onPressed: onAddSetPressed,
            style: TextButton.styleFrom(
              foregroundColor: ExercisePalette.accent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.add,
              color: ExercisePalette.accent,
              size: 18,
            ),
            label: const Text(
              '新增組',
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

  Widget _buildExerciseHeader() {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            exerciseName,
            style: const TextStyle(
              color: ExercisePalette.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          onPressed: onMorePressed,
          tooltip: '動作選項',
          icon: const Icon(
            Icons.more_vert,
            color: ExercisePalette.textPrimary,
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildColumnLabels() {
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

  Widget _buildSetRow(int index, EditSetDraft draft) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: _indexColumnWidth,
          child: Center(
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: ExercisePalette.accent,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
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
        SizedBox(
          width: _lockColumnWidth,
          child: IconButton(
            onPressed: () => onToggleLock(index),
            tooltip: draft.isLocked ? '解鎖' : '鎖定',
            icon: Icon(
              draft.isLocked ? Icons.lock : Icons.lock_open,
              color: ExercisePalette.iconMuted,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

class _CapsuleNumberField extends StatelessWidget {
  const _CapsuleNumberField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          color: ExercisePalette.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: ExercisePalette.accent,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(
              color: ExercisePalette.cardBorder,
              width: 1,
            ),
          ),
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
