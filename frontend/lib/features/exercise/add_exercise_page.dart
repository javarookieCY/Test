import 'package:flutter/material.dart';

import 'models/exercise_option.dart';
import 'theme/exercise_palette.dart';
import 'widgets/add_exercise_header.dart';
import 'widgets/add_selection_fab.dart';
import 'widgets/exercise_filter_bar.dart';
import 'widgets/exercise_option_tile.dart';
import 'widgets/exercise_search_bar.dart';

/// 點擊「+ 新增計劃」後開啟的運動項目選擇頁面，支援多選反白並回傳已選項目。
class AddExercisePage extends StatefulWidget {
  const AddExercisePage({
    super.key,
    this.options,
  });

  /// 允許外部注入動作選項清單以利後續擴充或測試；未提供時使用預設五部位展示清單。
  final List<ExerciseOption>? options;

  @override
  State<AddExercisePage> createState() => _AddExercisePageState();
}

class _AddExercisePageState extends State<AddExercisePage> {
  static const List<ExerciseOption> _defaultOptions = <ExerciseOption>[
    // 胸
    ExerciseOption(
      id: 'chest_bench_press',
      name: '槓鈴臥推',
      englishName: 'Barbell Bench Press',
      bodyGroup: ExerciseBodyGroup.chest,
      icon: Icons.fitness_center,
    ),
    ExerciseOption(
      id: 'chest_incline_press',
      name: '上斜啞鈴臥推',
      englishName: 'Incline Dumbbell Press',
      bodyGroup: ExerciseBodyGroup.chest,
      icon: Icons.fitness_center,
    ),
    // 背
    ExerciseOption(
      id: 'back_lat_pulldown',
      name: '滑輪下拉',
      englishName: 'Lat Pulldown',
      bodyGroup: ExerciseBodyGroup.back,
      icon: Icons.accessibility_new,
    ),
    ExerciseOption(
      id: 'back_barbell_row',
      name: '俯身划船 (槓鈴)',
      englishName: 'Barbell Row',
      bodyGroup: ExerciseBodyGroup.back,
      icon: Icons.accessibility_new,
    ),
    // 肩
    ExerciseOption(
      id: 'shoulders_arnold_press',
      name: '阿諾肩推 (啞鈴)',
      englishName: 'Arnold Press (Dumbbell)',
      bodyGroup: ExerciseBodyGroup.shoulders,
      icon: Icons.sports_gymnastics,
    ),
    ExerciseOption(
      id: 'shoulders_lateral_raise',
      name: '側平舉 (啞鈴)',
      englishName: 'Lateral Raise (Dumbbell)',
      bodyGroup: ExerciseBodyGroup.shoulders,
      icon: Icons.sports_gymnastics,
    ),
    // 腿
    ExerciseOption(
      id: 'legs_barbell_squat',
      name: '槓鈴深蹲',
      englishName: 'Barbell Back Squat',
      bodyGroup: ExerciseBodyGroup.legs,
      icon: Icons.directions_run,
    ),
    ExerciseOption(
      id: 'legs_leg_press',
      name: '腿推 (機器)',
      englishName: 'Leg Press (Machine)',
      bodyGroup: ExerciseBodyGroup.legs,
      icon: Icons.directions_run,
    ),
    // 腹
    ExerciseOption(
      id: 'abs_crunch',
      name: '捲腹',
      englishName: 'Crunch',
      bodyGroup: ExerciseBodyGroup.abs,
      icon: Icons.self_improvement,
    ),
    ExerciseOption(
      id: 'abs_hanging_leg_raise',
      name: '懸吊抬腿',
      englishName: 'Hanging Leg Raise',
      bodyGroup: ExerciseBodyGroup.abs,
      icon: Icons.self_improvement,
    ),
  ];

  ExerciseGroupFilter _selectedGroup = ExerciseGroupFilter.all;
  final List<ExerciseOption> _selectedOptions = <ExerciseOption>[];

  // 第一階段尚未串接搜尋與器材子功能。
  static void _noop() {}

  bool _isSelected(ExerciseOption option) {
    return _selectedOptions.any((ExerciseOption item) => item.id == option.id);
  }

  void _toggleSelection(ExerciseOption option) {
    setState(() {
      final int existingIndex = _selectedOptions.indexWhere(
        (ExerciseOption item) => item.id == option.id,
      );
      if (existingIndex >= 0) {
        _selectedOptions.removeAt(existingIndex);
      } else {
        _selectedOptions.add(option);
      }
    });
  }

  void _handleGroupSelected(ExerciseGroupFilter group) {
    setState(() {
      _selectedGroup = group;
    });
  }

  void _confirmSelection() {
    Navigator.of(context).pop(
      List<ExerciseOption>.unmodifiable(_selectedOptions),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ExerciseOption> source = widget.options ?? _defaultOptions;
    final List<ExerciseOption> visibleOptions = source
        .where((ExerciseOption option) => _selectedGroup.matches(option.bodyGroup))
        .toList(growable: false);

    return Scaffold(
      backgroundColor: ExercisePalette.background,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: AddExerciseHeader(
                    onClosePressed: () => Navigator.of(context).pop(),
                    onAddPressed: _noop,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 12, 0),
                  child: ExerciseSearchBar(
                    onResetPressed: _noop,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: ExerciseFilterBar(
                    selectedGroup: _selectedGroup,
                    onGroupSelected: _handleGroupSelected,
                    onEquipmentPressed: _noop,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: visibleOptions.length,
                    itemBuilder: (BuildContext context, int index) {
                      final ExerciseOption option = visibleOptions[index];
                      return ExerciseOptionTile(
                        option: option,
                        isSelected: _isSelected(option),
                        onTap: () => _toggleSelection(option),
                        onMorePressed: _noop,
                      );
                    },
                  ),
                ),
              ],
            ),
            if (_selectedOptions.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 20,
                child: Center(
                  child: AddSelectionFab(
                    selectedCount: _selectedOptions.length,
                    onPressed: _confirmSelection,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
