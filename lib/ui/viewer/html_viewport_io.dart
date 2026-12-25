import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';

/// IO 平台（移动端 / 桌面端）的 HTML 承载组件。
///
/// Android / iOS / macOS 使用 `webview_flutter` 内嵌渲染；
/// Windows / Linux 没有可用的 Flutter 插件（而且 Windows 未开启开发者模式时
/// 无法构建插件符号链接），改为把 HTML 写入临时文件并在系统浏览器窗口中打开。
class HtmlViewport extends StatefulWidget {
  const HtmlViewport({
    super.key,
    required this.html,
    required this.title,
  });

  /// 测试可注入的「打开浏览器」替身，避免在测试环境拉起真实窗口。
  @visibleForTesting
  static Future<bool> Function(File file)? debugBrowserLauncher;

  final String html;
  final String title;

  @override
  State<HtmlViewport> createState() => _HtmlViewportState();
}

bool get _supportsWebView =>
    Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

class _HtmlViewportState extends State<HtmlViewport> {
  WebViewController? _controller;
  String? _error;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    if (_supportsWebView) {
      _controller = _createController();
    }
  }

  WebViewController _createController() {
    _finished = false;
    _error = null;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF7F6F2))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _finished = true);
          },
          onWebResourceError: (error) {
            if (!mounted) return;
            // 只把主文档错误当作加载失败，忽略个别子资源（如字体）失败。
            if (error.isForMainFrame ?? true) {
              setState(() => _error = error.description);
            }
          },
        ),
      )
      ..loadHtmlString(widget.html);
    return controller;
  }

  void _retry() {
    setState(() {
      _controller = _createController();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_supportsWebView) {
      return _ExternalHtmlView(html: widget.html, title: widget.title);
    }
    final controller = _controller;
    if (controller == null) return const SizedBox.expand();
    final error = _error;
    return ColoredBox(
      color: const Color(0xFFF7F6F2),
      child: Stack(
        fit: StackFit.expand,
        children: [
          WebViewWidget(controller: controller),
          if (!_finished && error == null)
            const ColoredBox(
              color: Color(0xFFF7F6F2),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (error != null)
            ColoredBox(
              color: AppColors.background,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 40,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t.viewerLoadFailed,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh),
                        label: Text(t.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Windows / Linux 桌面端：在系统浏览器中打开临时 HTML 文件。
class _ExternalHtmlView extends StatefulWidget {
  const _ExternalHtmlView({required this.html, required this.title});

  final String html;
  final String title;

  @override
  State<_ExternalHtmlView> createState() => _ExternalHtmlViewState();
}

class _ExternalHtmlViewState extends State<_ExternalHtmlView> {
  bool _opened = false;
  bool _failed = false;
  String? _filePath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _open();
    });
  }

  Future<void> _open() async {
    if (mounted) {
      setState(() {
        _failed = false;
      });
    }
    var opened = false;
    try {
      final dir = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}'
        'math_assistant_preview',
      );
      await dir.create(recursive: true);
      final safeName = widget.title.replaceAll(
        RegExp(r'[\\/:*?"<>|\s]+'),
        '_',
      );
      final file = File(
        '${dir.path}${Platform.pathSeparator}'
        '${safeName}_${widget.html.hashCode}.html',
      );
      await file.writeAsString(widget.html, flush: true);
      _filePath = file.path;
      opened = await _launchBrowser(file);
    } on Object {
      opened = false;
    }
    if (!mounted) return;
    setState(() {
      _opened = opened;
      _failed = !opened;
    });
  }

  Future<bool> _launchBrowser(File file) async {
    final debugLauncher = HtmlViewport.debugBrowserLauncher;
    if (debugLauncher != null) return debugLauncher(file);
    try {
      if (Platform.isWindows) {
        final candidates = <String>[
          r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
          r'C:\Program Files\Microsoft\Edge\Application\msedge.exe',
          r'C:\Program Files\Google\Chrome\Application\chrome.exe',
          r'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe',
          if (Platform.environment['LOCALAPPDATA'] != null)
            '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\Application\\chrome.exe',
        ];
        for (final path in candidates) {
          if (!File(path).existsSync()) continue;
          await Process.start(
            path,
            <String>['--app=${file.uri}', '--window-size=1024,940'],
            mode: ProcessStartMode.detached,
          );
          return true;
        }
        await Process.start(
          'cmd',
          <String>['/c', 'start', '', file.path],
          mode: ProcessStartMode.detached,
          runInShell: true,
        );
        return true;
      }
      if (Platform.isLinux) {
        await Process.start(
          'xdg-open',
          <String>[file.path],
          mode: ProcessStartMode.detached,
        );
        return true;
      }
      await Process.start(
        'open',
        <String>[file.path],
        mode: ProcessStartMode.detached,
      );
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _opened
                          ? Icons.open_in_new_rounded
                          : Icons.language_rounded,
                      size: 28,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _failed
                        ? t.viewerLoadFailed
                        : t.externalViewerTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _failed ? t.externalViewerFailed : t.externalViewerHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_filePath != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      t.externalViewerFile,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _open,
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(t.externalViewerOpen),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
