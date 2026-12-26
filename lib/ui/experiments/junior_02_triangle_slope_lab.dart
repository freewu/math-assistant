import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 三角函数坡度实验室（初中 · 三角函数 · 比较）。
class Junior02TriangleSlopeLab extends StatefulWidget {
  const Junior02TriangleSlopeLab({super.key});

  @override
  State<Junior02TriangleSlopeLab> createState() =>
      _Junior02TriangleSlopeLabState();
}

class _Junior02TriangleSlopeLabState extends State<Junior02TriangleSlopeLab> {
  int _theta = 30;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2A5C8F);
    const teal = Color(0xFF0F6E56);
    const amber = Color(0xFF854F0B);

    final rad = _theta * math.pi / 180;
    final sinT = math.sin(rad);
    final cosT = math.cos(rad);
    final tanT = math.tan(rad);
    const hyp = 180.0;
    final adj = hyp * cosT;
    final opp = hyp * sinT;

    final feedback =
        expTrf('θ = {0}°：\nsin θ = 对边/斜边 = {1}/180 = {2}（爬升高度占斜面的比例）\ncos θ = 邻边/斜边 = {3}/180 = {4}（水平延伸占斜面的比例）\ntan θ = 对边/邻边 = {5}/{6} = {7}（坡度，即纵横比）', [_theta, opp.toStringAsFixed(1), sinT.toStringAsFixed(4), adj.toStringAsFixed(1), cosT.toStringAsFixed(4), opp.toStringAsFixed(1), adj.toStringAsFixed(1), tanT.toStringAsFixed(4)]);

    return ExperimentLayout(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final narrow = w < 520;
            final gap = 8.0;
            final itemW = narrow ? (w - gap) / 2 : (w - gap * 3) / 4;
            final cards = [
              _StatCard(label: expTr('角度 θ'), value: '$_theta°', color: blue),
              _StatCard(
                label: expTr('sin θ = 对/斜'),
                value: sinT.toStringAsFixed(3),
                color: teal,
              ),
              _StatCard(
                label: expTr('cos θ = 邻/斜'),
                value: cosT.toStringAsFixed(3),
                color: amber,
              ),
              _StatCard(
                label: expTr('tan θ = 对/邻'),
                value: tanT > 99 ? '>99' : tanT.toStringAsFixed(3),
                color: blue,
              ),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final card in cards) SizedBox(width: itemW, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 340,
              width: double.infinity,
              child: CustomPaint(painter: _TrianglePainter(theta: _theta)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Text(
                expTr('坡度角 θ'),
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: blue,
                    inactiveTrackColor: AppColors.outline,
                    thumbColor: blue,
                    overlayColor: blue.withValues(alpha: 0.16),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: _theta.toDouble(),
                    min: 5,
                    max: 85,
                    divisions: 80,
                    onChanged: (v) => setState(() => _theta = v.round()),
                  ),
                ),
              ),
              SizedBox(
                width: 42,
                child: Text(
                  '$_theta°',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: blue,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: feedback),
      ],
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
    return ExperimentPanel(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({required this.theta});

  final int theta;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final w = size.width;
    const h = 340.0;
    final thetaRad = theta * math.pi / 180;
    final sinT = math.sin(thetaRad);
    final cosT = math.cos(thetaRad);
    final tanT = math.tan(thetaRad);

    const hyp = 180.0;
    final adj = hyp * cosT;
    final opp = hyp * sinT;

    final ox = w / 2 - adj / 2;
    final oy = h * 0.72;
    final bx = ox + adj;
    final by = oy;
    final cx2 = ox;
    final cy2 = oy - opp;

    // 直角标记
    const sq = 14.0;
    final rightAngle = Path()
      ..moveTo(bx - sq, by)
      ..lineTo(bx - sq, by - sq)
      ..lineTo(bx, by - sq);
    canvas.drawPath(
      rightAngle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _ink2,
    );

    // 三角形填充
    final tri = Path()
      ..moveTo(ox, oy)
      ..lineTo(bx, by)
      ..lineTo(cx2, cy2)
      ..close();
    canvas.drawPath(tri, Paint()..color = _blueL);

    final sidePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(ox, oy), Offset(cx2, cy2), sidePaint..color = _blue);
    canvas.drawLine(Offset(ox, oy), Offset(bx, by), sidePaint..color = _amber);
    canvas.drawLine(Offset(bx, by), Offset(cx2, cy2), sidePaint..color = _teal);

    _text(
      canvas,
      expTrf('斜边c={0}', [hyp.toInt()]),
      (ox + cx2) / 2 - 18,
      (oy + cy2) / 2,
      color: _blue,
      size: 14,
      bold: true,
      align: TextAlign.right,
      middle: true,
    );
    _text(
      canvas,
      expTrf('邻边b={0}', [adj.toStringAsFixed(1)]),
      ox + adj / 2,
      oy + 6,
      color: _amber,
      size: 14,
      bold: true,
    );
    _text(
      canvas,
      expTrf('对边a={0}', [opp.toStringAsFixed(1)]),
      bx + 6,
      (oy + cy2) / 2,
      color: _teal,
      size: 14,
      bold: true,
      align: TextAlign.left,
      middle: true,
    );

    const arcR = 40.0;
    final arcRect = Rect.fromCircle(center: Offset(ox, oy), radius: arcR);
    canvas.drawArc(
      arcRect,
      -thetaRad,
      thetaRad,
      true,
      Paint()..color = _blue.withValues(alpha: 0.2),
    );
    canvas.drawArc(
      arcRect,
      -thetaRad,
      thetaRad,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _blue,
    );
    _text(
      canvas,
      'θ=$theta°',
      ox + arcR + 6,
      oy - 8,
      color: _blue,
      size: 15,
      bold: true,
      align: TextAlign.left,
      bottom: true,
    );

    final vertices = [
      (Offset(ox, oy), 'A'),
      (Offset(bx, by), 'B'),
      (Offset(cx2, cy2), 'C'),
    ];
    for (final v in vertices) {
      canvas.drawCircle(v.$1, 5, Paint()..color = _ink);
      _text(
        canvas,
        v.$2,
        v.$1.dx,
        v.$1.dy - 6,
        color: _ink2,
        size: 12,
        bold: true,
        bottom: true,
      );
    }

    // 比值柱状图
    final barX = w - 180;
    const barY = 40.0;
    const barW = 24.0;
    const barH = 200.0;
    const barGap = 36.0;
    final vals = [
      (
        v: sinT,
        label: 'sin',
        color: _teal,
        formula: 'a/c=${sinT.toStringAsFixed(3)}',
      ),
      (
        v: cosT,
        label: 'cos',
        color: _amber,
        formula: 'b/c=${cosT.toStringAsFixed(3)}',
      ),
      (
        v: math.min(tanT, 3) / 3,
        label: 'tan',
        color: _blue,
        formula: 'a/b=${tanT > 10 ? '>10' : tanT.toStringAsFixed(3)}',
      ),
    ];

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barX - 10, barY - 20, 190, barH + 60),
        const Radius.circular(8),
      ),
      Paint()..color = _border.withValues(alpha: 0.2),
    );

    for (var i = 0; i < vals.length; i++) {
      final item = vals[i];
      final bx2 = barX + i * barGap;
      final bh = math.min(item.v, 1) * barH;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx2, barY, barW, barH),
          const Radius.circular(4),
        ),
        Paint()..color = _border,
      );
      if (bh > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(bx2, barY + barH - bh, barW, bh),
            const Radius.circular(4),
          ),
          Paint()..color = item.color,
        );
      }
      _text(
        canvas,
        item.label,
        bx2 + barW / 2,
        barY + barH + 4,
        color: item.color,
        size: 13,
        bold: true,
      );
      _text(
        canvas,
        item.formula,
        bx2 + barW / 2,
        barY + barH + 20,
        color: item.color,
        size: 11,
      );
    }

    // “1”参考虚线
    _drawDashedLine(
      canvas,
      Offset(barX - 5, barY),
      Offset(barX + vals.length * barGap + 10, barY),
      Paint()
        ..color = _ink3
        ..strokeWidth = 1,
      const [3, 2],
    );
    _text(
      canvas,
      '1',
      barX - 7,
      barY,
      color: _ink3,
      size: 11,
      align: TextAlign.right,
      middle: true,
    );
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint,
    List<double> dash,
  ) {
    final total = (p2 - p1).distance;
    if (total == 0) return;
    final dir = (p2 - p1) / total;
    var dist = 0.0;
    var i = 0;
    while (dist < total) {
      final seg = dash[i % dash.length];
      final end = math.min(dist + seg, total);
      if (i.isEven) canvas.drawLine(p1 + dir * dist, p1 + dir * end, paint);
      dist = end;
      i++;
    }
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    bool bold = false,
    TextAlign align = TextAlign.center,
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
    final dx = switch (align) {
      TextAlign.center => x - painter.width / 2,
      TextAlign.right => x - painter.width,
      _ => x,
    };
    final dy = bottom
        ? y - painter.height
        : middle
        ? y - painter.height / 2
        : y;
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.theta != theta;
}
