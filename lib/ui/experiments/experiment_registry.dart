import 'package:flutter/widgets.dart';

import '../../models/visualization_tool.dart';
import 'primary_01_multiplication_array.dart';
import 'primary_02_rmb_shopping.dart';
import 'primary_03_place_value_blocks.dart';
import 'primary_04_make_break_ten.dart';
import 'primary_05_fraction_bar_comparator.dart';
import 'primary_06_same_denominator_compare.dart';
import 'primary_07_perimeter_walk.dart';
import 'primary_08_coordinate_treasure.dart';
import 'primary_09_decimal_zoom_axis.dart';
import 'primary_10_equal_sharing_division.dart';
import 'primary_11_area_cut_paste.dart';

/// 已迁移为 Dart 原生实现的实验登记表。
///
/// 返回 `null` 表示该实验仍使用 HTML 资源，由运行页通过 WebView / 浏览器承载。
/// 后续迁移某个实验时，只需在此处按 `tool.id` 增加一条分支。
Widget? buildNativeExperiment(VisualizationTool tool) {
  switch (tool.id) {
    case 'primary-01':
      return const Primary01MultiplicationArray();
    case 'primary-02':
      return const Primary02RmbShopping();
    case 'primary-03':
      return const Primary03PlaceValueBlocks();
    case 'primary-04':
      return const Primary04MakeBreakTen();
    case 'primary-05':
      return const Primary05FractionBarComparator();
    case 'primary-06':
      return const Primary06SameDenominatorCompare();
    case 'primary-07':
      return const Primary07PerimeterWalk();
    case 'primary-08':
      return const Primary08CoordinateTreasure();
    case 'primary-09':
      return const Primary09DecimalZoomAxis();
    case 'primary-10':
      return const Primary10EqualSharingDivision();
    case 'primary-11':
      return const Primary11AreaCutPaste();
    default:
      return null;
  }
}
