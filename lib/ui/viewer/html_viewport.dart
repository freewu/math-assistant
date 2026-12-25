/// 跨平台 HTML 可视化承载组件：
/// - Web：iframe（srcdoc）
/// - Android / iOS / macOS：内嵌 WebView
/// - Windows / Linux：写入临时文件并用系统浏览器窗口打开
library;

export 'html_viewport_io.dart'
    if (dart.library.js_interop) 'html_viewport_web.dart';
