import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 反比例函数（初中 · 函数 · 变换）。
class Junior09InverseProportion extends StatefulWidget {
  const Junior09InverseProportion({super.key});

  @override
  State<Junior09InverseProportion> createState() =>
      _Junior09InverseProportionState();
}

class _Junior09InverseProportionState extends State<Junior09InverseProportion> {
  double _sliderK = 4;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);

  @override
  Widget build(BuildContext context) {
    final k = _sliderK == 0 ? 0.1 : _sliderK;
    final fb = k > 0
        ? expTrf('k = {0} > 0：双曲线在第一、三象限。x和y同号，乘积 xy = {1}（恒正）。\n每个点P(x,y)对应的矩形面积等于 |k| = {2}，这就是反比例关系的几何本质！\n渐近线：x→0时y→∞，y→0时x→∞，双曲线永远不碰坐标轴。', [k.toStringAsFixed(1), k.toStringAsFixed(1), k.abs().toStringAsFixed(1)])
        : expTrf('k = {0} < 0：双曲线在第二、四象限。x和y异号，乘积 xy = {1}（恒负）。\nk越大（绝对值越大），双曲线离原点越远；|k|越小，越靠近原点。', [k.toStringAsFixed(1), k.toStringAsFixed(1)]);

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: expTr('系数 k'),
                value: k.toStringAsFixed(1),
                color: _blue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: expTr('在哪个象限'),
                value: k > 0 ? expTr('一三象限') : expTr('二四象限'),
                color: _teal,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: expTr('xy 乘积'),
                value: k.toStringAsFixed(1),
                color: _amber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 380,
              width: double.infinity,
              child: CustomPaint(painter: _InverseProportionPainter(k: k)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Row(
            children: [
              Text(
                expTr('k 值'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: _blue,
                    inactiveTrackColor: AppColors.outline,
                    thumbColor: _blue,
                    overlayColor: _blue.withValues(alpha: 0.16),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: _sliderK,
                    min: -10,
                    max: 10,
                    divisions: 40,
                    onChanged: (v) => setState(() => _sliderK = v),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 42,
                child: Text(
                  k.toStringAsFixed(1),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _blue,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: fb),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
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

class _InverseProportionPainter extends CustomPainter {
  const _InverseProportionPainter({required this.k});

  final double k;

  static const _blue = Color(0xFF2A5C8F);
  static const _amber = Color(0xFF854F0B);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final w = size.width;
    const h = 380.0;
    const left = 44.0;
    const right = 16.0;
    const top = 16.0;
    const bottom = 40.0;
    final plotW = w - left - right;
    final plotH = h - top - bottom;
    const xRange = 6.0;
    const yRange = 6.0;
    double xToP(double x) => left + (x + xRange) / (2 * xRange) * plotW;
    double yToP(double y) => top + (yRange - y) / (2 * yRange) * plotH;

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 0.5;
    for (var i = -6; i <= 6; i++) {
      final x = xToP(i.toDouble());
      canvas.drawLine(Offset(x, top), Offset(x, top + plotH), gridPaint);
    }
    for (var i = -6; i <= 6; i++) {
      final y = yToP(i.toDouble());
      canvas.drawLine(Offset(left, y), Offset(left + plotW, y), gridPaint);
    }

    final asymPaint = Paint()
      ..color = _ink3
      ..strokeWidth = 1.5;
    _dashedSegment(
      canvas,
      Offset(xToP(0), top),
      Offset(xToP(0), top + plotH),
      asymPaint,
      6,
      4,
    );
    _dashedSegment(
      canvas,
      Offset(left, yToP(0)),
      Offset(left + plotW, yToP(0)),
      asymPaint,
      6,
      4,
    );
    _text(
      canvas,
      expTr('渐近线:x=0'),
      xToP(0) + 3,
      top + 3,
      color: _ink3,
      size: 11,
      align: TextAlign.left,
    );
    _text(
      canvas,
      expTr('渐近线:y=0'),
      left + plotW - 3,
      yToP(0) - 3,
      color: _ink3,
      size: 11,
      align: TextAlign.right,
      bottom: true,
    );

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(left, yToP(0)),
      Offset(left + plotW, yToP(0)),
      axisPaint,
    );
    canvas.drawLine(
      Offset(xToP(0), top),
      Offset(xToP(0), top + plotH),
      axisPaint,
    );
    for (var i = -6; i <= 6; i++) {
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
    for (var i = -6; i <= 6; i++) {
      if (i != 0) {
        _text(
          canvas,
          '$i',
          xToP(0) - 4,
          yToP(i.toDouble()),
          color: _ink2,
          size: 11,
          align: TextAlign.right,
          middle: true,
        );
      }
    }

    final color = k > 0 ? _blue : _amber;
    final curvePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final path = Path();

    var first = true;
    for (var px = 1.0; px <= plotW; px++) {
      final x = (px / plotW) * (2 * xRange) - xRange;
      if (x <= 0 || x < 0.1) continue;
      final y = k / x;
      if (y < -yRange * 1.5 || y > yRange * 1.5) continue;
      final offX = left + px;
      final offY = yToP(y);
      if (first) {
        path.moveTo(offX, offY);
        first = false;
      } else {
        path.lineTo(offX, offY);
      }
    }
    first = true;
    for (var px = plotW - 1; px >= 0; px--) {
      final x = (px / plotW) * (2 * xRange) - xRange;
      if (x >= 0 || x > -0.1) continue;
      final y = k / x;
      if (y < -yRange * 1.5 || y > yRange * 1.5) continue;
      final offX = left + px;
      final offY = yToP(y);
      if (first) {
        path.moveTo(offX, offY);
        first = false;
      } else {
        path.lineTo(offX, offY);
      }
    }
    canvas.drawPath(path, curvePaint);

    final ptX = k > 0 ? 1.0 : -1.0;
    final ptY = k / ptX;
    if (ptY.abs() <= yRange) {
      canvas.drawRect(
        Rect.fromLTWH(
          xToP(0),
          yToP(math.max(0, ptY).toDouble()),
          (xToP(ptX) - xToP(0)).abs(),
          (yToP(ptY) - yToP(0)).abs(),
        ),
        Paint()..color = color.withValues(alpha: 0x22 / 255),
      );
      final guidePaint = Paint()
        ..color = color.withValues(alpha: 0x66 / 255)
        ..strokeWidth = 1;
      _dashedSegment(
        canvas,
        Offset(xToP(ptX), top),
        Offset(xToP(ptX), yToP(ptY)),
        guidePaint,
        3,
        2,
      );
      _dashedSegment(
        canvas,
        Offset(left, yToP(ptY)),
        Offset(xToP(ptX), yToP(ptY)),
        guidePaint,
        3,
        2,
      );
      final dot = Offset(xToP(ptX), yToP(ptY));
      canvas.drawCircle(dot, 6, Paint()..color = color);
      _text(
        canvas,
        'P',
        dot.dx,
        dot.dy,
        color: Colors.white,
        size: 10,
        align: TextAlign.center,
        middle: true,
      );
      _text(
        canvas,
        '(${ptX.toStringAsFixed(1)}, ${ptY.toStringAsFixed(1)})',
        dot.dx,
        dot.dy + 8,
        color: color,
        size: 10,
        align: TextAlign.center,
      );
    }

    _text(
      canvas,
      'y = ${_fmtK(k)}/x',
      left + 4,
      top + 4,
      color: color,
      size: 14,
      bold: true,
      align: TextAlign.left,
    );
  }

  static String _fmtK(double v) {
    if (v == v.roundToDouble()) return '${v.toInt()}';
    return '$v';
  }

  void _dashedSegment(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint,
    double dash,
    double gap,
  ) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist <= 0) return;
    var t = 0.0;
    while (t < dist) {
      final t2 = math.min(t + dash, dist);
      canvas.drawLine(
        Offset(a.dx + dx / dist * t, a.dy + dy / dist * t),
        Offset(a.dx + dx / dist * t2, a.dy + dy / dist * t2),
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
  bool shouldRepaint(covariant _InverseProportionPainter oldDelegate) =>
      oldDelegate.k != k;
}
