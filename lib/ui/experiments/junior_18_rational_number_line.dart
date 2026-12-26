import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 有理数数轴实验室（初中 · 有理数 · 比较）。
class Junior18RationalNumberLine extends StatefulWidget {
  const Junior18RationalNumberLine({super.key});

  @override
  State<Junior18RationalNumberLine> createState() =>
      _Junior18RationalNumberLineState();
}

class _Junior18RationalNumberLineState
    extends State<Junior18RationalNumberLine> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static final _modeLabels = [
    ('mark', expTr('标注点')),
    ('abs', expTr('绝对值')),
    ('opposite', expTr('相反数')),
    ('compare', expTr('比较大小')),
  ];

  final TextEditingController _inputCtrl = TextEditingController();
  final List<double> _points = [];
  String _mode = 'mark';

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  static String _fmt(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toString();
  }

  void _addPoint() {
    final v = double.tryParse(_inputCtrl.text.trim());
    if (v == null || v < -8 || v > 8) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(expTr('请输入 -8 到 8 之间的数'))));
      return;
    }
    setState(() {
      if (!_points.any((p) => p == v)) _points.add(v);
      _inputCtrl.clear();
    });
  }

  void _addFromCanvas(double v) {
    if (v < -8 || v > 8) return;
    setState(() {
      if (!_points.any((p) => p == v)) _points.add(v);
    });
  }

  void _removePoint(int idx) {
    setState(() => _points.removeAt(idx));
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _buildFeedback() {
    if (_points.isEmpty) {
      return Text.rich(
        TextSpan(
          style: const TextStyle(
            fontSize: 14,
            height: 1.7,
            color: Color(0xFF1A1814),
          ),
          children: [
            TextSpan(text: expTr('在数轴上，')),
            _bold(expTr('正数')),
            TextSpan(text: expTr('在0的右边，')),
            _bold(expTr('负数')),
            TextSpan(text: expTr('在0的左边。数越大，位置越靠右。')),
          ],
        ),
      );
    }
    final p = _points.last;
    final absVal = p.abs();
    final neg = -p;
    final List<InlineSpan> spans;
    if (_mode == 'abs') {
      spans = [
        _bold(expTr('绝对值')),
        TextSpan(text: expTrf('是点到原点0的距离。{0}到0的距离 = |{1}| = ', [_fmt(p), _fmt(p)])),
        _bold(_fmt(absVal)),
        TextSpan(text: expTr('，与符号无关。')),
      ];
    } else if (_mode == 'opposite') {
      spans = [
        _bold(expTr('相反数')),
        TextSpan(text: expTrf('是关于原点对称的点。{0}的相反数是 ', [_fmt(p)])),
        _bold(_fmt(neg)),
        TextSpan(text: expTr('，它们到0的距离相同，方向相反。')),
      ];
    } else if (_mode == 'compare' && _points.length >= 2) {
      final sorted = [..._points]..sort();
      final negDesc = sorted
          .where((v) => v < 0)
          .toList()
          .reversed
          .map(_fmt)
          .join(', ');
      spans = [
        TextSpan(text: expTr('在数轴上，越靠右的数越大。排序：')),
        _bold(sorted.map(_fmt).join(' < ')),
        TextSpan(text: expTrf('。负数之间，绝对值越大的反而越小（{0}从大到小）。', [negDesc])),
      ];
    } else {
      final posText = p > 0 ? expTr('0的右边（正数）') : (p < 0 ? expTr('0的左边（负数）') : expTr('原点0处'));
      spans = [
        TextSpan(text: expTrf('{0} 在数轴上 ', [_fmt(p)])),
        _bold(posText),
        TextSpan(text: expTrf('，|{0}| = {1}，相反数 = {2}。', [_fmt(p), _fmt(absVal), _fmt(neg)])),
      ];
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

  Widget _infoRow(String prefix, String value, bool last) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: last ? Colors.transparent : const Color(0xFFE4E2DA),
          ),
        ),
      ),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 14, color: Color(0xFF1A1814)),
          children: [
            TextSpan(text: prefix),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: _blue,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required List<({String prefix, String value})> rows,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E2DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < rows.length; i++)
            _infoRow(rows[i].prefix, rows[i].value, i == rows.length - 1),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pointsView = List<double>.unmodifiable(_points);
    final absRows = [
      for (final p in _points)
        (prefix: '|${_fmt(p)}| = ', value: _fmt(p.abs())),
    ];
    final oppRows = [
      for (final p in _points) (prefix: expTrf('{0}的相反数 = ', [_fmt(p)]), value: _fmt(-p)),
    ];

    return ExperimentLayout(
      children: [
        Container(
          height: 180,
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
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) {
                      final px = details.localPosition.dx;
                      final raw = -8 + (px - 40) / (width - 80) * 16;
                      final v = ((raw * 2) + 0.5).floor() / 2;
                      _addFromCanvas(v);
                    },
                    child: CustomPaint(
                      size: Size(width, 180),
                      painter: _NumberLinePainter(
                        points: pointsView,
                        mode: _mode,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                expTr('模式：'),
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              for (final m in _modeLabels)
                GestureDetector(
                  onTap: () => setState(() => _mode = m.$1),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _mode == m.$1 ? _blue : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _mode == m.$1 ? _blue : const Color(0xFFE4E2DA),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      m.$2,
                      style: TextStyle(
                        fontSize: 13,
                        color: _mode == m.$1
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _inputCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  onSubmitted: (_) => _addPoint(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                  decoration: InputDecoration(
                    hintText: expTr('输入数字，如 -3.5'),
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFFA8A69F),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE4E2DA),
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _blue, width: 2),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _addPoint,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  expTr('添加到数轴'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: _points.isEmpty
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    expTr('点击数轴或输入数字添加点…'),
                    style: TextStyle(fontSize: 13, color: Color(0xFFA8A69F)),
                  ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _points.length; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _points[i] > 0
                              ? _blue
                              : (_points[i] < 0 ? _amber : _teal),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _fmt(_points[i]),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => _removePoint(i),
                              behavior: HitTestBehavior.opaque,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 2),
                                child: Text(
                                  '✕',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xCCFFFFFF),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        if (_points.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <= 500) {
                return Column(
                  children: [
                    _infoCard(title: expTr('绝对值（到原点距离）'), rows: absRows),
                    const SizedBox(height: 10),
                    _infoCard(title: expTr('相反数（关于0对称）'), rows: oppRows),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _infoCard(title: expTr('绝对值（到原点距离）'), rows: absRows),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _infoCard(title: expTr('相反数（关于0对称）'), rows: oppRows),
                  ),
                ],
              );
            },
          ),
        if (_points.isNotEmpty) const SizedBox(height: 12),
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

class _NumberLinePainter extends CustomPainter {
  const _NumberLinePainter({required this.points, required this.mode});

  final List<double> points;
  final String mode;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);

  static String _fmt(double v) {
    if (v == 0) return '0';
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toString();
  }

  double _toX(double v, double w) => 40 + (v + 8) / 16 * (w - 80);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    const axisY = 100.0;

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(30, axisY), Offset(w - 30, axisY), axisPaint);
    final arrowPaint = Paint()..color = _ink2;
    final rightArrow = Path()
      ..moveTo(w - 28, axisY)
      ..lineTo(w - 38, axisY - 5)
      ..lineTo(w - 38, axisY + 5)
      ..close();
    canvas.drawPath(rightArrow, arrowPaint);
    final leftArrow = Path()
      ..moveTo(32, axisY)
      ..lineTo(42, axisY - 5)
      ..lineTo(42, axisY + 5)
      ..close();
    canvas.drawPath(leftArrow, arrowPaint);

    for (var v = -8; v <= 8; v++) {
      final x = _toX(v.toDouble(), w);
      final isMajor = v % 2 == 0;
      canvas.drawLine(
        Offset(x, axisY - (isMajor ? 8 : 4)),
        Offset(x, axisY + (isMajor ? 8 : 4)),
        Paint()
          ..color = isMajor ? _ink2 : _ink3
          ..strokeWidth = isMajor ? 1.5 : 1,
      );
      if (isMajor) {
        _text(
          canvas,
          '$v',
          x,
          axisY + 10,
          color: v == 0 ? _teal : _ink2,
          size: 12,
          weight: v == 0 ? FontWeight.w700 : FontWeight.w400,
          align: TextAlign.center,
          baseline: 'top',
        );
      }
    }

    if (mode == 'abs' && points.isNotEmpty) {
      final ox = _toX(0, w);
      for (final p in points) {
        final px = _toX(p, w);
        final color = p >= 0 ? _blue : _amber;
        canvas.drawLine(
          Offset(ox, axisY - 14),
          Offset(px, axisY - 14),
          Paint()
            ..color = color
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
        _text(
          canvas,
          '|${_fmt(p)}|=${_fmt(p.abs())}',
          (ox + px) / 2,
          axisY - 16,
          color: color,
          size: 12,
          weight: FontWeight.w700,
          align: TextAlign.center,
          baseline: 'bottom',
        );
      }
    }

    if (mode == 'opposite' && points.isNotEmpty) {
      final ox = _toX(0, w);
      for (final p in points) {
        final px = _toX(p, w);
        final opx = _toX(-p, w);
        final path = Path()
          ..moveTo(px, axisY - 20)
          ..lineTo(ox, axisY - 20)
          ..lineTo(opx, axisY - 20);
        _dashedPath(
          canvas,
          path,
          Paint()
            ..color = _teal.withValues(alpha: 0x66 / 255)
            ..strokeWidth = 2,
          4,
          3,
        );
        _text(
          canvas,
          expTr('对称中心 0'),
          (px + opx) / 2,
          axisY - 22,
          color: _teal,
          size: 12,
          align: TextAlign.center,
          baseline: 'bottom',
        );
      }
    }

    for (final p in points) {
      final px = _toX(p, w);
      final col = p > 0 ? _blue : (p < 0 ? _amber : _teal);
      canvas.drawCircle(Offset(px, axisY), 7, Paint()..color = col);
      canvas.drawCircle(Offset(px, axisY), 2.5, Paint()..color = Colors.white);
      _text(
        canvas,
        _fmt(p),
        px,
        axisY - (mode == 'abs' ? 30 : 18),
        color: col,
        size: 13,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'bottom',
      );
      if (mode == 'opposite') {
        final opx = _toX(-p, w);
        canvas.drawCircle(
          Offset(opx, axisY),
          5,
          Paint()..color = col.withValues(alpha: 0x88 / 255),
        );
        canvas.drawCircle(
          Offset(opx, axisY),
          5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = col,
        );
        _text(
          canvas,
          _fmt(-p),
          opx,
          axisY + 10,
          color: col,
          size: 12,
          align: TextAlign.center,
          baseline: 'top',
        );
      }
    }

    if (mode == 'compare' && points.length >= 2) {
      final sorted = [...points]..sort();
      _text(
        canvas,
        expTrf('从小到大：{0}', [sorted.map(_fmt).join(' < ')]),
        w / 2,
        axisY + 24,
        color: _ink2,
        size: 13,
        align: TextAlign.center,
        baseline: 'top',
      );
    }
  }

  void _dashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dash + gap;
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
  bool shouldRepaint(covariant _NumberLinePainter oldDelegate) =>
      oldDelegate.mode != mode || !identical(oldDelegate.points, points);
}
