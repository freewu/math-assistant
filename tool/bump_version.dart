import 'dart:io';

/// 修改 pubspec.yaml 的版本号（构建号在原有基础上 +1）。
///
/// 用法：`dart run tool/bump_version.dart 1.1.0`
/// 跨平台实现，避免依赖 bash 脚本。
void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('用法：dart run tool/bump_version.dart <版本号>，例如 1.1.0');
    exitCode = 64;
    return;
  }
  final version = args.single.trim();
  if (!RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) {
    stderr.writeln('版本号格式应为 X.Y.Z，当前：$version');
    exitCode = 64;
    return;
  }

  final file = File('pubspec.yaml');
  if (!file.existsSync()) {
    stderr.writeln('找不到 pubspec.yaml，请在项目根目录运行');
    exitCode = 66;
    return;
  }

  final lines = file.readAsLinesSync();
  var matched = false;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!line.startsWith('version:')) continue;
    final current = line.substring('version:'.length).trim();
    final buildText = current.contains('+')
        ? current.split('+').last
        : '0';
    final build = int.tryParse(buildText) ?? 0;
    lines[i] = 'version: $version+${build + 1}';
    matched = true;
    stdout.writeln('pubspec.yaml version -> ${version}+${build + 1}');
    break;
  }
  if (!matched) {
    stderr.writeln('pubspec.yaml 中没有找到 version 字段');
    exitCode = 65;
    return;
  }
  file.writeAsStringSync('${lines.join('\n')}\n');
}
