import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/visualization_tool.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import 'stage_style.dart';

/// 实验卡片：网格、横向列表和收藏页共用。
class ToolCard extends StatelessWidget {
  const ToolCard({
    super.key,
    required this.tool,
    required this.onTap,
    required this.settings,
    this.margin = EdgeInsets.zero,
  });

  final VisualizationTool tool;
  final VoidCallback onTap;
  final SettingsController settings;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final accent = StageStyle.color(tool.stage);
    final favorite = settings.isFavorite(tool.id);
    return Padding(
      padding: margin,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StageIcon(stage: tool.stage),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                tool.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ),
                          _FavoriteButton(
                            tool: tool,
                            settings: settings,
                            active: favorite,
                            accent: accent,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tool.subtitle.isEmpty
                            ? tool.description
                            : tool.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Flexible(
                            child: _MetaPill(
                              label:
                                  '${t.stageLabel(tool.stage)} · ${t.topicLabel(tool.topic)}',
                              color: accent,
                              background: accent.withValues(alpha: 0.13),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _MetaPill(
                            label: t.difficultyLabel(tool.difficulty),
                            color: AppColors.textSecondary,
                            background: AppColors.surfaceHigh,
                          ),
                          const SizedBox(width: 6),
                          _MetaPill(
                            label: t.priorityShort(tool.priority),
                            color: StageStyle.priorityColor(tool.priority),
                            background: StageStyle.priorityColor(tool.priority)
                                .withValues(alpha: 0.14),
                          ),
                        ],
                      ),
                    ],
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

class _StageIcon extends StatelessWidget {
  const _StageIcon({required this.stage});

  final GradeStage stage;

  @override
  Widget build(BuildContext context) {
    final color = StageStyle.color(stage);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(StageStyle.icon(stage), size: 21, color: color),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.tool,
    required this.settings,
    required this.active,
    required this.accent,
  });

  final VisualizationTool tool;
  final SettingsController settings;
  final bool active;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: active ? t.favoriteRemove : t.favoriteAdd,
      child: IconButton(
        key: ValueKey('fav-${tool.id}'),
        onPressed: () {
          final nowFavorite = settings.toggleFavorite(tool.id);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  nowFavorite ? t.favoriteAdded : t.favoriteRemoved,
                ),
                duration: const Duration(milliseconds: 1200),
              ),
            );
        },
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
        padding: EdgeInsets.zero,
        iconSize: 19,
        icon: Icon(
          active ? Icons.star_rounded : Icons.star_border_rounded,
          color: active ? const Color(0xFFF59E0B) : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
