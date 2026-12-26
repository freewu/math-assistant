import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 条形图生成器（小学 · 统计与图表 · 比较）。
class Primary18BarChartGenerator extends StatefulWidget {
  const Primary18BarChartGenerator({super.key});

  @override
  State<Primary18BarChartGenerator> createState() =>
      _Primary18BarChartGeneratorState();
}

class _Primary18BarChartGeneratorState
    extends State<Primary18BarChartGenerator> {
  static final _presets =
      <String, ({List<String> labels, List<int> values, String title})>{
        'fruit': (
          labels: [expTr('苹果'), expTr('香蕉'), expTr('橙子'), expTr('葡萄'), expTr('草莓')],
          values: [12, 8, 15, 6, 10],
          title: expTr('水果销售量（个）'),
        ),
        'score': (
          labels: [expTr('语文'), expTr('数学'), expTr('英语'), expTr('科学'), expTr('美术')],
          values: [88, 95, 82, 90, 78],
          title: expTr('各科测试成绩（分）'),
        ),
        'weather': (
          labels: [expTr('周一'), expTr('周二'), expTr('周三'), expTr('周四'), expTr('周五')],
          values: [18, 22, 25, 20, 16],
          title: expTr('本周气温（℃）'),
        ),
        'hobby': (
          labels: [expTr('画画'), expTr('唱歌'), expTr('跑步'), expTr('读书'), expTr('游戏')],
          values: [5, 8, 12, 7, 15],
          title: expTr('同学兴趣人数'),
        ),
      };

  List<String> _labels = [];
  List<int> _values = [];
  String _title = '';
  List<TextEditingController> _controllers = [];
  int? _dragging;
  double _dragStartY = 0;
  int _dragStartVal = 0;

  @override
  void initState() {
    super.initState();
    final p = _presets['fruit']!;
    _labels = List.of(p.labels);
    _values = List.of(p.values);
    _title = p.title;
    _controllers = [for (final v in _values) TextEditingController(text: '$v')];
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _loadPreset(String key) {
    final p = _presets[key]!;
    final old = _controllers;
    final fresh = [for (final v in p.values) TextEditingController(text: '$v')];
    setState(() {
      _labels = List.of(p.labels);
      _values = List.of(p.values);
      _title = p.title;
      _controllers = fresh;
      _dragging = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in old) {
        c.dispose();
      }
    });
  }

  void _onInput(int i, String raw) {
    final parsed = double.tryParse(raw) ?? 0;
    setState(() {
      _values[i] = math.max(0, math.min(200, parsed)).round();
    });
  }

  String get _feedback {
    if (_values.isEmpty) return '';
    var maxVal = _values.first;
    var minVal = _values.first;
    var maxIdx = 0;
    var minIdx = 0;
    var sum = 0;
    for (var i = 0; i < _values.length; i++) {
      final v = _values[i];
      sum += v;
      if (v > maxVal) {
        maxVal = v;
        maxIdx = i;
      }
      if (v < minVal) {
        minVal = v;
        minIdx = i;
      }
    }
    return expTrf('最多：{0}（{1}），最少：{2}（{3}），总计：{4}。\n条形越高代表数量越多，条形的高度由数据决定。通过比较条形的长短，可以一眼看出各类别的大小关系。', [_labels[maxIdx], maxVal, _labels[minIdx], minVal, sum]);
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expTr('数据输入（修改数字，图表同步更新）'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 8.0;
                  final w = constraints.maxWidth;
                  final cols = math.max(1, ((w + gap) / (110 + gap)).floor());
                  final cellW = (w - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (var i = 0; i < _labels.length; i++)
                        SizedBox(
                          width: cellW,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _labels[i],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _controllers[i],
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warning,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.outline,
                                      width: 2,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.warning,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                onChanged: (v) => _onInput(i, v),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expTr('场景预设'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _PresetButton(
                    label: expTr('🍎水果销售'),
                    onTap: () => _loadPreset('fruit'),
                  ),
                  _PresetButton(
                    label: expTr('📝各科成绩'),
                    onTap: () => _loadPreset('score'),
                  ),
                  _PresetButton(
                    label: expTr('🌤每日气温'),
                    onTap: () => _loadPreset('weather'),
                  ),
                  _PresetButton(
                    label: expTr('🎮兴趣爱好'),
                    onTap: () => _loadPreset('hobby'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final canvasW = constraints.maxWidth;
                void onDown(Offset local) {
                  final n = _values.length;
                  final cw = canvasW - 40 - 16;
                  for (var i = 0; i < n; i++) {
                    final gap = cw / n * 0.4;
                    final x = 40 + i * (cw / n) + gap / 2;
                    final barW = cw / n * 0.6;
                    if (local.dx >= x && local.dx <= x + barW) {
                      setState(() {
                        _dragging = i;
                        _dragStartY = local.dy;
                        _dragStartVal = _values[i];
                      });
                      break;
                    }
                  }
                }

                void onMove(Offset local) {
                  if (_dragging == null) return;
                  final idx = _dragging!;
                  final dy = _dragStartY - local.dy;
                  const ch = 280.0 - 28 - 40;
                  var maxVal = 1;
                  for (var i = 0; i < _values.length; i++) {
                    final v = i == idx ? _dragStartVal : _values[i];
                    if (v > maxVal) maxVal = v;
                  }
                  final newVal = math.max(
                    0,
                    math.min(200, (_dragStartVal + dy / ch * maxVal).round()),
                  );
                  setState(() {
                    _values[idx] = newVal;
                    _controllers[idx].text = '$newVal';
                  });
                }

                return Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) => onDown(e.localPosition),
                  onPointerMove: (e) => onMove(e.localPosition),
                  onPointerUp: (_) => setState(() => _dragging = null),
                  onPointerCancel: (_) => setState(() => _dragging = null),
                  child: SizedBox(
                    height: 280,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _BarChartPainter(
                        title: _title,
                        labels: _labels,
                        values: _values,
                        dragging: _dragging,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedback),
      ],
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outline, width: 2),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.title,
    required this.labels,
    required this.values,
    required this.dragging,
  });

  final String title;
  final List<String> labels;
  final List<int> values;
  final int? dragging;

  static const _colors = [
    Color(0xFFC06000),
    Color(0xFF1A5CB5),
    Color(0xFF0A7A50),
    Color(0xFF854F0B),
    Color(0xFF7B3F9E),
    Color(0xFFDC2626),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 280.0;
    const padL = 40.0;
    const padR = 16.0;
    const padT = 28.0;
    const padB = 40.0;
    final cw = w - padL - padR;
    final ch = h - padT - padB;
    final n = values.length;
    if (n == 0) return;
    var maxVal = 1;
    for (final v in values) {
      if (v > maxVal) maxVal = v;
    }
    final barW = cw / n * 0.6;
    final gap = cw / n * 0.4;

    // 网格线
    const steps = 5;
    final gridPaint = Paint()
      ..color = const Color(0xFFF0D8B0)
      ..strokeWidth = 1;
    for (var i = 0; i <= steps; i++) {
      final y = padT + ch - (i / steps) * ch;
      canvas.drawLine(Offset(padL, y), Offset(w - padR, y), gridPaint);
      final v = ((i / steps) * maxVal).round();
      _text(
        canvas,
        '$v',
        padL - 4,
        y,
        color: const Color(0xFF7A5A30),
        size: 10,
        align: TextAlign.right,
        middle: true,
      );
    }

    // 条形
    for (var i = 0; i < n; i++) {
      final val = values[i];
      final x = padL + i * (cw / n) + gap / 2;
      final barH = (val / maxVal) * ch;
      final y = padT + ch - barH;
      canvas.drawRect(
        Rect.fromLTWH(x, y, barW, barH),
        Paint()..color = _colors[i % _colors.length],
      );
      if (dragging == i) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, barW, barH),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xFF2A1A00),
        );
      }
      _text(
        canvas,
        '$val',
        x + barW / 2,
        y - 3,
        color: const Color(0xFF2A1A00),
        size: 12,
        bold: true,
        bottom: true,
      );
      _text(
        canvas,
        labels[i],
        x + barW / 2,
        padT + ch + 5,
        color: const Color(0xFF7A5A30),
        size: 12,
      );
    }

    // 坐标轴
    final axisPaint = Paint()
      ..color = const Color(0xFF2A1A00)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(padL, padT), Offset(padL, padT + ch), axisPaint);
    canvas.drawLine(
      Offset(padL, padT + ch),
      Offset(w - padR, padT + ch),
      axisPaint,
    );

    // 标题
    _text(
      canvas,
      title,
      w / 2,
      6,
      color: const Color(0xFF2A1A00),
      size: 13,
      bold: true,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    bool bold = false,
    bool middle = false,
    bool bottom = false,
    TextAlign align = TextAlign.center,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (align) {
      TextAlign.center => x - painter.width / 2,
      TextAlign.right => x - painter.width,
      _ => x,
    };
    final dy = middle
        ? y - painter.height / 2
        : (bottom ? y - painter.height : y);
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    if (oldDelegate.title != title || oldDelegate.dragging != dragging) {
      return true;
    }
    if (oldDelegate.labels.length != labels.length ||
        oldDelegate.values.length != values.length) {
      return true;
    }
    for (var i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i] ||
          oldDelegate.labels[i] != labels[i]) {
        return true;
      }
    }
    return false;
  }
}
