import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 轴对称折叠（初中 · 轴对称 · 变换）。
class Junior23AxialSymmetryFold extends StatefulWidget {
  const Junior23AxialSymmetryFold({super.key});

  @override
  State<Junior23AxialSymmetryFold> createState() =>
      _Junior23AxialSymmetryFoldState();
}

class _GP {
  const _GP(this.x, this.y);

  final double x;
  final double y;
}

List<_GP> _buildStar() {
  final pts = <_GP>[];
  for (var i = 0; i < 5; i++) {
    final a = i * 4 * math.pi / 5 - math.pi / 2;
    final outer = _GP(2 * math.cos(a), 2 * math.sin(a));
    final b = (i * 4 + 2) * math.pi / 5 - math.pi / 2;
    pts.add(outer);
    pts.add(_GP(0.8 * math.cos(b), 0.8 * math.sin(b)));
  }
  return pts;
}

final List<List<_GP>> _shapes = [
  const [_GP(0, 3), _GP(2, 0), _GP(-1, 0)],
  const [
    _GP(-2, 3),
    _GP(0, 3),
    _GP(0, 1.5),
    _GP(1, 1.5),
    _GP(1, 1),
    _GP(0, 1),
    _GP(0, 0),
    _GP(-2, 0),
  ],
  _buildStar(),
];

class _Junior23AxialSymmetryFoldState extends State<Junior23AxialSymmetryFold> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static final _shapeLabels = [expTr('三角形'), expTr('字母 F'), expTr('五角星')];

  int _shapeIdx = 0;
  int _axDeg = 0;
  double _axOffset = 0;

  static String _jsNum(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toString();
  }

  String _axPosLabel() {
    if (_axOffset == 0) return expTr('中心');
    if (_axOffset > 0) return '+${_jsNum(_axOffset)}';
    return _jsNum(_axOffset);
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _statBox({
    required String label,
    required String value,
    required Color color,
  }) {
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
                fontSize: 15,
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

  Widget _sliderBlock({
    required String label,
    required Widget value,
    required double sliderValue,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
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

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _statBox(label: expTr('对称轴角度'), value: '$_axDeg°', color: _blue),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statBox(label: expTr('对应点到轴距离'), value: expTr('相等'), color: _teal),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statBox(label: expTr('连线与轴'), value: expTr('垂直'), color: _amber),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 380,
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
                  size: Size(width, 380),
                  painter: _AxialSymmetryPainter(
                    shapeIdx: _shapeIdx,
                    axDeg: _axDeg.toDouble(),
                    axOffset: _axOffset,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _sliderBlock(
                  label: expTr('对称轴角度'),
                  value: Text(
                    '$_axDeg°',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _blue,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  sliderValue: _axDeg.toDouble(),
                  min: 0,
                  max: 180,
                  divisions: 180,
                  onChanged: (v) => setState(() => _axDeg = v.round()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _sliderBlock(
                  label: expTr('对称轴位置'),
                  value: Text(
                    _axPosLabel(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _teal,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  sliderValue: _axOffset,
                  min: -3,
                  max: 3,
                  divisions: 12,
                  onChanged: (v) =>
                      setState(() => _axOffset = (v * 2).round() / 2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < _shapeLabels.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _shapeIdx = i),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _shapeIdx == i ? _blue : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _shapeIdx == i ? _blue : const Color(0xFFE4E2DA),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      _shapeLabels[i],
                      style: TextStyle(
                        fontSize: 13,
                        color: _shapeIdx == i
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 14,
                height: 1.7,
                color: Color(0xFF1A1814),
              ),
              children: [
                _bold(expTr('轴对称')),
                TextSpan(
                  text: expTr('：蓝色图形关于对称轴（蓝色虚线）翻转得到绿色图形。\n橙色点是对应点连线的中点，都在对称轴上。'),
                ),
                _bold(expTr('对应点连线垂直于对称轴，且到轴距离相等。')),
                TextSpan(text: expTr('\n旋转对称轴，感受不同方向的对称！')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AxialSymmetryPainter extends CustomPainter {
  const _AxialSymmetryPainter({
    required this.shapeIdx,
    required this.axDeg,
    required this.axOffset,
  });

  final int shapeIdx;
  final double axDeg;
  final double axOffset;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _tealL = Color(0xFFE1F5EE);
  static const _amber = Color(0xFF854F0B);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);
  static const _scale = 40.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 380.0;
    final cx = w / 2;
    const cy = h / 2;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 0.5;
    for (var x = 0.0; x < w; x += _scale) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (var y = 0.0; y < h; y += _scale) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }
    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, cy), Offset(w, cy), axisPaint);
    canvas.drawLine(Offset(cx, 0), Offset(cx, h), axisPaint);

    final axRad = axDeg * math.pi / 180;
    final axCos = math.cos(axRad);
    final axSin = math.sin(axRad);
    const extend = 400.0;
    final axPx = cx;
    final axPy = cy - axOffset * _scale;
    _dashedLine(
      canvas,
      Offset(axPx - extend * axCos, axPy + extend * axSin),
      Offset(axPx + extend * axCos, axPy - extend * axSin),
      Paint()
        ..color = _blue
        ..strokeWidth = 2.5,
      8,
      4,
    );
    _text(
      canvas,
      expTr('对称轴'),
      axPx + extend * 0.7 * axCos + 20,
      axPy - extend * 0.7 * axSin,
      color: _blue,
      size: 13,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'bottom',
    );

    final shape = _shapes[shapeIdx];
    final reflected = shape.map((p) {
      const ox = 0.0;
      final oy = axOffset;
      final dx = p.x - ox;
      final dy = p.y - oy;
      final dot = dx * axCos + dy * axSin;
      return _GP(ox + 2 * dot * axCos - dx, oy + 2 * dot * axSin - dy);
    }).toList();

    Offset toP(_GP p) => Offset(cx + p.x * _scale, cy - p.y * _scale);

    void drawPolygon(List<_GP> pts, Color fillColor, Color strokeColor) {
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final q = toP(pts[i]);
        if (i == 0) {
          path.moveTo(q.dx, q.dy);
        } else {
          path.lineTo(q.dx, q.dy);
        }
      }
      path.close();
      canvas.drawPath(path, Paint()..color = fillColor);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = strokeColor,
      );
    }

    drawPolygon(shape, _blueL, _blue);
    drawPolygon(reflected, _tealL, _teal);

    final maxCorr = math.min(3, shape.length);
    for (var i = 0; i < maxCorr; i++) {
      final p = toP(shape[i]);
      final q = toP(reflected[i]);
      _dashedLine(
        canvas,
        p,
        q,
        Paint()
          ..color = _amber.withValues(alpha: 0x88 / 255)
          ..strokeWidth = 1,
        3,
        3,
      );
      final mid = Offset((p.dx + q.dx) / 2, (p.dy + q.dy) / 2);
      canvas.drawCircle(mid, 4, Paint()..color = _amber);
    }

    for (final p in shape) {
      final c = toP(p);
      canvas.drawCircle(c, 5, Paint()..color = _blue);
    }
    for (final p in reflected) {
      final c = toP(p);
      canvas.drawCircle(c, 5, Paint()..color = _teal);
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
  bool shouldRepaint(covariant _AxialSymmetryPainter oldDelegate) =>
      oldDelegate.shapeIdx != shapeIdx ||
      oldDelegate.axDeg != axDeg ||
      oldDelegate.axOffset != axOffset;
}
