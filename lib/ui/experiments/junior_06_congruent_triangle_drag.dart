import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 全等三角形拖拽验证器（初中 · 三角形 · 变换）。
class Junior06CongruentTriangleDrag extends StatefulWidget {
  const Junior06CongruentTriangleDrag({super.key});

  @override
  State<Junior06CongruentTriangleDrag> createState() =>
      _Junior06CongruentTriangleDragState();
}

class _TriangleSpec {
  const _TriangleSpec({
    required this.pts,
    required this.label,
    required this.desc,
  });

  final List<Offset> pts;
  final String label;
  final String desc;
}

final Map<String, _TriangleSpec> _kTriangles = {
  'SSS': _TriangleSpec(
    pts: [Offset(-60, -30), Offset(60, -30), Offset(0, 50)],
    label: expTr('SSS：三边相等（a=b=c）'),
    desc: expTr('三条边分别对应相等（a₁=a₂, b₁=b₂, c₁=c₂），可以唯一确定三角形的形状和大小。'),
  ),
  'SAS': _TriangleSpec(
    pts: [Offset(-70, -20), Offset(70, -20), Offset(20, 55)],
    label: expTr('SAS：两边夹角相等'),
    desc: expTr('两条边和夹角对应相等，夹角是两边之间的角。注意：SSA（角不是夹角）不能判定全等。'),
  ),
  'ASA': _TriangleSpec(
    pts: [Offset(-60, -30), Offset(80, -30), Offset(-10, 50)],
    label: expTr('ASA：两角夹边相等'),
    desc: expTr('两个角和夹边对应相等，夹边是两角之间的边。'),
  ),
  'AAS': _TriangleSpec(
    pts: [Offset(-50, -30), Offset(70, -30), Offset(30, 60)],
    label: expTr('AAS：两角一边相等'),
    desc: expTr('两个角和一条边（非夹边）对应相等。由于三角形内角和=180°，AAS等价于ASA。'),
  ),
};

class _Junior06CongruentTriangleDragState
    extends State<Junior06CongruentTriangleDrag>
    with SingleTickerProviderStateMixin {
  String _cond = 'SSS';
  double _offsetX = 0;
  double _offsetY = -20;
  bool _initialized = false;
  double _width = 0;

  bool _dragging = false;
  bool _animating = false;
  Offset? _dragStart;
  Offset? _animStart;

  String _resultText = expTr('拖动橙色三角形到蓝色三角形上方验证');
  bool _resultYes = true;

  late final AnimationController _overlapCtrl;

  static const _teal = Color(0xFF0F6E56);
  static const _tealL = Color(0xFFE1F5EE);
  static const _amber = Color(0xFF854F0B);
  static const _amberL = Color(0xFFFAEEDA);

  @override
  void initState() {
    super.initState();
    _overlapCtrl =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1000),
          )
          ..addListener(_onTick)
          ..addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    _overlapCtrl.dispose();
    super.dispose();
  }

  double _ease(double t) {
    if (t < 0.5) return 2 * t * t;
    return (1 - math.pow(-2 * t + 2, 2) / 2).toDouble();
  }

  void _onTick() {
    final start = _animStart;
    if (start == null) return;
    final e = _ease(_overlapCtrl.value);
    setState(() {
      _offsetX = start.dx * (1 - e);
      _offsetY = start.dy * (1 - e);
    });
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _animating = false;
    _animStart = null;
    setState(() {
      _offsetX = 0;
      _offsetY = 0;
    });
    _checkResult();
  }

  double _currentDist() => math.sqrt(_offsetX * _offsetX + _offsetY * _offsetY);

  void _checkResult() {
    final dist = _currentDist();
    if (dist < 5) {
      setState(() {
        _resultText = expTrf('✓ 完全重合！两三角形全等（{0}条件）', [_cond]);
        _resultYes = true;
      });
    }
  }

  void _animateOverlap() {
    if (_animating) return;
    _animating = true;
    _animStart = Offset(_offsetX, _offsetY);
    _overlapCtrl.forward(from: 0);
  }

  void _applyResetFields() {
    _offsetX = _width * 0.35;
    _offsetY = -20;
    _animating = false;
    _animStart = null;
    _dragging = false;
    _dragStart = null;
  }

  void _reset() {
    _overlapCtrl.stop();
    setState(_applyResetFields);
  }

  void _setCond(String cond) {
    _overlapCtrl.stop();
    setState(() {
      _cond = cond;
      _applyResetFields();
    });
  }

  @override
  Widget build(BuildContext context) {
    final spec = _kTriangles[_cond]!;
    final fb =
        expTrf('{0}：{1}\n拖动橙色三角形到蓝色三角形上，或点击"动画叠合"自动重合。当两三角形完全叠合时，验证了全等关系：△ABC ≅ △A\'B\'C\'。', [spec.label, spec.desc]);

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _CondButton(
                code: 'SSS',
                desc: expTr('三边相等'),
                active: _cond == 'SSS',
                onTap: () => _setCond('SSS'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _CondButton(
                code: 'SAS',
                desc: expTr('两边夹角'),
                active: _cond == 'SAS',
                onTap: () => _setCond('SAS'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _CondButton(
                code: 'ASA',
                desc: expTr('两角夹边'),
                active: _cond == 'ASA',
                onTap: () => _setCond('ASA'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _CondButton(
                code: 'AAS',
                desc: expTr('两角一边'),
                active: _cond == 'AAS',
                onTap: () => _setCond('AAS'),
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
              height: 320,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  if (!_initialized) {
                    _initialized = true;
                    _width = w;
                    _offsetX = w * 0.35;
                    _offsetY = -20;
                  } else if (_width != w) {
                    _width = w;
                    _offsetX = w * 0.35;
                    _offsetY = -20;
                  }
                  return Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) {
                      _dragging = true;
                      _dragStart = e.localPosition - Offset(_offsetX, _offsetY);
                    },
                    onPointerMove: (e) {
                      if (!_dragging || _animating) return;
                      final start = _dragStart;
                      if (start == null) return;
                      final next = e.localPosition - start;
                      final dist = math.sqrt(
                        next.dx * next.dx + next.dy * next.dy,
                      );
                      setState(() {
                        _offsetX = next.dx;
                        _offsetY = next.dy;
                        if (dist < 15) {
                          _resultText = expTrf('✓ 已重合！{0}条件成立', [_cond]);
                          _resultYes = true;
                        } else {
                          _resultText =
                              expTrf('继续拖动橙色三角形靠近蓝色三角形（距离：{0}px）', [dist.toStringAsFixed(0)]);
                          _resultYes = false;
                        }
                      });
                    },
                    onPointerUp: (_) => _dragging = false,
                    onPointerCancel: (_) => _dragging = false,
                    child: CustomPaint(
                      painter: _CongruencePainter(
                        cond: _cond,
                        offsetX: _offsetX,
                        offsetY: _offsetY,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                ),
                onPressed: _animateOverlap,
                child: Text(expTr('▶ 动画叠合')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: _reset,
                child: Text(expTr('↺ 重置位置')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _resultYes ? _tealL : _amberL,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _resultYes ? _teal : _amber, width: 2),
          ),
          child: Text(
            _resultText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _resultYes ? _teal : _amber,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: fb),
      ],
    );
  }
}

class _CondButton extends StatelessWidget {
  const _CondButton({
    required this.code,
    required this.desc,
    required this.active,
    required this.onTap,
  });

  final String code;
  final String desc;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2A5C8F);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
        decoration: BoxDecoration(
          color: active ? blue : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? blue : AppColors.outline,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: active
                    ? Colors.white.withValues(alpha: 0.85)
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CongruencePainter extends CustomPainter {
  const _CongruencePainter({
    required this.cond,
    required this.offsetX,
    required this.offsetY,
  });

  final String cond;
  final double offsetX;
  final double offsetY;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _amberD = Color(0xFFC47A0E);
  static const _amberL = Color(0xFFFAEEDA);
  static const _ink2 = Color(0xFF6B6860);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final w = size.width;
    const h = 320.0;
    final spec = _kTriangles[cond]!;
    final bx = w * 0.35;
    const by = h * 0.5;
    final ox = w * 0.35 + offsetX;
    final oy = h * 0.5 + offsetY;
    final bPts = [for (final p in spec.pts) Offset(bx + p.dx, by + p.dy)];
    final oPts = [for (final p in spec.pts) Offset(ox + p.dx, oy + p.dy)];

    final bPath = Path()
      ..moveTo(bPts[0].dx, bPts[0].dy)
      ..lineTo(bPts[1].dx, bPts[1].dy)
      ..lineTo(bPts[2].dx, bPts[2].dy)
      ..close();
    canvas.drawPath(bPath, Paint()..color = _blueL);
    canvas.drawPath(
      bPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _blue,
    );
    _drawTicks(canvas, bPts, _blue, cond);

    final oPath = Path()
      ..moveTo(oPts[0].dx, oPts[0].dy)
      ..lineTo(oPts[1].dx, oPts[1].dy)
      ..lineTo(oPts[2].dx, oPts[2].dy)
      ..close();
    canvas.drawPath(oPath, Paint()..color = _amberL.withValues(alpha: 0.75));
    canvas.drawPath(
      oPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _amberD.withValues(alpha: 0.75),
    );
    _drawTicks(canvas, oPts, _amberD, cond);

    _text(
      canvas,
      expTr('△ABC（基准）'),
      bx,
      by - 60,
      color: _blue,
      size: 13,
      bold: true,
      align: TextAlign.center,
      bottom: true,
    );
    _text(
      canvas,
      expTr('△A\'B\'C\'（拖动）'),
      ox,
      oy - 60,
      color: _amberD,
      size: 13,
      bold: true,
      align: TextAlign.center,
      bottom: true,
    );

    final dist = math.sqrt(offsetX * offsetX + offsetY * offsetY);
    if (dist < 10) {
      canvas.drawPath(
        bPath,
        Paint()..color = _teal.withValues(alpha: 0x30 / 255),
      );
      _text(
        canvas,
        expTr('✓ 完全重合'),
        bx,
        by,
        color: _teal,
        size: 14,
        bold: true,
        align: TextAlign.center,
        middle: true,
      );
    }

    _text(
      canvas,
      expTrf('偏移: ({0}, {1}) | 距离: {2}px', [offsetX.toStringAsFixed(0), offsetY.toStringAsFixed(0), dist.toStringAsFixed(0)]),
      w / 2,
      h - 15,
      color: _ink2,
      size: 11,
      align: TextAlign.center,
    );
  }

  void _drawTicks(Canvas canvas, List<Offset> pts, Color col, String cond) {
    const sides = [
      [0, 1],
      [1, 2],
      [0, 2],
    ];
    final ticked = cond == 'SSS'
        ? [0, 1, 2]
        : cond == 'SAS'
        ? [0, 2]
        : [0];
    final paint = Paint()
      ..color = col
      ..strokeWidth = 2;
    for (var idx = 0; idx < sides.length; idx++) {
      if (!ticked.contains(idx)) continue;
      final p1 = pts[sides[idx][0]];
      final p2 = pts[sides[idx][1]];
      final mx = (p1.dx + p2.dx) / 2;
      final my = (p1.dy + p2.dy) / 2;
      final dx = p2.dx - p1.dx;
      final dy = p2.dy - p1.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      final nx = -dy / len;
      final ny = dx / len;
      canvas.drawLine(
        Offset(mx + nx * 6, my + ny * 6),
        Offset(mx - nx * 6, my - ny * 6),
        paint,
      );
      canvas.drawLine(
        Offset(mx + nx * 6 + 2, my + ny * 6 + 2),
        Offset(mx - nx * 6 + 2, my - ny * 6 + 2),
        paint,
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
    required TextAlign align,
    bool bold = false,
    bool middle = false,
    bool bottom = false,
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
  bool shouldRepaint(covariant _CongruencePainter oldDelegate) =>
      oldDelegate.cond != cond ||
      oldDelegate.offsetX != offsetX ||
      oldDelegate.offsetY != offsetY;
}
