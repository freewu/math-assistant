import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/visualization_tool.dart';
import '../../state/catalog_controller.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/stage_style.dart';
import '../widgets/tool_card.dart';

/// 工具库：搜索、学段切换、排序、条件筛选与实验网格。
class LibraryTab extends StatefulWidget {
  const LibraryTab({
    super.key,
    required this.catalog,
    required this.settings,
    required this.onOpenTool,
    required this.focusNode,
  });

  final CatalogController catalog;
  final SettingsController settings;
  final ValueChanged<VisualizationTool> onOpenTool;
  final FocusNode focusNode;

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.catalog.query);
    widget.catalog.addListener(_syncQuery);
  }

  @override
  void didUpdateWidget(covariant LibraryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.catalog != widget.catalog) {
      oldWidget.catalog.removeListener(_syncQuery);
      widget.catalog.addListener(_syncQuery);
      _syncQuery();
    }
  }

  void _syncQuery() {
    final query = widget.catalog.query;
    if (_searchController.text == query) return;
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
  }

  @override
  void dispose() {
    widget.catalog.removeListener(_syncQuery);
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    widget.catalog.setQuery('');
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _FilterSheet(catalog: widget.catalog);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Listenable.merge([widget.catalog, widget.settings]),
        builder: (context, _) {
          final catalog = widget.catalog;
          final tools = catalog.loaded
              ? catalog.filteredTools
              : const <VisualizationTool>[];
          return Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              t.libraryTitle,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 10),
                            _CountBadge(
                              label: t.countTools(catalog.totalCount),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('library-search'),
                          controller: _searchController,
                          focusNode: widget.focusNode,
                          textInputAction: TextInputAction.search,
                          onChanged: catalog.setQuery,
                          decoration: InputDecoration(
                            hintText: t.searchHint,
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                            ),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    key: const ValueKey('search-clear'),
                                    tooltip: t.clear,
                                    onPressed: _clearSearch,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _StageChip(
                                key: const ValueKey('stage-all'),
                                label: t.all,
                                count: catalog.totalCount,
                                selected: catalog.stage == null,
                                accent: AppColors.primary,
                                onTap: () => catalog.setStage(null),
                              ),
                              for (final stage in GradeStage.values)
                                _StageChip(
                                  key: ValueKey('stage-${stage.key}'),
                                  label: t.stageLabel(stage),
                                  count: catalog.countOfStage(stage),
                                  selected: catalog.stage == stage,
                                  accent: StageStyle.color(stage),
                                  onTap: () => catalog.setStage(
                                    catalog.stage == stage ? null : stage,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final countText = Text(
                              catalog.loaded
                                  ? t.searchResultCount(tools.length)
                                  : t.viewerLoading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            );
                            final filterButton = OutlinedButton.icon(
                              key: const ValueKey('open-filters'),
                              onPressed: _openFilterSheet,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 8,
                                ),
                                minimumSize: const Size(0, 36),
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(Icons.tune_rounded, size: 17),
                              label: Text(
                                t.filterWithCount(catalog.activeFilterCount),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                            if (constraints.maxWidth < 560) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: countText),
                                      const SizedBox(width: 8),
                                      _SortMenu(catalog: catalog),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: filterButton,
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: countText),
                                _SortMenu(catalog: catalog),
                                const SizedBox(width: 8),
                                filterButton,
                              ],
                            );
                          },
                        ),
                        if (catalog.activeFilterCount > 0) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _activeFilterChips(catalog),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(child: _buildBody(catalog, tools)),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _activeFilterChips(CatalogController catalog) {
    return [
      if (catalog.topic != null)
        _ActiveFilterChip(
          label: '${t.filterTopic}: ${t.topicLabel(catalog.topic!)}',
          onDeleted: () => catalog.setTopic(null),
        ),
      if (catalog.difficulty != null)
        _ActiveFilterChip(
          label:
              '${t.filterDifficulty}: '
              '${t.difficultyLabel(catalog.difficulty!)}',
          onDeleted: () => catalog.setDifficulty(null),
        ),
      if (catalog.cognitive != null)
        _ActiveFilterChip(
          label:
              '${t.filterCognitive}: ${t.cognitiveLabel(catalog.cognitive!)}',
          onDeleted: () => catalog.setCognitive(null),
        ),
      if (catalog.priority != null)
        _ActiveFilterChip(
          label: '${t.filterPriority}: ${t.priorityShort(catalog.priority!)}',
          onDeleted: () => catalog.setPriority(null),
        ),
    ];
  }

  Widget _buildBody(CatalogController catalog, List<VisualizationTool> tools) {
    if (!catalog.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (catalog.allTools.isEmpty) {
      return _CenteredMessage(
        icon: Icons.error_outline_rounded,
        title: t.viewerLoadFailed,
        message: catalog.error ?? t.emptyHint,
        actionLabel: t.retry,
        onAction: catalog.load,
      );
    }
    if (tools.isEmpty) {
      return _CenteredMessage(
        icon: Icons.search_off_rounded,
        title: t.emptyTitle,
        message: t.emptyHint,
        actionLabel: t.emptyClear,
        onAction: () {
          catalog.resetFilters();
          _searchController.clear();
        },
        actionKey: const ValueKey('empty-clear'),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: GridView.builder(
          key: const ValueKey('tool-grid'),
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 460,
            mainAxisExtent: 156,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: tools.length,
          itemBuilder: (context, index) {
            final tool = tools[index];
            return ToolCard(
              key: ValueKey('tool-${tool.id}'),
              tool: tool,
              settings: widget.settings,
              onTap: () => widget.onOpenTool(tool),
            );
          },
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _StageChip extends StatelessWidget {
  const _StageChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? accent : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? accent.withValues(alpha: 0.14) : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected
                ? accent.withValues(alpha: 0.55)
                : AppColors.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: selected ? accent : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.catalog});

  final CatalogController catalog;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ToolSort>(
      key: const ValueKey('sort-menu'),
      tooltip: t.sortLabel,
      initialValue: catalog.sort,
      onSelected: catalog.setSort,
      position: PopupMenuPosition.under,
      itemBuilder: (context) => [
        for (final option in ToolSort.values)
          PopupMenuItem<ToolSort>(
            value: option,
            child: Row(
              children: [
                Icon(
                  option == catalog.sort
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 17,
                  color: option == catalog.sort
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  t.toolSortLabel(option.code),
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.swap_vert_rounded,
              size: 17,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              t.toolSortLabel(catalog.sort.code),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded, size: 19),
          ],
        ),
      ),
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({required this.label, required this.onDeleted});

  final String label;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onDeleted: onDeleted,
      deleteIcon: const Icon(Icons.close_rounded, size: 15),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      backgroundColor: AppColors.surfaceHigh,
      side: BorderSide(color: AppColors.outline),
      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet({required this.catalog});

  final CatalogController catalog;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: catalog,
          builder: (context, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.filtersTitle,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: t.close,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: AppColors.outline),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FilterGroup(
                          title: t.filterTopic,
                          emptyText: t.noFiltersAvailable,
                          children: [
                            for (final entry in catalog.availableTopics)
                              _FilterOption(
                                key: ValueKey('filter-topic-${entry.topic}'),
                                label:
                                    '${t.topicLabel(entry.topic)} · ${entry.count}',
                                selected: catalog.topic == entry.topic,
                                onTap: () => catalog.setTopic(
                                  catalog.topic == entry.topic
                                      ? null
                                      : entry.topic,
                                ),
                              ),
                          ],
                        ),
                        _FilterGroup(
                          title: t.filterDifficulty,
                          emptyText: t.noFiltersAvailable,
                          children: [
                            for (final value in catalog.availableDifficulties)
                              _FilterOption(
                                key: ValueKey('filter-difficulty-$value'),
                                label: t.difficultyLabel(value),
                                selected: catalog.difficulty == value,
                                onTap: () => catalog.setDifficulty(
                                  catalog.difficulty == value ? null : value,
                                ),
                              ),
                          ],
                        ),
                        _FilterGroup(
                          title: t.filterCognitive,
                          emptyText: t.noFiltersAvailable,
                          children: [
                            for (final value in catalog.availableCognitives)
                              _FilterOption(
                                key: ValueKey('filter-cognitive-$value'),
                                label: t.cognitiveLabel(value),
                                selected: catalog.cognitive == value,
                                onTap: () => catalog.setCognitive(
                                  catalog.cognitive == value ? null : value,
                                ),
                              ),
                          ],
                        ),
                        _FilterGroup(
                          title: t.filterPriority,
                          emptyText: t.noFiltersAvailable,
                          children: [
                            for (final value in catalog.availablePriorities)
                              _FilterOption(
                                key: ValueKey('filter-priority-$value'),
                                label: t.priorityLabel(value),
                                selected: catalog.priority == value,
                                onTap: () => catalog.setPriority(
                                  catalog.priority == value ? null : value,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.outline)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: const ValueKey('sheet-clear-filters'),
                          onPressed: catalog.activeFilterCount == 0
                              ? null
                              : catalog.clearFilters,
                          child: Text(t.clearFilters),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey('sheet-done'),
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(t.done),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.children,
    required this.emptyText,
  });

  final String title;
  final List<Widget> children;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (children.isEmpty)
            Text(
              emptyText,
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            )
          else
            Wrap(spacing: 8, runSpacing: 6, children: children),
        ],
      ),
    );
  }
}

class _FilterOption extends StatelessWidget {
  const _FilterOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.primary : AppColors.textPrimary,
      ),
      backgroundColor: AppColors.surfaceHigh,
      selectedColor: AppColors.primary.withValues(alpha: 0.16),
      side: BorderSide(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.6)
            : AppColors.outline,
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 46, color: AppColors.textSecondary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                key: actionKey,
                onPressed: onAction,
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
