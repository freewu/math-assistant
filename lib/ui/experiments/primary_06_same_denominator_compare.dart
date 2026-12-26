import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 同分母分数比较（小学 · 分数 · 比较）。
class Primary06SameDenominatorCompare extends StatefulWidget {
  const Primary06SameDenominatorCompare({super.key});

  @override
  State<Primary06SameDenominatorCompare> createState() =>
      _Primary06SameDenominatorCompareState();
}

class _Primary06SameDenominatorCompareState
    extends State<Primary06SameDenominatorCompare> {
  int _den = 6;
  int _numA = 4;
  int _numB = 2;

  void _setDen(int den) {
    setState(() {
      _den = den;
      _numA = math.min(_numA, den);
      _numB = math.min(_numB, den);
    });
  }

  String get _sign {
    if (_numA > _numB) return '>';
    if (_numA < _numB) return '<';
    return '=';
  }

  Color get _signColor {
    if (_numA > _numB) return AppColors.primary;
    if (_numA < _numB) return AppColors.orange;
    return AppColors.secondary;
  }

  String get _feedback {
    final diff = _numA - _numB;
    final comparison = diff > 0
        ? expTrf('{0} > {1}，所以 {2}/{3} > {4}/{5}。', [_numA, _numB, _numA, _den, _numB, _den])
        : (diff < 0
              ? expTrf('{0} < {1}，所以 {2}/{3} < {4}/{5}。', [_numA, _numB, _numA, _den, _numB, _den])
              : expTrf('{0} = {1}，两个分数相等。', [_numA, _numB]));
    return expTrf('分母都是 {0}，表示把整体均分成 {1} 份。\n甲取了 {2} 份，乙取了 {3} 份。\n同分母比较：看分子，分子大的分数大。{4}', [_den, _den, _numA, _numB, comparison]);
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 320,
              width: double.infinity,
              child: CustomPaint(
                painter: _SameDenBarsPainter(
                  den: _den,
                  numA: _numA,
                  numB: _numB,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            children: [
              _CompactSlider(
                label: expTr('分母（共几份）'),
                value: _den,
                min: 2,
                max: 12,
                color: AppColors.textPrimary,
                onChanged: _setDen,
              ),
              _CompactSlider(
                label: expTr('分数甲（紫）'),
                value: _numA,
                min: 1,
                max: _den,
                color: AppColors.primary,
                onChanged: (v) => setState(() => _numA = v),
              ),
              _CompactSlider(
                label: expTr('分数乙（橙）'),
                value: _numB,
                min: 1,
                max: _den,
                color: AppColors.orange,
                onChanged: (v) => setState(() => _numB = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Center(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$_numA/$_den',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  TextSpan(
                    text: ' $_sign ',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: _signColor,
                    ),
                  ),
                  TextSpan(
                    text: '$_numB/$_den',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedback),
      ],
    );
  }
}

class _CompactSlider extends StatelessWidget {
  const _CompactSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final Color color;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeMax = math.max(min, max);
    final clamped = value.clamp(min, safeMax);
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$clamped',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              inactiveTrackColor: AppColors.outline,
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.16),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: clamped.toDouble(),
              min: min.toDouble(),
              max: safeMax.toDouble(),
              divisions: safeMax - min,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ),
      ],
    );
  }
}

class _SameDenBarsPainter extends CustomPainter {
  const _SameDenBarsPainter({
    required this.den,
    required this.numA,
    required this.numB,
  });

  final int den;
  final int numA;
  final int numB;

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 320.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    const w = designWidth;
    const marginLeft = 80.0;
    const marginRight = 24.0;
    const top = 40.0;
    const barH = 60.0;
    const gap = 40.0;
    final barW = w - marginLeft - marginRight;
    const y1 = top;
    const y2 = top + barH + gap;

    _label(
      canvas,
      expTr('分数条（同分母比较）'),
      w / 2,
      8,
      color: AppColors.textPrimary,
      size: 14,
      bold: true,
    );

    _paintBar(canvas, marginLeft, y1, barW, barH, numA, AppColors.primary, expTr('甲'));
    _paintBar(canvas, marginLeft, y2, barW, barH, numB, AppColors.orange, expTr('乙'));

    final mid1 = y1 + barH / 2;
    final mid2 = y2 + barH / 2;
    final solidTeal = Paint()
      ..color = AppColors.secondary
      ..strokeWidth = 2;
    final endA = marginLeft + (numA / den) * barW;
    final endB = marginLeft + (numB / den) * barW;
    canvas.drawLine(Offset(endA, mid1), Offset(endA + 20, mid1), solidTeal);
    canvas.drawLine(Offset(endB, mid2), Offset(endB + 20, mid2), solidTeal);

    final compareX = marginLeft + barW * 0.5;
    final dashPaint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.6)
      ..strokeWidth = 1.5;
    var yy = y1 - 8;
    while (yy < y2 + barH + 8) {
      final y2d = math.min(yy + 5, y2 + barH + 8);
      canvas.drawLine(Offset(compareX, yy), Offset(compareX, y2d), dashPaint);
      yy += 9;
    }

    canvas.restore();
  }

  void _paintBar(
    Canvas canvas,
    double x,
    double y,
    double barW,
    double barH,
    int num,
    Color color,
    String label,
  ) {
    _label(
      canvas,
      '$num/$den',
      x - 8,
      y + barH / 2,
      color: AppColors.textPrimary,
      size: 16,
      bold: true,
      align: TextAlign.right,
    );

    final barRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, barW, barH),
      const Radius.circular(8),
    );
    canvas.drawRRect(barRect, Paint()..color = AppColors.surfaceHigher);

    final segW = barW / den;
    final whiteDivider = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;
    for (var i = 0; i <= den; i++) {
      final lx = x + i * segW;
      canvas.drawLine(Offset(lx, y), Offset(lx, y + barH), whiteDivider);
    }

    final fillW = (num / den) * barW;
    if (fillW > 0) {
      canvas.save();
      canvas.clipRRect(barRect);
      canvas.drawRect(Rect.fromLTWH(x, y, fillW, barH), Paint()..color = color);
      final fillDivider = Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..strokeWidth = 2;
      for (var i = 0; i <= num; i++) {
        final lx = x + i * segW;
        canvas.drawLine(Offset(lx, y), Offset(lx, y + barH), fillDivider);
      }
      canvas.restore();

      _label(
        canvas,
        '$num/$den',
        x + fillW / 2,
        y + barH / 2,
        color: Colors.white,
        size: 18,
        bold: true,
      );
    }

    _label(
      canvas,
      label,
      x + barW + 6,
      y + 10,
      color: color,
      size: 14,
      bold: true,
      align: TextAlign.left,
    );
  }

  void _label(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    TextAlign align = TextAlign.center,
    bool bold = false,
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
    final dy = align == TextAlign.left ? y : y - painter.height / 2;
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _SameDenBarsPainter oldDelegate) {
    return oldDelegate.den != den ||
        oldDelegate.numA != numA ||
        oldDelegate.numB != numB;
  }
}
