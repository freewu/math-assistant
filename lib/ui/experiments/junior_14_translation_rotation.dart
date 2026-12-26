import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 平移与旋转变换（初中 · 图形变换 · 变换）。
class Junior14TranslationRotation extends StatefulWidget {
  const Junior14TranslationRotation({super.key});

  @override
  State<Junior14TranslationRotation> createState() =>
      _Junior14TranslationRotationState();
}

class _Junior14TranslationRotationState
    extends State<Junior14TranslationRotation>
    with SingleTickerProviderStateMixin {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);

  String _mode = 'translate';
  double _dx = 2;
  double _dy = 1;
  int _rotDeg = 45;
  double _animProgress = 1;
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..addListener(_onTick);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _onTick() {
    final p = _animCtrl.value;
    final ease = p < 0.5 ? 2 * p * p : 1 - math.pow(-2 * p + 2, 2) / 2;
    setState(() => _animProgress = ease.toDouble());
  }

  void _setMode(String m) {
    setState(() {
      _mode = m;
      _animProgress = 1;
    });
  }

  void _playAnim() {
    if (_animCtrl.isAnimating) _animCtrl.stop();
    setState(() => _animProgress = 0);
    _animCtrl.forward(from: 0);
  }

  static String _numStr(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    return v.toStringAsFixed(1);
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _buildFeedback() {
    final dxStr = _numStr(_dx);
    final dyStr = _numStr(_dy);
    late final List<InlineSpan> spans;
    if (_mode == 'translate') {
      spans = [
        _bold(expTr('平移')),
        TextSpan(text: expTr('：图形上每个点向右移 ')),
        _bold(dxStr),
        TextSpan(text: expTr('，向上移 ')),
        _bold(dyStr),
        TextSpan(text: expTrf('。坐标变换：(x,y) → (x+{0}, y+{1})。\n', [dxStr, dyStr])),
        TextSpan(text: expTr('平移不改变图形的形状、大小、方向，只改变位置。')),
      ];
    } else if (_mode == 'rotate') {
      spans = [
        _bold(expTr('旋转')),
        TextSpan(text: expTr('：图形绕旋转中心逆时针转 ')),
        _bold('$_rotDeg°'),
        TextSpan(
          text:
              expTr('。坐标变换：(x,y) → (x·cosθ−y·sinθ, x·sinθ+y·cosθ)。\n旋转不改变形状和大小，改变方向。'),
        ),
      ];
    } else {
      spans = [
        _bold(expTr('平移+旋转的组合')),
        TextSpan(text: expTrf('：先旋转 {0}°，再平移 ({1}, {2})。两种变换都是', [_rotDeg, dxStr, dyStr])),
        _bold(expTr('刚体运动')),
        TextSpan(text: expTr('（保持形状和大小不变）。')),
      ];
    }
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 14,
          height: 1.7,
          color: Color(0xFF1A1814),
        ),
        children: spans,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _ModeBtn(
                label: expTr('平移'),
                active: _mode == 'translate',
                onTap: () => _setMode('translate'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ModeBtn(
                label: expTr('旋转'),
                active: _mode == 'rotate',
                onTap: () => _setMode('rotate'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ModeBtn(
                label: expTr('平移+旋转'),
                active: _mode == 'both',
                onTap: () => _setMode('both'),
              ),
            ),
          ],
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
            child: CustomPaint(
              painter: _TransformPainter(
                mode: _mode,
                dx: _dx,
                dy: _dy,
                rotRad: _rotDeg * math.pi / 180,
                t: _animProgress,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 10.0;
              final cols = constraints.maxWidth <= 470 ? 2 : 3;
              final width = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: width,
                    child: _SliderBlock(
                      label: expTr('平移 dx（横向）'),
                      value: _dx.toStringAsFixed(1),
                      valueColor: _blue,
                      slider: Slider(
                        min: -5,
                        max: 5,
                        divisions: 20,
                        value: _dx,
                        activeColor: _blue,
                        onChanged: (v) => setState(() {
                          _dx = v;
                          _animProgress = 1;
                        }),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _SliderBlock(
                      label: expTr('平移 dy（纵向）'),
                      value: _dy.toStringAsFixed(1),
                      valueColor: _blue,
                      slider: Slider(
                        min: -5,
                        max: 5,
                        divisions: 20,
                        value: _dy,
                        activeColor: _blue,
                        onChanged: (v) => setState(() {
                          _dy = v;
                          _animProgress = 1;
                        }),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _SliderBlock(
                      label: expTr('旋转角度 θ'),
                      value: '$_rotDeg°',
                      valueColor: _teal,
                      slider: Slider(
                        min: 0,
                        max: 360,
                        divisions: 360,
                        value: _rotDeg.toDouble(),
                        activeColor: _teal,
                        onChanged: (v) => setState(() {
                          _rotDeg = v.round();
                          _animProgress = 1;
                        }),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _playAnim,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 10),
              backgroundColor: _blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(expTr('▶ 播放动画'), style: TextStyle(fontSize: 14)),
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
          child: _buildFeedback(),
        ),
      ],
    );
  }
}

class _ModeBtn extends StatelessWidget {
  const _ModeBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2A5C8F) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? const Color(0xFF2A5C8F) : const Color(0xFFE4E2DA),
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: active ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _SliderBlock extends StatelessWidget {
  const _SliderBlock({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.slider,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Widget slider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(height: 30, child: slider),
      ],
    );
  }
}

class _TransformPainter extends CustomPainter {
  const _TransformPainter({
    required this.mode,
    required this.dx,
    required this.dy,
    required this.rotRad,
    required this.t,
  });

  final String mode;
  final double dx;
  final double dy;
  final double rotRad;
  final double t;

  static const _scale = 40.0;
  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _tealL = Color(0xFFE1F5EE);
  static const _amber = Color(0xFF854F0B);
  static const _border = Color(0xFFE4E2DA);
  static const _ink2 = Color(0xFF6B6860);

  static const _shape = [
    (x: 0.0, y: 1.2),
    (x: 0.8, y: 0.4),
    (x: 0.4, y: 0.4),
    (x: 0.4, y: -0.6),
    (x: -0.4, y: -0.6),
    (x: -0.4, y: 0.4),
    (x: -0.8, y: 0.4),
  ];

  static ({double x, double y}) _transformPoint(
    double px,
    double py,
    double dx,
    double dy,
    double rotRad,
  ) {
    final cos = math.cos(rotRad);
    final sin = math.sin(rotRad);
    final rx = px * cos - py * sin;
    final ry = px * sin + py * cos;
    return (x: rx + dx, y: ry + dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const h = 360.0;
    final w = size.width;
    final cx = w / 2;
    final cy = h / 2;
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

    var tdx = 0.0;
    var tdy = 0.0;
    var trot = 0.0;
    if (mode == 'translate' || mode == 'both') {
      tdx = dx * t;
      tdy = dy * t;
    }
    if (mode == 'rotate' || mode == 'both') {
      trot = rotRad * t;
    }

    final transformed = [
      for (final p in _shape) _transformPoint(p.x, p.y, tdx, tdy, trot),
    ];

    if (mode == 'rotate' || mode == 'both') {
      final center = Offset(cx, cy);
      canvas.drawCircle(
        center,
        8,
        Paint()..color = _amber.withValues(alpha: 0x88 / 255),
      );
      canvas.drawCircle(
        center,
        8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _amber,
      );
      _text(
        canvas,
        expTr('旋转中心'),
        cx + 10,
        cy - 4,
        color: _amber,
        size: 12,
        align: TextAlign.left,
        baseline: 'bottom',
      );
    }

    _drawShape(
      canvas,
      [for (final p in _shape) (x: p.x, y: p.y)],
      cx,
      cy,
      _blueL.withValues(alpha: (0x88 / 255) * 0.5),
      _blue.withValues(alpha: (0x66 / 255) * 0.5),
    );
    _drawShape(canvas, transformed, cx, cy, _tealL, _teal);

    if (t > 0.05) {
      _drawTrail(canvas, _shape, transformed, cx, cy);
    }

    // 居中原点 (0,0) 即画布中心，原图形质心偏移
    final c1SumX = _shape.fold<double>(0, (s, p) => s + p.x);
    final c1SumY = _shape.fold<double>(0, (s, p) => s + p.y);
    final c2SumX = transformed.fold<double>(0, (s, p) => s + p.x);
    final c2SumY = transformed.fold<double>(0, (s, p) => s + p.y);
    final label1x = cx + c1SumX / _shape.length * _scale;
    final label1y = cy - c1SumY / _shape.length * _scale;
    final label2x = cx + c2SumX / transformed.length * _scale;
    final label2y = cy - c2SumY / transformed.length * _scale;
    _text(
      canvas,
      expTr('原图形'),
      label1x,
      label1y + 20,
      color: _blue.withValues(alpha: 0x88 / 255),
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'top',
    );
    _text(
      canvas,
      expTr('变换后'),
      label2x,
      label2y + 20,
      color: _teal,
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'top',
    );
  }

  void _drawShape(
    Canvas canvas,
    List<({double x, double y})> pts,
    double cx,
    double cy,
    Color fill,
    Color stroke,
  ) {
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = cx + pts[i].x * _scale;
      final y = cy - pts[i].y * _scale;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = stroke,
    );
  }

  void _drawTrail(
    Canvas canvas,
    List<({double x, double y})> from,
    List<({double x, double y})> to,
    double cx,
    double cy,
  ) {
    final c1x = from.fold<double>(0, (s, p) => s + p.x) / from.length;
    final c1y = from.fold<double>(0, (s, p) => s + p.y) / from.length;
    final c2x = to.fold<double>(0, (s, p) => s + p.x) / to.length;
    final c2y = to.fold<double>(0, (s, p) => s + p.y) / to.length;
    final p1 = Offset(cx + c1x * _scale, cy - c1y * _scale);
    final p2 = Offset(cx + c2x * _scale, cy - c2y * _scale);
    final paint = Paint()
      ..color = _amber
      ..strokeWidth = 1.5;
    _dashedLine(canvas, p1, p2, paint, 5, 3);
    final angle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
    final head = Path()
      ..moveTo(p2.dx, p2.dy)
      ..lineTo(
        p2.dx - 12 * math.cos(angle - 0.4),
        p2.dy - 12 * math.sin(angle - 0.4),
      )
      ..lineTo(
        p2.dx - 12 * math.cos(angle + 0.4),
        p2.dy - 12 * math.sin(angle + 0.4),
      )
      ..close();
    canvas.drawPath(head, Paint()..color = _amber);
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
    TextAlign align = TextAlign.left,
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
  bool shouldRepaint(covariant _TransformPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.dx != dx ||
      oldDelegate.dy != dy ||
      oldDelegate.rotRad != rotRad ||
      oldDelegate.t != t;
}
