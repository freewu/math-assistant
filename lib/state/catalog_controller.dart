import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/visualization_tool.dart';

/// 工具库排序方式。
enum ToolSort {
  recommended('推荐优先', 'recommended'),
  difficulty('难度从低到高', 'difficulty'),
  name('按名称排序', 'name');

  const ToolSort(this.label, this.code);

  final String label;
  final String code;
}

/// 目录数据与筛选状态。
///
/// 首页、工具库、收藏页共用同一份数据与筛选条件，切换 tab 后状态保持。
class CatalogController extends ChangeNotifier {
  CatalogController({
    AssetBundle? bundle,
    List<VisualizationTool>? initialTools,
    GradeStage? initialStage,
    String initialQuery = '',
  }) : _bundle = bundle ?? rootBundle,
       _tools = initialTools ?? const <VisualizationTool>[],
       _loaded = initialTools != null,
       _query = initialQuery,
       _stage = initialStage {
    _rebuildIndex();
  }

  static const String catalogAsset = 'assets/catalog/tools.json';

  final AssetBundle _bundle;
  List<VisualizationTool> _tools;
  final Map<String, VisualizationTool> _byId = <String, VisualizationTool>{};
  bool _loaded;
  String? _error;

  String _query;
  GradeStage? _stage;
  String? _topic;
  String? _difficulty;
  String? _cognitive;
  String? _priority;
  ToolSort _sort = ToolSort.recommended;

  /// 是否已完成首次加载。
  bool get loaded => _loaded;
  String? get error => _error;
  List<VisualizationTool> get allTools => _tools;
  int get totalCount => _tools.length;

  String get query => _query;
  GradeStage? get stage => _stage;
  String? get topic => _topic;
  String? get difficulty => _difficulty;
  String? get cognitive => _cognitive;
  String? get priority => _priority;
  ToolSort get sort => _sort;

  /// 依次尝试：AssetBundle → 内置默认清单（测试 / 资源异常兜底）。
  Future<void> load() async {
    if (_loaded && _tools.isNotEmpty) return;
    try {
      final raw = await _bundle.loadString(catalogAsset);
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        throw const FormatException('目录数据格式不正确');
      }
      final catalog = ToolCatalog.fromJson(decoded.cast<String, Object?>());
      _tools = catalog.tools;
      _rebuildIndex();
      _loaded = true;
      _error = null;
      _validateFilters();
    } on Object catch (error) {
      _error = error.toString();
      _loaded = true;
    }
    notifyListeners();
  }

  void _rebuildIndex() {
    _byId
      ..clear()
      ..addEntries(_tools.map((tool) => MapEntry(tool.id, tool)));
  }

  VisualizationTool? toolById(String? id) => id == null ? null : _byId[id];

  /// 按学段统计数量。
  int countOfStage(GradeStage stage) =>
      _tools.where((tool) => tool.stage == stage).length;

  /// 主题总数。
  int get topicCount => _tools.map((tool) => tool.topic).toSet().length;

  /// 认知动作总数。
  int get cognitiveCount => _tools.map((tool) => tool.cognitive).toSet().length;

  /// 优先级 A 的实验数量。
  int get priorityACount => _tools.where((tool) => tool.priority == 'A').length;

  // ------------------------------------------------------------ 筛选操作

  void setQuery(String value) {
    final next = value.trim();
    if (_query == next) return;
    _query = next;
    notifyListeners();
  }

  void setStage(GradeStage? value) {
    if (_stage == value) return;
    _stage = value;
    _validateFilters();
    notifyListeners();
  }

  void setTopic(String? value) {
    if (_topic == value) return;
    _topic = value;
    notifyListeners();
  }

  void setDifficulty(String? value) {
    if (_difficulty == value) return;
    _difficulty = value;
    notifyListeners();
  }

  void setCognitive(String? value) {
    if (_cognitive == value) return;
    _cognitive = value;
    notifyListeners();
  }

  void setPriority(String? value) {
    if (_priority == value) return;
    _priority = value;
    notifyListeners();
  }

  void setSort(ToolSort value) {
    if (_sort == value) return;
    _sort = value;
    notifyListeners();
  }

  /// 当前生效的附加筛选数量（不含搜索词与学段）。
  int get activeFilterCount => <String?>[
    _topic,
    _difficulty,
    _cognitive,
    _priority,
  ].where((value) => value != null).length;

  /// 清除主题 / 难度 / 认知动作 / 优先级筛选，保留搜索词与学段。
  void clearFilters() {
    if (activeFilterCount == 0) return;
    _topic = null;
    _difficulty = null;
    _cognitive = null;
    _priority = null;
    notifyListeners();
  }

  /// 重置全部筛选条件（含搜索词与学段）。
  void resetFilters() {
    final changed =
        _query.isNotEmpty ||
        _stage != null ||
        activeFilterCount > 0 ||
        _sort != ToolSort.recommended;
    if (!changed) return;
    _query = '';
    _stage = null;
    _topic = null;
    _difficulty = null;
    _cognitive = null;
    _priority = null;
    _sort = ToolSort.recommended;
    notifyListeners();
  }

  /// 学段变化后，如果已选主题在该学段不存在就清掉主题。
  void _validateFilters() {
    final stage = _stage;
    if (stage == null || _topic == null) return;
    final exists = _tools.any(
      (tool) => tool.stage == stage && tool.topic == _topic,
    );
    if (!exists) _topic = null;
  }

  // ------------------------------------------------------------ 筛选结果

  /// 先按学段圈定的工具集合，用于生成筛选项与统计。
  List<VisualizationTool> _stageScopedTools() {
    final stage = _stage;
    if (stage == null) return _tools;
    return _tools.where((tool) => tool.stage == stage).toList();
  }

  /// 当前学段下可选的主题及数量，按数量从多到少排列。
  List<({String topic, int count})> get availableTopics {
    final counts = <String, int>{};
    for (final tool in _stageScopedTools()) {
      counts[tool.topic] = (counts[tool.topic] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.compareTo(b.key);
      });
    return [
      for (final entry in entries) (topic: entry.key, count: entry.value),
    ];
  }

  List<String> get availableDifficulties {
    final values =
        _stageScopedTools().map((tool) => tool.difficulty).toSet().toList()
          ..sort((a, b) => _difficultyRank(a).compareTo(_difficultyRank(b)));
    return values;
  }

  List<String> get availableCognitives {
    const preferred = <String>['比较', '变换', '分解', '模拟', '累积', '缩放', '逼近', '投影'];
    final present = _stageScopedTools()
        .map((tool) => tool.cognitive)
        .toSet()
        .toList();
    present.sort((a, b) {
      final ai = preferred.indexOf(a);
      final bi = preferred.indexOf(b);
      if (ai != -1 || bi != -1) {
        return (ai == -1 ? preferred.length : ai).compareTo(
          bi == -1 ? preferred.length : bi,
        );
      }
      return a.compareTo(b);
    });
    return present;
  }

  List<String> get availablePriorities {
    final present =
        _stageScopedTools().map((tool) => tool.priority).toSet().toList()
          ..sort();
    return present;
  }

  static int _difficultyRank(String value) => switch (value) {
    '低' => 0,
    '中' => 1,
    '高' => 2,
    _ => 3,
  };

  /// 应用搜索词与全部筛选条件、排序后的列表。
  List<VisualizationTool> get filteredTools {
    final result = _tools.where((tool) {
      if (_stage != null && tool.stage != _stage) return false;
      if (_topic != null && tool.topic != _topic) return false;
      if (_difficulty != null && tool.difficulty != _difficulty) return false;
      if (_cognitive != null && tool.cognitive != _cognitive) return false;
      if (_priority != null && tool.priority != _priority) return false;
      if (!tool.matchesQuery(_query)) return false;
      return true;
    }).toList();

    result.sort((a, b) {
      switch (_sort) {
        case ToolSort.recommended:
          final byPriority = a.priorityRank.compareTo(b.priorityRank);
          if (byPriority != 0) return byPriority;
          return a.order.compareTo(b.order);
        case ToolSort.difficulty:
          final byDifficulty = a.difficultyRank.compareTo(b.difficultyRank);
          if (byDifficulty != 0) return byDifficulty;
          final byPriority = a.priorityRank.compareTo(b.priorityRank);
          if (byPriority != 0) return byPriority;
          return a.order.compareTo(b.order);
        case ToolSort.name:
          return a.name.compareTo(b.name);
      }
    });
    return result;
  }

  // ------------------------------------------------------------ 推荐与相关

  /// 今日推荐：从优先级 A 的实验里按日期轮换挑选。
  List<VisualizationTool> dailyPicks(
    DateTime now, {
    int seed = 0,
    int count = 3,
  }) {
    if (_tools.isEmpty) return const <VisualizationTool>[];
    final pool = _tools.where((tool) => tool.priority == 'A').toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final source = pool.isEmpty ? _tools : pool;
    final day = now.difference(DateTime(now.year)).inDays;
    final start = (day + seed * count) % source.length;
    final result = <VisualizationTool>[];
    for (var i = 0; i < count && i < source.length; i++) {
      result.add(source[(start + i * 7) % source.length]);
    }
    return result;
  }

  /// 相关实验：优先同主题，其次同学段。
  List<VisualizationTool> relatedTools(
    VisualizationTool tool, {
    int limit = 4,
  }) {
    final sameTopic =
        _tools.where((item) {
          if (item.id == tool.id) return false;
          return item.topic == tool.topic;
        }).toList()..sort((a, b) {
          final byPriority = a.priorityRank.compareTo(b.priorityRank);
          if (byPriority != 0) return byPriority;
          return a.order.compareTo(b.order);
        });

    final result = <VisualizationTool>[...sameTopic];
    if (result.length < limit) {
      final used = <String>{tool.id, ...result.map((item) => item.id)};
      final sameStage =
          _tools.where((item) {
            return !used.contains(item.id) &&
                item.stage == tool.stage &&
                item.cognitive == tool.cognitive;
          }).toList()..sort((a, b) {
            final byPriority = a.priorityRank.compareTo(b.priorityRank);
            if (byPriority != 0) return byPriority;
            return a.order.compareTo(b.order);
          });
      result.addAll(sameStage);
    }
    return result.take(limit).toList();
  }

  /// 按 id 列表解析工具，忽略已不存在的 id。
  List<VisualizationTool> resolveIds(List<String> ids) {
    final result = <VisualizationTool>[];
    for (final id in ids) {
      final tool = _byId[id];
      if (tool != null) result.add(tool);
    }
    return result;
  }
}
