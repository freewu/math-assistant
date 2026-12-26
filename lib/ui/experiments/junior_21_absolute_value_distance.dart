import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 绝对值距离模型（初中 · 数轴与绝对值 · 变换）。
class Junior21AbsoluteValueDistance extends StatefulWidget {
  const Junior21AbsoluteValueDistance({super.key});

  @override
  State<Junior21AbsoluteValueDistance> createState() =>
      _Junior21AbsoluteValueDistanceState();
}

class _Junior21AbsoluteValueDistanceState
    extends State<Junior21AbsoluteValueDistance> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);

  static final _modeLabels = [
    ('one', expTr('|x| 单点')),
    ('two', expTr('|x-a| 两点距离')),
    ('sum', expTr('|x-a|+|x-b| 到两点距离和')),
  ];

  String _mode = 'one';
  double _x = 3;
  double _a = -4;
  double _b = 5;
  String? _dragging;

  static const _range = 10.0;

  static double _xToP(double x, double w) =>
      48 + (x + _range) / (2 * _range) * (w - 96);

  static double _pToX(double px, double w) =>
      (px - 48) / (w - 96) * 2 * _range - _range;

  static String _f1(double v) => v.toStringAsFixed(1);

  void _setMode(String mode) {
    setState(() => _mode = mode);
  }

  void _onDown(double px, double width) {
    final pts = [('x', _x), ('a', _a), ('b', _b)];
    String? best;
    var bestD = 20.0;
    for (final p in pts) {
      final d = (_xToP(p.$2, width) - px).abs();
      if (d < bestD) {
        bestD = d;
        best = p.$1;
      }
    }
    _dragging = best;
  }

  void _onMove(double px, double width) {
    final id = _dragging;
    if (id == null) return;
    final raw = _pToX(px, width);
    final v = math.max(
      -_range,
      math.min(_range, ((raw * 2) + 0.5).floor() / 2),
    );
    setState(() {
      if (id == 'x') {
        _x = v;
      } else if (id == 'a') {
        _a = v;
      } else {
        _b = v;
      }
    });
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _statBox({
    required String label,
    required String value,
    required Color color,
    double fontSize = 22,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E2DA)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedback() {
    const style = TextStyle(
      fontSize: 14,
      height: 1.7,
      color: Color(0xFF1A1814),
    );
    if (_mode == 'one') {
      return Text.rich(
        TextSpan(
          style: style,
          children: [
            const TextSpan(text: 'x = '),
            _bold(_f1(_x)),
            TextSpan(text: '（${_x >= 0 ? '正方向，原点右侧' : '负方向，原点左侧'}）。\n'),
            const TextSpan(text: '|x| = '),
            _bold(_f1(_x.abs())),
            TextSpan(text: expTr('，这是点 x 到原点 0 的')),
            _bold(expTr('距离')),
            const TextSpan(text: '。\n'),
            _bold(expTr('绝对值去掉了方向信息，只保留距离大小。')),
            TextSpan(text: expTr(' 无论 x 正负，|x| ≥ 0。')),
          ],
        ),
      );
    }
    if (_mode == 'two') {
      final dist = (_x - _a).abs();
      return Text.rich(
        TextSpan(
          style: style,
          children: [
            const TextSpan(text: 'x = '),
            _bold(_f1(_x)),
            const TextSpan(text: '，a = '),
            _bold(_f1(_a)),
            const TextSpan(text: '。\n'),
            TextSpan(text: '|x − a| = |${_f1(_x)} − ${_f1(_a)}| = '),
            _bold(_f1(dist)),
            const TextSpan(text: '。\n'),
            _bold(expTr('|x − a| 表示数轴上 x 和 a 两点之间的距离。')),
            TextSpan(text: expTr(' 它等于两数之差的绝对值，与谁减谁无关。')),
          ],
        ),
      );
    }
    final da = (_x - _a).abs();
    final db = (_x - _b).abs();
    final sum = da + db;
    final minSum = (_b - _a).abs();
    final isMin = (sum - minSum).abs() < 0.3;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: '|x−a| + |x−b| = ${_f1(da)} + ${_f1(db)} = '),
          _bold(_f1(sum)),
          const TextSpan(text: '。\n'),
          TextSpan(text: expTr('当 x 在 a 和 b ')),
          _bold(expTr('之间')),
          TextSpan(text: expTr('时，两距离之和取得最小值 = |a−b| = ')),
          _bold(_f1(minSum)),
          const TextSpan(text: '。\n'),
          if (isMin)
            _bold(expTr('此时 x 在 a 和 b 之间，距离和已最小！✓'))
          else
            TextSpan(text: expTrf('把 x 拖到 a({0}) 和 b({1}) 之间，看看最小值。', [_f1(_a), _f1(_b)])),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final da = (_x - _a).abs();
    final db = (_x - _b).abs();
    final sum = da + db;
    final minSum = (_b - _a).abs();

    final String exprLabel;
    final String exprValue;
    final String noteValue;
    switch (_mode) {
      case 'two':
        exprLabel = '|x−a|';
        exprValue = _f1(da);
        noteValue = expTr('x到a的距离');
      case 'sum':
        exprLabel = '|x-a|+|x-b|';
        exprValue = _f1(sum);
        noteValue = expTrf('最小值{0}', [_f1(minSum)]);
      default:
        exprLabel = '|x|';
        exprValue = _f1(_x.abs());
        noteValue = expTr('到原点距离');
    }

    return ExperimentLayout(
      children: [
        Row(
          children: [
            for (var i = 0; i < _modeLabels.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: GestureDetector(
                  onTap: () => _setMode(_modeLabels[i].$1),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _mode == _modeLabels[i].$1
                          ? _blue
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _mode == _modeLabels[i].$1
                            ? _blue
                            : const Color(0xFFE4E2DA),
                        width: 2,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _modeLabels[i].$2,
                        style: TextStyle(
                          fontSize: 13,
                          color: _mode == _modeLabels[i].$1
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statBox(label: 'x', value: _f1(_x), color: _blue),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statBox(label: exprLabel, value: exprValue, color: _teal),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statBox(
                label: expTr('含义'),
                value: noteValue,
                color: _amber,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 220,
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
                  cursor: SystemMouseCursors.resizeLeftRight,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) => _onDown(e.localPosition.dx, width),
                    onPointerMove: (e) => _onMove(e.localPosition.dx, width),
                    onPointerUp: (_) => _dragging = null,
                    onPointerCancel: (_) => _dragging = null,
                    child: CustomPaint(
                      size: Size(width, 220),
                      painter: _AbsoluteValuePainter(
                        mode: _mode,
                        x: _x,
                        a: _a,
                        b: _b,
                      ),
                    ),
                  ),
                );
              },
            ),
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

class _AbsoluteValuePainter extends CustomPainter {
  const _AbsoluteValuePainter({
    required this.mode,
    required this.x,
    required this.a,
    required this.b,
  });

  final String mode;
  final double x;
  final double a;
  final double b;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amberD = Color(0xFFC47A0E);
  static const _ink2 = Color(0xFF6B6860);
  static const _range = 10.0;

  static double _xToP(double v, double w) =>
      48 + (v + _range) / (2 * _range) * (w - 96);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const axY = 110.0;
    const margin = 48.0;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 1.5;
    canvas.drawLine(
      const Offset(margin, axY),
      Offset(w - margin, axY),
      axisPaint,
    );
    for (var i = -10; i <= 10; i++) {
      final px = _xToP(i.toDouble(), w);
      canvas.drawLine(Offset(px, axY - 5), Offset(px, axY + 5), axisPaint);
      if (i % 2 == 0) {
        _text(
          canvas,
          '$i',
          px,
          axY + 8,
          color: _ink2,
          size: 11,
          align: TextAlign.center,
          baseline: 'top',
        );
      }
    }
    final arrow = Path()
      ..moveTo(w - margin, axY)
      ..lineTo(w - margin - 8, axY - 4)
      ..lineTo(w - margin - 8, axY + 4)
      ..close();
    canvas.drawPath(arrow, Paint()..color = _ink2);

    if (mode == 'one') {
      final px = _xToP(x, w);
      final p0 = _xToP(0, w);
      canvas.drawRect(
        Rect.fromLTWH(math.min(px, p0), axY - 18, (px - p0).abs(), 16),
        Paint()..color = _blue.withValues(alpha: 0x44 / 255),
      );
      canvas.drawLine(
        Offset(p0, axY - 10),
        Offset(px, axY - 10),
        Paint()
          ..color = _blue
          ..strokeWidth = 2,
      );
      _text(
        canvas,
        '|${x.toStringAsFixed(1)}|=${x.abs().toStringAsFixed(1)}',
        (px + p0) / 2,
        axY - 18,
        color: _blue,
        size: 12,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'bottom',
      );
      canvas.drawCircle(Offset(px, axY), 8, Paint()..color = _blue);
      _text(
        canvas,
        'x',
        px,
        axY,
        color: Colors.white,
        size: 11,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
      canvas.drawCircle(Offset(p0, axY), 5, Paint()..color = _teal);
      _text(
        canvas,
        expTr('原点'),
        p0,
        axY + 12,
        color: _teal,
        size: 11,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'top',
      );
    } else if (mode == 'two') {
      final px = _xToP(x, w);
      final pa = _xToP(a, w);
      canvas.drawRect(
        Rect.fromLTWH(math.min(px, pa), axY - 18, (px - pa).abs(), 16),
        Paint()..color = _amberD.withValues(alpha: 0x44 / 255),
      );
      canvas.drawLine(
        Offset(pa, axY - 10),
        Offset(px, axY - 10),
        Paint()
          ..color = _amberD
          ..strokeWidth = 2,
      );
      final dist = (x - a).abs();
      _text(
        canvas,
        '|x-a|=${dist.toStringAsFixed(1)}',
        (px + pa) / 2,
        axY - 18,
        color: _amberD,
        size: 12,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'bottom',
      );
      canvas.drawCircle(Offset(px, axY), 8, Paint()..color = _blue);
      _text(
        canvas,
        'x',
        px,
        axY,
        color: Colors.white,
        size: 11,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
      canvas.drawCircle(Offset(pa, axY), 8, Paint()..color = _amberD);
      _text(
        canvas,
        'a',
        pa,
        axY,
        color: Colors.white,
        size: 11,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
      _text(
        canvas,
        x.toStringAsFixed(1),
        px,
        axY + 12,
        color: _blue,
        size: 12,
        align: TextAlign.center,
        baseline: 'top',
      );
      _text(
        canvas,
        a.toStringAsFixed(1),
        pa,
        axY + 12,
        color: _amberD,
        size: 12,
        align: TextAlign.center,
        baseline: 'top',
      );
    } else {
      final px = _xToP(x, w);
      final pa = _xToP(a, w);
      final pb = _xToP(b, w);
      final da = (x - a).abs();
      final db = (x - b).abs();
      canvas.drawRect(
        Rect.fromLTWH(math.min(px, pa), axY - 30, (px - pa).abs(), 14),
        Paint()..color = _blue.withValues(alpha: 0x33 / 255),
      );
      canvas.drawLine(
        Offset(pa, axY - 23),
        Offset(px, axY - 23),
        Paint()
          ..color = _blue
          ..strokeWidth = 1.5,
      );
      canvas.drawRect(
        Rect.fromLTWH(math.min(px, pb), axY - 14, (px - pb).abs(), 14),
        Paint()..color = _amberD.withValues(alpha: 0x33 / 255),
      );
      canvas.drawLine(
        Offset(pb, axY - 7),
        Offset(px, axY - 7),
        Paint()
          ..color = _amberD
          ..strokeWidth = 1.5,
      );
      _text(
        canvas,
        da.toStringAsFixed(1),
        (px + pa) / 2,
        axY - 30,
        color: _blue,
        size: 11,
        align: TextAlign.center,
        baseline: 'bottom',
      );
      _text(
        canvas,
        db.toStringAsFixed(1),
        (px + pb) / 2,
        axY - 14,
        color: _amberD,
        size: 11,
        align: TextAlign.center,
        baseline: 'bottom',
      );
      canvas.drawCircle(Offset(px, axY), 8, Paint()..color = _blue);
      _text(
        canvas,
        'x',
        px,
        axY,
        color: Colors.white,
        size: 10,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
      canvas.drawCircle(Offset(pa, axY), 7, Paint()..color = _blue);
      _text(
        canvas,
        'a',
        pa,
        axY,
        color: Colors.white,
        size: 10,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
      canvas.drawCircle(Offset(pb, axY), 7, Paint()..color = _amberD);
      _text(
        canvas,
        'b',
        pb,
        axY,
        color: Colors.white,
        size: 10,
        weight: FontWeight.w700,
        align: TextAlign.center,
        baseline: 'middle',
      );
      _text(
        canvas,
        x.toStringAsFixed(1),
        px,
        axY + 12,
        color: _blue,
        size: 11,
        align: TextAlign.center,
        baseline: 'top',
      );
      _text(
        canvas,
        a.toStringAsFixed(1),
        pa,
        axY + 12,
        color: _blue,
        size: 11,
        align: TextAlign.center,
        baseline: 'top',
      );
      _text(
        canvas,
        b.toStringAsFixed(1),
        pb,
        axY + 12,
        color: _amberD,
        size: 11,
        align: TextAlign.center,
        baseline: 'top',
      );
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
  bool shouldRepaint(covariant _AbsoluteValuePainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.x != x ||
      oldDelegate.a != a ||
      oldDelegate.b != b;
}
