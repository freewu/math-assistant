import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/visualization_tool.dart';
import '../state/app_appearance.dart';
import '../state/catalog_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'tool_viewer_page.dart';
import 'widgets/stage_style.dart';
import 'widgets/tool_card.dart';

/// 实验详情页：展示元数据、简介与相关推荐，点「开始实验」进入运行页。
class ToolDetailPage extends StatelessWidget {
  const ToolDetailPage({
    super.key,
    required this.tool,
    required this.settings,
    required this.catalog,
    this.assetBundle,
  });

  final VisualizationTool tool;
  final SettingsController settings;
  final CatalogController catalog;
  final AssetBundle? assetBundle;

  void _openViewer(BuildContext context) {
    settings.recordRecent(tool.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ToolViewerPage(
          tool: tool,
          settings: settings,
          assetBundle: assetBundle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appAppearanceRevision,
      builder: (context, _, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final accent = StageStyle.color(tool.stage);
    final related = catalog.relatedTools(tool);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '实验详情',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          ListenableBuilder(
            listenable: settings,
            builder: (context, _) {
              final active = settings.isFavorite(tool.id);
              return IconButton(
                tooltip: active ? t.favoriteRemove : t.favoriteAdd,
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
                icon: Icon(
                  active ? Icons.star_rounded : Icons.star_border_rounded,
                  color: active ? const Color(0xFFF59E0B) : null,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _Header(tool: tool, accent: accent),
                const SizedBox(height: 18),
                _StartButton(onPressed: () => _openViewer(context)),
                const SizedBox(height: 18),
                _SectionTitle(
                  icon: Icons.lightbulb_outline_rounded,
                  title: t.aboutTitle,
                ),
                const SizedBox(height: 8),
                _AboutCard(tool: tool, accent: accent),
                const SizedBox(height: 18),
                _SectionTitle(
                  icon: Icons.info_outline_rounded,
                  title: t.infoTitle,
                ),
                const SizedBox(height: 8),
                _InfoCard(tool: tool, accent: accent),
                if (related.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.auto_awesome_outlined,
                    title: t.relatedTitle,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 156,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: related.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final item = related[index];
                        return SizedBox(
                          width: 286,
                          child: ToolCard(
                            tool: item,
                            settings: settings,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ToolDetailPage(
                                    tool: item,
                                    settings: settings,
                                    catalog: catalog,
                                    assetBundle: assetBundle,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.tool, required this.accent});

  final VisualizationTool tool;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(StageStyle.icon(tool.stage), size: 28, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tool.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  if (tool.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      tool.subtitle,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(
              label: tool.stage.label,
              color: accent,
              background: accent.withValues(alpha: 0.14),
              icon: StageStyle.icon(tool.stage),
            ),
            _Tag(
              label: tool.topic,
              color: AppColors.textPrimary,
              background: AppColors.surfaceHigh,
              icon: Icons.sell_outlined,
            ),
            _Tag(
              label: t.difficultyLabel(tool.difficulty),
              color: AppColors.textPrimary,
              background: AppColors.surfaceHigh,
              icon: Icons.speed_rounded,
            ),
            _Tag(
              label: tool.cognitive,
              color: AppColors.textPrimary,
              background: AppColors.surfaceHigh,
              icon: Icons.psychology_outlined,
            ),
            _Tag(
              label: t.priorityShort(tool.priority),
              color: StageStyle.priorityColor(tool.priority),
              background: StageStyle.priorityColor(
                tool.priority,
              ).withValues(alpha: 0.14),
              icon: Icons.workspace_premium_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.color,
    required this.background,
    required this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.play_arrow_rounded, size: 24),
        label: Text(
          t.startExperiment,
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.tool, required this.accent});

  final VisualizationTool tool;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tool.subtitle.isNotEmpty &&
              tool.subtitle != tool.description) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  left: BorderSide(color: accent, width: 3),
                ),
              ),
              child: Text(
                tool.subtitle,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            tool.description,
            style: const TextStyle(fontSize: 13.5, height: 1.7),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.touch_app_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '实验页面内提供滑杆、按钮与画布，可直接拖动或点击体验变化过程。',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.tool, required this.accent});

  final VisualizationTool tool;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          _InfoRow(label: t.infoStage, value: tool.stage.label),
          _InfoRow(label: t.infoTopic, value: tool.topic),
          _InfoRow(label: t.infoDifficulty, value: tool.difficulty),
          _InfoRow(label: t.infoCognitive, value: tool.cognitive),
          _InfoRow(label: t.infoPriority, value: t.priorityLabel(tool.priority)),
          _InfoRow(
            label: t.infoFile,
            value: tool.sourceFile,
            valueColor: accent,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
