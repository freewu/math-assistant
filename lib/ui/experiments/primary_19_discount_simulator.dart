import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 百分数折扣模拟器（小学高年级 · 百分数 · 缩放）。
class Primary19DiscountSimulator extends StatefulWidget {
  const Primary19DiscountSimulator({super.key});

  @override
  State<Primary19DiscountSimulator> createState() =>
      _Primary19DiscountSimulatorState();
}

class _Primary19DiscountSimulatorState
    extends State<Primary19DiscountSimulator> {
  static final _products = [
    (icon: '👟', name: expTr('运动鞋'), price: 280),
    (icon: '🎒', name: expTr('书包'), price: 120),
    (icon: '📚', name: expTr('书本'), price: 45),
    (icon: '🎮', name: expTr('玩具'), price: 399),
  ];
  static final _chineseDisc = <int, String>{
    10: expTr('一折'),
    20: expTr('两折'),
    30: expTr('三折'),
    40: expTr('四折'),
    50: expTr('五折'),
    60: expTr('六折'),
    70: expTr('七折'),
    80: expTr('八折'),
    90: expTr('九折'),
    95: expTr('九五折'),
    99: expTr('九九折'),
  };
  static const _red = Color(0xFFB84040);
  static const _teal = Color(0xFF0F6E56);

  int _currentProd = 0;
  int _discPct = 70;

  String _chinese(int pct) =>
      _chineseDisc[pct] ?? expTrf('{0}折{1}', [pct ~/ 10, pct % 10 > 0 ? expTrf('{0}分', [pct % 10]) : '']);

  @override
  Widget build(BuildContext context) {
    final p = _products[_currentProd];
    final orig = p.price;
    final disc = (orig * _discPct / 100).round();
    final saved = orig - disc;
    final chinese = _chinese(_discPct);
    final tail = saved == 0
        ? expTr('不打折，原价购买。')
        : saved > orig / 2
        ? expTr('哇！节省超过一半价格，非常划算！')
        : expTrf('折扣后价格是原价的 {0}%。', [_discPct]);
    final feedback =
        expTrf('{0} 原价 ¥{1}，打 {2}%（{3}）：\n折后价 = {4} × {5}% = {6} × {7} = ¥{8}\n节省了 {9} × {10} = {11} × {12}% = ¥{13}（{14}%）\n{15}', [p.name, orig, _discPct, chinese, orig, _discPct, orig, _discPct / 100, disc, orig, (100 - _discPct) / 100, orig, 100 - _discPct, saved, 100 - _discPct, tail]);

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.icon, style: const TextStyle(fontSize: 42)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      expTrf('原价：¥{0}', [orig]),
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (var i = 0; i < _products.length; i++)
                          _ProductButton(
                            label:
                                '${_products[i].icon} ${_products[i].name} ''¥${_products[i].price}',
                            active: i == _currentProd,
                            onTap: () => setState(() => _currentProd = i),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expTr('折扣率（打几折）'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '$_discPct%',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: _red,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: _red,
                        inactiveTrackColor: AppColors.outline,
                        thumbColor: _red,
                        overlayColor: _red.withValues(alpha: 0.16),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: _discPct.toDouble(),
                        min: 10,
                        max: 99,
                        divisions: 89,
                        onChanged: (v) => setState(() => _discPct = v.round()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    expTrf('即{0}', [chinese]),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    expTr('常见折扣：'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  for (final e in [
                    (95, expTr('九五折')),
                    (90, expTr('九折')),
                    (80, expTr('八折')),
                    (70, expTr('七折')),
                    (50, expTr('五折')),
                    (30, expTr('三折')),
                  ])
                    _PresetChip(
                      label: e.$2,
                      onTap: () => setState(() => _discPct = e.$1),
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
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: CustomPaint(
                painter: _DiscountPainter(
                  orig: orig,
                  discPct: _discPct,
                  disc: disc,
                  saved: saved,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _PriceBox(
                label: expTr('原价'),
                value: '¥$orig',
                color: AppColors.textSecondary,
                background: AppColors.surface,
                border: AppColors.outline,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _PriceBox(
                label: expTr('折后价'),
                value: '¥$disc',
                color: _red,
                background: const Color(0xFFFDEAEA),
                border: _red,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _PriceBox(
                label: expTr('节省'),
                value: '¥$saved',
                color: _teal,
                background: const Color(0xFFE1F5EE),
                border: _teal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: feedback),
      ],
    );
  }
}

class _ProductButton extends StatelessWidget {
  const _ProductButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.outline,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            color: active ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outline, width: 1.5),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  const _PriceBox({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
    required this.border,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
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

class _DiscountPainter extends CustomPainter {
  const _DiscountPainter({
    required this.orig,
    required this.discPct,
    required this.disc,
    required this.saved,
  });

  final int orig;
  final int discPct;
  final int disc;
  final int saved;

  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);
  static const _red = Color(0xFFB84040);
  static const _teal = Color(0xFF0F6E56);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const margin = 20.0;
    const barY = 50.0;
    const barH = 44.0;
    final maxBarW = w - margin * 2 - 80;

    // 原价占位条
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(margin, barY, maxBarW, barH),
      const Radius.circular(6),
    );
    canvas.drawRRect(bgRect, Paint()..color = _ink3.withValues(alpha: 0.267));
    canvas.drawRRect(
      bgRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _border,
    );
    _text(
      canvas,
      expTrf('原价 ¥{0}', [orig]),
      margin,
      barY - 4,
      color: _ink2,
      size: 12,
      align: TextAlign.left,
      bottom: true,
    );

    // 折后部分
    final dw = maxBarW * discPct / 100;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(margin, barY, dw, barH),
        const Radius.circular(6),
      ),
      Paint()..color = _red.withValues(alpha: 0.667),
    );
    if (dw > 50) {
      _text(
        canvas,
        '¥$disc',
        margin + dw / 2,
        barY + barH / 2,
        color: Colors.white,
        size: 15,
        bold: true,
        middle: true,
      );
    }
    if (maxBarW - dw > 20) {
      _text(
        canvas,
        expTrf('省¥{0}', [saved]),
        margin + dw + (maxBarW - dw) / 2,
        barY + barH / 2,
        color: _teal,
        size: 13,
        bold: true,
        middle: true,
      );
    }

    // 节省条
    final savedBarY = barY + barH + 24;
    final sw = maxBarW * (1 - discPct / 100);
    final savedRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(margin + dw, savedBarY, math.max(sw, 2), 24),
      const Radius.circular(4),
    );
    canvas.drawRRect(savedRect, Paint()..color = _teal.withValues(alpha: 0.2));
    canvas.drawRRect(
      savedRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _teal,
    );
    _text(
      canvas,
      expTrf('节省 {0}% → ¥{1}', [100 - discPct, saved]),
      margin,
      savedBarY - 4,
      color: _ink2,
      size: 12,
      align: TextAlign.left,
      bottom: true,
    );

    // 百分比刻度
    for (var p = 0; p <= 10; p++) {
      final x = margin + maxBarW * p / 10;
      canvas.drawLine(
        Offset(x, barY - 2),
        Offset(x, barY + 2),
        Paint()
          ..color = _ink3
          ..strokeWidth = 1,
      );
      _text(canvas, '${p * 10}%', x, barY - 12, color: _ink3, size: 10);
    }

    // 折扣指针
    final px = margin + dw;
    final dashPaint = Paint()
      ..color = _red
      ..strokeWidth = 2;
    var yy = barY - 2;
    while (yy < barY + barH + 2) {
      final end = math.min(yy + 3, barY + barH + 2);
      canvas.drawLine(Offset(px, yy), Offset(px, end), dashPaint);
      yy += 6;
    }
    final triPath = Path()
      ..moveTo(px, barY - 4)
      ..lineTo(px - 5, barY - 12)
      ..lineTo(px + 5, barY - 12)
      ..close();
    canvas.drawPath(triPath, Paint()..color = _red);

    // 右侧价格标签
    final labelX = margin + maxBarW + 8;
    _text(
      canvas,
      '¥$orig',
      labelX,
      barY + barH / 2,
      color: _ink2,
      size: 13,
      align: TextAlign.left,
      middle: true,
    );
    _text(
      canvas,
      '¥$disc',
      labelX,
      savedBarY + 12,
      color: _red,
      size: 13,
      align: TextAlign.left,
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
    bool bottom = false,
    TextAlign align = TextAlign.center,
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
    final dy = middle
        ? y - painter.height / 2
        : (bottom ? y - painter.height : y);
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _DiscountPainter oldDelegate) =>
      oldDelegate.orig != orig ||
      oldDelegate.discPct != discPct ||
      oldDelegate.disc != disc ||
      oldDelegate.saved != saved;
}
