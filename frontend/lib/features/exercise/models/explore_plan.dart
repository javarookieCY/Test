import 'package:flutter/material.dart';

import 'workout_template.dart';

/// 【探索訓練計畫 - 分類資料模型】
/// 用於將預設的推薦訓練計畫依訓練課表類型（如「新手 3 天」、「腿 推 拉」、「全身」）分組顯示。
class ExplorePlanCategory {
  const ExplorePlanCategory({
    required this.title,
    required this.plans,
  });

  /// 分類標題（例如：「新手 3 天」）
  final String title;

  /// 該分類底下可水平滑動瀏覽的訓練計畫清單
  final List<WorkoutTemplate> plans;
}

/// 【探索訓練計畫 - 內建範例訓練計畫清單】
/// 提供「探索訓練計畫」頁面展示用的範例課表，點擊後可預覽動作並新增至「我的樣板」。
final List<ExplorePlanCategory> kExplorePlanCategories = <ExplorePlanCategory>[
  ExplorePlanCategory(
    title: '新手 3 天',
    plans: <WorkoutTemplate>[
      WorkoutTemplate(
        id: 'explore_beginner_chest_triceps',
        title: '胸與三頭',
        exercises: const <WorkoutExerciseItem>[
          WorkoutExerciseItem(
            name: '胸推 (機器)',
            sets: 3,
            categoryLabel: '胸',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '伏地挺身',
            sets: 3,
            categoryLabel: '胸',
            icon: Icons.sports_gymnastics,
            usesWeight: false,
          ),
          WorkoutExerciseItem(
            name: '三頭肌下壓 (滑輪)',
            sets: 3,
            categoryLabel: '手臂',
            icon: Icons.accessibility_new,
          ),
        ],
      ),
      WorkoutTemplate(
        id: 'explore_beginner_back_biceps',
        title: '背與二頭',
        exercises: const <WorkoutExerciseItem>[
          WorkoutExerciseItem(
            name: '滑輪下拉',
            sets: 3,
            categoryLabel: '背',
            icon: Icons.accessibility_new,
          ),
          WorkoutExerciseItem(
            name: '坐姿划船',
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
        ],
      ),
      WorkoutTemplate(
        id: 'explore_beginner_legs_shoulders',
        title: '腿與肩',
        exercises: const <WorkoutExerciseItem>[
          WorkoutExerciseItem(
            name: '深蹲 (槓鈴)',
            sets: 3,
            categoryLabel: '腿',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '腿推 (機器)',
            sets: 3,
            categoryLabel: '腿',
            icon: Icons.directions_run,
          ),
          WorkoutExerciseItem(
            name: '肩推 (啞鈴)',
            sets: 3,
            categoryLabel: '肩',
            icon: Icons.sports_gymnastics,
          ),
        ],
      ),
    ],
  ),
  ExplorePlanCategory(
    title: '腿 推 拉',
    plans: <WorkoutTemplate>[
      WorkoutTemplate(
        id: 'explore_ppl_push',
        title: '推',
        exercises: const <WorkoutExerciseItem>[
          WorkoutExerciseItem(
            name: '臥推 (槓鈴)',
            sets: 3,
            categoryLabel: '胸',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '上斜臥推 (啞鈴)',
            sets: 3,
            categoryLabel: '胸',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '三頭肌下壓 (滑輪)',
            sets: 3,
            categoryLabel: '手臂',
            icon: Icons.accessibility_new,
          ),
        ],
      ),
      WorkoutTemplate(
        id: 'explore_ppl_pull',
        title: '拉',
        exercises: const <WorkoutExerciseItem>[
          WorkoutExerciseItem(
            name: '引體向上',
            sets: 3,
            categoryLabel: '背',
            icon: Icons.sports_gymnastics,
            usesWeight: false,
          ),
          WorkoutExerciseItem(
            name: '俯身划船 (槓鈴)',
            sets: 3,
            categoryLabel: '背',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '鎚式彎舉 (啞鈴)',
            sets: 3,
            categoryLabel: '手臂',
            icon: Icons.fitness_center,
          ),
        ],
      ),
    ],
  ),
  ExplorePlanCategory(
    title: '全身',
    plans: <WorkoutTemplate>[
      WorkoutTemplate(
        id: 'explore_full_body_1',
        title: '全身 1',
        exercises: const <WorkoutExerciseItem>[
          WorkoutExerciseItem(
            name: '深蹲 (槓鈴)',
            sets: 3,
            categoryLabel: '腿',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '臥推 (槓鈴)',
            sets: 3,
            categoryLabel: '胸',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '滑輪下拉',
            sets: 3,
            categoryLabel: '背',
            icon: Icons.accessibility_new,
          ),
        ],
      ),
      WorkoutTemplate(
        id: 'explore_full_body_2',
        title: '全身 2',
        exercises: const <WorkoutExerciseItem>[
          WorkoutExerciseItem(
            name: '硬舉 (槓鈴)',
            sets: 3,
            categoryLabel: '背',
            icon: Icons.fitness_center,
          ),
          WorkoutExerciseItem(
            name: '肩推 (啞鈴)',
            sets: 3,
            categoryLabel: '肩',
            icon: Icons.sports_gymnastics,
          ),
          WorkoutExerciseItem(
            name: '伏地挺身',
            sets: 3,
            categoryLabel: '胸',
            icon: Icons.sports_gymnastics,
            usesWeight: false,
          ),
        ],
      ),
    ],
  ),
];
