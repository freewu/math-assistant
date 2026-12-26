import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 分数条比较器（小学 · 分数 · 比较）。
class Primary05FractionBarComparator extends StatefulWidget {
  const Primary05FractionBarComparator({super.key});

  @override
  State<Primary05FractionBarComparator> createState() =>
      _Primary05FractionBarComparatorState();
}

class _Primary05FractionBarComparatorState
    extends State<Primary05FractionBarComparator> {
  int _nA = 1;
  int _dA = 2;
  int _nB = 3;
  int _dB = 4;

  double get _va => _nA / _dA;
  double get _vb => _nB / _dB;

  String get _sign => _va > _vb ? '>' : (_va < _vb ? '<' : '=');

  String get _verdict => '$_nA/$_dA  $_sign  $_nB/$_dB';

  String get _feedback {
    final sign = _sign;
    String msg;
    if (_dA == _dB) {
      final cmp = _nA == _nB ? expTr('一样大') : (_nA > _nB ? expTr('A更大') : expTr('B更大'));
      msg =
          expTrf('两个分数分母相同（都是 {0}），每格一样大。分子{1}，所以 {2}/{3} {4} {5}/{6}。', [_dA, cmp, _nA, _dA, sign, _nB, _dB]);
    } else if (_nA == _nB) {
      final larger = _dA > _dB ? expTrf('A({0})更大，每格更小', [_dA]) : expTrf('B({0})更大，每格更小', [_dB]);
      msg =
          expTrf('两个分数分子相同（都是 {0}），取的份数一样多。分母 {1}，所以分母小的分数更大。', [_nA, larger]);
    } else {
      msg =
          expTrf('{0}/{1} 约等于 {2}，{3}/{4} 约等于 {5}。\n注意：分母 {6} 把整体分成 {7} 份，分母 {8} 把整体分成 {9} 份，每份的大小不同。', [_nA, _dA, _va.toStringAsFixed(3), _nB, _dB, _vb.toStringAsFixed(3), _dA, _dA, _dB, _dB]);
    }
    if (sign == '=') {
      msg += expTr('\n🎉 两个分数相等！它们在整体中占同样长度。');
    }
    return msg;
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
              height: 380,
              width: double.infinity,
              child: CustomPaint(
                painter: _FractionBarsPainter(
                  nA: _nA,
                  dA: _dA,
                  nB: _nB,
                  dB: _dB,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _FractionControl(
                title: expTr('分数 A（紫）'),
                color: AppColors.primary,
                numerator: _nA,
                denominator: _dA,
                onNumerator: (v) => setState(() => _nA = v),
                onDenominator: (v) => setState(() {
                  _dA = v;
                  _nA = math.min(_nA, _dA);
                }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FractionControl(
                title: expTr('分数 B（橙）'),
                color: AppColors.orange,
                numerator: _nB,
                denominator: _dB,
                onNumerator: (v) => setState(() => _nB = v),
                onDenominator: (v) => setState(() {
                  _dB = v;
                  _nB = math.min(_nB, _dB);
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Center(
            child: Text(
              _verdict,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _sign == '='
                    ? AppColors.secondary
                    : AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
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

class _FractionControl extends StatelessWidget {
  const _FractionControl({
    required this.title,
    required this.color,
    required this.numerator,
    required this.denominator,
    required this.onNumerator,
    required this.onDenominator,
  });

  final String title;
  final Color color;
  final int numerator;
  final int denominator;
  final ValueChanged<int> onNumerator;
  final ValueChanged<int> onDenominator;

  @override
  Widget build(BuildContext context) {
    return ExperimentPanel(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$numerator',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Container(
                width: 30,
                height: 2.5,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: color,
              ),
              Text(
                '$denominator',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _MiniSlider(
            label: expTr('分子'),
            value: numerator,
            min: 1,
            max: denominator,
            color: color,
            onChanged: onNumerator,
          ),
          _MiniSlider(
            label: expTr('分母'),
            value: denominator,
            min: 2,
            max: 12,
            color: color,
            onChanged: onDenominator,
          ),
        ],
      ),
    );
  }
}

class _MiniSlider extends StatelessWidget {
  const _MiniSlider({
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
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              inactiveTrackColor: AppColors.outline,
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.16),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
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
        SizedBox(
          width: 22,
          child: Text(
            '$clamped',
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _FractionBarsPainter extends CustomPainter {
  const _FractionBarsPainter({
    required this.nA,
    required this.dA,
    required this.nB,
    required this.dB,
  });

  final int nA;
  final int dA;
  final int nB;
  final int dB;

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 380.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    const w = designWidth;
    const margin = 24.0;
    const barW = designWidth - margin * 2 - 60;
    const barH = 44.0;
    const rowA = 70.0;
    const rowB = 170.0;
    const rowRef = 270.0;

    _label(
      canvas,
      expTr('整体（1）'),
      margin,
      rowRef - 22,
      color: AppColors.textSecondary,
      size: 12,
      align: TextAlign.left,
    );
    final refRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(margin, rowRef, barW, 14),
      const Radius.circular(3),
    );
    canvas.drawRRect(refRect, Paint()..color = AppColors.surfaceHigher);
    canvas.drawRRect(
      refRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.outline,
    );
    _label(
      canvas,
      expTr('← 整体长度相同 →'),
      margin + 4,
      rowRef + 7,
      color: AppColors.textSecondary,
      size: 11,
      align: TextAlign.left,
    );

    _label(
      canvas,
      expTrf('分数 A：分成 {0} 等份，取 {1} 份', [dA, nA]),
      margin,
      rowA - 22,
      color: AppColors.textSecondary,
      size: 13,
      align: TextAlign.left,
    );
    _divisionLines(canvas, margin, rowA, barW, barH, dA, AppColors.primary);
    _fractionBar(
      canvas,
      margin,
      rowA,
      barW,
      barH,
      nA,
      dA,
      AppColors.primary,
      '$nA/$dA ≈ ${(nA / dA).toStringAsFixed(2)}',
    );

    _label(
      canvas,
      expTrf('分数 B：分成 {0} 等份，取 {1} 份', [dB, nB]),
      margin,
      rowB - 22,
      color: AppColors.textSecondary,
      size: 13,
      align: TextAlign.left,
    );
    _divisionLines(canvas, margin, rowB, barW, barH, dB, AppColors.orange);
    _fractionBar(
      canvas,
      margin,
      rowB,
      barW,
      barH,
      nB,
      dB,
      AppColors.orange,
      '$nB/$dB ≈ ${(nB / dB).toStringAsFixed(2)}',
    );

    final lenA = barW * (nA / dA);
    final lenB = barW * (nB / dB);
    final compY = rowA + barH + 8;
    canvas.drawLine(
      Offset(margin, compY),
      Offset(margin + lenA, compY),
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(margin, compY + 6),
      Offset(margin + lenB, compY + 6),
      Paint()
        ..color = AppColors.orange
        ..strokeWidth = 2,
    );

    final va = nA / dA;
    final vb = nB / dB;
    final sign = va > vb ? '>' : (va < vb ? '<' : '=');
    _label(
      canvas,
      '$nA/$dA $sign $nB/$dB',
      w / 2,
      rowB + barH + 20,
      color: sign == '=' ? AppColors.secondary : AppColors.textPrimary,
      size: 22,
      bold: true,
    );

    if (dA != dB) {
      final cellA = barW / dA;
      final cellB = barW / dB;
      _label(
        canvas,
        expTrf('每格宽: A={0}px  B={1}px (分母越大每格越窄)', [cellA.toStringAsFixed(0), cellB.toStringAsFixed(0)]),
        w / 2,
        designHeight - 12,
        color: AppColors.textSecondary,
        size: 11,
      );
    }
    canvas.restore();
  }

  void _divisionLines(
    Canvas canvas,
    double x,
    double y,
    double totalW,
    double barH,
    int d,
    Color color,
  ) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    final dash = 3.0;
    for (var i = 0; i <= d; i++) {
      final lx = x + i * (totalW / d);
      var yy = y - 4;
      while (yy < y + barH + 4) {
        final y2 = math.min(yy + dash, y + barH + 4);
        canvas.drawLine(Offset(lx, yy), Offset(lx, y2), paint);
        yy += dash * 2;
      }
    }
  }

  void _fractionBar(
    Canvas canvas,
    double x,
    double y,
    double totalW,
    double barH,
    int n,
    int d,
    Color color,
    String label,
  ) {
    final cellW = totalW / d;
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, totalW, barH),
      const Radius.circular(4),
    );
    canvas.drawRRect(bgRect, Paint()..color = AppColors.surfaceHigh);
    canvas.drawRRect(
      bgRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.4),
    );

    final fillW = cellW * n;
    if (fillW > 0) {
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, fillW, barH),
        const Radius.circular(4),
      );
      canvas.drawRRect(fillRect, Paint()..color = color);
    }

    final divider = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;
    for (var i = 1; i < d; i++) {
      final lx = x + i * cellW;
      canvas.drawLine(Offset(lx, y), Offset(lx, y + barH), divider);
    }

    if (fillW > 30) {
      _label(
        canvas,
        '$n/$d',
        x + fillW / 2,
        y + barH / 2,
        color: Colors.white,
        size: 13,
        bold: true,
      );
    }
    _label(
      canvas,
      label,
      x + totalW + 10,
      y + barH / 2,
      color: color,
      size: 12,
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
    painter.paint(canvas, Offset(dx, y - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _FractionBarsPainter oldDelegate) {
    return oldDelegate.nA != nA ||
        oldDelegate.dA != dA ||
        oldDelegate.nB != nB ||
        oldDelegate.dB != dB;
  }
}
