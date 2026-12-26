import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 角度测量器（小学 · 几何 · 变换）。
class Primary21AngleMeasurer extends StatefulWidget {
  const Primary21AngleMeasurer({super.key});

  @override
  State<Primary21AngleMeasurer> createState() => _Primary21AngleMeasurerState();
}

class _Primary21AngleMeasurerState extends State<Primary21AngleMeasurer> {
  int _angleDeg = 60;
  bool _dragging = false;

  ({String name, Color color}) _angleType(int deg) {
    if (deg < 90) return (name: expTr('锐角'), color: const Color(0xFF2A5C8F));
    if (deg == 90) return (name: expTr('直角'), color: const Color(0xFF0F6E56));
    if (deg < 180) return (name: expTr('钝角'), color: const Color(0xFF854F0B));
    if (deg == 180) return (name: expTr('平角'), color: const Color(0xFF6B6860));
    return (name: expTr('优角'), color: const Color(0xFF7B3FA0));
  }

  void _setAngle(int deg) {
    setState(() => _angleDeg = deg);
  }

  void _onPointerDown(Offset local, double w) {
    final cx = w / 2;
    const cy = 230.0;
    const r = 120.0;
    final movAngleRad = -_angleDeg * math.pi / 180;
    final mx = cx + r * math.cos(movAngleRad);
    final my = cy + r * math.sin(movAngleRad);
    final dist = math.sqrt(
      math.pow(local.dx - mx, 2) + math.pow(local.dy - my, 2),
    );
    if (dist < 24) _dragging = true;
  }

  void _onPointerMove(Offset local, double w) {
    if (!_dragging) return;
    final cx = w / 2;
    const cy = 230.0;
    var angle = -math.atan2(local.dy - cy, local.dx - cx) * 180 / math.pi;
    angle = math.max(0, math.min(180, angle));
    setState(() => _angleDeg = angle.round());
  }

  @override
  Widget build(BuildContext context) {
    final t = _angleType(_angleDeg);
    final String desc;
    if (_angleDeg < 90) {
      desc = expTr('锐角：0° < 角度 < 90°，开口比直角小。');
    } else if (_angleDeg == 90) {
      desc = expTr('直角：恰好是 90°，两条边垂直，用小方块标记。');
    } else if (_angleDeg < 180) {
      desc = expTr('钝角：90° < 角度 < 180°，开口比直角大。');
    } else if (_angleDeg == 180) {
      desc = expTr('平角：180°，两条边在一条直线上。');
    } else {
      desc = expTr('优角');
    }
    final feedback =
        expTrf('角度 = {0}°，这是一个{1}。\n{2}\n角的大小 = 一条边从另一边旋转过的旋转量，与边的长度无关。', [_angleDeg, t.name, desc]);

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '$_angleDeg',
                style: TextStyle(
                  fontSize: 48,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: t.color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expTr('度°'),
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: t.color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) => _onPointerDown(e.localPosition, w),
                  onPointerMove: (e) => _onPointerMove(e.localPosition, w),
                  onPointerUp: (_) => _dragging = false,
                  onPointerCancel: (_) => _dragging = false,
                  child: SizedBox(
                    height: 340,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _AnglePainter(angleDeg: _angleDeg),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in [
              (30, expTr('30° 锐角')),
              (90, expTr('90° 直角')),
              (120, expTr('120° 钝角')),
              (180, expTr('180° 平角')),
            ])
              OutlinedButton(
                onPressed: () => _setAngle(e.$1),
                child: Text(e.$2),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: feedback),
      ],
    );
  }
}

class _AnglePainter extends CustomPainter {
  const _AnglePainter({required this.angleDeg});

  final int angleDeg;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w / 2;
    const cy = 230.0;
    const r = 120.0;
    const protR = 90.0;

    final movAngleRad = -angleDeg * math.pi / 180;
    final bx = cx + r;
    const by = 230.0;
    final mx = cx + r * math.cos(movAngleRad);
    final my = cy + r * math.sin(movAngleRad);

    // 量角器
    canvas.save();
    canvas.translate(cx, cy);
    final outerPaint = Paint()..color = _blueL.withValues(alpha: 0.533);
    final arcRect = Rect.fromCircle(center: Offset.zero, radius: protR);
    canvas.drawArc(arcRect, math.pi, math.pi, true, outerPaint);
    canvas.drawArc(
      arcRect,
      math.pi,
      math.pi,
      true,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _ink3,
    );

    for (var a = 0; a <= 180; a += 10) {
      final rad = (180 - a) * math.pi / 180;
      final isMajor = a % 30 == 0;
      final r1 = protR;
      final r2 = protR - (isMajor ? 14 : 7);
      canvas.drawLine(
        Offset(r1 * math.cos(rad), r1 * math.sin(rad)),
        Offset(r2 * math.cos(rad), r2 * math.sin(rad)),
        Paint()
          ..color = isMajor ? _ink2 : _ink3
          ..strokeWidth = isMajor ? 1.5 : 1.0,
      );
      if (isMajor) {
        final lr = r2 - 10;
        _text(
          canvas,
          '$a°',
          lr * math.cos(rad),
          lr * math.sin(rad),
          color: _ink2,
          size: 10,
          middle: true,
        );
      }
    }

    // 角度扇形填充
    final arcFillRect = Rect.fromCircle(
      center: Offset.zero,
      radius: protR - 20,
    );
    canvas.drawArc(
      arcFillRect,
      movAngleRad,
      -movAngleRad,
      true,
      Paint()..color = _blue.withValues(alpha: 0.2),
    );

    // 量角器指针线
    final pr = protR + 4;
    canvas.drawLine(
      Offset(
        (protR - 20) * math.cos(movAngleRad),
        (protR - 20) * math.sin(movAngleRad),
      ),
      Offset(pr * math.cos(movAngleRad), pr * math.sin(movAngleRad)),
      Paint()
        ..color = _blue
        ..strokeWidth = 2.5,
    );
    canvas.restore();

    // 角的两条边
    final armPaint = Paint()
      ..color = _blue
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, cy), Offset(bx, by), armPaint);
    canvas.drawLine(Offset(cx, cy), Offset(mx, my), armPaint);

    canvas.drawCircle(Offset(bx, by), 7, Paint()..color = _blue);
    canvas.drawCircle(Offset(mx, my), 7, Paint()..color = _teal);
    canvas.drawCircle(Offset(mx, my), 3, Paint()..color = Colors.white);

    canvas.drawCircle(Offset(cx, cy), 5, Paint()..color = _ink);
    _text(canvas, expTr('顶点'), cx, cy + 8, color: _ink2, size: 12);

    _text(
      canvas,
      expTr('← 拖动绿点调整角度 →'),
      cx,
      cy - r - 24,
      color: _teal.withValues(alpha: 0.667),
      size: 12,
    );

    if ((angleDeg - 90).abs() < 2) {
      const s = 12.0;
      final mark = Path()
        ..moveTo(cx + s, cy)
        ..lineTo(cx + s, cy - s)
        ..lineTo(cx, cy - s);
      canvas.drawPath(
        mark,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _teal,
      );
    }

    final midAngle = movAngleRad / 2;
    const lr = 38.0;
    _text(
      canvas,
      '$angleDeg°',
      cx + lr * math.cos(midAngle),
      cy + lr * math.sin(midAngle),
      color: _blue,
      size: 16,
      bold: true,
      middle: true,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    bool bold = false,
    bool middle = false,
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
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(x - painter.width / 2, middle ? y - painter.height / 2 : y),
    );
  }

  @override
  bool shouldRepaint(covariant _AnglePainter oldDelegate) =>
      oldDelegate.angleDeg != angleDeg;
}
