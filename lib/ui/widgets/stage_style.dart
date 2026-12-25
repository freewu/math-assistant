import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/visualization_tool.dart';

/// 每个学段一套固定色相与图标，卡片、详情页、首页保持一致。
abstract final class StageStyle {
  static Color color(GradeStage stage) => switch (stage) {
    GradeStage.primary => const Color(0xFFD97706),
    GradeStage.junior => const Color(0xFF059669),
    GradeStage.senior => const Color(0xFF2563EB),
    GradeStage.college => const Color(0xFF7C3AED),
  };

  static Color brightColor(GradeStage stage) => switch (stage) {
    GradeStage.primary => const Color(0xFFF59E0B),
    GradeStage.junior => const Color(0xFF10B981),
    GradeStage.senior => const Color(0xFF3B82F6),
    GradeStage.college => const Color(0xFFA855F7),
  };

  static IconData icon(GradeStage stage) => switch (stage) {
    GradeStage.primary => Icons.calculate_outlined,
    GradeStage.junior => Icons.category_outlined,
    GradeStage.senior => Icons.functions,
    GradeStage.college => Icons.insights,
  };

  static String description(GradeStage stage) => switch (stage) {
    GradeStage.primary => t.stagePrimaryDesc,
    GradeStage.junior => t.stageJuniorDesc,
    GradeStage.senior => t.stageSeniorDesc,
    GradeStage.college => t.stageCollegeDesc,
  };

  /// 优先级角标配色：A 级突出，B / C 更低调。
  static Color priorityColor(String priority) => switch (priority) {
    'A' => const Color(0xFFF59E0B),
    'B' => const Color(0xFF3B82F6),
    _ => const Color(0xFF8B95A7),
  };
}
