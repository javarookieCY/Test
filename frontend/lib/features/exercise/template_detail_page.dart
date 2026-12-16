import 'package:flutter/material.dart';

import 'edit_template_page.dart';
import 'models/workout_template.dart';
import 'theme/exercise_palette.dart';
import 'widgets/start_workout_fab.dart';
import 'widgets/template_delete_flow.dart';
import 'widgets/template_detail_header.dart';
import 'widgets/template_exercise_tile.dart';

/// 計劃詳情頁返回給列表頁的結果（更新內容或確認刪除）。
class TemplateDetailResult {
  const TemplateDetailResult.updated(this.updatedTemplate) : isDeleted = false;

  const TemplateDetailResult.deleted()
      : isDeleted = true,
        updatedTemplate = null;

  final bool isDeleted;
  final WorkoutTemplate? updatedTemplate;
}

/// 從樣板卡片點擊進入後的計劃詳情頁面。
class TemplateDetailPage extends StatefulWidget {
  const TemplateDetailPage({
    super.key,
    required this.template,
    this.onTemplateUpdated,
  });

  final WorkoutTemplate template;
  final ValueChanged<WorkoutTemplate>? onTemplateUpdated;

  @override
  State<TemplateDetailPage> createState() => _TemplateDetailPageState();
}

class _TemplateDetailPageState extends State<TemplateDetailPage> {
  late WorkoutTemplate _template;
  bool _hasEdited = false;

  // 第一階段僅先呈現畫面與互動外觀，後續步驟再接入分享與開始訓練邏輯。
  static void _noop() {}

  @override
  void initState() {
    super.initState();
    _template = widget.template;
  }

  Future<void> _openEditPage() async {
    final WorkoutTemplate? updated =
        await Navigator.of(context).push<WorkoutTemplate>(
      MaterialPageRoute<WorkoutTemplate>(
        builder: (BuildContext context) => EditTemplatePage(
          template: _template,
        ),
      ),
    );

    if (!mounted || updated == null) {
      return;
    }

    setState(() {
      _template = updated;
      _hasEdited = true;
    });
    widget.onTemplateUpdated?.call(updated);
  }

  Future<void> _openMoreActions() async {
    final bool confirmedDelete = await showTemplateDeleteActionsSheet(
      context,
      templateTitle: _template.title,
    );

    if (!mounted || !confirmedDelete) {
      return;
    }

    Navigator.of(context).pop(const TemplateDetailResult.deleted());
  }

  void _closePage() {
    Navigator.of(context).pop(
      _hasEdited ? TemplateDetailResult.updated(_template) : null,
    );
  }

  /// 【計劃詳情頁 - 整體畫面骨架】
  /// 點擊首頁樣板卡片後進入：頂部工具列 (`TemplateDetailHeader`) -> 大標題 -> 動作列表 -> 右下角「開始訓練」懸浮按鈕。
  @override
  Widget build(BuildContext context) {
    final List<WorkoutExerciseItem> exercises = _template.exercises;

    return PopScope<TemplateDetailResult>(
      canPop: !_hasEdited,
      onPopInvokedWithResult: (bool didPop, TemplateDetailResult? result) {
        if (!didPop && _hasEdited) {
          _closePage();
        }
      },
      child: Scaffold(
        // 計劃詳情頁背景底色
        backgroundColor: ExercisePalette.background,
        body: SafeArea(
          child: Stack(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    // 頂部工具列（返回、編輯、分享、更多）的外距：左 4、上 4、右 8
                    padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
                    child: TemplateDetailHeader(
                      onBackPressed: _closePage,
                      onEditPressed: _openEditPage,
                      onSharePressed: _noop,
                      onMorePressed: _openMoreActions,
                    ),
                  ),
                  Padding(
                    // 計劃大標題的外距：左右 20、上 12、下 14
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                    child: Text(
                      _template.title,
                      // 計劃大標題的字體樣式：顏色、字體大小 28、字重 w700（粗體）
                      style: const TextStyle(
                        color: ExercisePalette.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      // 動作列表底部留白 104，避免被右下角懸浮按鈕遮住
                      padding: const EdgeInsets.only(bottom: 104),
                      itemCount: exercises.length,
                      separatorBuilder: (BuildContext context, int index) {
                        // 每個動作列之間的垂直間距（預設 6）
                        return const SizedBox(height: 6);
                      },
                      itemBuilder: (BuildContext context, int index) {
                        return TemplateExerciseTile(
                          item: exercises[index],
                          onTap: _noop,
                        );
                      },
                    ),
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
      ),
    );
  }
}
