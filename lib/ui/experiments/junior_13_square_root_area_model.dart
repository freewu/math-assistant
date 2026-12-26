import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 平方根面积模型（初中 · 实数 · 变换）。
class Junior13SquareRootAreaModel extends StatefulWidget {
  const Junior13SquareRootAreaModel({super.key});

  @override
  State<Junior13SquareRootAreaModel> createState() =>
      _Junior13SquareRootAreaModelState();
}

class _Junior13SquareRootAreaModelState
    extends State<Junior13SquareRootAreaModel> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _perfectValues = [1, 4, 9, 16, 25, 36, 2, 3, 5, 10];

  double _area = 25;
  bool _dragging = false;

  double get _side => math.sqrt(_area);

  bool get _isPerfect {
    final s = _side;
    return (s - s.roundToDouble()).abs() < 1e-9;
  }

  bool get _areaIsInteger => (_area - _area.roundToDouble()).abs() < 1e-9;

  String get _areaIntStr => _area.round().toString();

  String get _areaPlainStr =>
      _areaIsInteger ? _areaIntStr : _area.toStringAsFixed(1);

  void _setArea(double a) {
    setState(() => _area = a);
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _buildFeedback() {
    if (_isPerfect) {
      final a = _areaIntStr;
      final s = _side.toStringAsFixed(0);
      return Text.rich(
        TextSpan(
          style: const TextStyle(
            fontSize: 13,
            height: 1.7,
            color: Color(0xFF1A1814),
          ),
          children: [
            _bold(expTr('完全平方数！')),
            TextSpan(text: expTrf('√{0} = {1}，因为 {2} × {3} = {4}。\n', [a, s, s, s, a])),
            TextSpan(text: expTr('边长恰好是整数的正方形，其面积就叫做')),
            _bold(expTr('完全平方数')),
            const TextSpan(text: '（1, 4, 9, 16, 25, ...）。'),
          ],
        ),
      );
    }
    final floor = _side.floor();
    final ceil = _side.ceil();
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 13,
          height: 1.7,
          color: Color(0xFF1A1814),
        ),
        children: [
          TextSpan(text: '√${_area.toStringAsFixed(2)} ≈ '),
          _bold(_side.toStringAsFixed(4)),
          TextSpan(text: expTr('（无理数）。\n')),
          TextSpan(
            text:
                expTrf('{0} 不是完全平方数，所以它的平方根不是有理数，是无限不循环小数。\n', [_areaPlainStr]),
          ),
          TextSpan(
            text:
                expTrf('可以估算：{0}² = {1} < {2} < {3} = {4}²，所以 {5} < √{6} < {7}。', [floor, floor * floor, _area.toStringAsFixed(1), ceil * ceil, ceil, floor, _area.toStringAsFixed(1), ceil]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sideStr = _isPerfect
        ? _side.toStringAsFixed(0)
        : _side.toStringAsFixed(4);
    final areaStr = _areaIsInteger ? _areaIntStr : _area.toStringAsFixed(2);

    return ExperimentLayout(
      children: [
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
                const height = 320.0;
                final scale = math.min((width - 80) / 10, (height - 80) / 10);
                return MouseRegion(
                  cursor: SystemMouseCursors.resizeLeftRight,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) {
                      final side = _side;
                      final ox = 40.0;
                      final oy = height - 40;
                      final hx = ox + side * scale;
                      final mx = e.localPosition.dx;
                      final my = e.localPosition.dy;
                      if ((mx - hx).abs() < 20 && (my - oy).abs() < 20) {
                        _dragging = true;
                      }
                    },
                    onPointerMove: (e) {
                      if (!_dragging) return;
                      const ox = 40.0;
                      final px = e.localPosition.dx - ox;
                      final newSide = math.max(0.5, math.min(9.9, px / scale));
                      setState(() {
                        _area = (newSide * newSide * 10).round() / 10;
                      });
                    },
                    onPointerUp: (_) => _dragging = false,
                    onPointerCancel: (_) => _dragging = false,
                    child: CustomPaint(
                      size: Size(width, height),
                      painter: _SquareRootPainter(area: _area),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _InfoBox(label: expTr('正方形面积 S'), value: areaStr, color: _blue),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _InfoBox(
                label: expTr('边长 = √S'),
                value: sideStr,
                color: _isPerfect ? _teal : _amber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expTr('完全平方数（边长为整数）：'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final v in _perfectValues)
                    GestureDetector(
                      onTap: () => _setArea(v.toDouble()),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE4E2DA),
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '$v',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1814),
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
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

class _InfoBox extends StatelessWidget {
  const _InfoBox({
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E2DA)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 24,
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

class _SquareRootPainter extends CustomPainter {
  const _SquareRootPainter({required this.area});

  final double area;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueFill = Color(0xFFE8F0F8);
  static const _blueDark = Color(0xFF1A5CB5);

  @override
  void paint(Canvas canvas, Size size) {
    const h = 320.0;
    final w = size.width;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final side = math.sqrt(area);
    const maxSide = 10.0;
    final scale = math.min((w - 80) / maxSide, (h - 80) / maxSide);
    const ox = 40.0;
    final oy = h - 40;
    final pxSide = side * scale;

    final gridPaint = Paint()
      ..color = const Color(0xFFF0EDE8)
      ..strokeWidth = 1;
    final gridMax = side.ceil() + 1;
    final gridLen = (side + 1).ceil() * scale;
    for (var i = 0; i <= gridMax; i++) {
      canvas.drawLine(
        Offset(ox + i * scale, oy),
        Offset(ox + i * scale, oy - gridLen),
        gridPaint,
      );
      canvas.drawLine(
        Offset(ox, oy - i * scale),
        Offset(ox + gridLen, oy - i * scale),
        gridPaint,
      );
    }

    final floorSide = side.floor();
    final fillPaint = Paint()..color = _blueFill;
    for (var i = 0; i < floorSide; i++) {
      for (var j = 0; j < floorSide; j++) {
        canvas.drawRect(
          Rect.fromLTWH(ox + i * scale, oy - (j + 1) * scale, scale, scale),
          fillPaint,
        );
      }
    }
    final frac = side - floorSide;
    if (frac > 0.001) {
      final stripPaint = Paint()..color = const Color(0xFFD0E8FF);
      for (var j = 0; j < floorSide; j++) {
        canvas.drawRect(
          Rect.fromLTWH(
            ox + floorSide * scale,
            oy - (j + 1) * scale,
            frac * scale,
            scale,
          ),
          stripPaint,
        );
      }
      for (var i = 0; i < floorSide; i++) {
        canvas.drawRect(
          Rect.fromLTWH(
            ox + i * scale,
            oy - (floorSide + frac) * scale,
            scale,
            frac * scale,
          ),
          stripPaint,
        );
      }
      canvas.drawRect(
        Rect.fromLTWH(
          ox + floorSide * scale,
          oy - (floorSide + frac) * scale,
          frac * scale,
          frac * scale,
        ),
        Paint()..color = const Color(0xFFB8D4FF),
      );
    }

    canvas.drawRect(
      Rect.fromLTWH(ox, oy - pxSide, pxSide, pxSide),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _blue,
    );

    final areaIsInteger = (area - area.roundToDouble()).abs() < 1e-9;
    final sideLabel = areaIsInteger
        ? '√${area.round()}'
        : '√${area.toStringAsFixed(1)}';
    _text(
      canvas,
      sideLabel,
      ox + pxSide / 2,
      oy - pxSide - 6,
      color: _blue,
      size: 14,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'bottom',
    );
    _text(
      canvas,
      sideLabel,
      ox + pxSide + 6,
      oy - pxSide / 2,
      color: _blue,
      size: 14,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );

    if (pxSide > 40) {
      final areaLabel = areaIsInteger
          ? area.round().toString()
          : area.toStringAsFixed(2);
      _text(
        canvas,
        'S = $areaLabel',
        ox + pxSide / 2,
        oy - pxSide / 2,
        color: _blueDark,
        size: 16,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
    }

    final hx = ox + pxSide;
    final hy = oy;
    canvas.drawCircle(Offset(hx, hy), 8, Paint()..color = _blue);
    _text(
      canvas,
      '⟷',
      hx,
      hy,
      color: Colors.white,
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'middle',
    );

    final axisPaint = Paint()
      ..color = const Color(0xFF6B6860)
      ..strokeWidth = 1.5;
    final axisPath = Path()
      ..moveTo(ox, oy - h + 20)
      ..lineTo(ox, oy + 2)
      ..lineTo(ox + w - 60, oy + 2);
    canvas.drawPath(axisPath, axisPaint);

    for (var i = 1; i <= 9; i++) {
      _text(
        canvas,
        '$i',
        ox + i * scale,
        oy + 6,
        color: const Color(0xFFA8A69F),
        size: 10,
        align: TextAlign.center,
        baseline: 'top',
      );
      _text(
        canvas,
        '$i',
        ox - 4,
        oy - i * scale,
        color: const Color(0xFFA8A69F),
        size: 10,
        align: TextAlign.right,
        baseline: 'middle',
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
  bool shouldRepaint(covariant _SquareRootPainter oldDelegate) =>
      oldDelegate.area != area;
}
