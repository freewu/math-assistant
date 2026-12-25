import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../models/visualization_tool.dart';
import '../state/app_appearance.dart';
import '../state/settings_controller.dart';
import 'experiments/experiment_registry.dart';
import 'viewer/html_viewport.dart';

/// 实验运行页：优先使用 Dart 原生实现的实验；尚未迁移的实验读取离线 HTML
/// 并在对应平台承载（WebView / 系统浏览器）。
class ToolViewerPage extends StatefulWidget {
  const ToolViewerPage({
    super.key,
    required this.tool,
    required this.settings,
    this.viewportBuilder,
    this.assetBundle,
  });

  final VisualizationTool tool;
  final SettingsController settings;

  /// 资源包，默认 [rootBundle]；测试可注入同步读取的实现。
  final AssetBundle? assetBundle;

  /// 测试可注入替身，避免在测试环境拉起真实浏览器 / WebView。
  final Widget Function(String html, String title)? viewportBuilder;

  @override
  State<ToolViewerPage> createState() => _ToolViewerPageState();
}

class _ToolViewerPageState extends State<ToolViewerPage>
    with AppAppearanceAware {
  Widget? _nativeExperiment;
  Future<String>? _htmlFuture;
  int _reloadToken = 0;

  @override
  void initState() {
    super.initState();
    widget.settings.recordRecent(widget.tool.id);
    _nativeExperiment = buildNativeExperiment(widget.tool);
    if (_nativeExperiment == null) {
      _htmlFuture = _loadHtml();
    }
  }

  Future<String> _loadHtml() =>
      (widget.assetBundle ?? rootBundle).loadString(widget.tool.asset);

  void _reload() {
    setState(() {
      _reloadToken++;
      if (_nativeExperiment == null) {
        _htmlFuture = _loadHtml();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.tool.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          ListenableBuilder(
            listenable: widget.settings,
            builder: (context, _) {
              final active = widget.settings.isFavorite(widget.tool.id);
              return IconButton(
                tooltip: active ? t.favoriteRemove : t.favoriteAdd,
                onPressed: () {
                  final nowFavorite = widget.settings.toggleFavorite(
                    widget.tool.id,
                  );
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
          IconButton(
            tooltip: t.reload,
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _nativeExperiment != null
          ? KeyedSubtree(
              key: ValueKey('native-${widget.tool.id}-$_reloadToken'),
              child: _nativeExperiment!,
            )
          : _buildHtmlBody(),
    );
  }

  Widget _buildHtmlBody() {
    return FutureBuilder<String>(
      future: _htmlFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 14),
                Text(
                  t.viewerLoading,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _ViewerError(onRetry: _reload);
        }
        final html = snapshot.data!;
        final builder = widget.viewportBuilder;
        if (builder != null) {
          return builder(html, widget.tool.name);
        }
        return HtmlViewport(
          key: ValueKey('${widget.tool.id}-$_reloadToken'),
          html: html,
          title: widget.tool.name,
        );
      },
    );
  }
}

class _ViewerError extends StatelessWidget {
  const _ViewerError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 42,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              t.viewerLoadFailed,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(t.retry),
            ),
          ],
        ),
      ),
    );
  }
}
