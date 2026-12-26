import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 小数数轴放大镜（小学 · 小数 · 缩放）。
class Primary09DecimalZoomAxis extends StatefulWidget {
  const Primary09DecimalZoomAxis({super.key});

  @override
  State<Primary09DecimalZoomAxis> createState() =>
      _Primary09DecimalZoomAxisState();
}

class _Primary09DecimalZoomAxisState extends State<Primary09DecimalZoomAxis> {
  double _selectedVal = 0.5;

  void _selectFromX(double localX, double width) {
    const designWidth = 520.0;
    const margin = 24.0;
    final scale = math.min(1.0, width / designWidth);
    final dx = localX / (scale == 0 ? 1 : scale);
    final v = ((dx - margin) / (designWidth - 2 * margin)).clamp(0.0, 1.0);
    _setValue(v);
  }

  void _setValue(double v) {
    final rounded = (v * 100).round() / 100;
    if (rounded == _selectedVal) return;
    setState(() => _selectedVal = rounded);
  }

  String get _span {
    final z0 = math.max(0.0, ((_selectedVal - 0.2) * 10).round() / 10);
    final z1 = math.min(1.0, ((_selectedVal + 0.2) * 10).round() / 10);
    return '${z0.toStringAsFixed(1)} ~ ${z1.toStringAsFixed(1)}';
  }

  String get _feedback {
    final tenths = (_selectedVal * 10).floor();
    final hundredths = (_selectedVal * 100).round() % 10;
    final buffer = StringBuffer(
      expTrf('{0}：十分位是 {1}，百分位是 {2}。\n', [_selectedVal.toStringAsFixed(2), tenths, hundredths]),
    );
    final v = _selectedVal;
    if (v < 0.1) {
      buffer.write(expTr('非常接近0，比0.1还小。'));
    } else if (v < 0.5) {
      buffer.write(expTr('在0和0.5之间，小于一半。'));
    } else if (v == 0.5) {
      buffer.write(expTr('恰好是正中间，等于 1/2。'));
    } else if (v < 1) {
      buffer.write(expTr('在0.5和1之间，大于一半。'));
    }
    buffer.write(expTrf('\n放大镜里你看到，就算是 {0} 这么小的区间，里面还有很多小数！', [_span]));
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final z0 = math.max(0.0, _selectedVal - 0.2);
    final z1 = math.min(1.0, _selectedVal + 0.2);
    final zoomSpan = z1 - z0;
    final zoomTick = zoomSpan > 0.15 ? 0.02 : 0.01;
    final tenths = (_selectedVal * 10).round();
    final hundredths = (_selectedVal * 100).round();

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: LayoutBuilder(
              builder: (context, constraints) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) =>
                    _selectFromX(d.localPosition.dx, constraints.maxWidth),
                onHorizontalDragUpdate: (d) =>
                    _selectFromX(d.localPosition.dx, constraints.maxWidth),
                child: SizedBox(
                  height: 140,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _MainAxisPainter(selected: _selectedVal),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Row(
            children: [
              Text(
                _selectedVal.toStringAsFixed(2),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expTr('当前位置'),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expTrf('= {0}个0.1 = {1}个0.01', [tenths, hundredths]),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expTrf('放大镜：{0} ~ {1} 之间的细节', [z0.toStringAsFixed(2), z1.toStringAsFixed(2)]),
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                width: double.infinity,
                child: CustomPaint(
                  painter: _ZoomAxisPainter(
                    rangeStart: z0,
                    rangeEnd: z1,
                    selected: _selectedVal,
                    tickInterval: zoomTick,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedback),
      ],
    );
  }
}

void _drawAxis(
  Canvas canvas,
  double w,
  double y,
  List<double> range,
  double? selected, {
  required double tickInterval,
  required double labelInterval,
  bool showLabels = true,
}) {
  const margin = 24.0;
  final plotW = w - 2 * margin;

  double valToX(double v) =>
      margin + (v - range[0]) / (range[1] - range[0]) * plotW;

  canvas.drawLine(
    Offset(margin, y),
    Offset(w - margin, y),
    Paint()
      ..color = AppColors.textSecondary
      ..strokeWidth = 2,
  );

  final n = ((range[1] - range[0]) / tickInterval).round();
  final labelEvery = math.max(1, (labelInterval / tickInterval).round());
  for (var i = 0; i <= n; i++) {
    final v = range[0] + i * tickInterval;
    final x = valToX(v);
    final isMajor = i % labelEvery == 0;
    canvas.drawLine(
      Offset(x, y - (isMajor ? 10 : 5)),
      Offset(x, y + (isMajor ? 10 : 5)),
      Paint()
        ..color = isMajor ? AppColors.textPrimary : AppColors.textSecondary
        ..strokeWidth = isMajor ? 1.5 : 1,
    );
    if (isMajor && showLabels) {
      final rounded = v.roundToDouble();
      final label = (v - rounded).abs() < 1e-9
          ? v.toStringAsFixed(0)
          : v.toStringAsFixed(1);
      _text(
        canvas,
        label,
        x,
        y + 24,
        color: AppColors.textSecondary,
        size: 11,
        align: TextAlign.center,
      );
    }
  }

  if (selected != null) {
    final sx = valToX(selected);
    canvas.drawCircle(Offset(sx, y), 7, Paint()..color = AppColors.primary);
    canvas.drawCircle(Offset(sx, y), 3, Paint()..color = Colors.white);
    final dashPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.33)
      ..strokeWidth = 1;
    var d = y - 11.0;
    while (d < y + 11) {
      final end = math.min(d + 3, y + 11);
      canvas.drawLine(Offset(sx, d), Offset(sx, end), dashPaint);
      d += 6;
    }
    _text(
      canvas,
      selected.toStringAsFixed(2),
      sx,
      y - 22,
      color: AppColors.primary,
      size: 13,
      bold: true,
      align: TextAlign.center,
    );
  }
}

void _text(
  Canvas canvas,
  String text,
  double x,
  double y, {
  required Color color,
  required double size,
  TextAlign align = TextAlign.center,
  bool bold = false,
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
  painter.paint(canvas, Offset(dx, y));
}

class _MainAxisPainter extends CustomPainter {
  const _MainAxisPainter({required this.selected});

  final double selected;

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 140.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    const w = designWidth;
    const h = designHeight;

    _text(
      canvas,
      expTr('点击数轴上任意位置'),
      w / 2,
      6,
      color: AppColors.textSecondary,
      size: 12,
      align: TextAlign.center,
    );
    _drawAxis(
      canvas,
      w,
      h / 2 + 10,
      [0, 1],
      selected,
      tickInterval: 0.1,
      labelInterval: 0.1,
    );

    // 放大镜映射区域
    const margin = 24.0;
    final z0 = math.max(0.0, selected - 0.2);
    final z1 = math.min(1.0, selected + 0.2);
    double toX(double v) => margin + v * (w - 2 * margin);
    final x0 = toX(z0);
    final x1 = toX(z1);
    final y = h / 2 + 10;
    final rect = Rect.fromLTRB(x0, y - 18, x1, y + 18);
    canvas.drawRect(
      rect,
      Paint()..color = AppColors.secondary.withValues(alpha: 0.13),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.secondary,
    );
    _text(
      canvas,
      expTr('放大区域'),
      (x0 + x1) / 2,
      y - 32,
      color: AppColors.secondary,
      size: 11,
      align: TextAlign.center,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MainAxisPainter oldDelegate) =>
      oldDelegate.selected != selected;
}

class _ZoomAxisPainter extends CustomPainter {
  const _ZoomAxisPainter({
    required this.rangeStart,
    required this.rangeEnd,
    required this.selected,
    required this.tickInterval,
  });

  final double rangeStart;
  final double rangeEnd;
  final double selected;
  final double tickInterval;

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 80.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    const w = designWidth;

    _drawAxis(
      canvas,
      w,
      48,
      [rangeStart, rangeEnd],
      selected,
      tickInterval: tickInterval,
      labelInterval: tickInterval * 5,
    );

    final dash = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    for (final x in [20.0, w - 20]) {
      var d = 4.0;
      while (d < 20) {
        final end = math.min(d + 3, 20.0);
        canvas.drawLine(Offset(x, d), Offset(x, end), dash);
        d += 6;
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomAxisPainter oldDelegate) =>
      oldDelegate.rangeStart != rangeStart ||
      oldDelegate.rangeEnd != rangeEnd ||
      oldDelegate.selected != selected ||
      oldDelegate.tickInterval != tickInterval;
}
