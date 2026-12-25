import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Web 端的 HTML 承载组件：用 iframe 的 `srcdoc` 渲染完整离线实验。
class HtmlViewport extends StatefulWidget {
  const HtmlViewport({
    super.key,
    required this.html,
    required this.title,
  });

  final String html;
  final String title;

  @override
  State<HtmlViewport> createState() => _HtmlViewportState();
}

int _nextViewId = 0;

class _HtmlViewportState extends State<HtmlViewport> {
  late final String _viewType = 'math-html-view-${_nextViewId++}';

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#f7f6f2'
        ..setAttribute('title', widget.title)
        ..srcdoc = widget.html.toJS;
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
