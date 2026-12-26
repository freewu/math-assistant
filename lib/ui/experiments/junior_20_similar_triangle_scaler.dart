import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 相似三角形缩放器（初中 · 相似三角形 · 缩放）。
class Junior20SimilarTriangleScaler extends StatefulWidget {
  const Junior20SimilarTriangleScaler({super.key});

  @override
  State<Junior20SimilarTriangleScaler> createState() =>
      _Junior20SimilarTriangleScalerState();
}

class _Pt {
  const _Pt(this.x, this.y);

  final double x;
  final double y;
}

List<_Pt> _buildTriangle(
  double cx,
  double cy,
  double a,
  double b,
  double alphaDeg,
) {
  final A = _Pt(cx - a / 2, cy);
  final B = _Pt(cx + a / 2, cy);
  final rad = alphaDeg * math.pi / 180;
  final C = _Pt(A.x + b * math.cos(rad), A.y - b * math.sin(rad));
  return [A, B, C];
}

double _dist(_Pt p, _Pt q) {
  final dx = q.x - p.x;
  final dy = q.y - p.y;
  return math.sqrt(dx * dx + dy * dy);
}

({double ab, double bc, double ca}) _sideLengths(List<_Pt> pts) {
  final a = pts[0];
  final b = pts[1];
  final c = pts[2];
  return (ab: _dist(a, b), bc: _dist(b, c), ca: _dist(c, a));
}

class _Junior20SimilarTriangleScalerState
    extends State<Junior20SimilarTriangleScaler> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);

  double _k = 2.0;
  int _alpha = 60;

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
          Text(
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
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

  Widget _headCell(String text, {Color? color}) {
    return Text(
      text,
      style: TextStyle(fontSize: 12, color: color ?? AppColors.textSecondary),
    );
  }

  Widget _bodyRow({
    required String name,
    required String v1,
    required String v2,
    required String ratio,
  }) {
    const mono = TextStyle(
      fontSize: 13,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE4E2DA))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(name, style: mono)),
          Expanded(
            flex: 2,
            child: Text(v1, style: mono.copyWith(color: _blue)),
          ),
          Expanded(
            flex: 3,
            child: Text(v2, style: mono.copyWith(color: _teal)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              ratio,
              style: mono.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tri1 = _buildTriangle(0, 0, 100, 80, _alpha.toDouble());
    final tri2 = _buildTriangle(0, 0, 100 * _k, 80 * _k, _alpha.toDouble());
    final sl1 = _sideLengths(tri1);
    final sl2 = _sideLengths(tri2);
    final k = _k;

    return ExperimentLayout(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth <= 500 ? 2 : 4;
            const gap = 8.0;
            final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                SizedBox(
                  width: itemW,
                  child: _statBox(
                    label: expTr('缩放比 k'),
                    value: k.toStringAsFixed(1),
                    color: _blue,
                  ),
                ),
                SizedBox(
                  width: itemW,
                  child: _statBox(
                    label: expTr('面积比 k²'),
                    value: (k * k).toStringAsFixed(2),
                    color: _teal,
                  ),
                ),
                SizedBox(
                  width: itemW,
                  child: _statBox(
                    label: expTr('周长比'),
                    value: k.toStringAsFixed(1),
                    color: _amber,
                  ),
                ),
                SizedBox(
                  width: itemW,
                  child: _statBox(
                    label: expTr('角度'),
                    value: expTr('不变'),
                    color: const Color(0xFF6B6860),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Container(
          height: 360,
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
                  size: Size(width, 360),
                  painter: _SimilarTrianglePainter(
                    k: k,
                    alpha: _alpha.toDouble(),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth <= 500 ? 1 : 2;
              const gap = 12.0;
              final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  SizedBox(
                    width: itemW,
                    child: _sliderBlock(
                      label: expTr('缩放比例 k'),
                      value: Text(
                        k.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _blue,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      sliderValue: k,
                      min: 0.3,
                      max: 3.5,
                      divisions: 32,
                      onChanged: (v) =>
                          setState(() => _k = (v * 10).round() / 10),
                    ),
                  ),
                  SizedBox(
                    width: itemW,
                    child: _sliderBlock(
                      label: expTr('原三角形顶角 α'),
                      value: Text(
                        '$_alpha°',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _amber,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      sliderValue: _alpha.toDouble(),
                      min: 20,
                      max: 120,
                      divisions: 20,
                      onChanged: (v) => setState(() => _alpha = v.round()),
                    ),
                  ),
                ],
              );
            },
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
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: _headCell(expTr('边'))),
                      Expanded(
                        flex: 2,
                        child: _headCell(expTr('△ABC（原）'), color: _blue),
                      ),
                      Expanded(
                        flex: 3,
                        child: _headCell(expTr('△A\'B\'C\'（缩放）'), color: _teal),
                      ),
                      Expanded(flex: 2, child: _headCell(expTr('比值'))),
                    ],
                  ),
                ),
                _bodyRow(
                  name: expTr('AB (底边)'),
                  v1: sl1.ab.toStringAsFixed(1),
                  v2: sl2.ab.toStringAsFixed(1),
                  ratio: (sl2.ab / sl1.ab).toStringAsFixed(2),
                ),
                _bodyRow(
                  name: expTr('BC (斜边)'),
                  v1: sl1.bc.toStringAsFixed(1),
                  v2: sl2.bc.toStringAsFixed(1),
                  ratio: (sl2.bc / sl1.bc).toStringAsFixed(2),
                ),
                _bodyRow(
                  name: expTr('CA (左边)'),
                  v1: sl1.ca.toStringAsFixed(1),
                  v2: sl2.ca.toStringAsFixed(1),
                  ratio: (sl2.ca / sl1.ca).toStringAsFixed(2),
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
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 14,
                height: 1.7,
                color: Color(0xFF1A1814),
              ),
              children: [
                TextSpan(text: expTr('缩放比 k = ')),
                _bold(k.toStringAsFixed(1)),
                TextSpan(text: expTrf('：所有边长同时变为原来的 {0} 倍，三个角度', [k.toStringAsFixed(1)])),
                _bold(expTr('完全不变')),
                TextSpan(
                  text: expTrf('。\n面积比 = k² = {0}。相似三角形的本质：', [(k * k).toStringAsFixed(2)]),
                ),
                _bold(expTr('形状相同（角相等），大小等比缩放')),
                const TextSpan(text: '。'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SimilarTrianglePainter extends CustomPainter {
  const _SimilarTrianglePainter({required this.k, required this.alpha});

  final double k;
  final double alpha;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 360.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final tri1cx = w * 0.28;
    final tri1cy = h * 0.62;
    final tri2cx = w * 0.72;
    final tri2cy = h * 0.62;
    final tri1 = _buildTriangle(tri1cx, tri1cy, 100, 80, alpha);
    final tri2 = _buildTriangle(tri2cx, tri2cy, 100 * k, 80 * k, alpha);

    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 0.4;
    for (var x = 0.0; x < w; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (var y = 0.0; y < h; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    final ratioPaint = Paint()
      ..color = _ink3.withValues(alpha: 0x44 / 255)
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      _dashedLine(
        canvas,
        Offset(tri1[i].x, tri1[i].y),
        Offset(tri2[i].x, tri2[i].y),
        ratioPaint,
        4,
        4,
      );
    }

    _drawTriangle(canvas, tri1, _blue, '');
    _drawTriangle(canvas, tri2, _teal, "'");

    final sl1 = _sideLengths(tri1);
    final sl2 = _sideLengths(tri2);
    _drawSideLabel(canvas, tri1[0], tri1[1], sl1.ab.toStringAsFixed(0), _blue);
    _drawSideLabel(canvas, tri1[1], tri1[2], sl1.bc.toStringAsFixed(0), _blue);
    _drawSideLabel(canvas, tri1[2], tri1[0], sl1.ca.toStringAsFixed(0), _blue);
    _drawSideLabel(canvas, tri2[0], tri2[1], sl2.ab.toStringAsFixed(0), _teal);
    _drawSideLabel(canvas, tri2[1], tri2[2], sl2.bc.toStringAsFixed(0), _teal);
    _drawSideLabel(canvas, tri2[2], tri2[0], sl2.ca.toStringAsFixed(0), _teal);

    _text(
      canvas,
      expTr('△ABC（原）'),
      tri1cx,
      h * 0.04,
      color: _blue,
      size: 14,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'top',
    );
    _text(
      canvas,
      "△A'B'C'（×${k.toStringAsFixed(1)}）",
      tri2cx,
      h * 0.04,
      color: _teal,
      size: 14,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'top',
    );
  }

  void _drawTriangle(
    Canvas canvas,
    List<_Pt> pts,
    Color color,
    String labelSuffix,
  ) {
    final path = Path()
      ..moveTo(pts[0].x, pts[0].y)
      ..lineTo(pts[1].x, pts[1].y)
      ..lineTo(pts[2].x, pts[2].y)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0x22 / 255));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = color,
    );
    const offset = 14.0;
    final verts = [
      (pt: pts[0], letter: 'A', dx: -1.0, dy: 1.0),
      (pt: pts[1], letter: 'B', dx: 1.0, dy: 1.0),
      (pt: pts[2], letter: 'C', dx: 0.0, dy: -1.0),
    ];
    for (final v in verts) {
      _text(
        canvas,
        '${v.letter}$labelSuffix',
        v.pt.x + v.dx * offset,
        v.pt.y + v.dy * offset,
        color: color,
        size: 13,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
    }
  }

  void _drawSideLabel(Canvas canvas, _Pt p1, _Pt p2, String text, Color color) {
    final mx = (p1.x + p2.x) / 2;
    final my = (p1.y + p2.y) / 2;
    final angle = math.atan2(p2.y - p1.y, p2.x - p1.x);
    final perp = angle + math.pi / 2;
    const d = 16.0;
    _text(
      canvas,
      text,
      mx + math.cos(perp) * d,
      my + math.sin(perp) * d,
      color: color,
      size: 12,
      align: TextAlign.center,
      baseline: 'middle',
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
  bool shouldRepaint(covariant _SimilarTrianglePainter oldDelegate) =>
      oldDelegate.k != k || oldDelegate.alpha != alpha;
}
