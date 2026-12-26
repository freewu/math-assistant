import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 三角函数参数变化实验室（高中 · 三角函数 · 变换）。
class Senior03TrigParameterLab extends StatefulWidget {
  const Senior03TrigParameterLab({super.key});

  @override
  State<Senior03TrigParameterLab> createState() =>
      _Senior03TrigParameterLabState();
}

String _jsNum(double v) {
  if (v == 0) return '0';
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toString();
}

String _phiStr(int steps) {
  switch (steps) {
    case 0:
      return '0';
    case 1:
      return 'π/2';
    case -1:
      return '-π/2';
    case 2:
      return 'π';
    case -2:
      return '-π';
    case 3:
      return '3π/2';
    default:
      return '-3π/2';
  }
}

class _Senior03TrigParameterLabState extends State<Senior03TrigParameterLab> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  double _a = 2;
  double _omega = 1;
  int _phiSteps = 0;
  double _b = 0;
  bool _showRef = true;
  bool _showGrid = true;

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _slider({
    required String label,
    required String valueText,
    required Color valueColor,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: _ink2)),
        const SizedBox(height: 4),
        Text(
          valueText,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: _blue,
            inactiveTrackColor: _blue.withValues(alpha: 0.2),
            thumbColor: _blue,
            overlayColor: _blue.withValues(alpha: 0.12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _checkItem(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: value,
            onChanged: (v) => onChanged(v ?? false),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            activeColor: _blue,
            side: const BorderSide(color: _ink2, width: 1.5),
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () => onChanged(!value),
          behavior: HitTestBehavior.opaque,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: _ink2),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 17,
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

  Widget _feedback(double period) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: const Color(0xFFE1F5EE),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(width: 4, child: ColoredBox(color: _teal)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: Color(0xFF1A1814),
                      ),
                      children: [
                        _bold('A = ${_jsNum(_a)}'),
                        TextSpan(text: expTr('：振幅，波峰到中线的距离（越大波越高）。\n')),
                        _bold('ω = ${_jsNum(_omega)}'),
                        TextSpan(text: expTr('：角频率，周期 T = 2π/ω = ')),
                        _bold(period.toStringAsFixed(3)),
                        TextSpan(text: expTr('（越大波越密）。\n')),
                        _bold('φ = ${_phiStr(_phiSteps)}'),
                        TextSpan(
                          text: expTr('：初相，图像向左平移 φ/ω（φ>0 左移，φ<0 右移）。\n'),
                        ),
                        _bold('b = ${_jsNum(_b)}'),
                        TextSpan(text: expTr('：中线，整体上下平移。四个参数相互独立，各司其职。')),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phi = _phiSteps * (math.pi / 2);
    final period = 2 * math.pi / _omega;
    final phiLabel = _phiStr(_phiSteps);
    final statPeriod = period < 0.1
        ? '≈0'
        : '${(period / math.pi).toStringAsFixed(2)}π';

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(child: _statBox(expTr('振幅 A'), _a.toStringAsFixed(1), _blue)),
            const SizedBox(width: 8),
            Expanded(child: _statBox(expTr('周期 T'), statPeriod, _teal)),
            const SizedBox(width: 8),
            Expanded(child: _statBox(expTr('初相 φ'), phiLabel, _amber)),
            const SizedBox(width: 8),
            Expanded(child: _statBox(expTr('中线 b'), _b.toStringAsFixed(1), _ink2)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 320,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return CustomPaint(
                  size: Size(constraints.maxWidth, 320),
                  painter: _TrigPainter(
                    a: _a,
                    omega: _omega,
                    phi: phi,
                    phiSteps: _phiSteps,
                    b: _b,
                    showRef: _showRef,
                    showGrid: _showGrid,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth > 500;
              final fields = [
                _slider(
                  label: expTr('A 振幅（波峰高度）'),
                  valueText: _a.toStringAsFixed(1),
                  valueColor: _blue,
                  value: _a,
                  min: 0.5,
                  max: 3,
                  divisions: 5,
                  onChanged: (v) => setState(() => _a = (v * 2).round() / 2),
                ),
                _slider(
                  label: expTr('ω 角频率（影响周期）'),
                  valueText: _omega.toStringAsFixed(1),
                  valueColor: _teal,
                  value: _omega,
                  min: 0.5,
                  max: 3,
                  divisions: 5,
                  onChanged: (v) =>
                      setState(() => _omega = (v * 2).round() / 2),
                ),
                _slider(
                  label: expTr('φ 初相（水平移动）'),
                  valueText: phiLabel,
                  valueColor: _amber,
                  value: _phiSteps.toDouble(),
                  min: -3,
                  max: 3,
                  divisions: 6,
                  onChanged: (v) => setState(() => _phiSteps = v.round()),
                ),
                _slider(
                  label: expTr('b 中线（上下平移）'),
                  valueText: _b.toStringAsFixed(1),
                  valueColor: _ink2,
                  value: _b,
                  min: -2,
                  max: 2,
                  divisions: 8,
                  onChanged: (v) => setState(() => _b = (v * 2).round() / 2),
                ),
              ];
              if (!twoCols) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < fields.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
                      fields[i],
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: fields[0]),
                      const SizedBox(width: 14),
                      Expanded(child: fields[1]),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: fields[2]),
                      const SizedBox(width: 14),
                      Expanded(child: fields[3]),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _checkItem(
                expTr('显示参考 sin(x)'),
                _showRef,
                (v) => setState(() => _showRef = v),
              ),
              _checkItem(
                expTr('显示网格'),
                _showGrid,
                (v) => setState(() => _showGrid = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _feedback(period),
      ],
    );
  }
}

class _TrigPainter extends CustomPainter {
  const _TrigPainter({
    required this.a,
    required this.omega,
    required this.phi,
    required this.phiSteps,
    required this.b,
    required this.showRef,
    required this.showGrid,
  });

  final double a;
  final double omega;
  final double phi;
  final int phiSteps;
  final double b;
  final bool showRef;
  final bool showGrid;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _ink3 = Color(0xFFA8A69F);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 320.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    const ml = 44.0;
    const mr = 20.0;
    const mt = 16.0;
    const mb = 36.0;
    final plotW = w - ml - mr;
    const plotH = h - mt - mb;
    const xRange = 2 * math.pi * 2;
    const yRange = 3.5;
    double xToP(double x) => ml + (x + xRange / 2) / xRange * plotW;
    double yToP(double y) => mt + (yRange - y) / (2 * yRange) * plotH;

    if (showGrid) {
      final gridPaint = Paint()
        ..color = _border
        ..strokeWidth = 0.5;
      for (var k = -4; k <= 4; k++) {
        final y = yToP(k.toDouble());
        canvas.drawLine(Offset(ml, y), Offset(ml + plotW, y), gridPaint);
      }
      for (var k = -2; k <= 2; k++) {
        final x = xToP(k * math.pi);
        canvas.drawLine(Offset(x, mt), Offset(x, mt + plotH), gridPaint);
        final label = k == 0
            ? '0'
            : k == 1
            ? 'π'
            : k == -1
            ? '-π'
            : '$kπ';
        _text(
          canvas,
          label,
          x,
          mt + plotH + 2,
          color: _ink3,
          size: 10,
          align: TextAlign.center,
          baseline: 'top',
        );
      }
    }

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(ml, yToP(0)),
      Offset(ml + plotW, yToP(0)),
      axisPaint,
    );
    canvas.drawLine(
      Offset(xToP(0), mt),
      Offset(xToP(0), mt + plotH),
      axisPaint,
    );
    for (var k = -3; k <= 3; k++) {
      if (k != 0) {
        _text(
          canvas,
          '$k',
          ml - 3,
          yToP(k.toDouble()),
          color: _ink2,
          size: 11,
          align: TextAlign.right,
          baseline: 'middle',
        );
      }
    }

    if (showRef) {
      final path = Path();
      var first = true;
      for (var px = 0.0; px <= plotW; px += 2) {
        final x = (px / plotW) * xRange - xRange / 2;
        final y = math.sin(x);
        if (y.abs() > yRange * 1.5) {
          first = true;
          continue;
        }
        if (first) {
          path.moveTo(ml + px, yToP(y));
          first = false;
        } else {
          path.lineTo(ml + px, yToP(y));
        }
      }
      final refPaint = Paint()
        ..color = _ink3
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      _dashedPath(canvas, path, refPaint, 4, 3);
      _text(
        canvas,
        'sin(x)',
        xToP(-xRange / 2 + 0.1),
        yToP(1) - 2,
        color: _ink3,
        size: 11,
        align: TextAlign.left,
        baseline: 'top',
      );
    }

    if (b != 0) {
      final linePaint = Paint()
        ..color = _ink2
        ..strokeWidth = 1;
      _dashedLine(
        canvas,
        Offset(ml, yToP(b)),
        Offset(ml + plotW, yToP(b)),
        linePaint,
        6,
        4,
      );
      _text(
        canvas,
        'b=${_jsNum(b)}',
        ml - 3,
        yToP(b),
        color: _ink2,
        size: 11,
        align: TextAlign.right,
        baseline: 'middle',
      );
    }

    final ampPaint = Paint()
      ..color = _blue.withValues(alpha: 0x66 / 255)
      ..strokeWidth = 1;
    _dashedLine(
      canvas,
      Offset(ml, yToP(b + a)),
      Offset(ml + plotW, yToP(b + a)),
      ampPaint,
      3,
      3,
    );
    _dashedLine(
      canvas,
      Offset(ml, yToP(b - a)),
      Offset(ml + plotW, yToP(b - a)),
      ampPaint,
      3,
      3,
    );

    final pMax = yToP(b + a);
    final pMin = yToP(b - a);
    final pMid = yToP(b);
    final bracketPaint = Paint()
      ..color = _blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final bracket = Path()
      ..moveTo(ml + 4, pMax)
      ..lineTo(ml + 10, pMax)
      ..lineTo(ml + 10, pMin)
      ..lineTo(ml + 4, pMin);
    canvas.drawPath(bracket, bracketPaint);
    _text(
      canvas,
      'A=${_jsNum(a)}',
      ml + 12,
      pMid,
      color: _blue,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );

    final curve = Path();
    var first = true;
    for (var px = 0.0; px <= plotW; px += 2) {
      final x = (px / plotW) * xRange - xRange / 2;
      final y = a * math.sin(omega * x + phi) + b;
      if (y.abs() > yRange * 1.5) {
        first = true;
        continue;
      }
      if (first) {
        curve.moveTo(ml + px, yToP(y));
        first = false;
      } else {
        curve.lineTo(ml + px, yToP(y));
      }
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = _blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    final period = 2 * math.pi / omega;
    final x1 = (-phi) / omega;
    final x2 = x1 + period;
    if (x1.abs() < xRange / 2 && x2.abs() < xRange / 2) {
      final px1 = xToP(x1);
      final px2 = xToP(x2);
      final arY = yToP(b) - 14;
      final periodPaint = Paint()
        ..color = _teal
        ..strokeWidth = 2;
      canvas.drawLine(Offset(px1, arY), Offset(px2, arY), periodPaint);
      final leftArrow = Path()
        ..moveTo(px1, arY)
        ..lineTo(px1 + 6, arY - 3)
        ..lineTo(px1 + 6, arY + 3)
        ..close();
      canvas.drawPath(leftArrow, Paint()..color = _teal);
      final rightArrow = Path()
        ..moveTo(px2, arY)
        ..lineTo(px2 - 6, arY - 3)
        ..lineTo(px2 - 6, arY + 3)
        ..close();
      canvas.drawPath(rightArrow, Paint()..color = _teal);
      _text(
        canvas,
        'T=${period.toStringAsFixed(2)}',
        (px1 + px2) / 2,
        arY - 1,
        color: _teal,
        size: 11,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'bottom',
      );
    }

    final omStr = omega == 1 ? '' : omega.toStringAsFixed(1);
    final phiSign = phiSteps > 0
        ? '+'
        : phiSteps < 0
        ? ''
        : ' ';
    final bSign = b > 0
        ? '+'
        : b < 0
        ? ''
        : ' ';
    final formula =
        'y = ${_jsNum(a)}·sin(${omStr}x${phiSteps != 0 ? phiSign + _phiStr(phiSteps) : ''})${b != 0 ? bSign + _jsNum(b) : ''}';
    _text(
      canvas,
      formula,
      ml + 4,
      mt + 4,
      color: _blue,
      size: 13,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'top',
    );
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

  void _dashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dash + gap;
      }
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
  bool shouldRepaint(covariant _TrigPainter oldDelegate) =>
      oldDelegate.a != a ||
      oldDelegate.omega != omega ||
      oldDelegate.phi != phi ||
      oldDelegate.phiSteps != phiSteps ||
      oldDelegate.b != b ||
      oldDelegate.showRef != showRef ||
      oldDelegate.showGrid != showGrid;
}
