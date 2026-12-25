import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'l10n/app_strings.dart';
import 'models/visualization_tool.dart';
import 'services/system_tray.dart';
import 'state/app_appearance.dart';
import 'state/catalog_controller.dart';
import 'state/settings_controller.dart';
import 'theme/app_theme.dart';
import 'ui/home_page.dart';
import 'ui/tool_detail_page.dart';

/// 应用根组件。
///
/// 负责初始化全局 [SettingsController] / 全局配色，并支持测试注入依赖与
/// 深链参数（[initialTab]、[initialStage]、[initialQuery]、[initialThemeMode]、
/// [initialToolId]）。
class MathAssistantApp extends StatefulWidget {
  const MathAssistantApp({
    super.key,
    this.settings,
    this.catalog,
    this.initialTab = 0,
    this.initialStage,
    this.initialQuery = '',
    this.initialThemeMode,
    this.initialToolId,
    this.assetBundle,
  });

  final SettingsController? settings;
  final CatalogController? catalog;

  /// 资源包，默认 [rootBundle]；测试可注入同步读取的实现。
  final AssetBundle? assetBundle;
  final int initialTab;
  final GradeStage? initialStage;
  final String initialQuery;
  final AppThemeMode? initialThemeMode;
  final String? initialToolId;

  @override
  State<MathAssistantApp> createState() => _MathAssistantAppState();
}

class _MathAssistantAppState extends State<MathAssistantApp>
    with WidgetsBindingObserver {
  late final SettingsController _settings;
  late final CatalogController _catalog;
  late final bool _ownsSettings;
  late final bool _ownsCatalog;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final SystemTrayService _tray;

  String _appliedAppearanceKey = '';
  bool _handledInitialTool = false;

  @override
  void initState() {
    super.initState();
    _ownsSettings = widget.settings == null;
    _ownsCatalog = widget.catalog == null;
    _settings = widget.settings ?? SettingsController();
    _catalog =
        widget.catalog ??
        CatalogController(
          bundle: widget.assetBundle,
          initialStage: widget.initialStage,
          initialQuery: widget.initialQuery,
        );

    currentSettings = _settings;
    WidgetsBinding.instance.addObserver(this);
    _settings.addListener(_onSettingsChanged);
    _catalog.addListener(_onCatalogChanged);

    _syncGlobals();
    AppColors.apply(_resolvePalette());
    _tray = SystemTrayService()..init(_settings);

    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    await _settings.load();
    final deepTheme = widget.initialThemeMode;
    if (deepTheme != null) {
      _settings.overrideThemeMode(deepTheme);
    }
    await _catalog.load();
    _maybeOpenInitialTool();
  }

  @override
  void dispose() {
    _tray.dispose();
    if (currentSettings == _settings) currentSettings = null;
    WidgetsBinding.instance.removeObserver(this);
    _settings.removeListener(_onSettingsChanged);
    _catalog.removeListener(_onCatalogChanged);
    if (_ownsSettings) _settings.dispose();
    if (_ownsCatalog) _catalog.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    _syncGlobals();
    if (mounted) setState(() {});
  }

  AppPalette _resolvePalette() {
    final platformBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return _settings.paletteFor(platformBrightness);
  }

  /// 将当前设置解析成全局配色，并在明暗切换时通知已压栈页面重建。
  void _syncGlobals() {
    final palette = _resolvePalette();
    AppColors.apply(palette);
    currentAppLanguage = _settings.language;
    final key = '${palette.brightness.name}:${_settings.language.code}';
    if (_appliedAppearanceKey != key) {
      _appliedAppearanceKey = key;
      appAppearanceRevision.value++;
    }
  }

  void _onSettingsChanged() {
    _syncGlobals();
    if (mounted) setState(() {});
  }

  void _onCatalogChanged() {
    if (_catalog.loaded) _maybeOpenInitialTool();
    if (mounted) setState(() {});
  }

  void _maybeOpenInitialTool() {
    if (_handledInitialTool) return;
    final id = widget.initialToolId;
    if (id == null || id.isEmpty) {
      _handledInitialTool = true;
      return;
    }
    if (!_catalog.loaded) return;
    if (_catalog.allTools.isEmpty) return;
    _handledInitialTool = true;
    final tool = _catalog.toolById(id);
    if (tool == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = _navigatorKey.currentState;
      if (navigator == null) return;
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => ToolDetailPage(
            tool: tool,
            settings: _settings,
            catalog: _catalog,
            assetBundle: widget.assetBundle,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = _resolvePalette();
    // 兜底：确保构建 MaterialApp 之前全局配色已一致。
    AppColors.apply(palette);
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: t.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(palette),
      home: HomePage(
        catalog: _catalog,
        settings: _settings,
        initialIndex: widget.initialTab,
        assetBundle: widget.assetBundle,
      ),
    );
  }
}
