import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 圆周角与切线定理（初中 · 圆 · 比较）。
class Junior11InscribedAngleTangent extends StatefulWidget {
  const Junior11InscribedAngleTangent({super.key});

  @override
  State<Junior11InscribedAngleTangent> createState() =>
      _Junior11InscribedAngleTangentState();
}

class _Junior11InscribedAngleTangentState
    extends State<Junior11InscribedAngleTangent> {
  static const _angA = -math.pi / 3;
  static const _angB = math.pi / 4 + math.pi;
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);

  String _mode = 'inscribed';
  double _angP = math.pi / 2;
  bool _dragging = false;

  static double _angleBetween(double ax, double ay, double bx, double by) {
    final dot = ax * bx + ay * by;
    final cross = ax * by - ay * bx;
    return math.atan2(cross.abs(), dot).abs() * 180 / math.pi;
  }

  static ({double central, double inscribed}) _angles(double angP) {
    final ax = math.cos(_angA);
    final ay = math.sin(_angA);
    final bx = math.cos(_angB);
    final by = math.sin(_angB);
    final central = _angleBetween(ax, ay, bx, by);
    final px = math.cos(angP);
    final py = math.sin(angP);
    final pax = ax - px;
    final pay = ay - py;
    final pbx = bx - px;
    final pby = by - py;
    final inscribed = _angleBetween(pax, pay, pbx, pby);
    return (central: central, inscribed: inscribed);
  }

  @override
  Widget build(BuildContext context) {
    final angles = _angles(_angP);
    final centralDeg = angles.central;
    final inscribedDeg = angles.inscribed;
    final ratio = inscribedDeg > 0.1 ? centralDeg / inscribedDeg : 0.0;
    final inscribed = _mode == 'inscribed';
    final fb = inscribed
        ? expTrf('圆心角 ∠AOB = {0}°，圆周角 ∠APB = {1}°。\n无论 P 在弧 AB 的哪个位置，比值始终等于 2（圆周角 = 圆心角 / 2）。\n圆周角定理：同弧上所有圆周角相等，且等于圆心角的一半。', [centralDeg.toStringAsFixed(1), inscribedDeg.toStringAsFixed(1)])
        : expTr('切线 ⊥ 半径：切线在切点 T 处与半径 OT 垂直（夹角 = 90°）。\n拖动 P（切点）绕圆移动，切线方向也随之改变，但始终与半径垂直。\n切线定理：切线与过切点的半径垂直。');

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _ModeButton(
                label: expTr('圆周角定理'),
                active: inscribed,
                onTap: () => setState(() => _mode = 'inscribed'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ModeButton(
                label: expTr('切线定理'),
                active: !inscribed,
                onTap: () => setState(() => _mode = 'tangent'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: expTr('圆心角 ∠AOB'),
                value: inscribed ? '${centralDeg.toStringAsFixed(1)}°' : '—',
                color: _blue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: expTr('圆周角 ∠APB'),
                value: inscribed
                    ? '${inscribedDeg.toStringAsFixed(1)}°'
                    : '90°',
                color: _amber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: expTr('比值 ∠AOB/∠APB'),
                value: inscribed ? ratio.toStringAsFixed(2) : '—',
                color: _teal,
              ),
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
                const height = 380.0;
                final cx = width / 2;
                final cy = height / 2;
                final r = math.min(width, height) * 0.35;
                return Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) {
                    final p = e.localPosition;
                    final px = cx + r * math.cos(_angP);
                    final py = cy + r * math.sin(_angP);
                    final d = math.sqrt(
                      (p.dx - px) * (p.dx - px) + (p.dy - py) * (p.dy - py),
                    );
                    if (d < 20) _dragging = true;
                  },
                  onPointerMove: (e) {
                    if (!_dragging) return;
                    final p = e.localPosition;
                    setState(() {
                      _angP = math.atan2(p.dy - cy, p.dx - cx);
                    });
                  },
                  onPointerUp: (_) => _dragging = false,
                  onPointerCancel: (_) => _dragging = false,
                  child: CustomPaint(
                    size: Size(width, height),
                    painter: _CircleTheoremPainter(mode: _mode, angP: _angP),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: fb),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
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

class _CircleTheoremPainter extends CustomPainter {
  const _CircleTheoremPainter({required this.mode, required this.angP});

  final String mode;
  final double angP;

  static const _angA = -math.pi / 3;
  static const _angB = math.pi / 4 + math.pi;
  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);
  static const _border = Color(0xFFE4E2DA);

  static double _angleBetween(double ax, double ay, double bx, double by) {
    final dot = ax * bx + ay * by;
    final cross = ax * by - ay * bx;
    return math.atan2(cross.abs(), dot).abs() * 180 / math.pi;
  }

  static Offset _ptOnCircle(double ang, double cx, double cy, double r) =>
      Offset(cx + r * math.cos(ang), cy + r * math.sin(ang));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    const h = 380.0;
    final w = size.width;
    final cx = w / 2;
    final cy = h / 2;
    final r = math.min(w, h) * 0.35;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final dotPaint = Paint()..color = _border;
    for (var x = 0.0; x < w; x += 40) {
      for (var y = 0.0; y < h; y += 40) {
        canvas.drawCircle(Offset(x, y), 1, dotPaint);
      }
    }

    final a = _ptOnCircle(_angA, cx, cy, r);
    final b = _ptOnCircle(_angB, cx, cy, r);
    final p = _ptOnCircle(angP, cx, cy, r);
    final o = Offset(cx, cy);

    if (mode == 'inscribed') {
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _ink,
      );
      canvas.drawCircle(
        o,
        r,
        Paint()..color = _blueL.withValues(alpha: 0x33 / 255),
      );

      canvas.drawArc(
        Rect.fromCircle(center: o, radius: r),
        _angA,
        _angB - _angA,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = _teal,
      );

      final radiusPaint = Paint()
        ..color = _blue.withValues(alpha: 0x66 / 255)
        ..strokeWidth = 1.5;
      _dashedLine(canvas, o, a, radiusPaint, 4, 3);
      _dashedLine(canvas, o, b, radiusPaint, 4, 3);

      final chordPaint = Paint()
        ..color = _amber
        ..strokeWidth = 2.5;
      canvas.drawLine(p, a, chordPaint);
      canvas.drawLine(p, b, chordPaint);

      final vOAx = a.dx - cx;
      final vOAy = a.dy - cy;
      final vOBx = b.dx - cx;
      final vOBy = b.dy - cy;
      final centralDeg = _angleBetween(vOAx, vOAy, vOBx, vOBy);
      final vPAx = a.dx - p.dx;
      final vPAy = a.dy - p.dy;
      final vPBx = b.dx - p.dx;
      final vPBy = b.dy - p.dy;
      final inscribedDeg = _angleBetween(vPAx, vPAy, vPBx, vPBy);

      _drawAngleArc(
        canvas,
        cx,
        cy,
        _angA,
        _angB,
        r * 0.2,
        _blue,
        '${centralDeg.toStringAsFixed(0)}°',
      );
      final paAngle = math.atan2(vPAy, vPAx);
      final pbAngle = math.atan2(vPBy, vPBx);
      _drawAngleArc(
        canvas,
        p.dx,
        p.dy,
        math.min(paAngle, pbAngle),
        math.max(paAngle, pbAngle),
        r * 0.15,
        _amber,
        '${inscribedDeg.toStringAsFixed(0)}°',
      );

      final points = [
        (a, 'A', _teal),
        (b, 'B', _teal),
        (o, 'O', _blue),
        (p, 'P', _amber),
      ];
      for (final pt in points) {
        _drawPoint(canvas, pt.$1, pt.$2, pt.$3);
      }
    } else {
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _ink,
      );
      final t = _ptOnCircle(angP, cx, cy, r);
      canvas.drawLine(
        o,
        t,
        Paint()
          ..color = _blue
          ..strokeWidth = 2.5,
      );
      final radAngle = angP;
      final tanAngle = radAngle + math.pi / 2;
      const tanLen = 160.0;
      final tdx = math.cos(tanAngle);
      final tdy = math.sin(tanAngle);
      canvas.drawLine(
        Offset(t.dx - tanLen * tdx, t.dy - tanLen * tdy),
        Offset(t.dx + tanLen * tdx, t.dy + tanLen * tdy),
        Paint()
          ..color = _teal
          ..strokeWidth = 2.5,
      );
      const sq = 12.0;
      final rx = math.cos(radAngle);
      final ry = math.sin(radAngle);
      final path = Path()
        ..moveTo(t.dx - sq * rx, t.dy - sq * ry)
        ..lineTo(t.dx - sq * rx + sq * tdx, t.dy - sq * ry + sq * tdy)
        ..lineTo(t.dx + sq * tdx, t.dy + sq * tdy);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = _blue,
      );
      _drawPoint(canvas, o, 'O', _blue);
      _drawPoint(canvas, t, 'T', _amber);
      _text(
        canvas,
        expTr('切线'),
        t.dx + tanLen * 0.7 * tdx,
        t.dy + tanLen * 0.7 * tdy - 6,
        color: _teal,
        size: 13,
        weight: FontWeight.w700,
        bottom: true,
      );
    }
  }

  void _drawPoint(Canvas canvas, Offset p, String label, Color color) {
    canvas.drawCircle(p, 7, Paint()..color = color);
    _text(
      canvas,
      label,
      p.dx,
      p.dy,
      color: Colors.white,
      size: 10,
      weight: FontWeight.w700,
      middle: true,
    );
  }

  void _drawAngleArc(
    Canvas canvas,
    double px,
    double py,
    double angle1,
    double angle2,
    double r2,
    Color color,
    String label,
  ) {
    final rect = Rect.fromCircle(center: Offset(px, py), radius: r2);
    final fillPath = Path()
      ..moveTo(px, py)
      ..arcTo(rect, angle1, angle2 - angle1, false)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()..color = color.withValues(alpha: 0x33 / 255),
    );
    canvas.drawPath(
      Path()..arcTo(rect, angle1, angle2 - angle1, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color,
    );
    final mid = (angle1 + angle2) / 2;
    _text(
      canvas,
      label,
      px + r2 * 0.65 * math.cos(mid),
      py + r2 * 0.65 * math.sin(mid),
      color: color,
      size: 12,
      weight: FontWeight.w700,
      middle: true,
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
    bool middle = false,
    bool bottom = false,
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
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    final dy = bottom
        ? y - painter.height
        : middle
        ? y - painter.height / 2
        : y;
    painter.paint(canvas, Offset(x - painter.width / 2, dy));
  }

  @override
  bool shouldRepaint(covariant _CircleTheoremPainter oldDelegate) =>
      oldDelegate.mode != mode || oldDelegate.angP != angP;
}
