import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 方差与波动（初中 · 统计 · 比较）。
class Junior17VarianceFluctuation extends StatefulWidget {
  const Junior17VarianceFluctuation({super.key});

  @override
  State<Junior17VarianceFluctuation> createState() =>
      _Junior17VarianceFluctuationState();
}

class _Junior17VarianceFluctuationState
    extends State<Junior17VarianceFluctuation> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink2 = Color(0xFF6B6860);

  final math.Random _rng = math.Random();
  List<int> _data = [60, 70, 55, 80, 65, 75, 58, 72];
  int _dragging = -1;

  ({double mean, double variance, double std, double range}) get _stats {
    final n = _data.length;
    final mean = _data.reduce((a, b) => a + b) / n;
    final variance =
        _data.fold<double>(0, (s, v) => s + math.pow(v - mean, 2).toDouble()) /
        n;
    final std = math.sqrt(variance);
    final range = (_data.reduce(math.max) - _data.reduce(math.min)).toDouble();
    return (mean: mean, variance: variance, std: std, range: range);
  }

  void _loadPreset(String name) {
    late final List<int> next;
    switch (name) {
      case 'equal':
        next = List.filled(8, 65);
      case 'spread':
        next = [10, 20, 80, 90, 15, 85, 25, 75];
      case 'cluster':
        next = [62, 64, 65, 66, 63, 65, 64, 63];
      case 'outlier':
        next = [60, 62, 63, 61, 65, 64, 62, 5];
      default:
        next = [
          for (var i = 0; i < 8; i++) (20 + _rng.nextDouble() * 70).round(),
        ];
    }
    setState(() => _data = next);
  }

  static double _dataToY(double v) => 20 + (100 - v) / 100 * 270;

  static double _yToData(double py) {
    final v = 100 - (py - 20) / 270 * 100;
    return math.max(0, math.min(100, v));
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _buildFeedback({
    required double mean,
    required double variance,
    required double std,
  }) {
    final devsq = _data
        .map((v) => math.pow(v - mean, 2).toDouble().toStringAsFixed(1))
        .join(' + ');
    final isLarge = variance > 200;
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 14,
          height: 1.7,
          color: Color(0xFF1A1814),
        ),
        children: [
          TextSpan(text: expTrf('均值 x̄ = {0}，方差 = ', [mean.toStringAsFixed(1)])),
          _bold('Σ(xᵢ-x̄)²/n'),
          TextSpan(
            text:
                expTrf(' = ({0}) / 8 = {1}。\n标准差 σ = √方差 = ', [devsq, variance.toStringAsFixed(1)]),
          ),
          _bold(std.toStringAsFixed(2)),
          TextSpan(text: expTr('（与原数据单位相同，更直观）。方差越大，数据波动越')),
          _bold(isLarge ? expTr('大') : expTr('小')),
          TextSpan(text: isLarge ? expTr('（离散）。') : expTr('（集中）。')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _stats;
    final dataView = List<int>.unmodifiable(_data);

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatBox(
                label: expTr('均值 x̄'),
                value: s.mean.toStringAsFixed(1),
                color: _blue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatBox(
                label: expTr('方差 s²'),
                value: s.variance.toStringAsFixed(1),
                color: _amber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatBox(
                label: expTr('标准差 s'),
                value: s.std.toStringAsFixed(2),
                color: _teal,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatBox(
                label: expTr('极差'),
                value: s.range.toStringAsFixed(0),
                color: _ink2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 320,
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
                const height = 320.0;
                const marginLeft = 44.0;
                const marginRight = 16.0;
                final plotW = width - marginLeft - marginRight;
                final xStep = plotW / 9;
                return MouseRegion(
                  cursor: _dragging >= 0
                      ? SystemMouseCursors.grabbing
                      : SystemMouseCursors.basic,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) {
                      final px = e.localPosition.dx;
                      final py = e.localPosition.dy;
                      for (var i = 0; i < _data.length; i++) {
                        final x = marginLeft + (i + 1) * xStep;
                        final y = _dataToY(_data[i].toDouble());
                        if (math.sqrt(
                              math.pow(px - x, 2) + math.pow(py - y, 2),
                            ) <
                            16) {
                          _dragging = i;
                        }
                      }
                    },
                    onPointerMove: (e) {
                      if (_dragging < 0) return;
                      final py = e.localPosition.dy;
                      final v = _yToData(py).round();
                      setState(() {
                        _data = [
                          for (var i = 0; i < _data.length; i++)
                            if (i == _dragging) v else _data[i],
                        ];
                      });
                    },
                    onPointerUp: (_) {
                      if (_dragging < 0) return;
                      setState(() => _dragging = -1);
                    },
                    onPointerCancel: (_) {
                      if (_dragging < 0) return;
                      setState(() => _dragging = -1);
                    },
                    child: CustomPaint(
                      size: Size(width, height),
                      painter: _VariancePainter(
                        data: dataView,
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
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final item in [
              ('equal', expTr('所有相等（方差=0）')),
              ('spread', expTr('极端分散')),
              ('cluster', expTr('紧密聚集')),
              ('outlier', expTr('含异常值')),
              ('random', expTr('随机数据')),
            ])
              GestureDetector(
                onTap: () => _loadPreset(item.$1),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFE4E2DA),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color(0xFFE1F5EE),
            borderRadius: BorderRadius.all(Radius.circular(8)),
            border: Border(left: BorderSide(color: _teal, width: 4)),
          ),
          child: _buildFeedback(mean: s.mean, variance: s.variance, std: s.std),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E2DA)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VariancePainter extends CustomPainter {
  const _VariancePainter({required this.data, required this.dragging});

  final List<int> data;
  final int dragging;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _amber = Color(0xFF854F0B);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);

  static double _dataToY(double v) => 20 + (100 - v) / 100 * 270;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    const marginLeft = 44.0;
    const marginRight = 16.0;
    final plotW = w - marginLeft - marginRight;
    final mean = data.reduce((a, b) => a + b) / data.length;
    final variance =
        data.fold<double>(0, (s, v) => s + math.pow(v - mean, 2).toDouble()) /
        data.length;
    final std = math.sqrt(variance);
    final xStep = plotW / 9;

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 0.5;
    for (var v = 0; v <= 100; v += 20) {
      final y = _dataToY(v.toDouble());
      canvas.drawLine(
        Offset(marginLeft, y),
        Offset(marginLeft + plotW, y),
        gridPaint,
      );
      _text(
        canvas,
        '$v',
        marginLeft - 4,
        y,
        color: _ink3,
        size: 10,
        align: TextAlign.right,
        baseline: 'middle',
      );
    }

    final meanY = _dataToY(mean);
    _dashedLine(
      canvas,
      Offset(marginLeft, meanY),
      Offset(marginLeft + plotW, meanY),
      Paint()
        ..color = _blue
        ..strokeWidth = 2,
      8,
      4,
    );
    _text(
      canvas,
      expTrf('均值 x̄={0}', [mean.toStringAsFixed(1)]),
      marginLeft + 4,
      meanY - 3,
      color: _blue,
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'bottom',
    );

    final sigmaTopY = _dataToY(mean + std);
    final sigmaBotY = _dataToY(mean - std);
    final top = math.min(sigmaTopY, sigmaBotY);
    final bottom = math.max(sigmaTopY, sigmaBotY);
    canvas.drawRect(
      Rect.fromLTRB(marginLeft, top, marginLeft + plotW, bottom),
      Paint()..color = _blueL.withValues(alpha: 0x66 / 255),
    );
    final sigmaPaint = Paint()
      ..color = _blue.withValues(alpha: 0x44 / 255)
      ..strokeWidth = 1;
    _dashedLine(
      canvas,
      Offset(marginLeft, sigmaTopY),
      Offset(marginLeft + plotW, sigmaTopY),
      sigmaPaint,
      3,
      3,
    );
    _dashedLine(
      canvas,
      Offset(marginLeft, sigmaBotY),
      Offset(marginLeft + plotW, sigmaBotY),
      sigmaPaint,
      3,
      3,
    );
    _text(
      canvas,
      '±σ',
      marginLeft + plotW - 24,
      sigmaTopY + 3,
      color: _blue.withValues(alpha: 0x66 / 255),
      size: 11,
      align: TextAlign.left,
      baseline: 'top',
    );

    for (var i = 0; i < data.length; i++) {
      final v = data[i].toDouble();
      final x = marginLeft + (i + 1) * xStep;
      final y = _dataToY(v);
      final dev = v - mean;
      _dashedLine(
        canvas,
        Offset(x, y),
        Offset(x, meanY),
        Paint()
          ..color = _amber.withValues(alpha: 0x99 / 255)
          ..strokeWidth = 1.5,
        3,
        2,
      );
      _text(
        canvas,
        '${dev > 0 ? '+' : ''}${dev.toStringAsFixed(1)}',
        x,
        dev > 0 ? y - 2 : y + 2,
        color: _amber,
        size: 10,
        align: TextAlign.center,
        baseline: dev > 0 ? 'bottom' : 'top',
      );
    }

    final linePath = Path();
    for (var i = 0; i < data.length; i++) {
      final x = marginLeft + (i + 1) * xStep;
      final y = _dataToY(data[i].toDouble());
      if (i == 0) {
        linePath.moveTo(x, y);
      } else {
        linePath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _blue.withValues(alpha: 0x66 / 255),
    );

    for (var i = 0; i < data.length; i++) {
      final v = data[i].toDouble();
      final x = marginLeft + (i + 1) * xStep;
      final y = _dataToY(v);
      canvas.drawCircle(
        Offset(x, y),
        9,
        Paint()..color = i == dragging ? _amber : _blue,
      );
      _text(
        canvas,
        '${i + 1}',
        x,
        y,
        color: Colors.white,
        size: 10,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
      _text(
        canvas,
        v.toStringAsFixed(0),
        x,
        y - 12,
        color: _ink2,
        size: 11,
        align: TextAlign.center,
        baseline: 'bottom',
      );
    }
  }

  void _dashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint,
    double dash,
    double gap,
  ) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len <= 0) return;
    var t = 0.0;
    while (t < len) {
      final t2 = math.min(t + dash, len);
      canvas.drawLine(
        Offset(p1.dx + dx / len * t, p1.dy + dy / len * t),
        Offset(p1.dx + dx / len * t2, p1.dy + dy / len * t2),
        paint,
      );
      t += dash + gap;
    }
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
  bool shouldRepaint(covariant _VariancePainter oldDelegate) =>
      oldDelegate.dragging != dragging || !identical(oldDelegate.data, data);
}
