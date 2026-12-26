import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 三角恒等变换演示器（高中 · 三角函数 · 变换）。
class Senior04TrigIdentityTransform extends StatefulWidget {
  const Senior04TrigIdentityTransform({super.key});

  @override
  State<Senior04TrigIdentityTransform> createState() =>
      _Senior04TrigIdentityTransformState();
}

class _Senior04TrigIdentityTransformState
    extends State<Senior04TrigIdentityTransform> {
  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _tealL = Color(0xFFE1F5EE);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);
  static const _bg = Color(0xFFF7F6F2);

  String _mode = 'add';
  int _alpha = 30;
  int _beta = 45;

  static final _modes = [
    ('add', expTr('sin/cos 加法公式')),
    ('double', expTr('二倍角公式')),
    ('aux', expTr('辅助角公式')),
  ];

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  TextSpan _br() => const TextSpan(text: '\n');

  Widget _sliderRow({
    required String label,
    required String valueText,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: _ink2)),
              Text(
                valueText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _blue,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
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
              value: value.toDouble(),
              min: 0,
              max: 360,
              divisions: 360,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sliderRow(
            label: expTr('角 α'),
            valueText: '$_alpha°',
            value: _alpha,
            onChanged: (v) => setState(() => _alpha = v),
          ),
          if (_mode == 'add')
            _sliderRow(
              label: expTr('角 β'),
              valueText: '$_beta°',
              value: _beta,
              onChanged: (v) => setState(() => _beta = v),
            ),
        ],
      ),
    );
  }

  List<InlineSpan> _formulaSpans() {
    final a = _alpha * math.pi / 180;
    final b = _beta * math.pi / 180;
    final sa = math.sin(a);
    final ca = math.cos(a);
    final sb = math.sin(b);
    final cb = math.cos(b);
    final sab = math.sin(a + b);
    final cab = math.cos(a + b);
    final s2a = math.sin(2 * a);
    final c2a = math.cos(2 * a);

    if (_mode == 'add') {
      return [
        _bold('sin(α+β) = sinα·cosβ + cosα·sinβ'),
        _br(),
        TextSpan(
          text:
              '= ${sa.toStringAsFixed(3)}×${cb.toStringAsFixed(3)} + ''${ca.toStringAsFixed(3)}×${sb.toStringAsFixed(3)}',
        ),
        _br(),
        TextSpan(
          text:
              '= ${(sa * cb).toStringAsFixed(3)} + ''${(ca * sb).toStringAsFixed(3)} = ',
        ),
        _bold(sab.toStringAsFixed(3)),
        _br(),
        _br(),
        _bold('cos(α+β) = cosα·cosβ − sinα·sinβ'),
        _br(),
        TextSpan(
          text:
              '= ${ca.toStringAsFixed(3)}×${cb.toStringAsFixed(3)} − ''${sa.toStringAsFixed(3)}×${sb.toStringAsFixed(3)} = ',
        ),
        _bold(cab.toStringAsFixed(3)),
      ];
    }
    if (_mode == 'double') {
      return [
        _bold('sin2α = 2sinα·cosα'),
        _br(),
        TextSpan(
          text:
              '= 2×${sa.toStringAsFixed(3)}×${ca.toStringAsFixed(3)} = ',
        ),
        _bold(s2a.toStringAsFixed(3)),
        _br(),
        _br(),
        _bold('cos2α = cos²α − sin²α'),
        _br(),
        TextSpan(
          text:
              '= ${(ca * ca).toStringAsFixed(3)} − ''${(sa * sa).toStringAsFixed(3)} = ',
        ),
        _bold(c2a.toStringAsFixed(3)),
        _br(),
        const TextSpan(text: '= 1−2sin²α = '),
        _bold((1 - 2 * sa * sa).toStringAsFixed(3)),
        _br(),
        const TextSpan(text: '= 2cos²α−1 = '),
        _bold((2 * ca * ca - 1).toStringAsFixed(3)),
      ];
    }
    return [
      _bold(expTr('辅助角公式')),
      _br(),
      const TextSpan(text: 'a·sinx + b·cosx = R·sin(x+φ)'),
      _br(),
      TextSpan(text: expTr('其中 R = √(a²+b²)，tan φ = b/a')),
      _br(),
      _br(),
      TextSpan(text: expTrf('当前 α={0}°：', [_alpha])),
      _br(),
      TextSpan(text: expTrf('sinα = {0}（纵投影）', [sa.toStringAsFixed(3)])),
      _br(),
      TextSpan(text: expTrf('cosα = {0}（横投影）', [ca.toStringAsFixed(3)])),
      _br(),
      const TextSpan(text: 'R = √(sin²α+cos²α) = '),
      _bold('1'),
    ];
  }

  List<(String, String)> _valueItems() {
    final a = _alpha * math.pi / 180;
    final b = _beta * math.pi / 180;
    final sa = math.sin(a);
    final ca = math.cos(a);
    if (_mode == 'add') {
      return [
        ('sinα', sa.toStringAsFixed(4)),
        ('cosα', ca.toStringAsFixed(4)),
        ('sinβ', math.sin(b).toStringAsFixed(4)),
        ('cosβ', math.cos(b).toStringAsFixed(4)),
      ];
    }
    if (_mode == 'double') {
      return [
        ('sinα', sa.toStringAsFixed(4)),
        ('cosα', ca.toStringAsFixed(4)),
        ('sin2α', math.sin(2 * a).toStringAsFixed(4)),
        ('cos2α', math.cos(2 * a).toStringAsFixed(4)),
      ];
    }
    final tanStr = ca.abs() > 0.001
        ? (sa / ca).toStringAsFixed(4)
        : '∞';
    return [
      ('sinα', sa.toStringAsFixed(4)),
      ('cosα', ca.toStringAsFixed(4)),
      ('tanα', tanStr),
      ('R', '1.0000'),
    ];
  }

  Widget _valueItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: _ink2)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: _ink,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValues() {
    final items = _valueItems();
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 4));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _valueItem(items[i].$1, items[i].$2)),
            const SizedBox(width: 4),
            Expanded(
              child: i + 1 < items.length
                  ? _valueItem(items[i + 1].$1, items[i + 1].$2)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }

  (String, String) _feedbackParts() {
    if (_mode == 'add') {
      return (
        expTr('加法公式'),
        expTr('：两角之和的正弦/余弦，等于单位圆上对应点的投影之和。红线=sin(α+β)为纵坐标，棕线=cos(α+β)为横坐标。'),
      );
    }
    if (_mode == 'double') {
      return (
        expTr('二倍角公式'),
        expTr('：二倍角=将α在单位圆上"走两步"。sin2α=2sinα cosα 可从加法公式令β=α直接推导。cos2α有三种等价形式，都来自 cos²α+sin²α=1。'),
      );
    }
    return (
      expTr('辅助角公式'),
      expTr('：a·sinx + b·cosx 可用一个正弦波 R·sin(x+φ) 来表示。红线是 sinα（纵分量），棕线是 cosα（横分量），两者构成直角三角形，斜边长=1（半径）。'),
    );
  }

  Widget _buildCanvas() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return CustomPaint(
              size: Size(width, 300),
              painter: _TrigIdentityPainter(
                mode: _mode,
                alpha: _alpha,
                beta: _beta,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSliderBox(),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _blueL,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 13,
                height: 1.8,
                color: _blue,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              children: _formulaSpans(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildValues(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _modes.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _mode = _modes[i].$1),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _mode == _modes[i].$1 ? _blue : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _mode == _modes[i].$1 ? _blue : _border,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        _modes[i].$2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _mode == _modes[i].$1
                              ? Colors.white
                              : _ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth <= 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildCanvas(),
                  const SizedBox(height: 10),
                  _buildPanel(),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildCanvas()),
                const SizedBox(width: 10),
                Expanded(child: _buildPanel()),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: _tealL,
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
                            fontSize: 13,
                            height: 1.7,
                            color: _ink,
                          ),
                          children: [
                            _bold(_feedbackParts().$1),
                            TextSpan(text: _feedbackParts().$2),
                          ],
                        ),
                      ),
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

class _TrigIdentityPainter extends CustomPainter {
  const _TrigIdentityPainter({
    required this.mode,
    required this.alpha,
    required this.beta,
  });

  final String mode;
  final int alpha;
  final int beta;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink3 = Color(0xFFA8A69F);
  static const _circle = Color(0xFFC8C5BE);
  static const _red = Color(0xFFDC2626);

  static const _mono = [FontFeature.tabularFigures()];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 300.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final cx = w / 2;
    const cy = h / 2;
    final r = math.min(w, h) * 0.38;

    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _circle,
    );

    final axisPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _ink3;
    canvas.drawLine(
      Offset(cx - r - 15, cy),
      Offset(cx + r + 15, cy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(cx, cy - r - 15),
      Offset(cx, cy + r + 15),
      axisPaint,
    );

    _text(canvas, 'x', cx + r + 20, cy + 4, color: _ink3, size: 10);
    _text(
      canvas,
      'y',
      cx + 4,
      cy - r - 8,
      color: _ink3,
      size: 10,
      align: TextAlign.left,
      baseline: 'alphabetic',
    );

    final a = alpha * math.pi / 180;
    final b = beta * math.pi / 180;

    if (mode == 'add') {
      _drawAdd(canvas, cx, cy, r, a, b);
    } else if (mode == 'double') {
      _drawDouble(canvas, cx, cy, r, a);
    } else {
      _drawAux(canvas, cx, cy, r, a);
    }
  }

  void _drawAdd(
    Canvas canvas,
    double cx,
    double cy,
    double r,
    double a,
    double b,
  ) {
    final blueArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _blue.withValues(alpha: 0x44 / 255);
    final arc1 = Path()
      ..moveTo(cx, cy)
      ..arcTo(
        Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.25),
        0,
        -a,
        false,
      );
    canvas.drawPath(arc1, blueArc);

    final tealArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _teal.withValues(alpha: 0x44 / 255);
    final arc2 = Path()
      ..moveTo(cx, cy)
      ..arcTo(
        Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.3),
        -a,
        -b,
        false,
      );
    canvas.drawPath(arc2, tealArc);

    final ax = cx + r * math.cos(a);
    final ay = cy - r * math.sin(a);
    final bx = cx + r * math.cos(a + b);
    final by = cy - r * math.sin(a + b);

    canvas.drawLine(
      Offset(cx, cy),
      Offset(ax, ay),
      Paint()
        ..strokeWidth = 2
        ..color = _blue,
    );
    canvas.drawLine(
      Offset(cx, cy),
      Offset(bx, by),
      Paint()
        ..strokeWidth = 2
        ..color = _teal,
    );

    canvas.drawLine(
      Offset(bx, cy),
      Offset(bx, by),
      Paint()
        ..strokeWidth = 2.5
        ..color = _red,
    );
    canvas.drawLine(
      Offset(cx, by),
      Offset(bx, by),
      Paint()
        ..strokeWidth = 2.5
        ..color = _amber,
    );

    _text(
      canvas,
      'sin(α+β)',
      bx + 4,
      (by + cy) / 2,
      color: _red,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );
    _text(
      canvas,
      'cos(α+β)',
      (cx + bx) / 2,
      by + 4,
      color: _amber,
      size: 11,
      weight: FontWeight.w700,
      baseline: 'top',
    );

    _drawDot(canvas, ax, ay, _blue, 'A(α)');
    _drawDot(canvas, bx, by, _teal, 'B(α+β)');

    _text(
      canvas,
      'α',
      cx + r * 0.32 * math.cos(a / 2),
      cy - r * 0.32 * math.sin(a / 2),
      color: _blue,
      size: 12,
      baseline: 'middle',
    );
    _text(
      canvas,
      'β',
      cx + r * 0.36 * math.cos(a + b / 2),
      cy - r * 0.36 * math.sin(a + b / 2),
      color: _teal,
      size: 12,
      baseline: 'middle',
    );
  }

  void _drawDouble(
    Canvas canvas,
    double cx,
    double cy,
    double r,
    double a,
  ) {
    final ax = cx + r * math.cos(a);
    final ay = cy - r * math.sin(a);
    final a2x = cx + r * math.cos(2 * a);
    final a2y = cy - r * math.sin(2 * a);

    _dashedLine(
      canvas,
      Offset(cx + r, cy),
      Offset(ax, ay),
      Paint()
        ..strokeWidth = 1
        ..color = _circle,
      3,
      3,
    );

    canvas.drawLine(
      Offset(cx, cy),
      Offset(ax, ay),
      Paint()
        ..strokeWidth = 2
        ..color = _blue,
    );
    canvas.drawLine(
      Offset(cx, cy),
      Offset(a2x, a2y),
      Paint()
        ..strokeWidth = 2
        ..color = _teal,
    );

    canvas.drawLine(
      Offset(a2x, cy),
      Offset(a2x, a2y),
      Paint()
        ..strokeWidth = 2.5
        ..color = _red,
    );
    _text(
      canvas,
      'sin2α',
      a2x + 4,
      (a2y + cy) / 2,
      color: _red,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );

    canvas.drawLine(
      Offset(cx, a2y),
      Offset(a2x, a2y),
      Paint()
        ..strokeWidth = 2.5
        ..color = _amber,
    );
    _text(
      canvas,
      'cos2α',
      (cx + a2x) / 2,
      a2y + 4,
      color: _amber,
      size: 11,
      weight: FontWeight.w700,
      baseline: 'top',
    );

    _dashedLine(
      canvas,
      Offset(ax, cy),
      Offset(ax, ay),
      Paint()
        ..strokeWidth = 1.5
        ..color = _blue.withValues(alpha: 0x88 / 255),
      4,
      2,
    );
    _text(
      canvas,
      'sinα',
      ax - 4,
      (ay + cy) / 2,
      color: _blue,
      size: 11,
      align: TextAlign.right,
      baseline: 'middle',
    );

    _drawDot(canvas, ax, ay, _blue, 'α');
    _drawDot(canvas, a2x, a2y, _teal, '2α');

    _text(
      canvas,
      'α',
      cx + r * 0.3 * math.cos(a / 2),
      cy - r * 0.3 * math.sin(a / 2),
      color: _blue,
      size: 12,
      baseline: 'middle',
    );
    _text(
      canvas,
      '2α',
      cx + r * 0.22 * math.cos(a),
      cy - r * 0.22 * math.sin(a),
      color: _teal,
      size: 12,
      baseline: 'middle',
    );
  }

  void _drawAux(
    Canvas canvas,
    double cx,
    double cy,
    double r,
    double a,
  ) {
    final ax = cx + r * math.cos(a);
    final ay = cy - r * math.sin(a);

    canvas.drawLine(
      Offset(cx, cy),
      Offset(ax, ay),
      Paint()
        ..strokeWidth = 2
        ..color = _blue,
    );

    canvas.drawLine(
      Offset(ax, cy),
      Offset(ax, ay),
      Paint()
        ..strokeWidth = 2.5
        ..color = _red,
    );
    canvas.drawLine(
      Offset(cx, cy),
      Offset(ax, cy),
      Paint()
        ..strokeWidth = 2.5
        ..color = _amber,
    );

    const sq = 8.0;
    canvas.drawRect(
      Rect.fromLTWH(ax - sq, cy - sq, sq, sq),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF888888),
    );

    _text(
      canvas,
      'sinα',
      ax + 5,
      (ay + cy) / 2,
      color: _red,
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );
    _text(
      canvas,
      'cosα',
      (cx + ax) / 2,
      cy + 5,
      color: _amber,
      size: 12,
      weight: FontWeight.w700,
      baseline: 'top',
    );
    _text(
      canvas,
      '1',
      ax + 5,
      ay - 2,
      color: _blue,
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'bottom',
    );

    final arc = Path()
      ..moveTo(cx, cy)
      ..arcTo(
        Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.2),
        0,
        -a,
        false,
      );
    canvas.drawPath(
      arc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _blue.withValues(alpha: 0x44 / 255),
    );
    _text(
      canvas,
      'α',
      cx + r * 0.25 * math.cos(a / 2),
      cy - r * 0.25 * math.sin(a / 2),
      color: _blue,
      size: 12,
      baseline: 'middle',
    );

    _drawDot(canvas, ax, ay, _blue, 'P');
  }

  void _drawDot(Canvas canvas, double x, double y, Color color, String label) {
    canvas.drawCircle(Offset(x, y), 5, Paint()..color = color);
    _text(
      canvas,
      label,
      x + 7,
      y - 3,
      color: color,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'bottom',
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
          fontFeatures: _mono,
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
  bool shouldRepaint(covariant _TrigIdentityPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.alpha != alpha ||
      oldDelegate.beta != beta;
}
