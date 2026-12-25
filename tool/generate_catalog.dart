import 'dart:convert';
import 'dart:io';

/// 把「数学可视化工具」原始 HTML 资源整理进 Flutter 工程：
///
/// 1. 读取原始目录里的 `小学 / 初中 / 高中 / 大学` 四个子目录；
/// 2. 去掉 Google Fonts 外链与 `@import`，保证离线打开时不会卡在字体请求上；
/// 3. 以 ASCII 路径复制到 `assets/visualizations/<stage>/<序号>.html`；
/// 4. 解析每个文件头部 `<meta>` 与标题，生成 `assets/catalog/tools.json`。
///
/// 用法：
///
/// ```bash
/// dart run tool/generate_catalog.dart [原始数据目录]
/// ```
///
/// 不传目录时默认读取 `E:\BaiduNetdiskDownload\61尽快转存防失效--数学可视化工具`。
void main(List<String> args) {
  final sourcePath = args.isNotEmpty
      ? args.first
      : r'E:\BaiduNetdiskDownload\61尽快转存防失效--数学可视化工具';
  final source = Directory(sourcePath);
  if (!source.existsSync()) {
    stderr.writeln('找不到数据源目录：$sourcePath');
    exitCode = 1;
    return;
  }

  const stages = <String, String>{
    '小学': 'primary',
    '初中': 'junior',
    '高中': 'senior',
    '大学': 'college',
  };

  final projectRoot = File.fromUri(Platform.script).parent.parent;
  final outputRoot = Directory('${projectRoot.path}/assets');
  final visualizations = Directory('${outputRoot.path}/visualizations');
  if (visualizations.existsSync()) {
    visualizations.deleteSync(recursive: true);
  }
  Directory('${outputRoot.path}/catalog').createSync(recursive: true);

  final tools = <Map<String, Object?>>[];
  final stageStats = <Map<String, Object?>>[];

  for (final entry in stages.entries) {
    final stageName = entry.key;
    final stageKey = entry.value;
    final dir = Directory('${source.path}/$stageName');
    if (!dir.existsSync()) {
      stderr.writeln('缺少学段目录：$stageName');
      continue;
    }

    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((file) => file.path.toLowerCase().endsWith('.html'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    final outDir = Directory('${visualizations.path}/$stageKey');
    outDir.createSync(recursive: true);

    var index = 0;
    for (final file in files) {
      index++;
      final raw = utf8.decode(file.readAsBytesSync());
      final cleaned = _stripRemoteFonts(raw);
      final number = index.toString().padLeft(2, '0');
      final assetPath = 'assets/visualizations/$stageKey/$number.html';
      File('${projectRoot.path}/$assetPath').writeAsStringSync(cleaned);

      final fileName = file.uri.pathSegments.last;
      final baseName = fileName.substring(0, fileName.length - 5);
      final title = _parseTitle(raw, baseName);
      final heading = _parseHeading(raw);
      final subtitle = _parseSubtitle(raw);
      final meta = _parseMeta(raw);
      final description = (meta['desc'] ?? '').trim();
      final name = title.isNotEmpty ? title : baseName;

      tools.add(<String, Object?>{
        'id': '$stageKey-$number',
        'name': name,
        'heading': heading.isEmpty ? name : heading,
        'subtitle': subtitle,
        'description': description.isEmpty ? subtitle : description,
        'stage': stageKey,
        'grade': (meta['grade'] ?? stageName).trim(),
        'topic': (meta['topic'] ?? '综合').trim(),
        'difficulty': (meta['difficulty'] ?? '中').trim(),
        'priority': (meta['priority'] ?? 'B').trim().toUpperCase(),
        'cognitive': (meta['cognitive'] ?? '比较').trim(),
        'asset': assetPath,
        'sourceFile': '$stageName/$fileName',
        'bytes': utf8.encode(cleaned).length,
      });
    }

    stageStats.add(<String, Object?>{
      'key': stageKey,
      'name': stageName,
      'count': index,
    });
    stdout.writeln('$stageName（$stageKey）：$index 个');
  }

  final catalog = <String, Object?>{
    'count': tools.length,
    'stages': stageStats,
    'tools': tools,
  };
  File(
    '${outputRoot.path}/catalog/tools.json',
  ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(catalog));

  // 顺便输出一份便于排查的统计信息。
  final topics = <String, int>{};
  final grades = <String, int>{};
  for (final tool in tools) {
    final topic = tool['topic']! as String;
    final grade = tool['grade']! as String;
    topics[topic] = (topics[topic] ?? 0) + 1;
    grades[grade] = (grades[grade] ?? 0) + 1;
  }
  stdout.writeln('共 ${tools.length} 个可视化实验，写入 ${outputRoot.path}');
  stdout.writeln('主题 ${topics.length} 个：${topics.entries.map((e) => '${e.key}(${e.value})').join('、')}');
  stdout.writeln('年级标记：$grades');
}

/// 去掉在线字体（离线时这些请求会阻塞渲染），保留其余内容不变。
String _stripRemoteFonts(String html) {
  var out = html;
  // <link rel="preconnect" href="https://fonts.googleapis.com">
  // <link href="https://fonts.googleapis.com/css2?..." rel="stylesheet">
  out = out.replaceAll(
    RegExp(
      r'''[ \t]*<link\b[^>]*fonts\.(?:googleapis|gstatic)\.com[^>]*>[ \t]*\r?\n?''',
      caseSensitive: false,
    ),
    '',
  );
  // CSS 里的 @import url('https://fonts.googleapis.com/...');
  out = out.replaceAll(
    RegExp(
      r'''@import\s+url\(['"]?https?://fonts\.(?:googleapis|gstatic)\.com[^)]*\)\s*;?\s*''',
      caseSensitive: false,
    ),
    '',
  );
  return out;
}

Map<String, String> _parseMeta(String html) {
  final result = <String, String>{};
  final pattern = RegExp(
    r'''<meta\s+name=["']([^"']+)["']\s+content=["']([^"']*)["']''',
    caseSensitive: false,
  );
  for (final match in pattern.allMatches(html)) {
    result[match.group(1)!.toLowerCase()] = _decodeEntities(match.group(2)!);
  }
  return result;
}

String _parseTitle(String html, String fallback) {
  final match = RegExp(
    r'<title[^>]*>(.*?)</title>',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(html);
  if (match == null) return fallback;
  var title = _stripTags(match.group(1)!).trim();
  // 原文标题多为「XXX · 数学可视化」，目录名已经是干净的实验名。
  title = title.replaceFirst(RegExp(r'\s*[·|-]\s*数学可视化\s*$'), '');
  return title.isEmpty ? fallback : _decodeEntities(title);
}

String _parseHeading(String html) {
  final match = RegExp(
    r'<h1[^>]*>(.*?)</h1>',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(html);
  if (match == null) return '';
  return _decodeEntities(_stripTags(match.group(1)!).trim());
}

String _parseSubtitle(String html) {
  final match = RegExp(
    r'''<p[^>]*class=["'][^"']*\bsub\b[^"']*["'][^>]*>(.*?)</p>''',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(html);
  if (match == null) return '';
  return _decodeEntities(_stripTags(match.group(1)!).trim());
}

String _stripTags(String input) => input.replaceAll(RegExp(r'<[^>]+>'), '');

String _decodeEntities(String input) {
  return input
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&nbsp;', ' ');
}
