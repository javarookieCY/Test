import 'package:flutter/material.dart';

import 'models/workout_template.dart';
import 'theme/exercise_palette.dart';
import 'widgets/edit_exercise_section.dart';
import 'widgets/edit_template_header.dart';

class _ExerciseDraft {
  _ExerciseDraft({
    required this.source,
    required this.sets,
  });

  final WorkoutExerciseItem source;
  final List<EditSetDraft> sets;

  void dispose() {
    for (final EditSetDraft set in sets) {
      set.dispose();
    }
  }
}

/// 計劃編輯模式頁面：可編輯標題、各動作組數／重量／次數，並提供儲存與返回。
class EditTemplatePage extends StatefulWidget {
  const EditTemplatePage({
    super.key,
    required this.template,
  });

  final WorkoutTemplate template;

  @override
  State<EditTemplatePage> createState() => _EditTemplatePageState();
}

class _EditTemplatePageState extends State<EditTemplatePage> {
  late final TextEditingController _titleController;
  late final List<_ExerciseDraft> _exerciseDrafts;

  // 目前「新增筆記」與單一動作選單僅先保留 UI 外觀。
  static void _noop() {}

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.template.title);
    _exerciseDrafts = widget.template.exercises
        .map(
          (WorkoutExerciseItem item) => _ExerciseDraft(
            source: item,
            sets: List<EditSetDraft>.generate(
              item.sets,
              (_) => EditSetDraft(),
            ),
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final _ExerciseDraft draft in _exerciseDrafts) {
      draft.dispose();
    }
    super.dispose();
  }

  void _addSet(int exerciseIndex) {
    setState(() {
      _exerciseDrafts[exerciseIndex].sets.add(EditSetDraft());
    });
  }

  void _toggleLock(int exerciseIndex, int setIndex) {
    setState(() {
      final EditSetDraft target = _exerciseDrafts[exerciseIndex].sets[setIndex];
      target.isLocked = !target.isLocked;
    });
  }

  void _saveAndClose() {
    final String trimmedTitle = _titleController.text.trim();
    final String nextTitle =
        trimmedTitle.isEmpty ? widget.template.title : trimmedTitle;

    final List<WorkoutExerciseItem> nextExercises = _exerciseDrafts
        .map(
          (_ExerciseDraft draft) => draft.source.copyWith(
            sets: draft.sets.length,
          ),
        )
        .toList(growable: false);

    Navigator.of(context).pop(
      widget.template.copyWith(
        title: nextTitle,
        exercises: nextExercises,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExercisePalette.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
              child: EditTemplateHeader(
                onBackPressed: () => Navigator.of(context).pop(),
                onSavePressed: _saveAndClose,
              ),
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                children: <Widget>[
                  _buildTitleField(),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton.icon(
                      onPressed: _noop,
                      style: TextButton.styleFrom(
                        foregroundColor: ExercisePalette.textPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(
                        Icons.add,
                        color: ExercisePalette.textPrimary,
                        size: 18,
                      ),
                      label: const Text(
                        '新增筆記',
                        style: TextStyle(
                          color: ExercisePalette.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (int i = 0; i < _exerciseDrafts.length; i++) ...<Widget>[
                    EditExerciseSection(
                      exerciseName: _exerciseDrafts[i].source.name,
                      usesWeight: _exerciseDrafts[i].source.usesWeight,
                      sets: _exerciseDrafts[i].sets,
                      onAddSetPressed: () => _addSet(i),
                      onToggleLock: (int setIndex) => _toggleLock(i, setIndex),
                      onMorePressed: _noop,
                    ),
                    if (i < _exerciseDrafts.length - 1)
                      const SizedBox(height: 18),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextField(
      controller: _titleController,
      style: const TextStyle(
        color: ExercisePalette.textPrimary,
        fontSize: 16,
      ),
      cursorColor: ExercisePalette.accent,
      decoration: InputDecoration(
        labelText: '標題',
        labelStyle: const TextStyle(
          color: ExercisePalette.textSecondary,
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ExercisePalette.cardBorder,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ExercisePalette.accent,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
