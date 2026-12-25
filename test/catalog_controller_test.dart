import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_assistant/l10n/app_strings.dart';
import 'package:math_assistant/models/visualization_tool.dart';
import 'package:math_assistant/services/memory_settings_store.dart';
import 'package:math_assistant/state/catalog_controller.dart';
import 'package:math_assistant/state/settings_controller.dart';

class _FailingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    throw StateError('missing asset: $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    throw StateError('missing asset: $key');
  }
}

class _FlakyBundle extends CachingAssetBundle {
  int _calls = 0;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    _calls++;
    if (_calls == 1) throw StateError('temporary failure');
    return rootBundle.loadString(key, cache: cache);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('目录数据', () {
    late CatalogController catalog;

    setUpAll(() async {
      catalog = CatalogController();
      await catalog.load();
    });

    test('加载 127 个实验且学段分布正确', () {
      expect(catalog.loaded, isTrue);
      expect(catalog.error, isNull);
      expect(catalog.totalCount, 127);
      expect(catalog.countOfStage(GradeStage.primary), 23);
      expect(catalog.countOfStage(GradeStage.junior), 23);
      expect(catalog.countOfStage(GradeStage.senior), 37);
      expect(catalog.countOfStage(GradeStage.college), 44);
      expect(catalog.priorityACount, 79);
      expect(catalog.cognitiveCount, 8);
      expect(catalog.topicCount, greaterThan(50));
      expect(catalog.allTools.map((tool) => tool.id).toSet().length, 127);
      for (final tool in catalog.allTools) {
        expect(tool.id, isNotEmpty);
        expect(tool.name, isNotEmpty);
        expect(tool.asset, startsWith('assets/visualizations/'));
        expect(tool.topic, isNotEmpty);
        expect(tool.cognitive, isNotEmpty);
      }
    });

    test('所有实验 HTML 资源都已打包且非空', () async {
      for (final tool in catalog.allTools) {
        final data = await rootBundle.load(tool.asset);
        expect(data.lengthInBytes, greaterThan(1000), reason: tool.asset);
      }
    });

    test('按学段、主题、难度、认知动作、优先级筛选', () {
      final controller = CatalogController(initialTools: catalog.allTools);
      controller.setStage(GradeStage.primary);
      expect(controller.filteredTools.length, 23);
      expect(
        controller.filteredTools.every(
          (tool) => tool.stage == GradeStage.primary,
        ),
        isTrue,
      );

      final topic = controller.availableTopics.first.topic;
      final topicCount = controller.availableTopics.first.count;
      controller.setTopic(topic);
      expect(controller.filteredTools.length, topicCount);
      expect(controller.activeFilterCount, 1);

      controller.setDifficulty('低');
      expect(controller.activeFilterCount, 2);
      expect(
        controller.filteredTools.every((tool) => tool.difficulty == '低'),
        isTrue,
      );

      controller.setCognitive('比较');
      controller.setPriority('A');
      expect(controller.activeFilterCount, 4);
      for (final tool in controller.filteredTools) {
        expect(tool.stage, GradeStage.primary);
        expect(tool.topic, topic);
        expect(tool.difficulty, '低');
        expect(tool.cognitive, '比较');
        expect(tool.priority, 'A');
      }

      controller.clearFilters();
      expect(controller.activeFilterCount, 0);
      expect(controller.topic, isNull);
      expect(controller.difficulty, isNull);
      expect(controller.cognitive, isNull);
      expect(controller.priority, isNull);
      expect(controller.stage, GradeStage.primary);
      expect(controller.filteredTools.length, 23);
    });

    test('主题随学段变化清理失效选择', () {
      final controller = CatalogController(initialTools: catalog.allTools);
      controller.setStage(GradeStage.primary);
      controller.setTopic('乘法');
      controller.setStage(GradeStage.college);
      expect(controller.topic, isNull);
      expect(
        controller.filteredTools.every((t) => t.stage == GradeStage.college),
        isTrue,
      );
    });

    test('搜索与排序', () {
      final controller = CatalogController(initialTools: catalog.allTools);
      controller.setQuery('乘法数组实验室');
      expect(
        controller.filteredTools.map((tool) => tool.id),
        contains('primary-01'),
      );
      expect(controller.filteredTools.length, 1);

      controller.resetFilters();
      expect(controller.query, isEmpty);
      expect(controller.sort, ToolSort.recommended);
      expect(controller.filteredTools.length, 127);

      controller.setSort(ToolSort.difficulty);
      var previous = -1;
      for (final tool in controller.filteredTools) {
        expect(tool.difficultyRank, greaterThanOrEqualTo(previous));
        previous = tool.difficultyRank;
      }

      controller.setSort(ToolSort.name);
      final names = controller.filteredTools.map((tool) => tool.name).toList();
      final sorted = [...names]..sort();
      expect(names, sorted);
    });

    test('搜索无结果', () {
      final controller = CatalogController(initialTools: catalog.allTools);
      controller.setQuery('不存在的实验关键词xyz');
      expect(controller.filteredTools, isEmpty);
      controller.resetFilters();
      expect(controller.filteredTools.length, 127);
    });

    test('深链初始筛选条件', () async {
      final controller = CatalogController(
        initialStage: GradeStage.senior,
        initialQuery: '函数',
      );
      await controller.load();
      expect(controller.stage, GradeStage.senior);
      expect(controller.query, '函数');
      expect(
        controller.filteredTools.every(
          (tool) => tool.stage == GradeStage.senior,
        ),
        isTrue,
      );
      expect(controller.filteredTools, isNotEmpty);
      controller.dispose();
    });

    test('今日推荐稳定且只挑 A 级实验', () {
      final day = DateTime(2026, 5, 12);
      final first = catalog.dailyPicks(day);
      final second = catalog.dailyPicks(day);
      expect(first.length, 3);
      expect(first.map((tool) => tool.id), second.map((tool) => tool.id));
      expect(first.every((tool) => tool.priority == 'A'), isTrue);
      expect(first.map((tool) => tool.id).toSet().length, 3);

      final shuffled = catalog.dailyPicks(day, seed: 1);
      expect(
        shuffled.map((tool) => tool.id).toSet(),
        isNot(first.map((tool) => tool.id).toSet()),
      );
    });

    test('相关实验排除自身且优先同主题', () {
      final tool = catalog.toolById('primary-01')!;
      final related = catalog.relatedTools(tool);
      expect(related, isNotEmpty);
      expect(related.length, lessThanOrEqualTo(4));
      expect(related.any((item) => item.id == tool.id), isFalse);
      expect(related.map((item) => item.id).toSet().length, related.length);
      final sameTopic = catalog.allTools
          .where((item) => item.topic == tool.topic && item.id != tool.id)
          .toList();
      if (sameTopic.isNotEmpty) {
        expect(related.first.topic, tool.topic);
      }
    });

    test('resolveIds 忽略无效与重复之外的未知 id', () {
      final result = catalog.resolveIds(['primary-01', 'nope', 'primary-02']);
      expect(result.map((tool) => tool.id), ['primary-01', 'primary-02']);
    });
  });

  test('ToolCatalog 解析缺失字段时回退默认值', () {
    final parsed = ToolCatalog.fromJson({
      'tools': [
        {'id': 'x', 'name': '  ', 'subtitle': '引导语'},
        {'id': 'y', 'name': '正常名称', 'priority': 'a'},
      ],
    });
    expect(parsed.tools, hasLength(2));
    final fallback = parsed.tools[0];
    expect(fallback.name, '未命名实验');
    expect(fallback.heading, '未命名实验');
    expect(fallback.description, '引导语');
    expect(fallback.stage, GradeStage.primary);
    expect(fallback.priority, 'B');
    expect(parsed.tools[1].priority, 'A');
    expect(parsed.tools[1].order, 1);
  });

  test('目录加载失败后可通过重试恢复', () async {
    final bundle = _FlakyBundle();
    final catalog = CatalogController(bundle: bundle);
    await catalog.load();
    expect(catalog.loaded, isTrue);
    expect(catalog.error, isNotNull);
    expect(catalog.allTools, isEmpty);

    await catalog.load();
    expect(catalog.error, isNull);
    expect(catalog.totalCount, 127);

    final failing = CatalogController(bundle: _FailingBundle());
    await failing.load();
    expect(failing.loaded, isTrue);
    expect(failing.error, isNotNull);
    expect(failing.filteredTools, isEmpty);
    catalog.dispose();
    failing.dispose();
  });

  test('设置控制器加载与持久化', () async {
    final store = MemorySettingsStore({
      'theme_mode': 'dark',
      'language': 'en',
      'favorites': jsonEncode(['primary-01', 'primary-02']),
      'recents': jsonEncode(['primary-03', 'primary-01']),
    });
    final settings = SettingsController(store: store);
    await settings.load();
    expect(settings.themeMode, AppThemeMode.dark);
    expect(settings.language, AppLanguage.en);
    expect(settings.favorites, ['primary-01', 'primary-02']);
    expect(settings.recents, ['primary-03', 'primary-01']);
    expect(settings.paletteFor(Brightness.light).brightness, Brightness.dark);
    expect(settings.isFavorite('primary-01'), isTrue);

    expect(settings.toggleFavorite('primary-01'), isFalse);
    expect(settings.favorites, ['primary-02']);
    await Future<void>.delayed(Duration.zero);
    expect(jsonDecode(store.values['favorites']!), ['primary-02']);

    settings.recordRecent('primary-01');
    expect(settings.recents.first, 'primary-01');
    for (var i = 0; i < 20; i++) {
      settings.recordRecent('tool-$i');
    }
    expect(settings.recents.length, SettingsController.recentLimit);

    settings.setLanguage(AppLanguage.zh);
    await Future<void>.delayed(Duration.zero);
    expect(store.values['language'], 'zh');
    settings.setLanguage(AppLanguage.en);
    await Future<void>.delayed(Duration.zero);
    expect(settings.language, AppLanguage.en);

    settings.resetAll();
    await Future<void>.delayed(Duration.zero);
    expect(settings.favorites, isEmpty);
    expect(settings.recents, isEmpty);
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.language, AppLanguage.zh);
    expect(store.values['theme_mode'], 'system');
    expect(store.values['language'], 'zh');
    settings.dispose();
  });
}
