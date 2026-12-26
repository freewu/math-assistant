import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 二项式定理展开（高中 · 二项式定理 · 分解）。
class Senior05BinomialTheoremExpansion extends StatefulWidget {
  const Senior05BinomialTheoremExpansion({super.key});

  @override
  State<Senior05BinomialTheoremExpansion> createState() =>
      _Senior05BinomialTheoremExpansionState();
}

class _Senior05BinomialTheoremExpansionState
    extends State<Senior05BinomialTheoremExpansion> {
  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _tealL = Color(0xFFE1F5EE);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  int _n = 4;
  int _a = 1;
  int _b = 1;

  static List<List<int>> _buildPascal(int rows) {
    final tri = <List<int>>[
      [1],
    ];
    for (var r = 1; r < rows; r++) {
      final prev = tri[r - 1];
      final row = <int>[1];
      for (var k = 1; k < prev.length; k++) {
        row.add(prev[k - 1] + prev[k]);
      }
      row.add(1);
      tri.add(row);
    }
    return tri;
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  TextSpan _br() => const TextSpan(text: '\n');

  Widget _control({
    required String label,
    required String valueText,
    required Color valueColor,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: _ink2)),
        const SizedBox(height: 4),
        Text(
          valueText,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: _blue,
            inactiveTrackColor: _blue.withValues(alpha: 0.2),
            thumbColor: _blue,
            overlayColor: _blue.withValues(alpha: 0.12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
          ),
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }

  String _expansionText(List<int> coeffs) {
    final terms = <String>[];
    for (var k = 0; k < coeffs.length; k++) {
      final ap = _n - k;
      final bp = k;
      final aPart = _a == 1 ? '' : '$_a^$ap';
      final bPart = _b == 1 ? '' : '$_b^$bp';
      terms.add('C($_n,$k)·${aPart}a^$ap·${bPart}b^$bp');
    }
    return '(${_a}a+${_b}b)^$_n = ${terms.join(' + ')}';
  }

  Widget _buildFeedback(List<int> coeffs) {
    final sum = coeffs.fold<int>(0, (s, v) => s + v);
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 14, height: 1.7, color: _ink),
        children: [
          TextSpan(text: expTrf('第 {0} 行（从第0行开始）= ', [_n])),
          _bold(coeffs.join(', ')),
          TextSpan(text: expTrf(' = (a+b)^{0} 展开各项的系数。', [_n])),
          _br(),
          TextSpan(text: expTr('帕斯卡三角构造规律：')),
          _bold(expTr('每个数 = 上方左右两数之和')),
          TextSpan(text: expTr('（组合数递推）。')),
          _br(),
          TextSpan(text: expTrf('系数 C({0},k) = 从 {1} 个位置中选 k 个放 b（其余放 a）的方案数。', [_n, _n])),
          _br(),
          TextSpan(text: expTrf('当 a=b=1 时各行之和：{0} = 2^{1}。', [sum, _n])),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxRows = math.min(_n + 1, 9);
    final tri = _buildPascal(maxRows);
    final coeffs = tri[_n];

    return ExperimentLayout(
      children: [
        Container(
          height: 380,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return CustomPaint(
                  size: Size(width, 380),
                  painter: _BinomialPainter(n: _n, tri: tri),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fields = [
                _control(
                  label: expTr('指数 n'),
                  valueText: '$_n',
                  valueColor: _blue,
                  value: _n,
                  min: 1,
                  max: 8,
                  onChanged: (v) => setState(() => _n = v),
                ),
                _control(
                  label: expTr('a 值'),
                  valueText: '$_a',
                  valueColor: _teal,
                  value: _a,
                  min: 1,
                  max: 5,
                  onChanged: (v) => setState(() => _a = v),
                ),
                _control(
                  label: expTr('b 值'),
                  valueText: '$_b',
                  valueColor: _amber,
                  value: _b,
                  min: 1,
                  max: 5,
                  onChanged: (v) => setState(() => _b = v),
                ),
              ];
              if (constraints.maxWidth <= 500) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[0]),
                        const SizedBox(width: 12),
                        Expanded(child: fields[1]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[2]),
                        const SizedBox(width: 12),
                        const Expanded(child: SizedBox.shrink()),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: fields[0]),
                  const SizedBox(width: 12),
                  Expanded(child: fields[1]),
                  const SizedBox(width: 12),
                  Expanded(child: fields[2]),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _blueL,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              _expansionText(coeffs),
              style: const TextStyle(
                fontSize: 13,
                color: _ink,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: _tealL,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(width: 4, child: ColoredBox(color: _teal)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: _buildFeedback(coeffs),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BinomialPainter extends CustomPainter {
  const _BinomialPainter({required this.n, required this.tri});

  final int n;
  final List<List<int>> tri;

  static const _blue = Color(0xFF2A5C8F);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);
  static const _ink3 = Color(0xFFA8A69F);
  static const _surf = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 380.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    const ml = 16.0;
    const mr = 16.0;
    const mt = 20.0;
    const mb = 20.0;
    final plotH = h - mt - mb;
    final maxRows = tri.length;
    final rowH = plotH / maxRows;
    final cellW = math.min((w - ml - mr) / maxRows, 60.0);

    // 帕斯卡三角格子
    for (var ri = 0; ri < tri.length; ri++) {
      final row = tri[ri];
      final isHighlighted = ri == n;
      final rowWidth = row.length * cellW;
      final startX = w / 2 - rowWidth / 2 + cellW / 2;
      final yc = mt + ri * rowH + rowH / 2;

      for (var ki = 0; ki < row.length; ki++) {
        final val = row[ki];
        final xc = startX + ki * cellW;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            xc - cellW / 2 + 3,
            yc - rowH / 2 + 3,
            cellW - 6,
            rowH - 6,
          ),
          const Radius.circular(6),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..color = (isHighlighted ? _amber : _blue).withValues(
              alpha: isHighlighted ? 0xEE / 255 : 0x33 / 255,
            ),
        );
        if (isHighlighted) {
          canvas.drawRRect(
            rect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = _amber,
          );
        }
        _text(
          canvas,
          '$val',
          xc,
          yc,
          color: isHighlighted ? _surf : _ink,
          size: math.min(14, cellW * 0.4),
          weight: FontWeight.w700,
          baseline: 'middle',
        );
      }

      // 行标签
      if (ri <= n) {
        _text(
          canvas,
          'n=$ri',
          ml + w / 2 - rowWidth / 2 - 6,
          yc,
          color: isHighlighted ? _amber : _ink3,
          size: 12,
          weight: isHighlighted ? FontWeight.w700 : FontWeight.w400,
          align: TextAlign.right,
          baseline: 'middle',
        );
      }
    }

    // 高亮行标签
    final yc = mt + n * rowH + rowH / 2;
    _text(
      canvas,
      expTrf('← (a+b)^{0} 的系数', [n]),
      w - 4,
      yc,
      color: _amber,
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.right,
      baseline: 'middle',
    );

    // 构造连线（帕斯卡递推）
    for (var ri = 0; ri < tri.length; ri++) {
      if (ri >= maxRows - 1) continue;
      final row = tri[ri];
      final nextRow = tri[ri + 1];
      final rowW = row.length * cellW;
      final startX = w / 2 - rowW / 2 + cellW / 2;
      final yc1 = mt + ri * rowH + rowH / 2;
      final yc2 = mt + (ri + 1) * rowH + rowH / 2;
      final nextStartX = w / 2 - nextRow.length * cellW / 2 + cellW / 2;
      final linePaint = Paint()
        ..strokeWidth = 0.8
        ..color = _ink3.withValues(alpha: 0x44 / 255);
      for (var ki = 0; ki < row.length; ki++) {
        final x1 = startX + ki * cellW;
        final x2l = nextStartX + ki * cellW;
        final x2r = nextStartX + (ki + 1) * cellW;
        if (x2l != 0 && ki < nextRow.length) {
          canvas.drawLine(
            Offset(x1, yc1 + rowH / 2 - 4),
            Offset(x2l, yc2 - rowH / 2 + 4),
            linePaint,
          );
        }
        if (x2r != 0 && ki + 1 < nextRow.length) {
          canvas.drawLine(
            Offset(x1, yc1 + rowH / 2 - 4),
            Offset(x2r, yc2 - rowH / 2 + 4),
            linePaint,
          );
        }
      }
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
  bool shouldRepaint(covariant _BinomialPainter oldDelegate) =>
      oldDelegate.n != n;
}
