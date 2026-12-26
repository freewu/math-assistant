import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 有余数除法（小学 · 除法 · 有余数）。
class Primary17RemainderDivision extends StatefulWidget {
  const Primary17RemainderDivision({super.key});

  @override
  State<Primary17RemainderDivision> createState() =>
      _Primary17RemainderDivisionState();
}

class _Primary17RemainderDivisionState
    extends State<Primary17RemainderDivision> {
  int _total = 13;
  int _groupSize = 4;
  int _placed = 0;
  bool _animating = false;
  Timer? _animTimer;
  String? _resultText;
  String? _feedbackText;

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }

  void _update(int total, int groupSize) {
    _animTimer?.cancel();
    _animTimer = null;
    setState(() {
      _total = total;
      _groupSize = groupSize;
      _placed = 0;
      _animating = false;
      _resultText = null;
      _feedbackText = null;
    });
  }

  void _resetAll() {
    _animTimer?.cancel();
    _animTimer = null;
    setState(() {
      _placed = 0;
      _animating = false;
      _resultText = null;
      _feedbackText = null;
    });
  }

  void _startAnim() {
    if (_animating) return;
    if (_placed >= _total) {
      _resetAll();
      return;
    }
    setState(() => _animating = true);
    _animTimer = Timer(const Duration(milliseconds: 100), _tick);
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      _placed = math.min(_placed + 1, _total);
      if (_placed >= _total) {
        _finishAnim();
      }
    });
    if (_placed < _total) {
      final interval = math.max(60, 180 - _total * 2);
      _animTimer = Timer(Duration(milliseconds: interval), _tick);
    } else {
      _animTimer = null;
    }
  }

  void _finishAnim() {
    final q = _total ~/ _groupSize;
    final r = _total % _groupSize;
    _animating = false;
    _resultText = r == 0
        ? '$_total ÷ $_groupSize = $q'
        : expTrf('{0} ÷ {1} = {2} ……余 {3}', [_total, _groupSize, q, r]);
    if (r == 0) {
      _feedbackText =
          expTrf('正好分完！{0} 个积木分成 {1} 组，每组 {2} 个，没有剩余。\n验算：{3} × {4} = {5} ✓', [_total, q, _groupSize, _groupSize, q, _total]);
    } else {
      _feedbackText =
          expTrf('分成了 {0} 组，每组 {1} 个，还剩 {2} 个分不下去，这就是余数。\n验算：{3} × {4} + {5} = {6} + {7} = {8} ✓\n余数 {9} < 除数 {10}（余数一定比除数小！）', [q, _groupSize, r, _groupSize, q, r, _groupSize * q, r, _total, r, _groupSize]);
    }
  }

  String get _animLabel {
    if (_animating) return expTr('分组中…');
    if (_placed >= _total) return expTr('重新分组');
    return expTr('▶ 开始分组');
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            children: [
              ExperimentSliderField(
                label: expTr('🧱 积木总数'),
                value: _total,
                min: 3,
                max: 30,
                onChanged: (v) => _update(v, _groupSize),
              ),
              const SizedBox(height: 8),
              ExperimentSliderField(
                label: expTr('📦 每组几个'),
                value: _groupSize,
                min: 2,
                max: 9,
                onChanged: (v) => _update(_total, v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Center(
            child: Text(
              '$_total ÷ $_groupSize = ?',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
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
                painter: _DivisionPainter(
                  total: _total,
                  groupSize: _groupSize,
                  placed: _placed,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: _animating ? null : _startAnim,
              child: Text(_animLabel),
            ),
            OutlinedButton(onPressed: _resetAll, child: Text(expTr('重置'))),
          ],
        ),
        if (_resultText != null) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Center(
              child: Text(
                _resultText!,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
        if (_feedbackText != null) ...[
          const SizedBox(height: 12),
          ExperimentFeedbackCard(text: _feedbackText!),
        ],
      ],
    );
  }
}

class _DivisionPainter extends CustomPainter {
  const _DivisionPainter({
    required this.total,
    required this.groupSize,
    required this.placed,
  });

  final int total;
  final int groupSize;
  final int placed;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _amber = Color(0xFF854F0B);
  static const _amberL = Color(0xFFFAEEDA);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);
  static const _bg = Color(0xFFF7F6F2);

  static const double _bs = 28;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 280.0;
    final quotient = total ~/ groupSize;
    final remainder = total % groupSize;
    final numFullGroups = placed ~/ groupSize;
    final inCurrentGroup = placed % groupSize;

    final groupW = groupSize * (_bs + _gap) - _gap + 12;
    const startX = 20.0;
    const groupY = 50.0;

    for (var g = 0; g <= numFullGroups; g++) {
      final isComplete =
          (g < numFullGroups) ||
          (placed >= total && g == numFullGroups && remainder == 0);
      final gx = startX + g * (groupW + 16);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(gx - 6, groupY - 8, groupW + 12, _bs + 24),
        const Radius.circular(6),
      );
      canvas.drawRRect(rect, Paint()..color = isComplete ? _blueL : _bg);
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isComplete ? 2 : 1
          ..color = isComplete ? _blue : _border,
      );
      _text(
        canvas,
        expTrf('第{0}组', [g + 1]),
        gx + groupW / 2 - 6,
        groupY - 10,
        color: isComplete ? _blue : _ink3,
        size: 11,
        bottom: true,
      );
      for (var b = 0; b < groupSize; b++) {
        final bx = gx + b * (_bs + _gap);
        final blockRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, groupY, _bs, _bs),
          const Radius.circular(4),
        );
        if (g < numFullGroups || (g == numFullGroups && b < inCurrentGroup)) {
          canvas.drawRRect(blockRect, Paint()..color = _blue);
          canvas.drawRRect(
            blockRect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = const Color(0x1A000000),
          );
        } else {
          canvas.drawRRect(blockRect, Paint()..color = _bg);
          canvas.drawRRect(
            blockRect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = _border,
          );
          _text(
            canvas,
            '${b + 1}',
            bx + _bs / 2,
            groupY + _bs / 2,
            color: _ink3,
            size: 10,
            middle: true,
          );
        }
      }
    }

    // 余数框
    if (placed >= quotient * groupSize && remainder > 0) {
      final remX = startX + quotient * (groupW + 16);
      final remPlaced = math.min(placed - quotient * groupSize, remainder);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          remX - 6,
          groupY - 8,
          remainder * (_bs + _gap) + 6,
          _bs + 24,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(rect, Paint()..color = _amberL);
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _amber,
      );
      _text(
        canvas,
        expTr('余数'),
        remX + (remainder * (_bs + _gap)) / 2 - _gap / 2,
        groupY - 10,
        color: _amber,
        size: 11,
        bottom: true,
      );
      for (var b = 0; b < remainder; b++) {
        final bx = remX + b * (_bs + _gap);
        final blockRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, groupY, _bs, _bs),
          const Radius.circular(4),
        );
        if (b < remPlaced) {
          canvas.drawRRect(blockRect, Paint()..color = _amber);
          canvas.drawRRect(
            blockRect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = const Color(0x1A000000),
          );
        } else {
          canvas.drawRRect(blockRect, Paint()..color = _bg);
          canvas.drawRRect(
            blockRect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = const Color(0x88E4E2DA),
          );
        }
      }
    }

    // 待分配积木堆
    const srcY = 160.0;
    final remaining = total - placed;
    if (remaining > 0) {
      _text(
        canvas,
        expTrf('待分配：{0} 个', [remaining]),
        20,
        srcY - 4,
        color: _ink2,
        size: 12,
        bottom: true,
        align: TextAlign.left,
      );
      const perRow = 10;
      final count = math.min(remaining, 20);
      for (var i = 0; i < count; i++) {
        final bx = 20 + (i % perRow) * (_bs + _gap);
        final by = srcY + (i ~/ perRow) * (_bs + _gap);
        final blockRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(bx.toDouble(), by, _bs, _bs),
          const Radius.circular(4),
        );
        canvas.drawRRect(blockRect, Paint()..color = _ink3);
        canvas.drawRRect(
          blockRect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = _border,
        );
      }
      if (remaining > 20) {
        _text(
          canvas,
          '+${remaining - 20}',
          20 + perRow * (_bs + _gap),
          srcY + _bs / 2,
          color: _ink3,
          size: 12,
          middle: true,
          align: TextAlign.left,
        );
      }
    }

    // 进度文本
    if (placed > 0 && placed <= total) {
      _text(
        canvas,
        expTrf('已分 {0}/{1}', [placed, total]),
        w / 2,
        h - 22,
        color: _blue,
        size: 13,
        bold: true,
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
  bool shouldRepaint(covariant _DivisionPainter oldDelegate) =>
      oldDelegate.total != total ||
      oldDelegate.groupSize != groupSize ||
      oldDelegate.placed != placed;
}
