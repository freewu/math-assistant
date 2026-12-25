import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';

/// 披萨分数实验室（小学 · 分数 · 分解）。
class Primary12PizzaFraction extends StatefulWidget {
  const Primary12PizzaFraction({super.key});

  @override
  State<Primary12PizzaFraction> createState() => _Primary12PizzaFractionState();
}

class _Primary12PizzaFractionState extends State<Primary12PizzaFraction> {
  static const _chineseNums = [
    '零',
    '一',
    '二',
    '三',
    '四',
    '五',
    '六',
    '七',
    '八',
    '九',
    '十',
    '十一',
    '十二',
  ];

  int _den = 8;
  int _num = 3;
  int _interactions = 0;

  int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

  String _toChineseFrac(int n, int d) =>
      '${_chineseNums[d]}分之${_chineseNums[n]}';

  void _setDen(int v) {
    setState(() {
      _den = v;
      if (_num > _den) _num = _den;
      _interactions++;
    });
  }

  void _setNum(int v) {
    setState(() {
      _num = v;
      _interactions++;
    });
  }

  String get _feedback {
    final val = (_num / _den * 100).toStringAsFixed(1);
    final chinese = _toChineseFrac(_num, _den);
    if (_num == 0) {
      return '你一块都没吃！这是 0/$_den = 0。';
    }
    if (_num == _den) {
      return '你把整个披萨都吃完了！$_num/$_den = 1（一整个）。';
    }
    final buffer = StringBuffer(
      '把披萨切成 $_den 块（这是分母），你吃了 $_num 块（这是分子）。\n'
      '所以你吃了整个披萨的 $_num/$_den（$chinese），约等于 $val%。',
    );
    final g = _gcd(_num, _den);
    if (g > 1) {
      buffer.write(
        '\n注意：$_num/$_den 可以化简为 ${_num ~/ g}/${_den ~/ g}'
        '（除以公因数 $g）。',
      );
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final showInsight = _interactions >= 3;

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            children: [
              _PizzaSlider(
                label: '切成几块（分母）',
                value: _den,
                min: 2,
                max: 12,
                color: AppColors.primary,
                onChanged: _setDen,
              ),
              const SizedBox(height: 8),
              _PizzaSlider(
                label: '你吃几块（分子）',
                value: _num,
                min: 0,
                max: _den,
                color: AppColors.secondary,
                onChanged: _setNum,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.75),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Text(
                '$_num/$_den',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _toChineseFrac(_num, _den),
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 300,
              width: double.infinity,
              child: CustomPaint(
                painter: _PizzaPainter(den: _den, num: _num),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedback),
        if (showInsight) ...[
          const SizedBox(height: 12),
          const ExperimentFeedbackCard(
            insight: true,
            text:
                '🔍 发现了吗？\n'
                '• 分母越大，每块越小（切得越细）\n'
                '• 分子越大，吃的越多\n'
                '• 分数 = 几份中取几份，分母告诉你"总共分成几份"，'
                '分子告诉你"取了几份"',
          ),
        ],
      ],
    );
  }
}

class _PizzaSlider extends StatelessWidget {
  const _PizzaSlider({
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
            Text(
              '$clamped',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: AppColors.outline,
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.16),
            trackHeight: 4,
          ),
          child: Slider(
            value: clamped.toDouble(),
            min: min.toDouble(),
            max: safeMax.toDouble(),
            divisions: safeMax - min,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }
}

class _PizzaPainter extends CustomPainter {
  const _PizzaPainter({required this.den, required this.num});

  final int den;
  final int num;

  static const _pizzaTop = Color(0xFFF5A623);
  static const _pizzaCrust = Color(0xFFC0770A);
  static const _pieceEat = Color(0xFFE84040);
  static const _pieceLeft = Color(0xFFF0D080);

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 300.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    const w = designWidth;
    const h = designHeight;

    final cx = w / 2;
    const cy = 150.0;
    final r = math.min(w, h) * 0.38;
    const startAngle = -math.pi / 2;

    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = _pizzaTop);

    for (var i = 0; i < den; i++) {
      final a0 = startAngle + i * (2 * math.pi / den);
      final a1 = startAngle + (i + 1) * (2 * math.pi / den);
      final eaten = i < num;
      final path = Path()
        ..moveTo(cx, cy)
        ..arcTo(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          a0,
          a1 - a0,
          false,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = eaten ? _pieceEat : _pieceLeft);
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + r * math.cos(a0), cy + r * math.sin(a0)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.25)
          ..strokeWidth = 2,
      );
    }

    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = _pizzaCrust,
    );
    canvas.drawCircle(Offset(cx, cy), 4, Paint()..color = _pizzaCrust);

    for (var i = 0; i < num; i++) {
      final a = startAngle + (i + 0.5) * (2 * math.pi / den);
      final lr = r * 0.65;
      _text(
        canvas,
        '吃',
        cx + lr * math.cos(a),
        cy + lr * math.sin(a),
        color: Colors.white,
        size: 14,
        bold: true,
      );
    }

    // 图例
    final legendX = w - 80;
    canvas.drawCircle(
      const Offset(0, 0).translate(legendX, 20),
      8,
      Paint()..color = _pieceEat,
    );
    _text(
      canvas,
      '吃 $num 块',
      legendX + 12,
      20,
      color: AppColors.textSecondary,
      size: 12,
      align: TextAlign.left,
    );
    canvas.drawCircle(Offset(legendX, 40), 8, Paint()..color = _pieceLeft);
    _text(
      canvas,
      '剩 ${den - num} 块',
      legendX + 12,
      40,
      color: AppColors.textSecondary,
      size: 12,
      align: TextAlign.left,
    );

    canvas.restore();
  }

  void _text(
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
  bool shouldRepaint(covariant _PizzaPainter oldDelegate) =>
      oldDelegate.den != den || oldDelegate.num != num;
}
