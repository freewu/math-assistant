import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 二次函数参数实验室（初中 · 二次函数 · 变换）。
class Junior05QuadraticParameterLab extends StatefulWidget {
  const Junior05QuadraticParameterLab({super.key});

  @override
  State<Junior05QuadraticParameterLab> createState() =>
      _Junior05QuadraticParameterLabState();
}

class _Junior05QuadraticParameterLabState
    extends State<Junior05QuadraticParameterLab> {
  double _a = 1;
  double _b = 0;
  double _c = 0;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);

  static String _num(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return '${v.toInt()}';
    return '$v';
  }

  static double _round1(double v) => (v * 10).round() / 10;
  static double _round2(double v) => (v * 100).round() / 100;

  String _buildEq() {
    var eq = 'y = ';
    if (_a == 0) {
      final bPart = _b == 0
          ? ''
          : _b == 1
          ? 'x'
          : _b == -1
          ? '-x'
          : '${_num(_b)}x';
      final sep = _b != 0 && _c > 0
          ? '+'
          : _b != 0 && _c < 0
          ? ''
          : _b == 0
          ? ''
          : ' ';
      final cPart = _c == 0 && _b != 0
          ? ''
          : _c == 0 && _b == 0
          ? '0'
          : _num(_c);
      eq += '$bPart$sep$cPart';
    } else {
      final aPart = _a == 1
          ? ''
          : _a == -1
          ? '-'
          : _num(_a);
      eq += '${aPart}x²';
      if (_b != 0) {
        eq += _b > 0 ? ' + ${_num(_b)}x' : ' - ${_num(_b.abs())}x';
      }
      if (_c != 0) {
        eq += _c > 0 ? ' + ${_num(_c)}' : ' - ${_num(_c.abs())}';
      }
    }
    return eq;
  }

  void _resetParams() {
    setState(() {
      _a = 1;
      _b = 0;
      _c = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final axisX = _a != 0 ? -_b / (2 * _a) : 0.0;
    final vertY = _a != 0 ? _a * axisX * axisX + _b * axisX + _c : 0.0;
    final delta = _b * _b - 4 * _a * _c;

    final openDir = _a > 0
        ? expTr('向上 (a>0)')
        : _a < 0
        ? expTr('向下 (a<0)')
        : expTr('直线(a=0)');
    final axisVal = _a != 0 ? 'x = ${_num(_round2(axisX))}' : expTr('无');
    final vertexVal = _a != 0
        ? '(${_num(_round2(axisX))}, ${_num(_round2(vertY))})'
        : expTr('无');
    final yIntercept = _num(_c);
    final deltaVal =
        '${_num(_round2(delta))} ''(${delta > 0
            ? '2个根'
            : delta == 0
            ? '1个根'
            : '无实根'})';

    final msgs = <String>[];
    if (_a > 0) {
      msgs.add(expTrf('a={0}>0：抛物线开口向上，有最小值', [_num(_a)]));
    } else if (_a < 0) {
      msgs.add(expTrf('a={0}<0：抛物线开口向下，有最大值', [_num(_a)]));
    }
    if (_a.abs() > 1) {
      msgs.add(expTrf('|a|={0}>1：开口变窄', [_num(_a.abs())]));
    } else if (_a.abs() < 1 && _a != 0) {
      msgs.add(expTrf('|a|={0}<1：开口变宽', [_num(_a.abs())]));
    }
    if (_b != 0 && _a != 0) {
      msgs.add(expTrf('b={0}≠0：对称轴 x={1}（不在y轴上）', [_num(_b), _num(_round2(axisX))]));
    }
    if (_c != 0) {
      msgs.add(expTrf('c={0}：图像在y轴的截距为{1}', [_num(_c), _num(_c)]));
    }
    final fb = msgs.isNotEmpty
        ? expTrf('{0}。\n三个参数相互配合，完全决定了抛物线的形状和位置。', [msgs.join('；')])
        : expTr('调整参数观察抛物线变化。');

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(
            _buildEq(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _blue,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            children: [
              _ParamBlock(
                label: expTr('a（开口与宽窄）'),
                value: _a.toStringAsFixed(1),
                accent: _blue,
                sliderValue: _a,
                min: -3,
                max: 3,
                divisions: 60,
                onChanged: (v) => setState(() => _a = _round1(v)),
              ),
              _ParamBlock(
                label: expTr('b（对称轴位置）'),
                value: _b.toStringAsFixed(1),
                accent: _teal,
                sliderValue: _b,
                min: -4,
                max: 4,
                divisions: 16,
                onChanged: (v) => setState(() => _b = _round1(v)),
              ),
              _ParamBlock(
                label: expTr('c（y轴截距）'),
                value: _c.toStringAsFixed(1),
                accent: _amber,
                sliderValue: _c,
                min: -5,
                max: 5,
                divisions: 20,
                onChanged: (v) => setState(() => _c = _round1(v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('关键性质'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              _InfoRow(label: expTr('开口方向'), value: openDir),
              _InfoRow(label: expTr('对称轴'), value: axisVal),
              _InfoRow(label: expTr('顶点'), value: vertexVal),
              _InfoRow(label: expTr('y轴截距'), value: yIntercept),
              _InfoRow(label: expTr('判别式Δ'), value: deltaVal),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: _resetParams, child: Text(expTr('重置'))),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 380,
              width: double.infinity,
              child: CustomPaint(
                painter: _QuadraticPainter(a: _a, b: _b, c: _c),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: fb),
      ],
    );
  }
}

class _ParamBlock extends StatelessWidget {
  const _ParamBlock({
    required this.label,
    required this.value,
    required this.accent,
    required this.sliderValue,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String value;
  final Color accent;
  final double sliderValue;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: accent,
            inactiveTrackColor: AppColors.outline,
            thumbColor: accent,
            overlayColor: accent.withValues(alpha: 0.16),
            trackHeight: 4,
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
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuadraticPainter extends CustomPainter {
  const _QuadraticPainter({required this.a, required this.b, required this.c});

  final double a;
  final double b;
  final double c;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  static String _num(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return '${v.toInt()}';
    return '$v';
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final w = size.width;
    const h = 380.0;
    final cx = w / 2;
    const cy = h / 2;
    const scale = 28.0;
    final xRange = w / (2 * scale);
    final yRange = h / (2 * scale);

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 0.5;
    for (var gx = (-xRange).ceil(); gx <= xRange; gx++) {
      final px = cx + gx * scale;
      canvas.drawLine(Offset(px, 0), Offset(px, h), gridPaint);
    }
    for (var gy = (-yRange).ceil(); gy <= yRange; gy++) {
      final py = cy - gy * scale;
      canvas.drawLine(Offset(0, py), Offset(w, py), gridPaint);
    }

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(0, cy), Offset(w, cy), axisPaint);
    canvas.drawLine(Offset(cx, 0), Offset(cx, h), axisPaint);

    for (var gx = (-xRange).ceil(); gx <= xRange; gx++) {
      if (gx == 0) continue;
      _text(
        canvas,
        '$gx',
        cx + gx * scale,
        cy + 4,
        color: _ink2,
        size: 11,
        align: TextAlign.center,
      );
    }
    for (var gy = (-yRange).ceil(); gy <= yRange; gy++) {
      if (gy == 0) continue;
      _text(
        canvas,
        '$gy',
        cx - 4,
        cy - gy * scale,
        color: _ink2,
        size: 11,
        align: TextAlign.right,
        middle: true,
      );
    }
    _text(
      canvas,
      'x',
      w - 4,
      cy - 4,
      color: _ink,
      size: 13,
      bold: true,
      align: TextAlign.right,
      bottom: true,
    );
    _text(
      canvas,
      'y',
      cx + 4,
      4,
      color: _ink,
      size: 13,
      bold: true,
      align: TextAlign.center,
    );

    if (a == 0) {
      final x1 = -xRange;
      final y1 = b * x1 + c;
      final x2 = xRange;
      final y2 = b * x2 + c;
      canvas.drawLine(
        Offset(cx + x1 * scale, cy - y1 * scale),
        Offset(cx + x2 * scale, cy - y2 * scale),
        Paint()
          ..color = _blue
          ..strokeWidth = 2.5,
      );
      return;
    }

    final curvePaint = Paint()
      ..color = _blue
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    var first = true;
    for (var px = 0.0; px < w; px += 1) {
      final xv = (px - cx) / scale;
      final yv = a * xv * xv + b * xv + c;
      final py = cy - yv * scale;
      if (py > -50 && py < h + 50) {
        if (first) {
          path.moveTo(px, py);
          first = false;
        } else {
          path.lineTo(px, py);
        }
      } else {
        first = true;
      }
    }
    canvas.drawPath(path, curvePaint);

    final axisX = -b / (2 * a);
    final axPx = cx + axisX * scale;
    _dashedVertical(
      canvas,
      axPx,
      0,
      h,
      Paint()
        ..color = _teal.withValues(alpha: 0.533)
        ..strokeWidth = 1.5,
    );
    _text(
      canvas,
      'x=${_num(_round1(axisX))}',
      axPx,
      4,
      color: _teal,
      size: 12,
      align: TextAlign.center,
    );

    final vy = a * axisX * axisX + b * axisX + c;
    final vpx = cx + axisX * scale;
    final vpy = cy - vy * scale;
    canvas.drawCircle(Offset(vpx, vpy), 5, Paint()..color = _teal);
    _text(
      canvas,
      '(${_num(_round1(axisX))}, ${_num(_round1(vy))})',
      vpx + 8,
      vpy - 4,
      color: _teal,
      size: 12,
      bold: true,
      align: TextAlign.left,
      bottom: true,
    );

    final yip = cy - c * scale;
    canvas.drawCircle(Offset(cx, yip), 5, Paint()..color = _amber);
    _text(
      canvas,
      'c=${_num(c)}',
      cx + 8,
      yip,
      color: _amber,
      size: 12,
      bold: true,
      align: TextAlign.left,
      middle: true,
    );

    _text(
      canvas,
      'a=${a > 0 ? '+' : _num(a)}${_num(a)}: ''${a > 0 ? '开口向上' : '开口向下'}',
      w - 8,
      8,
      color: _blue.withValues(alpha: 0.6),
      size: 12,
      align: TextAlign.right,
    );
  }

  static double _round1(double v) => (v * 10).round() / 10;

  void _dashedVertical(
    Canvas canvas,
    double x,
    double y1,
    double y2,
    Paint paint,
  ) {
    var y = y1;
    while (y < y2) {
      final end = y + 5;
      canvas.drawLine(Offset(x, y), Offset(x, end > y2 ? y2 : end), paint);
      y += 10;
    }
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
    TextAlign align = TextAlign.left,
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
    double dx;
    if (align == TextAlign.center) {
      dx = x - painter.width / 2;
    } else if (align == TextAlign.right) {
      dx = x - painter.width;
    } else {
      dx = x;
    }
    final dy = middle
        ? y - painter.height / 2
        : bottom
        ? y - painter.height
        : y;
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _QuadraticPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c;
}
