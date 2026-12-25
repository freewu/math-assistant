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
import 'primary_12_pizza_fraction.dart';
import 'primary_13_counting_objects.dart';
import 'primary_14_number_decomposition.dart';
import 'primary_15_numberline_jump.dart';
import 'primary_16_clock_time.dart';
import 'primary_17_remainder_division.dart';
import 'primary_18_bar_chart_generator.dart';
import 'primary_19_discount_simulator.dart';
import 'primary_20_pattern_sequence.dart';
import 'primary_21_angle_measurer.dart';
import 'primary_22_vertical_carry_lab.dart';
import 'primary_23_area_tiling_model.dart';
import 'junior_01_linear_function_slider.dart';
import 'junior_02_triangle_slope_lab.dart';
import 'junior_03_inequality_number_line.dart';
import 'junior_04_linear_system_intersection.dart';
import 'junior_05_quadratic_parameter_lab.dart';
import 'junior_06_congruent_triangle_drag.dart';
import 'junior_07_surface_area_explorer.dart';
import 'junior_08_pythagoras_puzzle_proof.dart';
import 'junior_09_inverse_proportion.dart';
import 'junior_10_combine_like_terms.dart';
import 'junior_11_inscribed_angle_tangent.dart';
import 'junior_12_balance_equation_model.dart';
import 'junior_13_square_root_area_model.dart';
import 'junior_14_translation_rotation.dart';
import 'junior_15_parallel_lines_angles.dart';
import 'junior_16_probability_simulator.dart';
import 'junior_17_variance_fluctuation.dart';
import 'junior_18_rational_number_line.dart';
import 'junior_19_probability_tree.dart';
import 'junior_20_similar_triangle_scaler.dart';
import 'junior_21_absolute_value_distance.dart';
import 'junior_22_angle_relationships.dart';
import 'junior_23_axial_symmetry_fold.dart';
import 'senior_01_quadratic_inequality.dart';
import 'senior_02_three_view_linker.dart';
import 'senior_03_trig_parameter_lab.dart';
import 'senior_04_trig_identity_transform.dart';
import 'senior_05_binomial_theorem_expansion.dart';
import 'senior_06_optimization_problem_simulator.dart';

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
    case 'primary-12':
      return const Primary12PizzaFraction();
    case 'primary-13':
      return const Primary13CountingObjects();
    case 'primary-14':
      return const Primary14NumberDecomposition();
    case 'primary-15':
      return const Primary15NumberlineJump();
    case 'primary-16':
      return const Primary16ClockTime();
    case 'primary-17':
      return const Primary17RemainderDivision();
    case 'primary-18':
      return const Primary18BarChartGenerator();
    case 'primary-19':
      return const Primary19DiscountSimulator();
    case 'primary-20':
      return const Primary20PatternSequence();
    case 'primary-21':
      return const Primary21AngleMeasurer();
    case 'primary-22':
      return const Primary22VerticalCarryLab();
    case 'primary-23':
      return const Primary23AreaTilingModel();
    case 'junior-01':
      return const Junior01LinearFunctionSlider();
    case 'junior-02':
      return const Junior02TriangleSlopeLab();
    case 'junior-03':
      return const Junior03InequalityNumberLine();
    case 'junior-04':
      return const Junior04LinearSystemIntersection();
    case 'junior-05':
      return const Junior05QuadraticParameterLab();
    case 'junior-06':
      return const Junior06CongruentTriangleDrag();
    case 'junior-07':
      return const Junior07SurfaceAreaExplorer();
    case 'junior-08':
      return const Junior08PythagorasPuzzleProof();
    case 'junior-09':
      return const Junior09InverseProportion();
    case 'junior-10':
      return const Junior10CombineLikeTerms();
    case 'junior-11':
      return const Junior11InscribedAngleTangent();
    case 'junior-12':
      return const Junior12BalanceEquationModel();
    case 'junior-13':
      return const Junior13SquareRootAreaModel();
    case 'junior-14':
      return const Junior14TranslationRotation();
    case 'junior-15':
      return const Junior15ParallelLinesAngles();
    case 'junior-16':
      return const Junior16ProbabilitySimulator();
    case 'junior-17':
      return const Junior17VarianceFluctuation();
    case 'junior-18':
      return const Junior18RationalNumberLine();
    case 'junior-19':
      return const Junior19ProbabilityTree();
    case 'junior-20':
      return const Junior20SimilarTriangleScaler();
    case 'junior-21':
      return const Junior21AbsoluteValueDistance();
    case 'junior-22':
      return const Junior22AngleRelationships();
    case 'junior-23':
      return const Junior23AxialSymmetryFold();
    case 'senior-01':
      return const Senior01QuadraticInequality();
    case 'senior-02':
      return const Senior02ThreeViewLinker();
    case 'senior-03':
      return const Senior03TrigParameterLab();
    case 'senior-04':
      return const Senior04TrigIdentityTransform();
    case 'senior-05':
      return const Senior05BinomialTheoremExpansion();
    case 'senior-06':
      return const Senior06OptimizationProblemSimulator();
    default:
      return null;
  }
}
