import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 优化问题模拟器（高中 · 导数应用 · 逼近）。
class Senior06OptimizationProblemSimulator extends StatefulWidget {
  const Senior06OptimizationProblemSimulator({super.key});

  @override
  State<Senior06OptimizationProblemSimulator> createState() =>
      _Senior06OptimizationProblemSimulatorState();
}

class _OptScene {
  const _OptScene({
    required this.key,
    required this.name,
    required this.desc,
    required this.xMin,
    required this.xMax,
    required this.xOpt,
    required this.f,
    required this.df,
    required this.yLabel,
    required this.xLabel,
    required this.formula,
    required this.optLabel,
  });

  final String key;
  final String name;
  final String desc;
  final double xMin;
  final double xMax;
  final double xOpt;
  final double Function(double) f;
  final double Function(double) df;
  final String yLabel;
  final String xLabel;
  final String formula;
  final String optLabel;
}

final Map<String, _OptScene> _scenes = {
  'fence': _OptScene(
    key: 'fence',
    name: expTr('围栏最大面积'),
    desc:
        expTr('总围栏长度 L = 40m，围成一个矩形，宽为 x，则长为 (L/2 - x)。\n面积 A(x) = x × (20 - x)，在 x ∈ [0, 20]。'),
    xMin: 0.5,
    xMax: 19.5,
    xOpt: 10,
    f: (x) => x * (20 - x),
    df: (x) => 20 - 2 * x,
    yLabel: expTr('面积 A (m²)'),
    xLabel: expTr('宽 x (m)'),
    formula: "A(x) = x(20-x) = 20x - x²，A'(x) = 20-2x = 0 → x = 10",
    optLabel: 'A_max = 100 m²',
  ),
  'profit': _OptScene(
    key: 'profit',
    name: expTr('利润最大化'),
    desc:
        expTr('商品定价 p 元，需求量 q = 100 - 2p（件）。成本 c = 10 元/件。\n利润 π(p) = (p-10)(100-2p)，在 p ∈ [10, 50]。'),
    xMin: 11,
    xMax: 49,
    xOpt: 30,
    f: (p) => (p - 10) * (100 - 2 * p),
    df: (p) => (100 - 2 * p) + (p - 10) * (-2),
    yLabel: expTr('利润 π (元)'),
    xLabel: expTr('价格 p (元)'),
    formula: "π(p) = (p-10)(100-2p)，π'(p) = 80-4p = 0 → p = 30",
    optLabel: expTr('π_max = 800 元'),
  ),
  'box': _OptScene(
    key: 'box',
    name: expTr('剪角折盒最大体积'),
    desc:
        expTr('正方形纸板边长 12cm，四角各剪去边长 x 的小正方形后折叠成盒子。\n体积 V(x) = x(12-2x)²，在 x ∈ [0, 6]。'),
    xMin: 0.2,
    xMax: 5.8,
    xOpt: 2,
    f: (x) => x * math.pow(12 - 2 * x, 2).toDouble(),
    df: (x) =>
        math.pow(12 - 2 * x, 2).toDouble() +
        x * 2 * (12 - 2 * x) * (-2),
    yLabel: expTr('体积 V (cm³)'),
    xLabel: expTr('剪角边长 x (cm)'),
    formula: "V(x) = x(12-2x)²，V'(x) = (12-2x)(12-6x) = 0 → x = 2",
    optLabel: 'V_max = 128 cm³',
  ),
};

class _Senior06OptimizationProblemSimulatorState
    extends State<Senior06OptimizationProblemSimulator> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _tealL = Color(0xFFE1F5EE);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  static final _sceneButtons = [
    ('fence', expTr('🏠 围栏最大面积')),
    ('profit', expTr('📈 利润最大化')),
    ('box', expTr('📦 剪角折盒最大体积')),
  ];

  String _scene = 'fence';
  double _xCur = 10;

  void _setScene(String key) {
    final sc = _scenes[key]!;
    setState(() {
      _scene = key;
      _xCur = (sc.xMin + sc.xMax) / 2;
    });
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  List<InlineSpan> _feedbackSpans() {
    final sc = _scenes[_scene]!;
    final x = _xCur.clamp(sc.xMin, sc.xMax).toDouble();
    final dy = sc.df(x);
    final List<InlineSpan> msg;
    if (dy.abs() < 0.5) {
      msg = [
        TextSpan(text: expTr('当前 f\'(x) ≈ 0，')),
        _bold(expTr('这正是极值点附近')),
        TextSpan(text: expTr('！切线水平，函数到达最高/最低点。')),
      ];
    } else if (dy > 0) {
      msg = [
        TextSpan(text: expTrf('当前 f\'(x) = {0} > 0，函数', [dy.toStringAsFixed(2)])),
        _bold(expTr('仍在上升')),
        TextSpan(text: expTr('，向右移动可以增大目标值。')),
      ];
    } else {
      msg = [
        TextSpan(text: expTrf('当前 f\'(x) = {0} < 0，函数', [dy.toStringAsFixed(2)])),
        _bold(expTr('已在下降')),
        TextSpan(text: expTr('，向左移动可以增大目标值。')),
      ];
    }
    return [
      _bold(sc.name),
      const TextSpan(text: '：'),
      ...msg,
      const TextSpan(text: '\n'),
      TextSpan(text: sc.formula),
      const TextSpan(text: '\n'),
      _bold(expTrf('最优值：{0}', [sc.optLabel])),
    ];
  }

  Widget _buildCanvas(_OptScene sc, double width) {
    void handleDrag(Offset local) {
      const padL = 70.0;
      const padR = 20.0;
      final chartW = width - padL - padR;
      final x = sc.xMin + (local.dx - padL) / chartW * (sc.xMax - sc.xMin);
      setState(() {
        _xCur = x.clamp(sc.xMin, sc.xMax).toDouble();
      });
    }

    return Container(
      height: 380,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (d) => handleDrag(d.localPosition),
          onPanUpdate: (d) => handleDrag(d.localPosition),
          child: CustomPaint(
            size: Size(width, 380),
            painter: _OptimizationPainter(scene: sc, xCur: _xCur),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sc = _scenes[_scene]!;
    return ExperimentLayout(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _sceneButtons.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _setScene(_sceneButtons[i].$1),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _scene == _sceneButtons[i].$1
                            ? _blue
                            : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _scene == _sceneButtons[i].$1
                              ? _blue
                              : _border,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        _sceneButtons[i].$2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _scene == _sceneButtons[i].$1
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
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            return _buildCanvas(sc, constraints.maxWidth);
          },
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _border),
          ),
          child: Text(
            sc.desc,
            style: const TextStyle(fontSize: 13, height: 1.7, color: _ink2),
          ),
        ),
        const SizedBox(height: 12),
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
                            fontSize: 14,
                            height: 1.7,
                            color: _ink,
                          ),
                          children: _feedbackSpans(),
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

class _OptimizationPainter extends CustomPainter {
  const _OptimizationPainter({required this.scene, required this.xCur});

  final _OptScene scene;
  final double xCur;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _amberD = Color(0xFFC47A0E);
  static const _amberL = Color(0xFFFAEEDA);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);

  static const _padL = 70.0;
  static const _padR = 20.0;
  static const _padT = 20.0;
  static const _padB = 40.0;
  static const _chartFrac = 0.5;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 380.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    const sceneH = h * (1 - _chartFrac);
    const chartTop = h * (1 - _chartFrac) + _padT;
    const chartH = h * _chartFrac - _padT - _padB;
    final chartW = w - _padL - _padR;

    // 上半区：场景示意
    _drawSceneIllustration(canvas, w, sceneH, xCur);

    // 分隔线
    canvas.drawLine(
      const Offset(0, sceneH),
      Offset(w, sceneH),
      Paint()
        ..strokeWidth = 1
        ..color = _border,
    );

    // 值域
    final ys = <double>[];
    for (var i = 0; i <= 100; i++) {
      ys.add(scene.f(scene.xMin + i / 100 * (scene.xMax - scene.xMin)));
    }
    final yMax = ys.reduce(math.max) * 1.1;
    final yMin = math.min(0.0, ys.reduce(math.min));

    double toY(double y) =>
        chartTop + chartH - (y - yMin) / (yMax - yMin) * chartH;

    double xToCanvas(double x) =>
        _padL + (x - scene.xMin) / (scene.xMax - scene.xMin) * chartW;

    // 网格
    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 1;
    for (final p in [0.25, 0.5, 0.75, 1.0]) {
      final yy = chartTop + chartH - p * chartH;
      _dashedLine(
        canvas,
        Offset(_padL, yy),
        Offset(w - _padR, yy),
        gridPaint,
        3,
        3,
      );
      _text(
        canvas,
        (yMin + p * (yMax - yMin)).toStringAsFixed(0),
        _padL - 3,
        yy,
        color: _ink3,
        size: 10,
        align: TextAlign.right,
        baseline: 'middle',
      );
    }

    // 坐标轴
    final axisPaint = Paint()
      ..color = _ink
      ..strokeWidth = 1.5;
    canvas.drawLine(
      const Offset(_padL, chartTop),
      const Offset(_padL, chartTop + chartH),
      axisPaint,
    );
    canvas.drawLine(
      const Offset(_padL, chartTop + chartH),
      Offset(w - _padR, chartTop + chartH),
      axisPaint,
    );

    // 函数曲线
    final curve = Path();
    for (var px = 0; px <= chartW; px++) {
      final x = scene.xMin + px / chartW * (scene.xMax - scene.xMin);
      final yy = toY(scene.f(x));
      if (px == 0) {
        curve.moveTo(_padL + px, yy);
      } else {
        curve.lineTo(_padL + px, yy);
      }
    }
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _blue,
    );

    // 最优点
    final xOpt = scene.xOpt;
    final yOpt = scene.f(xOpt);
    final xOptPx = xToCanvas(xOpt);
    final yOptPx = toY(yOpt);
    final tealDash = Paint()
      ..color = _teal
      ..strokeWidth = 1.5;
    _dashedLine(
      canvas,
      Offset(xOptPx, chartTop),
      Offset(xOptPx, yOptPx),
      tealDash,
      4,
      3,
    );
    _dashedLine(
      canvas,
      Offset(_padL, yOptPx),
      Offset(xOptPx, yOptPx),
      tealDash,
      4,
      3,
    );
    canvas.drawCircle(Offset(xOptPx, yOptPx), 6, Paint()..color = _teal);
    _text(
      canvas,
      expTrf('最大值 {0}（x={1}）', [yOpt.toStringAsFixed(1), _jsNum(xOpt)]),
      xOptPx + 8,
      yOptPx - 2,
      color: _teal,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'bottom',
    );

    // 当前 x 指示
    final xc = xCur.clamp(scene.xMin, scene.xMax).toDouble();
    final yCur = scene.f(xc);
    final xcPx = xToCanvas(xc);
    final ycPx = toY(yCur);
    final amberDash = Paint()
      ..color = _amber
      ..strokeWidth = 1.5;
    _dashedLine(
      canvas,
      Offset(xcPx, chartTop + chartH),
      Offset(xcPx, ycPx),
      amberDash,
      4,
      3,
    );
    canvas.drawCircle(Offset(xcPx, ycPx), 7, Paint()..color = _amber);
    _text(
      canvas,
      'X',
      xcPx,
      ycPx,
      color: Colors.white,
      size: 10,
      weight: FontWeight.w700,
      baseline: 'middle',
    );

    // 当前点切线
    final slope = scene.df(xc);
    final tangLen = chartW * 0.08;
    final dyScale = chartH / (yMax - yMin);
    final dx =
        tangLen / math.sqrt(1 + slope * slope * dyScale * dyScale);
    canvas.drawLine(
      Offset(xcPx - dx, ycPx + slope * dx * dyScale),
      Offset(xcPx + dx, ycPx - slope * dx * dyScale),
      Paint()
        ..strokeWidth = 1.5
        ..color = _amberD.withValues(alpha: 0xAA / 255),
    );

    // 导数数值标签
    _text(
      canvas,
      'x=${xc.toStringAsFixed(2)}, f(x)=${yCur.toStringAsFixed(1)}, '"f'(x)=${slope.toStringAsFixed(2)}",
      _padL + 4,
      chartTop + 2,
      color: _amber,
      size: 11,
      align: TextAlign.left,
      baseline: 'top',
    );

    // 坐标轴标签
    _text(
      canvas,
      scene.xLabel,
      _padL + chartW / 2,
      chartTop + chartH + 6,
      color: _ink2,
      size: 11,
      baseline: 'top',
    );
    canvas.save();
    canvas.translate(14, chartTop + chartH / 2);
    canvas.rotate(-math.pi / 2);
    _text(
      canvas,
      scene.yLabel,
      0,
      0,
      color: _ink2,
      size: 11,
      baseline: 'middle',
    );
    canvas.restore();
  }

  void _drawSceneIllustration(
    Canvas canvas,
    double w,
    double sceneH,
    double x,
  ) {
    switch (scene.key) {
      case 'fence':
        _drawFenceScene(canvas, w, sceneH, x);
      case 'profit':
        _drawProfitScene(canvas, w, sceneH, x);
      case 'box':
        _drawBoxScene(canvas, w, sceneH, x);
    }
  }

  void _drawFenceScene(
    Canvas canvas,
    double w,
    double sceneH,
    double xRaw,
  ) {
    final x = xRaw.clamp(scene.xMin, scene.xMax).toDouble();
    final len = 20 - x;
    final scale = math.min((w - 60) / 20, (sceneH - 50) / 20);
    final cx = w / 2;
    final cy = sceneH / 2;
    final rw = x * scale;
    final rh = len * scale;
    final rx = cx - rw / 2;
    final ry = cy - rh / 2;
    final rect = Rect.fromLTWH(rx, ry, rw, rh);
    canvas.drawRect(rect, Paint()..color = const Color(0xFFE8F5E9));
    canvas.drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _amber,
    );
    _text(
      canvas,
      expTrf('宽 = {0}m', [x.toStringAsFixed(1)]),
      cx,
      ry - 2,
      color: _ink,
      size: 13,
      weight: FontWeight.w700,
      baseline: 'bottom',
    );
    _text(
      canvas,
      expTrf('长 = {0}m', [len.toStringAsFixed(1)]),
      rx + rw + 6,
      cy,
      color: _ink,
      size: 13,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );
    _text(
      canvas,
      'A = ${(x * len).toStringAsFixed(1)} m²',
      cx,
      cy,
      color: _blue,
      size: 14,
      weight: FontWeight.w700,
      baseline: 'middle',
    );
    _text(
      canvas,
      expTr('← 拖动图表调整宽度 →'),
      cx,
      sceneH - 8,
      color: _ink2,
      size: 12,
      baseline: 'middle',
    );
  }

  void _drawProfitScene(
    Canvas canvas,
    double w,
    double sceneH,
    double pRaw,
  ) {
    final p = pRaw.clamp(scene.xMin, scene.xMax).toDouble();
    final q = 100 - 2 * p;
    final profit = (p - 10) * q;
    final cx = w * 0.5;
    final cy = sceneH * 0.5;
    const barW = 40.0;
    final scale = sceneH * 0.45 / 800;
    final rect = Rect.fromLTWH(
      cx - barW / 2,
      cy - profit * scale,
      barW,
      profit * scale,
    );
    final barColor = profit > 0 ? _blue : _amber;
    canvas.drawRect(
      rect,
      Paint()..color = profit > 0 ? _blueL : _amberL,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = barColor,
    );
    _text(
      canvas,
      expTrf('定价 = {0}元', [p.toStringAsFixed(0)]),
      cx,
      cy - profit * scale - 4,
      color: _ink,
      size: 14,
      weight: FontWeight.w700,
      baseline: 'bottom',
    );
    final qShow = math.max(0.0, q);
    _text(
      canvas,
      expTrf('需求 = {0}件', [qShow.toStringAsFixed(0)]),
      cx,
      cy + 8,
      color: _ink,
      size: 14,
      weight: FontWeight.w700,
      baseline: 'top',
    );
    _text(
      canvas,
      expTrf('利润 = {0}元', [profit.toStringAsFixed(0)]),
      cx + barW / 2 + 8,
      cy - profit * scale / 2,
      color: barColor,
      size: 15,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );
  }

  void _drawBoxScene(Canvas canvas, double w, double sceneH, double xRaw) {
    final x = xRaw.clamp(scene.xMin, scene.xMax).toDouble();
    final side = 12 - 2 * x;
    final vol = x * side * side;
    final scale = math.min(w - 60, sceneH - 40) / 12;
    final cx = w / 2;
    final cy = sceneH * 0.48;
    final s = 12 * scale;
    final rx = cx - s / 2;
    final ry = cy - s / 2;
    final paper = Rect.fromLTWH(rx, ry, s, s);
    canvas.drawRect(paper, Paint()..color = const Color(0xFFFAFAFA));
    canvas.drawRect(
      paper,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _ink3,
    );
    final cs = x * scale;
    for (final corner in const [
      [0, 0],
      [1, 0],
      [0, 1],
      [1, 1],
    ]) {
      final cx2 = rx + corner[0] * (s - cs);
      final cy2 = ry + corner[1] * (s - cs);
      final cut = Rect.fromLTWH(cx2, cy2, cs, cs);
      canvas.drawRect(cut, Paint()..color = _amberL);
      canvas.drawRect(
        cut,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = _amber,
      );
      _text(
        canvas,
        'x',
        cx2 + cs / 2,
        cy2 + cs / 2,
        color: _amber,
        size: 9,
        baseline: 'middle',
      );
    }
    _text(
      canvas,
      expTrf('V = {0} cm³  (x={1}, 边长={2})', [vol.toStringAsFixed(1), x.toStringAsFixed(2), side.toStringAsFixed(2)]),
      cx,
      ry + s + 6,
      color: _blue,
      size: 13,
      weight: FontWeight.w700,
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
  bool shouldRepaint(covariant _OptimizationPainter oldDelegate) =>
      oldDelegate.scene.key != scene.key || oldDelegate.xCur != xCur;
}

String _jsNum(double v) {
  if (v == 0) return '0';
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toString();
}
