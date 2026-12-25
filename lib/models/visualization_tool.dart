/// 学段：小学、初中、高中、大学。
enum GradeStage {
  primary('primary', '小学'),
  junior('junior', '初中'),
  senior('senior', '高中'),
  college('college', '大学');

  const GradeStage(this.key, this.label);

  /// 写入目录数据、URL 参数里的稳定标识。
  final String key;

  /// 界面显示名称。
  final String label;

  static GradeStage? fromKey(String? key) {
    if (key == null) return null;
    for (final stage in GradeStage.values) {
      if (stage.key == key || stage.label == key) return stage;
    }
    return null;
  }
}

/// 单个可视化实验的元数据，来自生成脚本解析 HTML 头部的结果。
class VisualizationTool {
  const VisualizationTool({
    required this.id,
    required this.name,
    required this.heading,
    required this.subtitle,
    required this.description,
    required this.stage,
    required this.grade,
    required this.topic,
    required this.difficulty,
    required this.priority,
    required this.cognitive,
    required this.asset,
    required this.sourceFile,
    required this.order,
  });

  factory VisualizationTool.fromJson(
    Map<String, Object?> json, {
    required int order,
  }) {
    final stage =
        GradeStage.fromKey(json['stage'] as String?) ?? GradeStage.primary;
    final rawName = (json['name'] as String? ?? '').trim();
    final name = rawName.isEmpty ? '未命名实验' : rawName;
    final heading = (json['heading'] as String? ?? '').trim();
    final subtitle = (json['subtitle'] as String? ?? '').trim();
    final description = (json['description'] as String? ?? '').trim();
    return VisualizationTool(
      id: json['id'] as String? ?? 'tool-$order',
      name: name,
      heading: heading.isEmpty ? name : heading,
      subtitle: subtitle,
      description: description.isEmpty ? subtitle : description,
      stage: stage,
      grade: (json['grade'] as String? ?? stage.label).trim(),
      topic: (json['topic'] as String? ?? '综合').trim(),
      difficulty: (json['difficulty'] as String? ?? '中').trim(),
      priority: (json['priority'] as String? ?? 'B').trim().toUpperCase(),
      cognitive: (json['cognitive'] as String? ?? '比较').trim(),
      asset: json['asset'] as String? ?? '',
      sourceFile: json['sourceFile'] as String? ?? '',
      order: order,
    );
  }

  final String id;

  /// 实验名称（来源标题，去掉「· 数学可视化」后缀）。
  final String name;

  /// 页面内大标题，部分文件与名称略有差异。
  final String heading;

  /// 一句话引导语。
  final String subtitle;

  /// 更详细的能力说明。
  final String description;

  final GradeStage stage;

  /// 原始 `grade` 标记（小学 / 初中 / 高中 / 大学）。
  final String grade;

  final String topic;

  /// 难度：低 / 中 / 高。
  final String difficulty;

  /// 优先级：A / B / C。
  final String priority;

  /// 认知动作：比较 / 变换 / 分解 / 模拟 / 累积 / 缩放 / 逼近 / 投影。
  final String cognitive;

  /// Flutter 资源路径，如 `assets/visualizations/primary/01.html`。
  final String asset;

  /// 原始数据里的相对路径，便于追溯。
  final String sourceFile;

  /// 在目录中的稳定顺序。
  final int order;

  /// 难度排序权重（低 → 中 → 高）。
  int get difficultyRank => switch (difficulty) {
    '低' => 0,
    '中' => 1,
    '高' => 2,
    _ => 1,
  };

  /// 优先级排序权重（A → B → C）。
  int get priorityRank => switch (priority) {
    'A' => 0,
    'B' => 1,
    'C' => 2,
    _ => 1,
  };

  /// 搜索匹配：名称、标题、简介、主题、认知动作、学段都参与。
  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = <String>[
      name,
      heading,
      subtitle,
      description,
      topic,
      cognitive,
      difficulty,
      priority,
      grade,
      stage.label,
    ].join(' ').toLowerCase();
    // 多个关键词用空格分隔时要求全部命中。
    return q.split(RegExp(r'\s+')).every(haystack.contains);
  }
}

/// 整个目录的解析结果。
class ToolCatalog {
  const ToolCatalog({required this.tools});

  factory ToolCatalog.fromJson(Map<String, Object?> json) {
    final rawTools = json['tools'];
    final tools = <VisualizationTool>[];
    if (rawTools is List) {
      var order = 0;
      for (final raw in rawTools) {
        if (raw is Map) {
          tools.add(
            VisualizationTool.fromJson(
              raw.cast<String, Object?>(),
              order: order++,
            ),
          );
        }
      }
    }
    return ToolCatalog(tools: tools);
  }

  final List<VisualizationTool> tools;
}
