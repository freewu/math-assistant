import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/visualization_tool.dart';
import '../state/app_appearance.dart';
import '../state/catalog_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'tabs/favorites_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/library_tab.dart';
import 'tabs/settings_tab.dart';
import 'tool_detail_page.dart';

/// 主导航壳：宽屏用侧边 [NavigationRail]，窄屏用底部 [NavigationBar]。
///
/// 四个 tab 用 [IndexedStack] 保持各自状态（搜索词、滚动位置等）。
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.catalog,
    required this.settings,
    this.initialIndex = 0,
    this.assetBundle,
  });

  final CatalogController catalog;
  final SettingsController settings;
  final int initialIndex;
  final AssetBundle? assetBundle;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with AppAppearanceAware {
  late int _index = widget.initialIndex.clamp(0, 3);
  final FocusNode _libraryFocusNode = FocusNode();

  @override
  void dispose() {
    _libraryFocusNode.dispose();
    super.dispose();
  }

  void _openTool(VisualizationTool tool) {
    _libraryFocusNode.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ToolDetailPage(
          tool: tool,
          settings: widget.settings,
          catalog: widget.catalog,
          assetBundle: widget.assetBundle,
        ),
      ),
    );
  }

  void _goLibrary({GradeStage? stage, bool focusSearch = false}) {
    if (stage != null) widget.catalog.setStage(stage);
    setState(() => _index = 1);
    if (focusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _libraryFocusNode.requestFocus();
      });
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void _goFavorites() {
    _libraryFocusNode.unfocus();
    setState(() => _index = 2);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeTab(
        catalog: widget.catalog,
        settings: widget.settings,
        onOpenTool: _openTool,
        onOpenLibrary: _goLibrary,
        onOpenFavorites: _goFavorites,
      ),
      LibraryTab(
        catalog: widget.catalog,
        settings: widget.settings,
        onOpenTool: _openTool,
        focusNode: _libraryFocusNode,
      ),
      FavoritesTab(
        catalog: widget.catalog,
        settings: widget.settings,
        onOpenTool: _openTool,
        onGoLibrary: () => _goLibrary(),
      ),
      SettingsTab(catalog: widget.catalog, settings: widget.settings),
    ];

    final body = IndexedStack(index: _index, children: pages);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 940;
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                SafeArea(
                  right: false,
                  child: _Rail(
                    index: _index,
                    onSelected: (value) {
                      FocusScope.of(context).unfocus();
                      setState(() => _index = value);
                    },
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: AppColors.outline,
                ),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          body: body,
          bottomNavigationBar: _BottomBar(
            index: _index,
            onSelected: (value) {
              FocusScope.of(context).unfocus();
              setState(() => _index = value);
            },
          ),
        );
      },
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.index, required this.onSelected});

  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: index,
      onDestinationSelected: onSelected,
      labelType: NavigationRailLabelType.all,
      minWidth: 76,
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primary.withValues(alpha: 0.16),
      selectedIconTheme: IconThemeData(color: AppColors.primary, size: 23),
      unselectedIconTheme: IconThemeData(
        color: AppColors.textSecondary,
        size: 22,
      ),
      selectedLabelTextStyle: TextStyle(
        color: AppColors.primary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      leading: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 14),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.violet],
            ),
          ),
          child: Icon(
            Icons.functions_rounded,
            size: 23,
            color: AppColors.onPrimary,
          ),
        ),
      ),
      destinations: [
        NavigationRailDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: Text(t.navHome),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.widgets_outlined),
          selectedIcon: const Icon(Icons.widgets_rounded),
          label: Text(t.navLibrary),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.star_outline_rounded),
          selectedIcon: const Icon(Icons.star_rounded),
          label: Text(t.navFavorites),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings_rounded),
          label: Text(t.navSettings),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onSelected});

  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: onSelected,
        height: 64,
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: t.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.widgets_outlined),
            selectedIcon: const Icon(Icons.widgets_rounded),
            label: t.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.star_outline_rounded),
            selectedIcon: const Icon(Icons.star_rounded),
            label: t.navFavorites,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: t.navSettings,
          ),
        ],
      ),
    );
  }
}
