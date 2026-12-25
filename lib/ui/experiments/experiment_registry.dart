import 'package:flutter/widgets.dart';

import '../../models/visualization_tool.dart';
import 'primary_01_multiplication_array.dart';

/// 已迁移为 Dart 原生实现的实验登记表。
///
/// 返回 `null` 表示该实验仍使用 HTML 资源，由运行页通过 WebView / 浏览器承载。
/// 后续迁移某个实验时，只需在此处按 `tool.id` 增加一条分支。
Widget? buildNativeExperiment(VisualizationTool tool) {
  switch (tool.id) {
    case 'primary-01':
      return const Primary01MultiplicationArray();
    default:
      return null;
  }
}
