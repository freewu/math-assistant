import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 二元一次方程组交点（初中 · 方程组 · 比较）。
class Junior04LinearSystemIntersection extends StatefulWidget {
  const Junior04LinearSystemIntersection({super.key});

  @override
  State<Junior04LinearSystemIntersection> createState() =>
      _Junior04LinearSystemIntersectionState();
}

class _Junior04LinearSystemIntersectionState
    extends State<Junior04LinearSystemIntersection> {
  double _k1 = 1;
  double _b1 = 0;
  double _k2 = -1;
  double _b2 = 4;

  static const _blue = Color(0xFF2A5C8F);
  static const _amber = Color(0xFF854F0B);
  static const _amberD = Color(0xFFC47A0E);

  static String fmtNum(double v) {
    if (v == 0) return '0';
    var s = v.toStringAsFixed(2);
    s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return s;
  }

  static String _fmtSigned(double v) {
    if (v == 0) return '0';
    if (v > 0) return '+${fmtNum(v)}';
    return fmtNum(v);
  }

  static String _fmtSlider(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return '${v.toInt()}';
    return '$v';
  }

  ({double x, double y})? _solve() {
    final denom = _k1 - _k2;
    if (denom.abs() < 1e-9) return null;
    final x = (_b2 - _b1) / denom;
    final y = _k1 * x + _b1;
    return (x: x, y: y);
  }

  String _eqText(double k, double b) => 'y = ${fmtNum(k)}x ${_fmtSigned(b)}';

  @override
  Widget build(BuildContext context) {
    final sol = _solve();
    final inRange = sol != null && sol.x.abs() <= 12 && sol.y.abs() <= 12;
    final solX = inRange ? fmtNum(sol.x) : expTr('无');
    final solY = inRange ? fmtNum(sol.y) : expTr('无');

    String fb;
    if (sol != null && inRange) {
      final fx = fmtNum(sol.x);
      final fy = fmtNum(sol.y);
      final v1 = _sub6(fmtNum(_k1 * sol.x + _b1));
      final v2 = _sub6(fmtNum(_k2 * sol.x + _b2));
      fb =
          expTrf('交点 ({0}, {1}) 同时满足两个方程：\n① {2} = {3}×{4} + {5} = {6} ✓\n② {7} = {8}×{9} + {10} = {11} ✓\n这就是方程组的解！', [fx, fy, fy, fmtNum(_k1), fx, fmtNum(_b1), v1, fy, fmtNum(_k2), fx, fmtNum(_b2), v2]);
    } else if (sol == null) {
      fb = expTr('两直线平行（斜率相同，截距不同），方程组无解。两线永远不相交！');
    } else {
      fb = expTr('交点在显示范围之外。调整参数让交点进入图形区域。');
    }

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('直线①（蓝）'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _blue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _eqText(_k1, _b1),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _blue,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              _SliderRow(
                name: 'k₁',
                value: _k1,
                min: -4,
                max: 4,
                divisions: 16,
                accent: _blue,
                label: _fmtSlider(_k1),
                onChanged: (v) => setState(() => _k1 = v),
              ),
              _SliderRow(
                name: 'b₁',
                value: _b1,
                min: -6,
                max: 6,
                divisions: 24,
                accent: _blue,
                label: _fmtSlider(_b1),
                onChanged: (v) => setState(() => _b1 = v),
              ),
              const SizedBox(height: 12),
              Divider(color: AppColors.outline, height: 1),
              const SizedBox(height: 12),
              Text(
                expTr('直线②（橙）'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _amber,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _eqText(_k2, _b2),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _amber,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              _SliderRow(
                name: 'k₂',
                value: _k2,
                min: -4,
                max: 4,
                divisions: 16,
                accent: _amberD,
                label: _fmtSlider(_k2),
                onChanged: (v) => setState(() => _k2 = v),
              ),
              _SliderRow(
                name: 'b₂',
                value: _b2,
                min: -6,
                max: 6,
                divisions: 24,
                accent: _amberD,
                label: _fmtSlider(_b2),
                onChanged: (v) => setState(() => _b2 = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _InfoCard(title: expTr('交点 x'), value: solX),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _InfoCard(title: expTr('交点 y'), value: solY),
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
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 420,
              width: double.infinity,
              child: CustomPaint(
                painter: _IntersectionPainter(
                  k1: _k1,
                  b1: _b1,
                  k2: _k2,
                  b2: _b2,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: fb),
      ],
    );
  }

  static String _sub6(String s) => s.length <= 6 ? s : s.substring(0, 6);
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.name,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.accent,
    required this.label,
    required this.onChanged,
  });

  final String name;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final Color accent;
  final String label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Text(
            name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              inactiveTrackColor: AppColors.outline,
              thumbColor: accent,
              overlayColor: accent.withValues(alpha: 0.16),
              trackHeight: 4,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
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

class _IntersectionPainter extends CustomPainter {
  const _IntersectionPainter({
    required this.k1,
    required this.b1,
    required this.k2,
    required this.b2,
  });

  final double k1;
  final double b1;
  final double k2;
  final double b2;

  static const _blue = Color(0xFF2A5C8F);
  static const _amberD = Color(0xFFC47A0E);
  static const _teal = Color(0xFF0F6E56);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final w = size.width;
    const h = 420.0;
    const left = 44.0;
    const right = 16.0;
    const top = 16.0;
    const bottom = 40.0;
    final plotW = w - left - right;
    final plotH = h - top - bottom;
    const xRange = 8.0;
    const yRange = 8.0;
    const ox = left;
    const oy = top;
    double xToP(double x) => ox + (x + xRange) / (2 * xRange) * plotW;
    double yToP(double y) => oy + (yRange - y) / (2 * yRange) * plotH;

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 0.5;
    for (var i = -8; i <= 8; i++) {
      final x = xToP(i.toDouble());
      canvas.drawLine(Offset(x, oy), Offset(x, oy + plotH), gridPaint);
    }
    for (var i = -8; i <= 8; i++) {
      final y = yToP(i.toDouble());
      canvas.drawLine(Offset(ox, y), Offset(ox + plotW, y), gridPaint);
    }

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(ox, yToP(0)),
      Offset(ox + plotW, yToP(0)),
      axisPaint,
    );
    canvas.drawLine(
      Offset(xToP(0), oy),
      Offset(xToP(0), oy + plotH),
      axisPaint,
    );

    for (var i = -8; i <= 8; i += 2) {
      if (i != 0) {
        _text(
          canvas,
          '$i',
          xToP(i.toDouble()),
          yToP(0) + 4,
          color: _ink2,
          size: 11,
          align: TextAlign.center,
        );
      }
    }
    for (var i = -8; i <= 8; i += 2) {
      if (i != 0) {
        _text(
          canvas,
          '$i',
          ox - 4,
          yToP(i.toDouble()),
          color: _ink2,
          size: 11,
          align: TextAlign.right,
          middle: true,
        );
      }
    }
    _text(
      canvas,
      'x',
      ox + plotW + 10,
      yToP(0) - 6,
      color: _ink2,
      size: 12,
      bold: true,
      align: TextAlign.center,
    );
    _text(
      canvas,
      'y',
      xToP(0) + 4,
      oy - 10,
      color: _ink2,
      size: 12,
      bold: true,
      align: TextAlign.left,
      middle: true,
    );

    final linePaint1 = Paint()
      ..color = _blue
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(ox, yToP(k1 * -xRange + b1)),
      Offset(ox + plotW, yToP(k1 * xRange + b1)),
      linePaint1,
    );
    final linePaint2 = Paint()
      ..color = _amberD
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(ox, yToP(k2 * -xRange + b2)),
      Offset(ox + plotW, yToP(k2 * xRange + b2)),
      linePaint2,
    );

    final yAtRight1 = k1 * xRange + b1;
    if (yAtRight1 >= -yRange && yAtRight1 <= yRange) {
      _text(
        canvas,
        '①',
        ox + plotW + 4,
        yToP(yAtRight1) - 8,
        color: _blue,
        size: 13,
        bold: true,
        align: TextAlign.left,
      );
    }
    final yAtRight2 = k2 * xRange + b2;
    if (yAtRight2 >= -yRange && yAtRight2 <= yRange) {
      _text(
        canvas,
        '②',
        ox + plotW + 4,
        yToP(yAtRight2) + 4,
        color: _amberD,
        size: 13,
        bold: true,
        align: TextAlign.left,
      );
    }

    final denom = k1 - k2;
    if (denom.abs() < 1e-9) return;
    final sx = (b2 - b1) / denom;
    final sy = k1 * sx + b1;
    if (sx.abs() > xRange * 1.5 || sy.abs() > yRange * 1.5) return;

    final px = xToP(sx);
    final py = yToP(sy);
    final projPaint = Paint()
      ..color = _teal.withValues(alpha: 0.533)
      ..strokeWidth = 1.2;
    _dashedLine(canvas, Offset(px, py), Offset(px, yToP(0)), projPaint);
    _dashedLine(canvas, Offset(px, py), Offset(xToP(0), py), projPaint);

    final tealFill = Paint()..color = _teal;
    canvas.drawCircle(Offset(px, yToP(0)), 5, tealFill);
    canvas.drawCircle(Offset(xToP(0), py), 5, tealFill);

    canvas.drawCircle(Offset(px, py), 9, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(px, py),
      9,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _teal,
    );
    canvas.drawCircle(Offset(px, py), 5, tealFill);

    final fx = _Junior04LinearSystemIntersectionState.fmtNum(sx);
    final fy = _Junior04LinearSystemIntersectionState.fmtNum(sy);
    final labelRight = px > xToP(0) + 60;
    _text(
      canvas,
      '($fx, $fy)',
      labelRight ? px - 8 : px + 8,
      py - 6,
      color: _teal,
      size: 13,
      bold: true,
      align: labelRight ? TextAlign.right : TextAlign.left,
      bottom: true,
    );
  }

  void _dashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 5.0;
    const gap = 3.0;
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final dist = _distance(a, b);
    if (dist <= 0) return;
    var t = 0.0;
    while (t < dist) {
      final t2 = (t + dash).clamp(0.0, dist).toDouble();
      final p1 = Offset(a.dx + (dx / dist) * t, a.dy + (dy / dist) * t);
      final p2 = Offset(a.dx + (dx / dist) * t2, a.dy + (dy / dist) * t2);
      canvas.drawLine(p1, p2, paint);
      t += dash + gap;
    }
  }

  double _distance(Offset a, Offset b) {
    final dx = a.dx - b.dx;
    final dy = a.dy - b.dy;
    return math.sqrt(dx * dx + dy * dy);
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
  bool shouldRepaint(covariant _IntersectionPainter oldDelegate) =>
      oldDelegate.k1 != k1 ||
      oldDelegate.b1 != b1 ||
      oldDelegate.k2 != k2 ||
      oldDelegate.b2 != b2;
}
