import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 角关系动态观察器（初中 · 角 · 比较）。
class Junior22AngleRelationships extends StatefulWidget {
  const Junior22AngleRelationships({super.key});

  @override
  State<Junior22AngleRelationships> createState() =>
      _Junior22AngleRelationshipsState();
}

class _Junior22AngleRelationshipsState
    extends State<Junior22AngleRelationships> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);

  static final _modeLabels = [
    ('vertical', expTr('对顶角'), expTr('相等')),
    ('supp', expTr('补角'), expTr('和=180°')),
    ('comp', expTr('余角'), expTr('和=90°')),
    ('all', expTr('综合'), expTr('四个角')),
  ];

  String _mode = 'vertical';
  double _alpha = 50;
  bool _isDragging = false;

  static double _clampComp(double a) => math.max(5.0, math.min(85.0, a));

  void _onMove(double localX, double localY, double width) {
    if (!_isDragging) return;
    final dx = localX - width / 2;
    final dy = localY - 160;
    final deg = math.atan2(dy, dx) * 180 / math.pi;
    setState(() {
      _alpha = (deg + 360) % 360;
    });
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _chip(String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E2DA)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: color ?? AppColors.textPrimary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alpha = _alpha;
    final cl = _clampComp(alpha);
    final List<Widget> chips;
    final List<InlineSpan> fbSpans;
    const fbStyle = TextStyle(
      fontSize: 13,
      height: 1.7,
      color: Color(0xFF1A1814),
    );
    switch (_mode) {
      case 'supp':
        chips = [
          _chip('∠α = ${alpha.toStringAsFixed(1)}°', color: _blue),
          _chip('∠β = ${(180 - alpha).toStringAsFixed(1)}°', color: _amber),
          _chip(expTr('和 = 180.0°')),
        ];
        fbSpans = [
          _bold(expTr('互补')),
          TextSpan(
            text:
                expTrf('：两角之和为180°。\n∠α={0}°，∠β={1}°，∠α+∠β=180°。拖动射线，两角始终互补。', [alpha.toStringAsFixed(1), (180 - alpha).toStringAsFixed(1)]),
          ),
        ];
      case 'comp':
        chips = [
          _chip('∠α = ${cl.toStringAsFixed(1)}°', color: _blue),
          _chip('∠β = ${(90 - cl).toStringAsFixed(1)}°', color: _amber),
          _chip(expTr('和 = 90°')),
        ];
        fbSpans = [
          _bold(expTr('互余')),
          TextSpan(
            text:
                expTrf('：两角之和为90°。\n∠α={0}°，∠β={1}°，∠α+∠β=90°。拖动射线，两角始终互余。', [cl.toStringAsFixed(1), (90 - cl).toStringAsFixed(1)]),
          ),
        ];
      case 'all':
        chips = [_chip(expTr('对顶角相等')), _chip(expTr('相邻角互补'))];
        fbSpans = [
          _bold(expTr('综合关系')),
          TextSpan(text: expTr('：两直线相交形成4个角：对顶角相等（蓝色），相邻角互补（蓝+橙=180°）。')),
        ];
      default:
        final a1 = ((alpha % 90) + 90) % 90;
        final a2 = 90 - a1;
        chips = [
          _chip('∠1 = ∠3 = ${a1.toStringAsFixed(1)}°', color: _blue),
          _chip('∠2 = ∠4 = ${a2.toStringAsFixed(1)}°', color: _amber),
          _chip('∠1+∠2 = 180°'),
        ];
        fbSpans = [
          _bold(expTr('对顶角相等定理')),
          TextSpan(
            text: expTr('：两直线相交所得的对顶角相等。\n无论怎么旋转，蓝色的∠1始终等于∠3，橙色的∠2始终等于∠4——这就是"动中不变"的几何量。'),
          ),
        ];
    }

    return ExperimentLayout(
      children: [
        Row(
          children: [
            for (var i = 0; i < _modeLabels.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _mode = _modeLabels[i].$1),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: _mode == _modeLabels[i].$1
                          ? _blue
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _mode == _modeLabels[i].$1
                            ? _blue
                            : const Color(0xFFE4E2DA),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _modeLabels[i].$2,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _mode == _modeLabels[i].$1
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _modeLabels[i].$3,
                            style: TextStyle(
                              fontSize: 11,
                              color: _mode == _modeLabels[i].$1
                                  ? const Color(0xBFFFFFFF)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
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
                return MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => _isDragging = true,
                    onPointerMove: (e) =>
                        _onMove(e.localPosition.dx, e.localPosition.dy, width),
                    onPointerUp: (_) => _isDragging = false,
                    onPointerCancel: (_) => _isDragging = false,
                    child: CustomPaint(
                      size: Size(width, 320),
                      painter: _AnglePainter(mode: _mode, alpha: alpha),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: chips,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color(0xFFE1F5EE),
            borderRadius: BorderRadius.all(Radius.circular(8)),
            border: Border(left: BorderSide(color: _teal, width: 4)),
          ),
          child: Text.rich(TextSpan(style: fbStyle, children: fbSpans)),
        ),
      ],
    );
  }
}

class _AnglePainter extends CustomPainter {
  const _AnglePainter({required this.mode, required this.alpha});

  final String mode;
  final double alpha;

  static const _blue = Color(0xFF2A5C8F);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 320.0;
    final cx = w / 2;
    const cy = 160.0;
    final lineLen = w * 0.35;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    if (mode == 'vertical') {
      for (final offset in const [0, 90, 180, 270]) {
        _drawLine(canvas, cx, cy, alpha + offset, lineLen, _ink2, 1.5);
      }
      _drawArc(canvas, cx, cy, 45, alpha, alpha + 90, _blue, fill: true);
      _drawArc(canvas, cx, cy, 45, alpha + 90, alpha + 180, _amber, fill: true);
      _drawArc(canvas, cx, cy, 45, alpha + 180, alpha + 270, _blue, fill: true);
      _drawArc(
        canvas,
        cx,
        cy,
        45,
        alpha + 270,
        alpha + 360,
        _amber,
        fill: true,
      );
      _labelAng(canvas, cx, cy, 50, alpha, alpha + 90, '∠1', _blue);
      _labelAng(canvas, cx, cy, 50, alpha + 90, alpha + 180, '∠2', _amber);
      _labelAng(canvas, cx, cy, 50, alpha + 180, alpha + 270, '∠3', _blue);
      _labelAng(canvas, cx, cy, 50, alpha + 270, alpha + 360, '∠4', _amber);
      _text(
        canvas,
        expTr('蓝色=对顶角（∠1=∠3），橙色=对顶角（∠2=∠4）'),
        w / 2,
        8,
        color: _blue,
        size: 12,
        align: TextAlign.center,
        baseline: 'top',
      );
    } else if (mode == 'supp') {
      _drawLine(canvas, cx, cy, 180, lineLen, _ink2, 1.5);
      _drawLine(canvas, cx, cy, 0, lineLen, _ink2, 1.5);
      _drawLine(canvas, cx, cy, -alpha, lineLen, _blue, 2.5);
      _drawArc(canvas, cx, cy, 60, 180, 360 - alpha, _blue, fill: true);
      _drawArc(canvas, cx, cy, 60, 360 - alpha, 360, _amber, fill: true);
      _labelAng(canvas, cx, cy, 65, 180, 360 - alpha, '∠α', _blue);
      _labelAng(canvas, cx, cy, 65, 360 - alpha, 360, '∠β', _amber);
      _text(
        canvas,
        expTr('补角：∠α + ∠β = 180°'),
        w / 2,
        8,
        color: _ink,
        size: 12,
        align: TextAlign.center,
        baseline: 'top',
      );
    } else if (mode == 'comp') {
      final cy2 = cy + 60;
      _drawLine(canvas, cx, cy2, 0, lineLen, _ink2, 1.5);
      _drawLine(canvas, cx, cy2, 270, lineLen, _ink2, 1.5);
      final cl = math.max(5.0, math.min(85.0, alpha));
      _drawLine(canvas, cx, cy2, 270 + cl, math.min(lineLen, 120), _blue, 2.5);
      canvas.drawRect(
        Rect.fromLTWH(cx + 2, cy2 - 18, 16, 16),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = _ink2,
      );
      _drawArc(canvas, cx, cy2, 55, 270, 270 + cl, _blue, fill: true);
      _drawArc(canvas, cx, cy2, 55, 270 + cl, 360, _amber, fill: true);
      _labelAng(canvas, cx, cy2, 60, 270, 270 + cl, '∠α', _blue);
      _labelAng(canvas, cx, cy2, 60, 270 + cl, 360, '∠β', _amber);
      _text(
        canvas,
        expTr('余角：∠α + ∠β = 90°'),
        w / 2,
        8,
        color: _ink,
        size: 12,
        align: TextAlign.center,
        baseline: 'top',
      );
    } else {
      for (final offset in const [0, 90, 180, 270]) {
        _drawLine(canvas, cx, cy, alpha + offset, lineLen, _ink2, 1.5);
      }
      _drawArc(canvas, cx, cy, 40, alpha, alpha + 90, _blue, fill: true);
      _drawArc(canvas, cx, cy, 50, alpha + 90, alpha + 180, _amber, fill: true);
      _drawArc(canvas, cx, cy, 40, alpha + 180, alpha + 270, _blue, fill: true);
      _drawArc(
        canvas,
        cx,
        cy,
        50,
        alpha + 270,
        alpha + 360,
        _amber,
        fill: true,
      );
      final mod = alpha % 90;
      _labelAng(
        canvas,
        cx,
        cy,
        45,
        alpha,
        alpha + 90,
        '${(90 - mod).toStringAsFixed(0)}°',
        _blue,
      );
      _labelAng(
        canvas,
        cx,
        cy,
        55,
        alpha + 90,
        alpha + 180,
        '${mod.toStringAsFixed(0)}°',
        _amber,
      );
      _labelAng(
        canvas,
        cx,
        cy,
        45,
        alpha + 180,
        alpha + 270,
        '${(90 - mod).toStringAsFixed(0)}°',
        _blue,
      );
      _labelAng(
        canvas,
        cx,
        cy,
        55,
        alpha + 270,
        alpha + 360,
        '${mod.toStringAsFixed(0)}°',
        _amber,
      );
    }

    canvas.drawCircle(Offset(cx, cy), 4, Paint()..color = _ink);
    _text(
      canvas,
      expTr('拖动旋转'),
      w / 2,
      h - 4,
      color: _ink2,
      size: 11,
      align: TextAlign.center,
      baseline: 'bottom',
    );
  }

  void _drawArc(
    Canvas canvas,
    double cx,
    double cy,
    double r,
    double startDeg,
    double endDeg,
    Color color, {
    bool fill = false,
  }) {
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    final start = startDeg * math.pi / 180;
    final sweep = (endDeg - startDeg) * math.pi / 180;
    if (fill) {
      canvas.drawArc(
        rect,
        start,
        sweep,
        true,
        Paint()..color = color.withValues(alpha: 0x40 / 255),
      );
    }
    canvas.drawArc(
      rect,
      start,
      sweep,
      true,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  void _drawLine(
    Canvas canvas,
    double cx,
    double cy,
    double angDeg,
    double len,
    Color col,
    double lw,
  ) {
    final rad = angDeg * math.pi / 180;
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + math.cos(rad) * len, cy + math.sin(rad) * len),
      Paint()
        ..color = col
        ..strokeWidth = lw,
    );
  }

  void _labelAng(
    Canvas canvas,
    double cx,
    double cy,
    double r,
    double startDeg,
    double endDeg,
    String text,
    Color col,
  ) {
    final midDeg = (startDeg + endDeg) / 2;
    final rad = midDeg * math.pi / 180;
    _text(
      canvas,
      text,
      cx + math.cos(rad) * (r + 18),
      cy + math.sin(rad) * (r + 18),
      color: col,
      size: 13,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'middle',
    );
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
  bool shouldRepaint(covariant _AnglePainter oldDelegate) =>
      oldDelegate.mode != mode || oldDelegate.alpha != alpha;
}
