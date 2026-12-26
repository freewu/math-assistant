import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 位值系统积木（小学 · 数与运算 · 分解）。
class Primary03PlaceValueBlocks extends StatefulWidget {
  const Primary03PlaceValueBlocks({super.key});

  @override
  State<Primary03PlaceValueBlocks> createState() =>
      _Primary03PlaceValueBlocksState();
}

class _Primary03PlaceValueBlocksState extends State<Primary03PlaceValueBlocks> {
  int _h = 1;
  int _t = 3;
  int _o = 5;
  int _interactions = 0;

  void _change(String place, int delta) {
    setState(() {
      if (place == 'h') {
        _h = (_h + delta).clamp(0, 9);
      } else if (place == 't') {
        _t = (_t + delta).clamp(0, 9);
      } else {
        _o = (_o + delta).clamp(0, 9);
      }
      _interactions++;
    });
  }

  int get _total => _h * 100 + _t * 10 + _o;

  String get _equation {
    final parts = <String>[];
    if (_h > 0) parts.add('$_h×100');
    if (_t > 0) parts.add('$_t×10');
    if (_o > 0) parts.add('$_o×1');
    return parts.isEmpty ? '0' : '${parts.join(' + ')} = $_total';
  }

  String get _feedback {
    final parts = <String>[];
    if (_h > 0) parts.add(expTrf('百位的 {0} 表示 {1}个百 = {2}', [_h, _h, _h * 100]));
    if (_t > 0) parts.add(expTrf('十位的 {0} 表示 {1}个十 = {2}', [_t, _t, _t * 10]));
    if (_o > 0) parts.add(expTrf('个位的 {0} 表示 {1}个一 = {2}', [_o, _o, _o]));
    if (parts.isEmpty) return expTr('所有位都是0，总数是0。');
    return expTrf('{0}。\n加起来：{1}+{2}+{3} = {4}。这就是"位值"的意义——同一个数字在不同位置，大小相差10倍！', [parts.join('，'), _h * 100, _t * 10, _o, _total]);
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _DigitSlot(value: '$_h', label: expTr('百位'), color: AppColors.warning),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('，', style: TextStyle(fontSize: 20)),
              ),
              _DigitSlot(value: '$_t', label: expTr('十位'), color: AppColors.secondary),
              const SizedBox(width: 16),
              _DigitSlot(value: '$_o', label: expTr('个位'), color: AppColors.primary),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('=', style: TextStyle(fontSize: 22)),
              ),
              _DigitSlot(
                value: '$_total',
                label: expTr('总数'),
                color: AppColors.textPrimary,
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
              height: 280,
              width: double.infinity,
              child: CustomPaint(
                painter: _PlaceBlocksPainter(h: _h, t: _t, o: _o),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _PlaceControl(
                title: expTr('百位'),
                value: _h,
                color: AppColors.warning,
                onMinus: () => _change('h', -1),
                onPlus: () => _change('h', 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PlaceControl(
                title: expTr('十位'),
                value: _t,
                color: AppColors.secondary,
                onMinus: () => _change('t', -1),
                onPlus: () => _change('t', 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PlaceControl(
                title: expTr('个位'),
                value: _o,
                color: AppColors.primary,
                onMinus: () => _change('o', -1),
                onPlus: () => _change('o', 1),
              ),
            ),
          ],
        ),
        if (_interactions > 0) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Center(
              child: Text(
                _equation,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ExperimentFeedbackCard(text: _feedback),
        ],
      ],
    );
  }
}

class _DigitSlot extends StatelessWidget {
  const _DigitSlot({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _PlaceControl extends StatelessWidget {
  const _PlaceControl({
    required this.title,
    required this.value,
    required this.color,
    required this.onMinus,
    required this.onPlus,
  });

  final String title;
  final int value;
  final Color color;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return ExperimentPanel(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onMinus,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    foregroundColor: color,
                    side: BorderSide(color: color.withValues(alpha: 0.5)),
                  ),
                  child: const Text('−', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: FilledButton(
                  onPressed: onPlus,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('+', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlaceBlocksPainter extends CustomPainter {
  const _PlaceBlocksPainter({
    required this.h,
    required this.t,
    required this.o,
  });

  final int h;
  final int t;
  final int o;

  @override
  void paint(Canvas canvas, Size size) {
    const margin = 20.0;
    const blockH = 22.0;
    const gap = 3.0;
    final colW = (size.width - 60) / 3;
    final baseY = size.height - 20;

    final cols = [
      (expTr('百位（×100）'), h, AppColors.warning, '${h * 100}'),
      (expTr('十位（×10）'), t, AppColors.secondary, '${t * 10}'),
      (expTr('个位（×1）'), o, AppColors.primary, '$o'),
    ];

    for (var i = 0; i < cols.length; i++) {
      final (label, val, color, annotation) = cols[i];
      final x = margin + i * (colW + 10);
      final centerX = x + (colW - 16) / 2;

      _text(
        canvas,
        label,
        Offset(centerX, 4),
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        align: TextAlign.center,
      );

      for (var n = 0; n < val; n++) {
        final by = baseY - (n + 1) * (blockH + gap);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, by, colW - 16, blockH),
          const Radius.circular(4),
        );
        canvas.drawRRect(rect, Paint()..color = color.withValues(alpha: 0.8));
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = color,
        );
      }

      if (val > 0) {
        _text(
          canvas,
          '$val',
          Offset(centerX, baseY - val * (blockH + gap) - 4),
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          align: TextAlign.center,
          baselineBottom: true,
        );
      } else {
        _text(
          canvas,
          '0',
          Offset(centerX, baseY - 4),
          color: AppColors.textSecondary,
          fontSize: 13,
          align: TextAlign.center,
          baselineBottom: true,
        );
      }

      _dashedLine(
        canvas,
        Offset(x, baseY),
        Offset(x + colW - 16, baseY),
        color.withValues(alpha: 0.4),
      );

      _text(
        canvas,
        annotation,
        Offset(centerX, baseY + 4),
        color: color.withValues(alpha: 0.75),
        fontSize: 12,
        align: TextAlign.center,
      );
    }
  }

  void _dashedLine(Canvas canvas, Offset start, Offset end, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    var x = start.dx;
    while (x < end.dx) {
      final x2 = (x + dash).clamp(start.dx, end.dx);
      canvas.drawLine(Offset(x, start.dy), Offset(x2, end.dy), paint);
      x += dash + gap;
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset position, {
    required Color color,
    required double fontSize,
    FontWeight? fontWeight,
    TextAlign align = TextAlign.left,
    bool baselineBottom = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = align == TextAlign.center
        ? position.dx - painter.width / 2
        : position.dx;
    final dy = baselineBottom ? position.dy - painter.height : position.dy;
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _PlaceBlocksPainter oldDelegate) {
    return oldDelegate.h != h || oldDelegate.t != t || oldDelegate.o != o;
  }
}
