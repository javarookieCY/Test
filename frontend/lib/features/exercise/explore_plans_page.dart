import 'package:flutter/material.dart';

import 'explore_plan_detail_page.dart';
import 'models/explore_plan.dart';
import 'models/workout_template.dart';
import 'theme/exercise_palette.dart';

/// 【探索訓練計畫頁 - 整體畫面】
/// 從運動首頁右上角「探索」點入後顯示：頂部返回與「探索訓練計畫」標題列，下方依分類水平滑動瀏覽預設訓練計畫。
class ExplorePlansPage extends StatelessWidget {
  const ExplorePlansPage({
    super.key,
    this.categories,
  });

  /// 允許外部傳入自訂分類清單以利測試；未傳入時使用內建範例清單 `kExplorePlanCategories`。
  final List<ExplorePlanCategory>? categories;

  Future<void> _openPlanDetail(
    BuildContext context,
    WorkoutTemplate plan,
  ) async {
    final WorkoutTemplate? addedTemplate =
        await Navigator.of(context).push<WorkoutTemplate>(
      MaterialPageRoute<WorkoutTemplate>(
        builder: (BuildContext context) => ExplorePlanDetailPage(plan: plan),
      ),
    );

    if (!context.mounted || addedTemplate == null) {
      return;
    }

    // 將使用者選擇新增的樣板回傳給運動首頁並關閉探索列表頁
    Navigator.of(context).pop(addedTemplate);
  }

  @override
  Widget build(BuildContext context) {
    final List<ExplorePlanCategory> displayCategories =
        categories ?? kExplorePlanCategories;

    return Scaffold(
      // 整體頁面背景色（沿用運動頁深色底色）
      backgroundColor: ExercisePalette.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 【探索訓練計畫頁 - 頂部標題列】
            _ExplorePlansHeader(
              onBackPressed: () => Navigator.of(context).pop(),
            ),
            // 標題列與第一個分類區塊之間的垂直間距（預設 12）
            const SizedBox(height: 12),
            Expanded(
              child: displayCategories.isEmpty
                  ? _buildEmptyState(context)
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      // 列表上下留白：上方 4、下方 28
                      padding: const EdgeInsets.only(top: 4, bottom: 28),
                      itemCount: displayCategories.length,
                      separatorBuilder: (BuildContext context, int index) {
                        // 各分類區塊之間的垂直間距（預設 24）
                        return const SizedBox(height: 24);
                      },
                      itemBuilder: (BuildContext context, int index) {
                        final ExplorePlanCategory category =
                            displayCategories[index];
                        return _ExploreCategorySection(
                          category: category,
                          onPlanTap: (WorkoutTemplate plan) =>
                              _openPlanDetail(context, plan),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// 【探索訓練計畫頁 - 空狀態提示】
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        // 空狀態左右留白 24
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              '目前沒有可用的探索訓練計畫。',
              textAlign: TextAlign.center,
              // 空狀態提示文字：次要文字色、字體大小 15、行高 1.5
              style: TextStyle(
                color: ExercisePalette.textSecondary,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: ExercisePalette.primaryAction,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                // 小圓角 6，維持乾淨俐落風格
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                '返回我的訓練計劃',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 【探索訓練計畫頁 - 頂部標題列元件】
/// 左側為返回箭頭按鈕，正中間為「探索訓練計畫」標題。
class _ExplorePlansHeader extends StatelessWidget {
  const _ExplorePlansHeader({
    required this.onBackPressed,
  });

  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // 標題列外距：左 4、上 4、右 16、下 0
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: SizedBox(
        // 頂部標題列高度（預設 52，與運動首頁一致）
        height: 52,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            // 左側返回按鈕
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: onBackPressed,
                tooltip: '返回',
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  // 返回圖示顏色與大小（預設 20）
                  color: ExercisePalette.textPrimary,
                  size: 20,
                ),
              ),
            ),
            // 中間頁面標題
            const Text(
              '探索訓練計畫',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              // 標題字體：白色、大小 20、字重 w600
              style: TextStyle(
                color: ExercisePalette.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 【探索訓練計畫頁 - 單一分類區塊】
/// 上方顯示分類標題（如「新手 3 天」），下方為可左右滑動的計畫卡片列。
class _ExploreCategorySection extends StatelessWidget {
  const _ExploreCategorySection({
    required this.category,
    required this.onPlanTap,
  });

  final ExplorePlanCategory category;
  final ValueChanged<WorkoutTemplate> onPlanTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          // 分類標題左右留白 16
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            category.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            // 分類標題樣式：白色、字體大小 16、字重 w600
            style: const TextStyle(
              color: ExercisePalette.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        // 分類標題與下方卡片列之間的垂直間距（預設 12）
        const SizedBox(height: 12),
        SizedBox(
          // 水平滑動卡片列的高度（預設 104）
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            // 卡片列左右外距各 16
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: category.plans.length,
            separatorBuilder: (BuildContext context, int index) {
              // 相鄰卡片之間的水平間距（預設 12）
              return const SizedBox(width: 12);
            },
            itemBuilder: (BuildContext context, int index) {
              final WorkoutTemplate plan = category.plans[index];
              return _ExplorePlanCard(
                plan: plan,
                onTap: () => onPlanTap(plan),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 【探索訓練計畫頁 - 單一計畫卡片】
/// 顯示訓練計畫名稱，採用低圓角 (6.0) 與 1px 細邊框，點擊可進入計畫預覽詳情頁。
class _ExplorePlanCard extends StatelessWidget {
  const _ExplorePlanCard({
    required this.plan,
    required this.onTap,
  });

  final WorkoutTemplate plan;
  final VoidCallback onTap;

  /// 卡片圓角半徑（預設 6.0，維持克制、不浮誇的小圓角）
  static const double _cardRadius = 6.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // 卡片寬度（預設 164）
      width: 164,
      child: Material(
        // 卡片底色（與運動首頁樣板卡片一致）
        color: ExercisePalette.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
          // 1px 細邊框定義層次，不使用陰影
          side: const BorderSide(
            color: ExercisePalette.cardBorder,
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            // 卡片內距：左右 14、上下 12
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Center(
              child: Text(
                plan.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                // 計畫名稱字體：白色、大小 15、字重 w500、行高 1.35
                style: const TextStyle(
                  color: ExercisePalette.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
