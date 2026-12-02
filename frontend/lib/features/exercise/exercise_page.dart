import 'package:flutter/material.dart';

import 'add_exercise_page.dart';
import 'models/exercise_option.dart';
import 'models/workout_template.dart';
import 'template_detail_page.dart';
import 'theme/exercise_palette.dart';
import 'widgets/create_template_button.dart';
import 'widgets/exercise_header.dart';
import 'widgets/start_workout_fab.dart';
import 'widgets/template_delete_flow.dart';
import 'widgets/workout_template_card.dart';

/// 運動頁面（導覽列第二個按鈕）：顯示「我的樣板」列表與相關操作按鈕。
class ExercisePage extends StatefulWidget {
  const ExercisePage({
    super.key,
    this.templates,
  });

  /// 允許外部注入樣板清單以利後續串接狀態或測試；未提供時使用預設展示資料。
  final List<WorkoutTemplate>? templates;

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage>
    with AutomaticKeepAliveClientMixin {
  static final List<WorkoutTemplate> _defaultTemplates = <WorkoutTemplate>[
    WorkoutTemplate(
      id: 'chest_shoulder',
      title: '胸, 肩',
      isNew: true,
      exercises: const <WorkoutExerciseItem>[
        WorkoutExerciseItem(
          name: '平臥划舉 (啞鈴)',
          sets: 1,
          categoryLabel: '胸',
          icon: Icons.fitness_center,
        ),
        WorkoutExerciseItem(
          name: '阿諾肩推 (啞鈴)',
          sets: 1,
          categoryLabel: '肩',
          icon: Icons.sports_gymnastics,
        ),
      ],
    ),
    WorkoutTemplate(
      id: 'back_biceps',
      title: '背與二頭',
      exercises: const <WorkoutExerciseItem>[
        WorkoutExerciseItem(
          name: '滑輪下拉',
          sets: 3,
          categoryLabel: '背',
          icon: Icons.accessibility_new,
        ),
        WorkoutExerciseItem(
          name: '俯身划船 (槓鈴)',
          sets: 3,
          categoryLabel: '背',
          icon: Icons.accessibility_new,
        ),
        WorkoutExerciseItem(
          name: '二頭彎舉 (啞鈴)',
          sets: 3,
          categoryLabel: '手臂',
          icon: Icons.fitness_center,
        ),
        WorkoutExerciseItem(
          name: '牧師椅彎舉 (啞鈴)',
          sets: 3,
          categoryLabel: '手臂',
          icon: Icons.fitness_center,
        ),
      ],
    ),
    WorkoutTemplate(
      id: 'chest_triceps',
      title: '胸與三頭',
      exercises: const <WorkoutExerciseItem>[
        WorkoutExerciseItem(
          name: '臥推 (槓鈴)',
          sets: 3,
          categoryLabel: '胸',
          icon: Icons.fitness_center,
        ),
        WorkoutExerciseItem(
          name: '上斜臥推 (槓鈴)',
          sets: 3,
          categoryLabel: '胸',
          icon: Icons.fitness_center,
        ),
        WorkoutExerciseItem(
          name: '頭顱粉碎者 (啞鈴)',
          sets: 3,
          categoryLabel: '手臂',
          icon: Icons.fitness_center,
        ),
        WorkoutExerciseItem(
          name: '三頭肌下壓 (滑輪)',
          sets: 3,
          categoryLabel: '手臂',
          icon: Icons.fitness_center,
        ),
      ],
    ),
  ];

  late final List<WorkoutTemplate> _templates;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _templates = List<WorkoutTemplate>.of(widget.templates ?? _defaultTemplates);
  }

  // 第一階段僅先呈現畫面按鈕，後續步驟再接入實際事件處理。
  static void _noop() {}

  Future<void> _openAddExercisePage() async {
    final List<ExerciseOption>? selectedOptions =
        await Navigator.of(context).push<List<ExerciseOption>>(
      MaterialPageRoute<List<ExerciseOption>>(
        builder: (BuildContext context) => const AddExercisePage(),
      ),
    );

    if (!mounted || selectedOptions == null || selectedOptions.isEmpty) {
      return;
    }

    final WorkoutTemplate newTemplate = WorkoutTemplate.fromOptions(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      options: selectedOptions,
    );

    setState(() {
      _templates.insert(0, newTemplate);
    });
  }

  Future<void> _openTemplateDetail(int index) async {
    final WorkoutTemplate target = _templates[index];
    final TemplateDetailResult? result =
        await Navigator.of(context).push<TemplateDetailResult>(
      MaterialPageRoute<TemplateDetailResult>(
        builder: (BuildContext context) => TemplateDetailPage(
          template: target,
        ),
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      if (result.isDeleted) {
        _templates.removeWhere((WorkoutTemplate item) => item.id == target.id);
      } else if (result.updatedTemplate != null) {
        final int currentIndex =
            _templates.indexWhere((WorkoutTemplate item) => item.id == target.id);
        if (currentIndex >= 0) {
          _templates[currentIndex] = result.updatedTemplate!;
        }
      }
    });
  }

  Future<void> _confirmDeleteTemplate(WorkoutTemplate template) async {
    final bool confirmed = await showTemplateDeleteActionsSheet(
      context,
      templateTitle: template.title,
    );

    if (!mounted || !confirmed) {
      return;
    }

    setState(() {
      _templates.removeWhere((WorkoutTemplate item) => item.id == template.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: ExercisePalette.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 8, 0),
                  child: ExerciseHeader(
                    onExplorePressed: _noop,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _buildScrollableBody(),
                ),
              ],
            ),
            const Positioned(
              right: 20,
              bottom: 22,
              child: StartWorkoutFab(
                onPressed: _noop,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableBody() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverToBoxAdapter(
            child: CreateTemplateButton(
              onPressed: _openAddExercisePage,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
          sliver: SliverList.separated(
            itemCount: _templates.length,
            separatorBuilder: (BuildContext context, int index) {
              return const SizedBox(height: 14);
            },
            itemBuilder: (BuildContext context, int index) {
              final WorkoutTemplate template = _templates[index];
              return WorkoutTemplateCard(
                template: template,
                onTap: () => _openTemplateDetail(index),
                onMorePressed: () => _confirmDeleteTemplate(template),
              );
            },
          ),
        ),
      ],
    );
  }
}
