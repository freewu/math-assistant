import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/visualization_tool.dart';
import '../../state/catalog_controller.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/section_header.dart';
import '../widgets/stage_style.dart';
import '../widgets/tool_card.dart';

/// 首页：品牌头图、搜索入口、今日推荐、学段入口、最近使用与收藏预览。
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.catalog,
    required this.settings,
    required this.onOpenTool,
    required this.onOpenLibrary,
    required this.onOpenFavorites,
  });

  final CatalogController catalog;
  final SettingsController settings;
  final ValueChanged<VisualizationTool> onOpenTool;
  final void Function({GradeStage? stage, bool focusSearch}) onOpenLibrary;
  final VoidCallback onOpenFavorites;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _pickSeed = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.catalog, widget.settings]),
      builder: (context, _) {
        final catalog = widget.catalog;
        if (!catalog.loaded) {
          return _HomeMessage(
            icon: Icons.hourglass_top_rounded,
            title: t.appTitle,
            message: t.viewerLoading,
            loading: true,
          );
        }
        if (catalog.allTools.isEmpty) {
          return _HomeMessage(
            icon: Icons.error_outline_rounded,
            title: t.viewerLoadFailed,
            message: catalog.error ?? t.emptyHint,
            actionLabel: t.retry,
            onAction: catalog.load,
          );
        }

        final width = MediaQuery.sizeOf(context).width;
        final horizontal = width < 760;

        return SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                children: [
                  _BrandHeader(catalog: catalog),
                  const SizedBox(height: 18),
                  _SearchTrigger(
                    onTap: () {
                      widget.onOpenLibrary(focusSearch: true);
                    },
                  ),
                  const SizedBox(height: 18),
                  _HeroBanner(
                    catalog: catalog,
                    onBrowse: () => widget.onOpenLibrary(),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    icon: Icons.auto_awesome_outlined,
                    title: t.todayPick,
                    subtitle: t.todayPickHint,
                    trailing: TextButton.icon(
                      key: const ValueKey('shuffle-picks'),
                      onPressed: () {
                        setState(() => _pickSeed++);
                      },
                      icon: const Icon(Icons.shuffle_rounded, size: 16),
                      label: Text(t.shuffle),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ToolStrip(
                    tools: catalog.dailyPicks(
                      DateTime.now(),
                      seed: _pickSeed,
                      count: 3,
                    ),
                    settings: widget.settings,
                    catalog: catalog,
                    horizontal: horizontal,
                    onOpenTool: widget.onOpenTool,
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    icon: Icons.school_outlined,
                    title: t.stageSection,
                  ),
                  const SizedBox(height: 12),
                  _StageGrid(
                    catalog: catalog,
                    onOpenStage: (stage) {
                      widget.onOpenLibrary(stage: stage);
                    },
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    icon: Icons.history_rounded,
                    title: t.recentSection,
                    trailing: widget.settings.recents.isEmpty
                        ? null
                        : TextButton(
                            onPressed: widget.onOpenFavorites,
                            child: Text(t.seeAll),
                          ),
                  ),
                  const SizedBox(height: 12),
                  if (widget.settings.recents.isEmpty)
                    _EmptyHint(
                      icon: Icons.touch_app_outlined,
                      message: t.noRecent,
                      actionLabel: t.browseLibrary,
                      onAction: () {
                        widget.onOpenLibrary();
                      },
                    )
                  else
                    _ToolStrip(
                      tools: catalog.resolveIds(
                        widget.settings.recents.take(6).toList(),
                      ),
                      settings: widget.settings,
                      catalog: catalog,
                      horizontal: true,
                      onOpenTool: widget.onOpenTool,
                    ),
                  if (widget.settings.favorites.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    SectionHeader(
                      icon: Icons.star_outline_rounded,
                      title: t.favoriteSection,
                      trailing: TextButton(
                        onPressed: widget.onOpenFavorites,
                        child: Text(t.seeAll),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ToolStrip(
                      tools: catalog.resolveIds(
                        widget.settings.favorites.take(6).toList(),
                      ),
                      settings: widget.settings,
                      catalog: catalog,
                      horizontal: true,
                      onOpenTool: widget.onOpenTool,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.catalog});

  final CatalogController catalog;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.violet],
            ),
          ),
          child: Icon(
            Icons.functions_rounded,
            size: 26,
            color: AppColors.onPrimary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.appTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${t.appTagline} · ${t.countTools(catalog.totalCount)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchTrigger extends StatelessWidget {
  const _SearchTrigger({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('home-search'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  t.searchHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.catalog, required this.onBrowse});

  final CatalogController catalog;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            Color.lerp(AppColors.primary, AppColors.violet, 0.85)!,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            right: 46,
            bottom: -56,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.homeHeroTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  t.homeHeroSubtitle(catalog.totalCount),
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeroStat(
                      icon: Icons.widgets_outlined,
                      label: t.countTools(catalog.totalCount),
                    ),
                    _HeroStat(
                      icon: Icons.sell_outlined,
                      label: t.countTopics(catalog.topicCount),
                    ),
                    _HeroStat(
                      icon: Icons.workspace_premium_outlined,
                      label: '${catalog.priorityACount} 个 A 级',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onBrowse,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  icon: const Icon(Icons.explore_outlined, size: 18),
                  label: Text(t.browseLibrary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _StageGrid extends StatelessWidget {
  const _StageGrid({required this.catalog, required this.onOpenStage});

  final CatalogController catalog;
  final ValueChanged<GradeStage> onOpenStage;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900 ? 4 : (width >= 520 ? 2 : 1);
        const spacing = 12.0;
        final itemWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final stage in GradeStage.values)
              SizedBox(
                width: itemWidth,
                child: _StageCard(
                  stage: stage,
                  count: catalog.countOfStage(stage),
                  onTap: () => onOpenStage(stage),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.stage,
    required this.count,
    required this.onTap,
  });

  final GradeStage stage;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = StageStyle.color(stage);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('home-stage-${stage.key}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      StageStyle.icon(stage),
                      size: 20,
                      color: color,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      t.countTools(count),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                stage.label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                StageStyle.description(stage),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolStrip extends StatelessWidget {
  const _ToolStrip({
    required this.tools,
    required this.settings,
    required this.catalog,
    required this.horizontal,
    required this.onOpenTool,
  });

  final List<VisualizationTool> tools;
  final SettingsController settings;
  final CatalogController catalog;
  final bool horizontal;
  final ValueChanged<VisualizationTool> onOpenTool;

  @override
  Widget build(BuildContext context) {
    if (tools.isEmpty) {
      return _EmptyHint(
        icon: Icons.inbox_outlined,
        message: t.noRecent,
        actionLabel: t.browseLibrary,
        onAction: () {},
      );
    }
    if (!horizontal && tools.length <= 3) {
      return SizedBox(
        height: 156,
        child: Row(
          children: [
            for (var i = 0; i < tools.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: ToolCard(
                  tool: tools[i],
                  settings: settings,
                  onTap: () => onOpenTool(tools[i]),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return SizedBox(
      height: 156,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tools.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final tool = tools[index];
          return SizedBox(
            width: 288,
            child: ToolCard(
              tool: tool,
              settings: settings,
              onTap: () => onOpenTool(tool),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _HomeMessage extends StatelessWidget {
  const _HomeMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.loading = false,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool loading;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const CircularProgressIndicator()
            else
              Icon(icon, size: 44, color: AppColors.textSecondary),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
