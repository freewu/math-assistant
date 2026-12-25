import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/visualization_tool.dart';
import '../../state/catalog_controller.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/section_header.dart';
import '../widgets/tool_card.dart';

/// 收藏页：已收藏实验 + 最近使用记录。
class FavoritesTab extends StatelessWidget {
  const FavoritesTab({
    super.key,
    required this.catalog,
    required this.settings,
    required this.onOpenTool,
    required this.onGoLibrary,
  });

  final CatalogController catalog;
  final SettingsController settings;
  final ValueChanged<VisualizationTool> onOpenTool;
  final VoidCallback onGoLibrary;

  Future<void> _confirmClearRecents(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: t.clearRecentsTitle,
      body: t.clearRecentsBody,
      confirmLabel: t.clearRecents,
    );
    if (confirmed != true || !context.mounted) return;
    settings.clearRecents();
    _showSnack(context, t.recentsCleared);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Listenable.merge([catalog, settings]),
        builder: (context, _) {
          if (!catalog.loaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final favorites = catalog.resolveIds(settings.favorites);
          final recents = catalog.resolveIds(settings.recents);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFF59E0B,
                          ).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          size: 23,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.favoritesTitle,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              t.favoritesSubtitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SectionHeader(
                    icon: Icons.star_outline_rounded,
                    title: t.favoritesSection(settings.favorites.length),
                  ),
                  const SizedBox(height: 10),
                  if (favorites.isEmpty)
                    _EmptyPanel(
                      icon: Icons.star_border_rounded,
                      title: t.emptyFavoritesTitle,
                      message: t.emptyFavoritesHint,
                      actionLabel: t.goLibrary,
                      onAction: onGoLibrary,
                    )
                  else
                    _CardGrid(
                      tools: favorites,
                      settings: settings,
                      onOpenTool: onOpenTool,
                    ),
                  const SizedBox(height: 26),
                  SectionHeader(
                    icon: Icons.history_rounded,
                    title: t.recentsSection(settings.recents.length),
                    trailing: recents.isEmpty
                        ? null
                        : TextButton.icon(
                            key: const ValueKey('clear-recents'),
                            onPressed: () => _confirmClearRecents(context),
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              size: 17,
                            ),
                            label: Text(t.clearRecents),
                          ),
                  ),
                  const SizedBox(height: 10),
                  if (recents.isEmpty)
                    _EmptyPanel(
                      icon: Icons.history_toggle_off_rounded,
                      title: t.emptyRecentsTitle,
                      message: t.emptyRecentsHint,
                    )
                  else
                    _CardGrid(
                      tools: recents,
                      settings: settings,
                      onOpenTool: onOpenTool,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardGrid extends StatelessWidget {
  const _CardGrid({
    required this.tools,
    required this.settings,
    required this.onOpenTool,
  });

  final List<VisualizationTool> tools;
  final SettingsController settings;
  final ValueChanged<VisualizationTool> onOpenTool;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 880 ? 2 : 1;
        const spacing = 12.0;
        final itemWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final tool in tools)
              SizedBox(
                width: itemWidth,
                height: 156,
                child: ToolCard(
                  key: ValueKey('favorite-${tool.id}'),
                  tool: tool,
                  settings: settings,
                  onTap: () => onOpenTool(tool),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 24, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.explore_outlined, size: 18),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

Future<bool?> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
}

void _showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 1400),
      ),
    );
}
