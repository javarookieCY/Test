import 'package:flutter/material.dart';

import '../../database/database_service.dart';
import 'add_exercise_page.dart';
import 'explore_plans_page.dart';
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
  List<WorkoutTemplate> _templates = <WorkoutTemplate>[];
  bool _isLoading = false;

  bool get _useDatabase => widget.templates == null;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (!_useDatabase) {
      _templates = List<WorkoutTemplate>.of(widget.templates!);
    } else {
      _isLoading = true;
      _loadTemplates();
    }
  }

  Future<void> _loadTemplates() async {
    try {
      final List<WorkoutTemplate> loaded =
          await DatabaseService.instance.getWorkoutTemplates();
      if (!mounted) {
        return;
      }
      setState(() {
        _templates = loaded;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('載入訓練樣板失敗: $e');
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 第一階段僅先呈現畫面按鈕，後續步驟再接入實際事件處理。
  static void _noop() {}

  Future<void> _openExplorePlansPage() async {
    final WorkoutTemplate? addedTemplate =
        await Navigator.of(context).push<WorkoutTemplate>(
      MaterialPageRoute<WorkoutTemplate>(
        builder: (BuildContext context) => const ExplorePlansPage(),
      ),
    );

    if (!mounted || addedTemplate == null) {
      return;
    }

    if (_useDatabase) {
      await DatabaseService.instance.insertWorkoutTemplate(addedTemplate);
      if (!mounted) {
        return;
      }
    }

    setState(() {
      _templates.insert(0, addedTemplate);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已新增「${addedTemplate.title}」到我的樣板'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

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

    if (_useDatabase) {
      await DatabaseService.instance.insertWorkoutTemplate(newTemplate);
      if (!mounted) {
        return;
      }
    }

    setState(() {
      _templates.insert(0, newTemplate);
    });
  }

  Future<void> _handleTemplateUpdated(WorkoutTemplate updated) async {
    if (_useDatabase) {
      await DatabaseService.instance.updateWorkoutTemplate(updated);
      if (!mounted) {
        return;
      }
    }

    setState(() {
      final int currentIndex =
          _templates.indexWhere((WorkoutTemplate item) => item.id == updated.id);
      if (currentIndex >= 0) {
        _templates[currentIndex] = updated;
      }
    });
  }

  Future<void> _openTemplateDetail(int index) async {
    final WorkoutTemplate target = _templates[index];
    final TemplateDetailResult? result =
        await Navigator.of(context).push<TemplateDetailResult>(
      MaterialPageRoute<TemplateDetailResult>(
        builder: (BuildContext context) => TemplateDetailPage(
          template: target,
          onTemplateUpdated: _handleTemplateUpdated,
        ),
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    if (result.isDeleted) {
      if (_useDatabase) {
        await DatabaseService.instance.deleteWorkoutTemplate(target.id);
        if (!mounted) {
          return;
        }
      }
      setState(() {
        _templates.removeWhere((WorkoutTemplate item) => item.id == target.id);
      });
    } else if (result.updatedTemplate != null) {
      await _handleTemplateUpdated(result.updatedTemplate!);
    }
  }

  Future<void> _confirmDeleteTemplate(WorkoutTemplate template) async {
    final bool confirmed = await showTemplateDeleteActionsSheet(
      context,
      templateTitle: template.title,
    );

    if (!mounted || !confirmed) {
      return;
    }

    if (_useDatabase) {
      await DatabaseService.instance.deleteWorkoutTemplate(template.id);
      if (!mounted) {
        return;
      }
    }

    setState(() {
      _templates.removeWhere((WorkoutTemplate item) => item.id == template.id);
    });
  }

  /// 【運動首頁 - 整體畫面骨架】
  /// 上方是「運動」標題列 (`ExerciseHeader`)，中間是可捲動列表，右下角懸浮「開始訓練」按鈕 (`StartWorkoutFab`)。
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      // 整個運動首頁的背景底色（修改請至 ExercisePalette.background）
      backgroundColor: ExercisePalette.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  // 頂部標題列的外距：左 16、上 8、右 8、下 0（調整標題列與螢幕邊緣距離改這裡）
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                  child: ExerciseHeader(
                    onExplorePressed: _openExplorePlansPage,
                  ),
                ),
                // 頂部標題列與下方「+ 新增計劃」按鈕之間的垂直間距（預設 8）
                const SizedBox(height: 8),
                Expanded(
                  child: _buildScrollableBody(),
                ),
              ],
            ),
            // 右下角「開始訓練」懸浮按鈕的位置：距離右邊 20、距離底部 22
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

  /// 【運動首頁 - 中間可捲動內容區】
  /// 包含最上方的「+ 新增計劃」按鈕，以及下方的「訓練樣板卡片」列表。
  Widget _buildScrollableBody() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: <Widget>[
        SliverPadding(
          // 「+ 新增計劃」按鈕的外距：左右各 16、下方 12
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverToBoxAdapter(
            child: CreateTemplateButton(
              onPressed: _openAddExercisePage,
            ),
          ),
        ),
        SliverPadding(
          // 樣板卡片列表的外距：左右各 16、底部預留 104（避免最後一張卡片被右下角懸浮按鈕擋住）
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
          sliver: _buildTemplateListSliver(),
        ),
      ],
    );
  }

  /// 【運動首頁 - 樣板清單狀態切換區】
  /// 依序處理：1. 載入中靜態佔位骨架 -> 2. 空清單提示 -> 3. 樣板卡片列表。
  Widget _buildTemplateListSliver() {
    if (_isLoading) {
      return SliverList.separated(
        itemCount: 2,
        separatorBuilder: (BuildContext context, int index) {
          // 佔位卡片之間的垂直間距（預設 14）
          return const SizedBox(height: 14);
        },
        itemBuilder: (BuildContext context, int index) {
          return Container(
            // 靜態佔位卡片高度（預設 112）與左右邊距
            height: 112,
            decoration: BoxDecoration(
              // 佔位底色與邊框，維持 1px 扁平化邊界
              color: ExercisePalette.cardBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: ExercisePalette.cardBorder,
                width: 1,
              ),
            ),
          );
        },
      );
    }

    if (_templates.isEmpty) {
      return SliverToBoxAdapter(
        child: Container(
          // 空狀態區塊內距：左右 20、上下 28（調整留白改這裡）
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            color: ExercisePalette.cardBackground,
            // 圓角上限 8.0，搭配 1px 邊框
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: ExercisePalette.cardBorder,
              width: 1,
            ),
          ),
          child: const Text(
            '尚未建立訓練計劃，點擊上方「新增計劃」開始建立。',
            // 空狀態提示文字：次要文字色、字體大小 15、行高 1.5
            style: TextStyle(
              color: ExercisePalette.textSecondary,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ),
      );
    }

    return SliverList.separated(
      itemCount: _templates.length,
      separatorBuilder: (BuildContext context, int index) {
        // 每張樣板卡片之間的垂直間距（預設 14）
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
    );
  }
}
