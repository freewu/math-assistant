import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 一元二次不等式图像解题器（高中 · 不等式 · 变换）。
class Senior01QuadraticInequality extends StatefulWidget {
  const Senior01QuadraticInequality({super.key});

  @override
  State<Senior01QuadraticInequality> createState() =>
      _Senior01QuadraticInequalityState();
}

class _QuadSolution {
  const _QuadSolution(this.delta, this.roots);

  final double delta;
  final List<double> roots;
}

class _SolutionResult {
  const _SolutionResult(this.type, this.text);

  final String type;
  final String text;
}

_QuadSolution _solveQuadratic(double a, double b, double c) {
  final delta = b * b - 4 * a * c;
  if (delta < 0) return _QuadSolution(delta, const []);
  if (delta.abs() < 1e-9) return _QuadSolution(0, [-b / (2 * a)]);
  final sq = math.sqrt(delta);
  final r1 = (-b - sq) / (2 * a);
  final r2 = (-b + sq) / (2 * a);
  return _QuadSolution(delta, [math.min(r1, r2), math.max(r1, r2)]);
}

_SolutionResult _getSolution(double a, double b, double c, String op) {
  final quad = _solveQuadratic(a, b, c);
  final delta = quad.delta;
  final roots = quad.roots;
  final incl = op.contains('=');
  final gt = op.startsWith('>');

  if (delta < 0) {
    final fSign = a > 0 ? 1 : -1;
    if ((gt && fSign > 0) || (!gt && fSign < 0)) {
      return _SolutionResult('all', expTr('(-∞, +∞)（全体实数）'));
    }
    return _SolutionResult('empty', expTr('∅（空集）'));
  }
  if (delta.abs() < 1e-9) {
    final x0 = roots[0];
    final xs = x0.toStringAsFixed(2);
    if (gt) {
      return _SolutionResult('point_excl', expTrf('x ≠ {0}（即 (-∞,{1}) ∪ ({2},+∞)）', [xs, xs, xs]));
    }
    if (incl && !gt) {
      return _SolutionResult('point', 'x = $xs');
    }
    if (!incl && !gt) {
      return _SolutionResult('empty', expTr('∅（空集）'));
    }
    return _SolutionResult('all', expTr('(-∞, +∞)（全体实数）'));
  }
  final x1 = roots[0].toStringAsFixed(2);
  final x2 = roots[1].toStringAsFixed(2);
  final outerText = expTrf('x < {0} 或 x > {1}{2}', [x1, x2, incl ? expTr('（含端点）') : '']);
  final innerText = '${incl ? '[' : '('}$x1, $x2${incl ? ']' : ')'}';
  if (a > 0) {
    if (gt) return _SolutionResult('outer', outerText);
    return _SolutionResult('inner', innerText);
  }
  if (!gt) return _SolutionResult('outer', outerText);
  return _SolutionResult('inner', innerText);
}

String _jsNum(double v) {
  if (v == 0) return '0';
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toString();
}

class _Senior01QuadraticInequalityState
    extends State<Senior01QuadraticInequality> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);

  static const _opLabels = [
    ('>0', 'ax²+bx+c > 0'),
    ('≥0', 'ax²+bx+c ≥ 0'),
    ('<0', 'ax²+bx+c < 0'),
    ('≤0', 'ax²+bx+c ≤ 0'),
  ];

  double _rawA = 1;
  double _b = -3;
  double _c = 2;
  String _op = '>0';

  double get _a => _rawA.abs() < 0.1 ? (_rawA >= 0 ? 0.5 : -0.5) : _rawA;

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _sliderBox({
    required String label,
    required String valueText,
    required double sliderValue,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E2DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valueText,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _blue,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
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
              value: sliderValue,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedback(double a, double b, double c, double delta) {
    const style = TextStyle(
      fontSize: 14,
      height: 1.7,
      color: Color(0xFF1A1814),
    );
    final List<InlineSpan> spans;
    if (delta < 0 && a > 0) {
      spans = [
        TextSpan(text: expTr('Δ < 0 且 a > 0：抛物线')),
        _bold(expTr('整体在 x 轴上方')),
        TextSpan(text: expTr('，f(x) > 0 对所有 x 成立，f(x) < 0 无解。')),
      ];
    } else if (delta < 0 && a < 0) {
      spans = [
        TextSpan(text: expTr('Δ < 0 且 a < 0：抛物线')),
        _bold(expTr('整体在 x 轴下方')),
        TextSpan(text: expTr('，f(x) < 0 对所有 x 成立，f(x) > 0 无解。')),
      ];
    } else if (delta.abs() < 1e-9) {
      spans = [
        TextSpan(text: expTr('Δ = 0：抛物线与 x 轴')),
        _bold(expTr('相切')),
        TextSpan(text: expTr('（只有一个根），f(x) ≥ 0 或 ≤ 0 时端点要区别对待。')),
      ];
    } else if (a > 0) {
      final opStr = _op
          .replaceAll('>0', '> 0')
          .replaceAll('≥0', '≥ 0')
          .replaceAll('<0', '< 0')
          .replaceAll('≤0', '≤ 0');
      spans = [
        TextSpan(text: expTr('Δ > 0 且 a > 0（开口向上）：')),
        _bold(expTr('两根之间 f(x) < 0')),
        TextSpan(text: expTrf('，两根之外 f(x) > 0。\n蓝色高亮区域即当前不等式 f(x) {0} 的解集。', [opStr])),
      ];
    } else {
      spans = [
        TextSpan(text: expTr('Δ > 0 且 a < 0（开口向下）：')),
        _bold(expTr('两根之间 f(x) > 0')),
        TextSpan(text: expTr('，两根之外 f(x) < 0。\n规律与 a > 0 相反！注意开口方向决定解集形状。')),
      ];
    }
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          _bold(expTr('数形结合解题法')),
          const TextSpan(text: '：'),
          ...spans,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = _a;
    final b = _b;
    final c = _c;
    final quad = _solveQuadratic(a, b, c);
    final sol = _getSolution(a, b, c, _op);

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _sliderBox(
                label: expTr('a（开口方向）'),
                valueText: 'a = ${_jsNum(a)}',
                sliderValue: _rawA,
                min: -3,
                max: 3,
                divisions: 12,
                onChanged: (v) => setState(() => _rawA = (v * 2).round() / 2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _sliderBox(
                label: 'b',
                valueText: 'b = ${_jsNum(b)}',
                sliderValue: _b,
                min: -6,
                max: 6,
                divisions: 24,
                onChanged: (v) => setState(() => _b = (v * 2).round() / 2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _sliderBox(
                label: 'c',
                valueText: 'c = ${_jsNum(c)}',
                sliderValue: _c,
                min: -6,
                max: 6,
                divisions: 24,
                onChanged: (v) => setState(() => _c = (v * 2).round() / 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _opLabels.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _op = _opLabels[i].$1),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _op == _opLabels[i].$1
                            ? _blue
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _op == _opLabels[i].$1
                              ? _blue
                              : const Color(0xFFE4E2DA),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        _opLabels[i].$2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _op == _opLabels[i].$1
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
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
                return CustomPaint(
                  size: Size(width, 320),
                  painter: _QuadraticInequalityPainter(
                    a: a,
                    b: b,
                    c: c,
                    op: _op,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _blue, width: 2),
          ),
          child: Text(
            expTrf('解集：{0}', [sol.text]),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _blue,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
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
                      child: _buildFeedback(a, b, c, quad.delta),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuadraticInequalityPainter extends CustomPainter {
  const _QuadraticInequalityPainter({
    required this.a,
    required this.b,
    required this.c,
    required this.op,
  });

  final double a;
  final double b;
  final double c;
  final String op;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 320.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    const padL = 50.0;
    const padR = 20.0;
    const padT = 30.0;
    const padB = 50.0;
    final cw = w - padL - padR;
    const ch = h - padT - padB;
    const xMin = -5.0;
    const xMax = 5.0;
    final quad = _solveQuadratic(a, b, c);
    final delta = quad.delta;
    final roots = quad.roots;

    var rawMax = 0.0;
    for (var i = 0; i <= 100; i++) {
      final x = xMin + i / 100 * (xMax - xMin);
      final y = a * x * x + b * x + c;
      if (y.abs() > rawMax) rawMax = y.abs();
    }
    final yRange = math.min(rawMax * 1.2, 20.0);

    double toX(double x) => padL + (x - xMin) / (xMax - xMin) * cw;
    double toY(double y) => padT + ch / 2 - (y / yRange) * (ch / 2);
    final x0line = toY(0);

    final sol = _getSolution(a, b, c, op);

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(padL, padT, cw, ch));
    if (sol.type == 'all') {
      canvas.drawRect(
        Rect.fromLTWH(padL, padT, cw, ch),
        Paint()..color = _blueL,
      );
    } else if (sol.type != 'empty') {
      final fillPaint = Paint()..color = _blueL;
      for (var px = 0; px < cw; px++) {
        final x = xMin + px / cw * (xMax - xMin);
        var inSol = false;
        if (sol.type == 'inner') {
          if (roots.length >= 2) {
            final x1 = roots[0];
            final x2 = roots[1];
            inSol = op.contains('=')
                ? (x >= x1 && x <= x2)
                : (x > x1 && x < x2);
          }
        } else if (sol.type == 'outer') {
          if (roots.length >= 2) {
            final x1 = roots[0];
            final x2 = roots[1];
            inSol = op.contains('=')
                ? (x <= x1 || x >= x2)
                : (x < x1 || x > x2);
          } else if (roots.length == 1) {
            inSol = x != roots[0];
          }
        } else if (sol.type == 'point_excl') {
          inSol = roots.isNotEmpty && (x - roots[0]).abs() > 0.01;
        }
        if (inSol) {
          canvas.drawRect(Rect.fromLTWH(padL + px, padT, 1, ch), fillPaint);
        }
      }
    }
    canvas.restore();

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 1;
    for (var x = xMin.ceil(); x <= xMax; x++) {
      final xx = toX(x.toDouble());
      _dashedLine(
        canvas,
        Offset(xx, padT),
        Offset(xx, padT + ch),
        gridPaint,
        3,
        3,
      );
      _text(
        canvas,
        '$x',
        xx,
        padT + ch + 4,
        color: _ink3,
        size: 11,
        align: TextAlign.center,
        baseline: 'top',
      );
    }

    final axisPaint = Paint()
      ..color = _ink
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(padL, x0line), Offset(padL + cw, x0line), axisPaint);
    canvas.drawLine(
      const Offset(padL, padT),
      const Offset(padL, padT + ch),
      axisPaint,
    );
    final arrow = Path()
      ..moveTo(padL + cw, x0line)
      ..lineTo(padL + cw - 8, x0line - 4)
      ..lineTo(padL + cw - 8, x0line + 4)
      ..close();
    canvas.drawPath(arrow, Paint()..color = _ink);

    final parabola = Path();
    var first = true;
    for (var px = 0; px <= cw; px++) {
      final x = xMin + px / cw * (xMax - xMin);
      final y = a * x * x + b * x + c;
      final yy = toY(y);
      if (yy < padT - 20 || yy > padT + ch + 20) {
        first = true;
        continue;
      }
      if (first) {
        parabola.moveTo(padL + px, yy);
        first = false;
      } else {
        parabola.lineTo(padL + px, yy);
      }
    }
    canvas.drawPath(
      parabola,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _blue,
    );

    for (final x in roots) {
      final xx = toX(x);
      final yy = x0line;
      canvas.drawCircle(Offset(xx, yy), 5, Paint()..color = _amber);
      _text(
        canvas,
        'x=${x.toStringAsFixed(2)}',
        xx,
        yy - 8,
        color: _amber,
        size: 11,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'bottom',
      );
    }

    final formula =
        'f(x) = ${_jsNum(a)}x² ${b >= 0 ? '+' : ''}${_jsNum(b)}x ${c >= 0 ? '+' : ''}${_jsNum(c)}';
    _text(
      canvas,
      formula,
      padL + 4,
      6,
      color: _ink,
      size: 13,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'top',
    );
    final deltaText = delta < 0
        ? expTr('Δ < 0（无实根）')
        : (delta == 0
              ? expTr('Δ = 0（重根）')
              : expTrf('Δ = {0} > 0（两根）', [delta.toStringAsFixed(2)]));
    _text(
      canvas,
      deltaText,
      w - padR,
      6,
      color: _ink2,
      size: 12,
      align: TextAlign.right,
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
  bool shouldRepaint(covariant _QuadraticInequalityPainter oldDelegate) =>
      oldDelegate.a != a ||
      oldDelegate.b != b ||
      oldDelegate.c != c ||
      oldDelegate.op != op;
}
