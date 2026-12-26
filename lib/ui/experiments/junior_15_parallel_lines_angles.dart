import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 平行线与角关系（初中 · 平行线 · 比较）。
class Junior15ParallelLinesAngles extends StatefulWidget {
  const Junior15ParallelLinesAngles({super.key});

  @override
  State<Junior15ParallelLinesAngles> createState() =>
      _Junior15ParallelLinesAnglesState();
}

class _Junior15ParallelLinesAnglesState
    extends State<Junior15ParallelLinesAngles> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _purple = Color(0xFF7B3F9E);

  static const _modeColors = [_blue, _teal, _amber, _purple];
  static final _modeLabels = [expTr('同位角（相等）'), expTr('内错角（相等）'), expTr('同旁内角（互补）'), expTr('对顶角（相等）')];

  int _mode = 0;
  int _theta = 45;
  int _gap = 110;

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _buildFeedback() {
    final color = _modeColors[_mode];
    final spans = <InlineSpan>[];
    if (_mode == 0) {
      spans.addAll([
        TextSpan(
          text: expTr('同位角'),
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
        TextSpan(text: expTr('：在同一侧，上下对应位置的角。两平行线被截，同位角')),
        _bold(expTr('相等')),
        TextSpan(text: expTr('。当前角度：')),
        _bold('$_theta°'),
        TextSpan(text: expTr('。\n记忆方法：看起来像"F"形或"Z"形中相同位置的角。')),
      ]);
    } else if (_mode == 1) {
      spans.addAll([
        TextSpan(
          text: expTr('内错角'),
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
        TextSpan(text: expTr('：在两平行线之间，截线两侧的角。两平行线被截，内错角')),
        _bold(expTr('相等')),
        TextSpan(text: expTr('。当前角度：')),
        _bold('$_theta°'),
        TextSpan(text: expTr('。\n记忆方法：像"Z"字形中的两个角。')),
      ]);
    } else if (_mode == 2) {
      spans.addAll([
        TextSpan(
          text: expTr('同旁内角'),
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
        TextSpan(text: expTr('：在两平行线之间，截线同一侧的角。两平行线被截，同旁内角')),
        _bold(expTr('互补')),
        TextSpan(text: expTr('（相加 = 180°）。当前两角：')),
        _bold('$_theta° + ${180 - _theta}° = 180°'),
        const TextSpan(text: '。'),
      ]);
    } else {
      spans.addAll([
        TextSpan(
          text: expTr('对顶角'),
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
        TextSpan(text: expTr('：两直线相交时，对面的角（不需要平行线）。对顶角')),
        _bold(expTr('恒相等')),
        TextSpan(text: expTr('。当前角度：')),
        _bold('$_theta°'),
        TextSpan(text: expTr('。\n对顶角是任意两直线相交时都成立的关系，与平行线无关。')),
      ]);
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
    final gapLabel = _gap < 80 ? expTr('小') : (_gap < 120 ? expTr('中等') : expTr('大'));
    return ExperimentLayout(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < 4; i++)
              GestureDetector(
                onTap: () => setState(() => _mode = i),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _mode == i ? _modeColors[i] : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _mode == i
                          ? Colors.transparent
                          : const Color(0xFFE4E2DA),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _modeLabels[i],
                    style: TextStyle(
                      fontSize: 13,
                      color: _mode == i ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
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
              painter: _ParallelPainter(mode: _mode, theta: _theta, gap: _gap),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final oneCol = constraints.maxWidth <= 470;
              final thetaBlock = _SliderBlock(
                label: expTr('截线角度 θ'),
                value: '$_theta°',
                valueColor: _blue,
                slider: Slider(
                  min: 20,
                  max: 160,
                  divisions: 140,
                  value: _theta.toDouble(),
                  activeColor: _blue,
                  onChanged: (v) => setState(() => _theta = v.round()),
                ),
              );
              final gapBlock = _SliderBlock(
                label: expTr('平行线间距'),
                value: gapLabel,
                valueColor: _teal,
                slider: Slider(
                  min: 60,
                  max: 160,
                  divisions: 100,
                  value: _gap.toDouble(),
                  activeColor: _blue,
                  onChanged: (v) => setState(() => _gap = v.round()),
                ),
              );
              if (oneCol) {
                return Column(
                  children: [thetaBlock, const SizedBox(height: 12), gapBlock],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: thetaBlock),
                  const SizedBox(width: 12),
                  Expanded(child: gapBlock),
                ],
              );
            },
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
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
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

class _ParallelPainter extends CustomPainter {
  const _ParallelPainter({
    required this.mode,
    required this.theta,
    required this.gap,
  });

  final int mode;
  final int theta;
  final int gap;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _purple = Color(0xFF7B3F9E);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);

  static const _modeColors = [_blue, _teal, _amber, _purple];

  @override
  void paint(Canvas canvas, Size size) {
    const h = 360.0;
    final w = size.width;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final thetaRad = theta * math.pi / 180;
    final cx = w / 2;
    final y1 = h / 2 - gap / 2;
    final y2 = h / 2 + gap / 2;

    final linePaint = Paint()
      ..color = _ink
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(20, y1), Offset(w - 20, y1), linePaint);
    canvas.drawLine(Offset(20, y2), Offset(w - 20, y2), linePaint);
    for (final y in [y1, y2]) {
      final arrow = Path()
        ..moveTo(w - 20, y)
        ..lineTo(w - 28, y - 4)
        ..lineTo(w - 28, y + 4)
        ..close();
      canvas.drawPath(arrow, Paint()..color = _ink);
    }

    _text(
      canvas,
      'l₁',
      w - 15,
      y1,
      color: _ink2,
      size: 13,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );
    _text(
      canvas,
      'l₂',
      w - 15,
      y2,
      color: _ink2,
      size: 13,
      weight: FontWeight.w700,
      align: TextAlign.left,
      baseline: 'middle',
    );

    final tanT = math.tan(thetaRad);
    final dxBetween = (y2 - y1) / tanT;
    final p1x = cx - dxBetween / 2;
    final p2x = cx + dxBetween / 2;
    const extend = 300.0;
    final cosT = math.cos(thetaRad);
    final sinT = math.sin(thetaRad);
    final transPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 2;
    _dashedLine(
      canvas,
      Offset(p1x - extend * cosT, y1 + extend * sinT),
      Offset(p2x + extend * cosT, y2 - extend * sinT),
      transPaint,
      8,
      4,
    );

    final p1 = Offset(p1x, y1);
    final p2 = Offset(p2x, y2);
    final ta = math.atan2(y2 - y1, p2x - p1x);
    final color = _modeColors[mode];
    const arcR = 40.0;

    if (mode == 0) {
      _drawAngleArc(canvas, p1, 0, ta, arcR, color, '$theta°');
      _drawAngleArc(canvas, p2, 0, ta, arcR, color, '$theta°');
    } else if (mode == 1) {
      _drawAngleArc(canvas, p1, ta, math.pi, arcR, color, '${180 - theta}°');
      _drawAngleArc(canvas, p1, math.pi, math.pi + ta, arcR, color, '$theta°');
      _drawAngleArc(canvas, p2, -ta, 0, arcR, color, '$theta°');
    } else if (mode == 2) {
      _drawAngleArc(canvas, p1, math.pi, math.pi + ta, arcR, color, '$theta°');
      _drawAngleArc(canvas, p2, 0, ta, arcR, color, '${180 - theta}°');
    } else {
      _drawAngleArc(canvas, p1, 0, ta, arcR, color, '$theta°');
      _drawAngleArc(canvas, p1, math.pi, math.pi + ta, arcR, color, '$theta°');
    }

    for (final p in [p1, p2]) {
      canvas.drawCircle(p, 5, Paint()..color = _ink);
      canvas.drawCircle(p, 3, Paint()..color = Colors.white);
    }
  }

  void _drawAngleArc(
    Canvas canvas,
    Offset center,
    double fromAngle,
    double toAngle,
    double radius,
    Color color,
    String label,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweeps = toAngle - fromAngle;
    final fill = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, fromAngle, sweeps, false)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0x44 / 255));
    canvas.drawPath(
      Path()..arcTo(rect, fromAngle, sweeps, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
    final midA = (fromAngle + toAngle) / 2;
    final lr = radius * 0.65;
    _text(
      canvas,
      label,
      center.dx + math.cos(midA) * lr,
      center.dy + math.sin(midA) * lr,
      color: color,
      size: 13,
      weight: FontWeight.w700,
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
  bool shouldRepaint(covariant _ParallelPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.theta != theta ||
      oldDelegate.gap != gap;
}
