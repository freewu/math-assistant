import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 概率树状图（初中 · 概率 · 累积）。
class Junior19ProbabilityTree extends StatefulWidget {
  const Junior19ProbabilityTree({super.key});

  @override
  State<Junior19ProbabilityTree> createState() =>
      _Junior19ProbabilityTreeState();
}

class _Branch {
  const _Branch(this.label, this.p);

  final String label;
  final double p;
}

class _Event {
  const _Event(this.name, this.branches, {this.parentLabel});

  final String name;
  final List<_Branch> branches;
  final String? parentLabel;
}

class _Scenario {
  const _Scenario(this.name, this.events, {this.customTree = false});

  final String name;
  final List<_Event> events;
  final bool customTree;
}

class _PathData {
  const _PathData({
    required this.labels,
    required this.probs,
    required this.joint,
  });

  final List<String> labels;
  final List<double> probs;
  final double joint;
}

class _Junior19ProbabilityTreeState extends State<Junior19ProbabilityTree> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);

  static final List<_Scenario> _scenarios = [
    _Scenario(expTr('抛硬币两次'), [
      _Event(expTr('第一次'), [_Branch(expTr('正面H'), 0.5), _Branch(expTr('反面T'), 0.5)]),
      _Event(expTr('第二次'), [_Branch(expTr('正面H'), 0.5), _Branch(expTr('反面T'), 0.5)]),
    ]),
    _Scenario(expTr('掷骰子奇偶'), [
      _Event(expTr('第一次'), [_Branch(expTr('奇数'), 0.5), _Branch(expTr('偶数'), 0.5)]),
      _Event(expTr('第二次'), [_Branch(expTr('奇数'), 0.5), _Branch(expTr('偶数'), 0.5)]),
    ]),
    _Scenario(expTr('天气预报'), [
      _Event(expTr('今天'), [_Branch(expTr('晴☀'), 0.7), _Branch(expTr('雨🌧'), 0.3)]),
      _Event(expTr('明天（晴后）'), [
        _Branch(expTr('晴☀'), 0.8),
        _Branch(expTr('雨🌧'), 0.2),
      ], parentLabel: expTr('晴☀')),
      _Event(expTr('明天（雨后）'), [
        _Branch(expTr('晴☀'), 0.4),
        _Branch(expTr('雨🌧'), 0.6),
      ], parentLabel: expTr('雨🌧')),
    ], customTree: true),
  ];

  static final _scenarioLabels = [expTr('抛硬币两次'), expTr('掷骰子（奇/偶）'), expTr('天气预报'), expTr('自定义')];

  int _scenario = 0;
  double _p1 = 0.5;
  double _p2 = 0.5;

  static String _jsNum(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toString();
  }

  _Scenario _getTree() {
    if (_scenario == 3) {
      return _Scenario(expTr('自定义'), [
        _Event(expTr('第一次'), [_Branch(expTr('事件A'), _p1), _Branch(expTr('事件B'), 1 - _p1)]),
        _Event(expTr('第二次'), [_Branch(expTr('事件C'), _p2), _Branch(expTr('事件D'), 1 - _p2)]),
      ]);
    }
    return _scenarios[_scenario];
  }

  List<_Event> _secondEvents(_Scenario scenario, _Branch b1) {
    if (!scenario.customTree) return [scenario.events[1]];
    final found = scenario.events.where((e) => e.parentLabel == b1.label);
    if (found.isNotEmpty) return [found.first];
    return [scenario.events[1]];
  }

  List<_PathData> _buildPaths(_Scenario scenario) {
    final paths = <_PathData>[];
    final first = scenario.events[0].branches;
    for (final b1 in first) {
      final second = _secondEvents(scenario, b1);
      for (final ev in second) {
        for (final b2 in ev.branches) {
          paths.add(
            _PathData(
              labels: [b1.label, b2.label],
              probs: [b1.p, b2.p],
              joint: b1.p * b2.p,
            ),
          );
        }
      }
    }
    return paths;
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _sliderBlock({
    required String label,
    required Widget value,
    required double value1,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        value,
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: _blue,
            inactiveTrackColor: _blue.withValues(alpha: 0.2),
            thumbColor: _blue,
            overlayColor: _blue.withValues(alpha: 0.12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: value1,
            min: 0.1,
            max: 0.9,
            divisions: 8,
            onChanged: (v) => onChanged((v * 10).round() / 10),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scenario = _getTree();
    final paths = _buildPaths(scenario);
    final events = scenario.events;
    final nSecond = events[1].branches.length;

    return ExperimentLayout(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < _scenarioLabels.length; i++)
              GestureDetector(
                onTap: () => setState(() => _scenario = i),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _scenario == i ? _blue : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _scenario == i ? _blue : const Color(0xFFE4E2DA),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _scenarioLabels[i],
                    style: TextStyle(
                      fontSize: 13,
                      color: _scenario == i
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_scenario == 3)
          ExperimentPanel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth <= 560 ? 2 : 3;
                const gap = 12.0;
                final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(
                      width: itemW,
                      child: _sliderBlock(
                        label: expTr('第一次：事件A概率'),
                        value: Text(
                          _p1.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: _blue,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        value1: _p1,
                        onChanged: (v) => setState(() => _p1 = v),
                      ),
                    ),
                    SizedBox(
                      width: itemW,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expTr('第一次：事件B名称'),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'P(B₁)=${(1 - _p1).toStringAsFixed(1)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _teal,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: itemW,
                      child: _sliderBlock(
                        label: expTr('第二次：事件A概率'),
                        value: Text(
                          _p2.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: _blue,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        value1: _p2,
                        onChanged: (v) => setState(() => _p2 = v),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        if (_scenario == 3) const SizedBox(height: 12),
        Container(
          height: 400,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE4E2DA)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return CustomPaint(
                  size: Size(width, 400),
                  painter: _TreePainter(scenario: scenario),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE4E2DA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: const Color(0xFFF7F6F2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: _headCell(expTr('路径'))),
                      Expanded(flex: 2, child: _headCell(expTr('结果'))),
                      Expanded(flex: 2, child: _headCell(expTr('计算'))),
                      Expanded(flex: 2, child: _headCell(expTr('概率'))),
                    ],
                  ),
                ),
                for (var i = 0; i < paths.length; i++)
                  _resultRow(
                    paths[i],
                    _TreePainter.colors[((i ~/ nSecond) %
                        _TreePainter.colors.length)],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color(0xFFE1F5EE),
            borderRadius: BorderRadius.all(Radius.circular(8)),
            border: Border(left: BorderSide(color: _teal, width: 4)),
          ),
          child: Builder(
            builder: (context) {
              final totalCheck = paths.fold<double>(0, (s, p) => s + p.joint);
              return Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: Color(0xFF1A1814),
                  ),
                  children: [
                    TextSpan(text: expTr('树图每条路径的概率 = 路径上各分支概率')),
                    _bold(expTr('相乘')),
                    TextSpan(text: expTr('。所有末端概率之和 = ')),
                    _bold(totalCheck.toStringAsFixed(4)),
                    TextSpan(text: expTr('（应等于1）。\n')),
                    _bold(expTr('规律：独立事件同时发生的概率 = 各自概率的乘积。')),
                    TextSpan(text: expTr('树图帮助我们不遗漏任何可能性！')),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _headCell(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
    );
  }

  Widget _resultRow(_PathData path, Color stripe) {
    const mono = TextStyle(
      fontSize: 13,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: Color(0xFFE4E2DA)),
          left: BorderSide(color: stripe, width: 3),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              path.labels.join(' → '),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Expanded(flex: 2, child: Text(path.labels.join(''), style: mono)),
          Expanded(
            flex: 2,
            child: Text(path.probs.map(_jsNum).join(' × '), style: mono),
          ),
          Expanded(
            flex: 2,
            child: Text(
              path.joint.toStringAsFixed(4),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreePainter extends CustomPainter {
  const _TreePainter({required this.scenario});

  final _Scenario scenario;

  static const _colBlue = Color(0xFF2A5C8F);
  static const _colTeal = Color(0xFF0F6E56);
  static const _colAmber = Color(0xFF854F0B);
  static const _colPurple = Color(0xFF7B3F9E);
  static const colors = [_colBlue, _colTeal, _colAmber, _colPurple];
  static const _ink2 = Color(0xFF6B6860);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 400.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    const marginLeft = 60.0;
    const marginRight = 80.0;
    const marginTop = 40.0;
    const marginBottom = 40.0;
    final plotW = w - marginLeft - marginRight;
    const plotH = h - marginTop - marginBottom;

    final firstBranches = scenario.events[0].branches;
    final nFirst = firstBranches.length;
    final nSecond = scenario.events[1].branches.length;
    final nLeaves = nFirst * nSecond;

    const rootX = 60.0;
    const rootY = 200.0;
    final midX = marginLeft + plotW * 0.45;
    final leafX = marginLeft + plotW;

    final leafYs = <double>[
      for (var i = 0; i < nLeaves; i++) marginTop + plotH * (i + 0.5) / nLeaves,
    ];
    final midYs = <double>[
      for (var i = 0; i < nFirst; i++)
        (leafYs[i * nSecond] + leafYs[i * nSecond + nSecond - 1]) / 2,
    ];

    for (var i = 0; i < nFirst; i++) {
      final b = firstBranches[i];
      final color = colors[i % colors.length];
      canvas.drawLine(
        const Offset(rootX, rootY),
        Offset(midX, midYs[i]),
        Paint()
          ..color = color
          ..strokeWidth = 2.5,
      );
      final mx = (rootX + midX) / 2;
      final my = (rootY + midYs[i]) / 2;
      final angle = math.atan2(midYs[i] - rootY, midX - rootX);
      canvas.save();
      canvas.translate(mx, my);
      canvas.rotate(angle);
      _text(
        canvas,
        '${b.label} (${_jsNum(b.p)})',
        0,
        -4,
        color: color,
        size: 12,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'bottom',
      );
      canvas.restore();
    }

    var leafIdx = 0;
    for (var i1 = 0; i1 < nFirst; i1++) {
      final b1 = firstBranches[i1];
      final color = colors[i1 % colors.length];
      final secondEvents = scenario.customTree
          ? scenario.events.where((e) => e.parentLabel == b1.label).toList()
          : [scenario.events[1]];
      final sec = secondEvents.isNotEmpty
          ? secondEvents.first
          : scenario.events[1];
      for (final b2 in sec.branches) {
        canvas.drawLine(
          Offset(midX, midYs[i1]),
          Offset(leafX, leafYs[leafIdx]),
          Paint()
            ..color = color.withValues(alpha: 0xaa / 255)
            ..strokeWidth = 2,
        );
        final mx = (midX + leafX) / 2;
        final my = (midYs[i1] + leafYs[leafIdx]) / 2;
        final angle = math.atan2(leafYs[leafIdx] - midYs[i1], leafX - midX);
        canvas.save();
        canvas.translate(mx, my);
        canvas.rotate(angle);
        _text(
          canvas,
          '${b2.label} (${_jsNum(b2.p)})',
          0,
          -3,
          color: color,
          size: 12,
          align: TextAlign.center,
          baseline: 'bottom',
        );
        canvas.restore();
        leafIdx++;
      }
    }

    canvas.drawCircle(
      const Offset(rootX, rootY),
      14,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      const Offset(rootX, rootY),
      14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _ink2,
    );
    _text(
      canvas,
      expTr('开始'),
      rootX,
      rootY,
      color: _ink2,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'middle',
    );

    for (var i = 0; i < nFirst; i++) {
      final color = colors[i % colors.length];
      canvas.drawCircle(
        Offset(midX, midYs[i]),
        10,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(midX, midYs[i]),
        10,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = color,
      );
    }

    leafIdx = 0;
    for (var i1 = 0; i1 < nFirst; i1++) {
      final b1 = firstBranches[i1];
      final color = colors[i1 % colors.length];
      final secondEvents = scenario.customTree
          ? scenario.events.where((e) => e.parentLabel == b1.label).toList()
          : [scenario.events[1]];
      final sec = secondEvents.isNotEmpty
          ? secondEvents.first
          : scenario.events[1];
      for (final b2 in sec.branches) {
        final joint = b1.p * b2.p;
        canvas.drawCircle(
          Offset(leafX, leafYs[leafIdx]),
          8,
          Paint()..color = color,
        );
        _text(
          canvas,
          joint.toStringAsFixed(3),
          leafX + 14,
          leafYs[leafIdx],
          color: color,
          size: 13,
          weight: FontWeight.w700,
          align: TextAlign.left,
          baseline: 'middle',
        );
        leafIdx++;
      }
    }

    _text(
      canvas,
      scenario.events[0].name,
      (rootX + midX) / 2,
      marginTop - 6,
      color: _ink2,
      size: 12,
      align: TextAlign.center,
      baseline: 'bottom',
    );
    _text(
      canvas,
      scenario.events[1].name,
      (midX + leafX) / 2,
      marginTop - 6,
      color: _ink2,
      size: 12,
      align: TextAlign.center,
      baseline: 'bottom',
    );
    _text(
      canvas,
      expTr('结果概率'),
      leafX + 40,
      marginTop - 6,
      color: _ink2,
      size: 12,
      align: TextAlign.center,
      baseline: 'bottom',
    );
  }

  static String _jsNum(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toString();
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.center,
    String baseline = 'alphabetic',
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    double dx;
    if (align == TextAlign.center) {
      dx = x - painter.width / 2;
    } else if (align == TextAlign.right) {
      dx = x - painter.width;
    } else {
      dx = x;
    }
    final dy = baseline == 'top'
        ? y
        : baseline == 'middle'
        ? y - painter.height / 2
        : baseline == 'bottom'
        ? y - painter.height
        : y;
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _TreePainter oldDelegate) =>
      oldDelegate.scenario != scenario ||
      oldDelegate.scenario.name != scenario.name ||
      oldDelegate.scenario.events != scenario.events ||
      oldDelegate.scenario.events[0].branches != scenario.events[0].branches ||
      oldDelegate.scenario.events[1].branches != scenario.events[1].branches;
}
