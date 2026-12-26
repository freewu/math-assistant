import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_assistant/app.dart';
import 'package:math_assistant/l10n/app_strings.dart';
import 'package:math_assistant/models/visualization_tool.dart';
import 'package:math_assistant/services/memory_settings_store.dart';
import 'package:math_assistant/state/catalog_controller.dart';
import 'package:math_assistant/state/settings_controller.dart';
import 'package:math_assistant/theme/app_theme.dart';
import 'package:math_assistant/ui/tabs/settings_tab.dart';
import 'package:math_assistant/ui/tool_viewer_page.dart';

/// 测试用资源包：从工程目录同步读取资源，避免 widget 测试的假时钟卡在
/// rootBundle 的平台消息上。
class _SyncFileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    final bytes = File('build/unit_test_assets/$key').readAsBytesSync();
    return SynchronousFuture<ByteData>(ByteData.view(bytes.buffer));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    final text = File('build/unit_test_assets/$key').readAsStringSync();
    return SynchronousFuture<String>(text);
  }
}

AssetBundle _testBundle() => _SyncFileBundle();

Future<CatalogController> _loadCatalog() async {
  final catalog = CatalogController(bundle: _testBundle());
  await catalog.load();
  expect(catalog.totalCount, 127);
  return catalog;
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required SettingsController settings,
  CatalogController? catalog,
  int initialTab = 0,
  GradeStage? initialStage,
  String initialQuery = '',
  AppThemeMode? initialThemeMode,
  String? initialToolId,
}) async {
  await tester.pumpWidget(
    MathAssistantApp(
      settings: settings,
      catalog: catalog,
      assetBundle: _testBundle(),
      initialTab: initialTab,
      initialStage: initialStage,
      initialQuery: initialQuery,
      initialThemeMode: initialThemeMode,
      initialToolId: initialToolId,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapDestination(WidgetTester tester, String label) async {
  final bar = find.byType(NavigationBar);
  if (bar.evaluate().isNotEmpty) {
    await tester.tap(find.descendant(of: bar, matching: find.text(label)));
  } else {
    final rail = find.byType(NavigationRail);
    await tester.tap(find.descendant(of: rail, matching: find.text(label)));
  }
  await tester.pumpAndSettle();
}

Future<void> _settleSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('手机尺寸首页与四个标签页正常显示', (tester) async {
    await _setSize(tester, const Size(390, 844));
    final catalog = await _loadCatalog();
    final settings = SettingsController(store: MemorySettingsStore());
    await _pumpApp(tester, settings: settings, catalog: catalog);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text(t.homeHeroTitle), findsOneWidget);
    expect(find.text(t.appTitle), findsOneWidget);
    expect(find.text(t.todayPick), findsOneWidget);

    await _tapDestination(tester, t.navLibrary);
    expect(find.byKey(const ValueKey('library-search')), findsOneWidget);
    expect(find.text(t.searchResultCount(127)), findsOneWidget);

    await _tapDestination(tester, t.navFavorites);
    expect(find.text(t.favoritesTitle), findsOneWidget);
    expect(find.text(t.emptyFavoritesTitle), findsOneWidget);
    expect(find.text(t.goLibrary), findsOneWidget);

    await _tapDestination(tester, t.navSettings);
    expect(
      find.descendant(
        of: find.byType(SettingsTab),
        matching: find.text(t.settingsTitle),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('theme-system')), findsOneWidget);
    expect(find.byKey(const ValueKey('theme-light')), findsOneWidget);
    expect(find.byKey(const ValueKey('theme-dark')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('桌面宽屏使用侧边导航并可回到收藏/最近使用', (tester) async {
    await _setSize(tester, const Size(1280, 900));
    final catalog = await _loadCatalog();
    final settings = SettingsController(
      store: MemorySettingsStore({
        'favorites': jsonEncode(['primary-01']),
        'recents': jsonEncode(['primary-02', 'primary-01']),
      }),
    );
    await _pumpApp(tester, settings: settings, catalog: catalog);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(settings.favorites, ['primary-01']);
    expect(find.text(t.recentSection), findsOneWidget);

    await _tapDestination(tester, t.navFavorites);
    expect(find.text(t.favoritesSection(1)), findsOneWidget);
    expect(find.text(t.recentsSection(2)), findsOneWidget);
    expect(find.byKey(const ValueKey('clear-recents')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('工具库搜索、学段、筛选、排序与空结果复位', (tester) async {
    await _setSize(tester, const Size(1280, 900));
    final catalog = await _loadCatalog();
    final settings = SettingsController(store: MemorySettingsStore());
    await _pumpApp(tester, settings: settings, catalog: catalog, initialTab: 1);

    expect(find.byKey(const ValueKey('tool-grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('tool-primary-01')), findsOneWidget);

    // 搜索
    await tester.enterText(
      find.byKey(const ValueKey('library-search')),
      '乘法数组实验室',
    );
    await tester.pumpAndSettle();
    expect(catalog.query, '乘法数组实验室');
    expect(catalog.filteredTools.length, 1);
    expect(find.byKey(const ValueKey('tool-primary-01')), findsOneWidget);
    expect(find.text(t.searchResultCount(1)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('search-clear')));
    await tester.pumpAndSettle();
    expect(catalog.query, isEmpty);
    expect(find.text(t.searchResultCount(127)), findsOneWidget);

    // 学段
    await tester.tap(find.byKey(const ValueKey('stage-primary')));
    await tester.pumpAndSettle();
    expect(catalog.stage, GradeStage.primary);
    expect(find.text(t.searchResultCount(23)), findsOneWidget);

    // 筛选面板
    await tester.tap(find.byKey(const ValueKey('open-filters')));
    await tester.pumpAndSettle();
    expect(find.text(t.filtersTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('filter-topic-乘法')));
    await tester.pumpAndSettle();
    expect(catalog.topic, '乘法');
    expect(catalog.activeFilterCount, 1);
    await tester.tap(find.byKey(const ValueKey('sheet-done')));
    await tester.pumpAndSettle();
    expect(find.text('主题: 乘法'), findsOneWidget);
    expect(find.text(t.filterWithCount(1)), findsOneWidget);
    final filteredCount = catalog.filteredTools.length;
    expect(find.text(t.searchResultCount(filteredCount)), findsOneWidget);

    // 空结果 + 清除条件
    await tester.enterText(
      find.byKey(const ValueKey('library-search')),
      'zzzz-no-result',
    );
    await tester.pumpAndSettle();
    expect(find.text(t.emptyTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('empty-clear')));
    await tester.pumpAndSettle();
    expect(catalog.query, isEmpty);
    expect(catalog.stage, isNull);
    expect(catalog.topic, isNull);
    expect(catalog.activeFilterCount, 0);
    expect(find.text(t.searchResultCount(127)), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('library-search')),
    );
    expect(field.controller!.text, isEmpty);

    // 排序
    await tester.tap(find.byKey(const ValueKey('sort-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.sortDifficulty));
    await tester.pumpAndSettle();
    expect(catalog.sort, ToolSort.difficulty);
    expect(catalog.filteredTools.first.difficulty, '低');
    expect(find.text(t.sortDifficulty), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('收藏、详情、运行实验与最近使用记录', (tester) async {
    await _setSize(tester, const Size(1280, 900));
    final catalog = await _loadCatalog();
    final store = MemorySettingsStore();
    final settings = SettingsController(store: store);
    await _pumpApp(tester, settings: settings, catalog: catalog, initialTab: 1);

    // 收藏第一张卡片
    await tester.tap(find.byKey(const ValueKey('fav-primary-01')));
    await tester.pump();
    expect(settings.isFavorite('primary-01'), isTrue);
    await _settleSnackBar(tester);

    await _tapDestination(tester, t.navFavorites);
    expect(find.text(t.favoritesSection(1)), findsOneWidget);
    expect(find.byKey(const ValueKey('favorite-primary-01')), findsOneWidget);

    // 打开实验详情
    await _tapDestination(tester, t.navLibrary);
    await tester.tap(find.byKey(const ValueKey('tool-primary-01')));
    await tester.pumpAndSettle();
    expect(find.text(t.startExperiment), findsOneWidget);
    expect(find.text('乘法数组实验室'), findsOneWidget);
    expect(find.text(t.aboutTitle), findsOneWidget);
    final tool = catalog.toolById('primary-01')!;
    expect(find.text(tool.subtitle), findsWidgets);

    // 开始实验 → 运行页（primary-01 已是 Dart 原生实现，不再加载 HTML）
    await tester.tap(find.text(t.startExperiment));
    await tester.pumpAndSettle();
    expect(settings.recents.first, 'primary-01');
    expect(find.text(tool.name), findsOneWidget);
    expect(find.text('行数（几行）'), findsOneWidget);
    expect(find.text('列数（每行几个）'), findsOneWidget);
    expect(find.text('3 × 4 = 12'), findsOneWidget);
    expect(find.text('↻ 旋转点阵（验证交换律）'), findsOneWidget);

    // 写回持久化
    await tester.pump();
    expect(jsonDecode(store.values['recents']!), contains('primary-01'));

    // 返回工具库，最近使用在收藏页可见
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tapDestination(tester, t.navFavorites);
    expect(find.text(t.recentsSection(1)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('实验运行页加载 HTML、收藏与重新加载', (tester) async {
    await _setSize(tester, const Size(412, 860));
    final catalog = await _loadCatalog();
    final tool = catalog.toolById('senior-07')!;
    final settings = SettingsController(store: MemorySettingsStore());
    var receivedHtml = '';
    var builds = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.of(kLightPalette),
        home: ToolViewerPage(
          tool: tool,
          settings: settings,
          assetBundle: _testBundle(),
          viewportBuilder: (html, title) {
            builds++;
            receivedHtml = html;
            return Center(child: Text('VIEWPORT:$title:${html.length}'));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(receivedHtml, contains('<html'));
    expect(receivedHtml, isNot(contains('fonts.googleapis')));
    expect(
      find.text('VIEWPORT:${tool.name}:${receivedHtml.length}'),
      findsOneWidget,
    );
    expect(builds, greaterThanOrEqualTo(1));
    expect(settings.recents.first, tool.id);

    await tester.tap(find.byTooltip(t.favoriteAdd));
    await _settleSnackBar(tester);
    expect(settings.isFavorite(tool.id), isTrue);
    expect(find.byTooltip(t.favoriteRemove), findsOneWidget);

    await tester.tap(find.byTooltip(t.reload));
    await tester.pumpAndSettle();
    expect(receivedHtml, contains('<canvas'));
    expect(builds, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('原生 Dart 实验：滑杆、旋转动画、反馈与重置', (tester) async {
    await _setSize(tester, const Size(412, 860));
    final catalog = await _loadCatalog();
    final tool = catalog.toolById('primary-01')!;
    final settings = SettingsController(store: MemorySettingsStore());
    var viewportBuilds = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.of(kLightPalette),
        home: ToolViewerPage(
          tool: tool,
          settings: settings,
          assetBundle: _testBundle(),
          viewportBuilder: (html, title) {
            viewportBuilds++;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(viewportBuilds, 0);
    expect(find.text('3 × 4 = 12'), findsOneWidget);
    expect(find.text('（3行，每行4个）'), findsOneWidget);

    // 调整行数滑杆，算式联动更新
    final rowSlider = tester.widget<Slider>(find.byType(Slider).first);
    rowSlider.onChanged!(5);
    await tester.pumpAndSettle();
    expect(find.text('5 × 4 = 20'), findsOneWidget);
    expect(find.text('（5行，每行4个）'), findsOneWidget);

    // 旋转点阵，动画结束后展示概念反馈与发现
    await tester.tap(find.text('↻ 旋转点阵（验证交换律）'));
    await tester.pumpAndSettle();
    expect(find.textContaining('旋转后变成了 4 行 × 5 列'), findsOneWidget);
    expect(find.textContaining('你发现了乘法交换律'), findsOneWidget);

    // 重置后反馈消失
    await tester.tap(find.text('重置'));
    await tester.pumpAndSettle();
    expect(find.textContaining('旋转后变成了'), findsNothing);
    expect(find.textContaining('你发现了乘法交换律'), findsNothing);

    // 重新加载重新挂载实验状态
    await tester.tap(find.byTooltip(t.reload));
    await tester.pumpAndSettle();
    expect(find.text('3 × 4 = 12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('所有已迁移的原生实验都能正常挂载并渲染', (tester) async {
    await _setSize(tester, const Size(412, 860));
    final catalog = await _loadCatalog();
    const nativeIds = [
      'primary-01',
      'primary-02',
      'primary-03',
      'primary-04',
      'primary-05',
      'primary-06',
      'primary-07',
      'primary-08',
      'primary-09',
      'primary-10',
      'primary-11',
      'primary-12',
      'primary-13',
      'primary-14',
      'primary-15',
      'primary-16',
      'primary-17',
      'primary-18',
      'primary-19',
      'primary-20',
      'primary-21',
      'primary-22',
      'primary-23',
      'junior-01',
      'junior-02',
      'junior-03',
      'junior-04',
      'junior-05',
      'junior-06',
      'junior-07',
      'junior-08',
      'junior-09',
      'junior-10',
      'junior-11',
      'junior-12',
      'junior-13',
      'junior-14',
      'junior-15',
      'junior-16',
      'junior-17',
      'junior-18',
      'junior-19',
      'junior-20',
      'junior-21',
      'junior-22',
      'junior-23',
      'senior-01',
      'senior-02',
      'senior-03',
      'senior-04',
      'senior-05',
      'senior-06',
    ];
    addTearDown(() => currentAppLanguage = AppLanguage.zh);
    for (final id in nativeIds) {
      for (final language in AppLanguage.values) {
        currentAppLanguage = language;
        final tool = catalog.toolById(id)!;
        final settings = SettingsController(store: MemorySettingsStore());
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey('app-$id-${language.code}'),
            theme: AppTheme.of(kLightPalette),
            home: ToolViewerPage(tool: tool, settings: settings),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BackButton), findsNothing);
        expect(
          tester.takeException(),
          isNull,
          reason: '$id(${language.code}) 渲染异常',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    }
    currentAppLanguage = AppLanguage.zh;
  });

  testWidgets('设置页主题切换、清空与重置数据', (tester) async {
    await _setSize(tester, const Size(430, 900));
    final catalog = await _loadCatalog();
    final store = MemorySettingsStore({
      'theme_mode': 'dark',
      'favorites': jsonEncode(['primary-01', 'primary-02']),
      'recents': jsonEncode(['primary-03', 'primary-01']),
    });
    final settings = SettingsController(store: store);
    await _pumpApp(tester, settings: settings, catalog: catalog, initialTab: 3);

    expect(settings.themeMode, AppThemeMode.dark);
    expect(AppColors.active.brightness, Brightness.dark);
    expect(find.text(t.appTitle), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('theme-light')));
    await tester.pumpAndSettle();
    expect(settings.themeMode, AppThemeMode.light);
    expect(AppColors.active.brightness, Brightness.light);
    expect(store.values['theme_mode'], 'light');

    await tester.tap(find.byKey(const ValueKey('theme-system')));
    await tester.pumpAndSettle();
    expect(settings.themeMode, AppThemeMode.system);
    expect(store.values['theme_mode'], 'system');

    // 清空最近使用
    await tester.tap(find.byKey(const ValueKey('settings-clear-recents')));
    await tester.pumpAndSettle();
    expect(find.text(t.clearRecentsTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, t.clearRecents));
    await tester.pumpAndSettle();
    expect(settings.recents, isEmpty);
    expect(store.values['recents'], '[]');
    expect(find.text(t.recentsCleared), findsOneWidget);
    await _settleSnackBar(tester);

    // 清空收藏
    await tester.tap(find.byKey(const ValueKey('settings-clear-favorites')));
    await tester.pumpAndSettle();
    expect(find.text(t.clearFavoritesTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, t.clearFavorites));
    await tester.pumpAndSettle();
    expect(settings.favorites, isEmpty);
    expect(store.values['favorites'], '[]');
    await _settleSnackBar(tester);

    // 重置全部数据（先把主题切回深色再验证重置）
    await tester.tap(find.byKey(const ValueKey('theme-dark')));
    await tester.pumpAndSettle();
    expect(settings.themeMode, AppThemeMode.dark);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-reset-all')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('settings-reset-all')));
    await tester.pumpAndSettle();
    expect(find.text(t.resetAllTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, t.resetAll));
    await tester.pumpAndSettle();
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.favorites, isEmpty);
    expect(settings.recents, isEmpty);
    expect(store.values['theme_mode'], 'system');
    expect(AppColors.active.brightness, Brightness.light);
    expect(find.text(t.resetDone), findsOneWidget);
    await _settleSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('设置页切换界面语言、整站文案更新并持久化', (tester) async {
    await _setSize(tester, const Size(430, 900));
    addTearDown(() => currentAppLanguage = AppLanguage.zh);
    final catalog = await _loadCatalog();
    final store = MemorySettingsStore();
    final settings = SettingsController(store: store);
    await _pumpApp(tester, settings: settings, catalog: catalog, initialTab: 3);

    expect(find.byKey(const ValueKey('language-zh')), findsOneWidget);
    expect(find.byKey(const ValueKey('language-en')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.en);
    expect(store.values['language'], 'en');
    expect(currentAppLanguage, AppLanguage.en);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    expect(tester.takeException(), isNull, reason: '设置页英文布局不应溢出');
    await _tapDestination(tester, 'Home');
    expect(find.text('Turn math into hands-on experiments'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: '首页英文布局不应溢出');
    await _tapDestination(tester, 'Library');
    expect(find.text('Filter'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: '工具库英文布局不应溢出');

    await _tapDestination(tester, 'Settings');
    await tester.tap(find.byKey(const ValueKey('language-zh')));
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.zh);
    expect(store.values['language'], 'zh');
    expect(find.text(t.settingsTitle), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('深链参数：主题、初始页签与详情跳转', (tester) async {
    await _setSize(tester, const Size(1280, 900));
    final settings = SettingsController(store: MemorySettingsStore());
    await _pumpApp(
      tester,
      settings: settings,
      initialThemeMode: AppThemeMode.dark,
    );
    expect(settings.themeMode, AppThemeMode.dark);
    expect(AppColors.active.brightness, Brightness.dark);

    final settings2 = SettingsController(store: MemorySettingsStore());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _pumpApp(tester, settings: settings2, initialTab: 2);
    expect(find.text(t.favoritesTitle), findsOneWidget);

    final settings3 = SettingsController(store: MemorySettingsStore());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _pumpApp(
      tester,
      settings: settings3,
      initialThemeMode: AppThemeMode.light,
      initialStage: GradeStage.primary,
      initialQuery: '乘法',
      initialToolId: 'primary-01',
    );
    expect(settings3.themeMode, AppThemeMode.light);
    expect(AppColors.active.brightness, Brightness.light);
    expect(find.text(t.startExperiment), findsOneWidget);
    expect(find.text('乘法数组实验室'), findsOneWidget);

    // 返回主界面后验证深链筛选条件已应用到工具库
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tapDestination(tester, t.navLibrary);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('library-search')),
    );
    expect(field.controller!.text, '乘法');
    expect(find.byKey(const ValueKey('stage-primary')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('目录首次加载失败时可点击重试恢复', (tester) async {
    await _setSize(tester, const Size(430, 900));
    final catalog = CatalogController(bundle: _FlakyBundle());
    final settings = SettingsController(store: MemorySettingsStore());
    await _pumpApp(tester, settings: settings, catalog: catalog);
    expect(find.text(t.viewerLoadFailed), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, t.retry));
    await tester.pumpAndSettle();
    expect(find.text(t.homeHeroTitle), findsOneWidget);
    expect(find.text(t.countTools(127)), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

class _FlakyBundle extends CachingAssetBundle {
  int _calls = 0;
  final _SyncFileBundle _delegate = _SyncFileBundle();

  @override
  Future<ByteData> load(String key) => _delegate.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    _calls++;
    if (_calls == 1) {
      return Future<String>.error(StateError('temporary failure'));
    }
    return _delegate.loadString(key);
  }
}
