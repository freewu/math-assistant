import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 凑十法与破十法（小学 · 加减法 · 变换）。
class Primary04MakeBreakTen extends StatefulWidget {
  const Primary04MakeBreakTen({super.key});

  @override
  State<Primary04MakeBreakTen> createState() => _Primary04MakeBreakTenState();
}

class _Primary04MakeBreakTenState extends State<Primary04MakeBreakTen>
    with SingleTickerProviderStateMixin {
  static const _make10A = [8, 7, 6, 9];
  static const _make10B = [5, 6, 7, 4, 3, 8];
  static const _break10A = [15, 13, 14, 12, 11, 16, 17];
  static const _break10B = [7, 6, 8, 9, 5];

  late final AnimationController _controller;
  String _mode = 'make10';
  int _numA = 8;
  int _numB = 5;
  int _step = 0;
  bool _resultShown = false;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1400),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && _animating) {
            setState(() {
              _animating = false;
              _step = 3;
            });
          }
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isMake10 => _mode == 'make10';

  int get _borrow => 10 - _numA;
  int get _makeRem => _numB - _borrow;
  int get _makeResult => _numA + _numB;

  int get _ones => _numA % 10;
  int get _rem10 => 10 - _numB;
  int get _breakResult => _numA - _numB;

  void _setMode(String mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _numA = mode == 'make10' ? 8 : 15;
      _numB = mode == 'make10' ? 5 : 7;
      _reset();
    });
  }

  void _reset() {
    _controller.stop();
    _controller.value = 0;
    _animating = false;
    _step = 0;
    _resultShown = false;
  }

  void _nextStep() {
    if (_step == 0) {
      setState(() => _step = 1);
    } else if (_step == 1) {
      setState(() {
        _step = 2;
        _animating = true;
      });
      _controller.forward(from: 0);
    } else if (_step == 3) {
      if (!_resultShown) {
        setState(() => _resultShown = true);
      } else {
        setState(_reset);
      }
    }
  }

  String get _buttonLabel {
    if (_animating) return expTr('演示中…');
    if (_step == 0) return expTr('开始演示');
    if (_step == 1) return expTr('下一步：移入方块');
    if (_step == 2) return expTr('演示中…');
    return _resultShown ? expTr('重新开始') : expTr('查看结论');
  }

  String get _preview {
    if (_resultShown) {
      return '= ${_isMake10 ? _makeResult : _breakResult}';
    }
    return '= ?';
  }

  String get _equation {
    if (_isMake10) {
      return '$_numA + $_numB = $_numA + $_borrow + $_makeRem ''= 10 + $_makeRem = $_makeResult';
    }
    return '$_numA − $_numB = 10 − $_numB + $_ones ''= $_rem10 + $_ones = $_breakResult';
  }

  String get _feedback {
    if (_isMake10) {
      return expTrf('你把 {0} 拆成了 {1} + {2}，先把第一个数凑到了10。\n凑满10之后，加法变成了简单的 10 + {3} = {4}。\n这就是凑十法的核心：先凑10，再加余数。', [_numB, _borrow, _makeRem, _makeRem, _makeResult]);
    }
    return expTrf('个位 {0} 不够减 {1}，所以从 10 里借。\n10 − {2} = {3}，再加上个位的 {4}：{5} + {6} = {7}。\n这就是破十法：先从10里减，再补上个位。', [_ones, _numB, _numB, _rem10, _ones, _rem10, _ones, _breakResult]);
  }

  @override
  Widget build(BuildContext context) {
    final listA = _isMake10 ? _make10A : _break10A;
    final listB = _isMake10 ? _make10B : _break10B;

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _ModeTab(
                label: expTr('▶ 凑十法（进位加法）'),
                active: _isMake10,
                onTap: () => _setMode('make10'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModeTab(
                label: expTr('▶ 破十法（退位减法）'),
                active: !_isMake10,
                onTap: () => _setMode('break10'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                expTr('算式：'),
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              _NumberDropdown(
                value: _numA,
                items: listA,
                onChanged: (v) => setState(() {
                  _numA = v;
                  _reset();
                }),
              ),
              Text(
                _isMake10 ? '+' : '−',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _NumberDropdown(
                value: _numB,
                items: listB,
                onChanged: (v) => setState(() {
                  _numB = v;
                  _reset();
                }),
              ),
              Text(
                _preview,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _resultShown
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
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
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _MakeBreakTenPainter(
                      isMake10: _isMake10,
                      step: _step,
                      t: _controller.value,
                      numA: _numA,
                      numB: _numB,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _animating ? null : _nextStep,
          child: Text(_buttonLabel),
        ),
        if (_resultShown) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Center(
              child: Text(
                _equation,
                style: TextStyle(
                  fontSize: 16,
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

class _ModeTab extends StatelessWidget {
  const _ModeTab({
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
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _NumberDropdown extends StatelessWidget {
  const _NumberDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final int value;
  final List<int> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<int>(
      value: value,
      isDense: true,
      items: [
        for (final v in items)
          DropdownMenuItem<int>(
            value: v,
            child: Text(
              '$v',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _MakeBreakTenPainter extends CustomPainter {
  const _MakeBreakTenPainter({
    required this.isMake10,
    required this.step,
    required this.t,
    required this.numA,
    required this.numB,
  });

  final bool isMake10;
  final int step;
  final double t;
  final int numA;
  final int numB;

  static const double _bs = 36;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    // 设计基准宽度 520，按画布宽度整体缩放，保证 10 格框不溢出。
    const designWidth = 520.0;
    const designHeight = 300.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    final w = designWidth;

    if (isMake10) {
      _paintMake10(canvas, w);
    } else {
      _paintBreak10(canvas, w);
    }
    canvas.restore();
  }

  void _block(
    Canvas canvas,
    double x,
    double y,
    Color color, {
    double alpha = 1,
  }) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, _bs, _bs),
      const Radius.circular(5),
    );
    canvas.drawRRect(rect, Paint()..color = color.withValues(alpha: alpha));
    canvas.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.12),
    );
  }

  void _tenFrame(
    Canvas canvas,
    double fx,
    double fy,
    int filled, {
    int? highlightStart,
    required Color fillColor,
    Color? highlightColor,
  }) {
    final fw = 5 * (_bs + _gap) - _gap + 10;
    final fh = 2 * (_bs + _gap) - _gap + 10;
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(fx - 5, fy - 5, fw, fh),
      const Radius.circular(8),
    );
    canvas.drawRRect(frameRect, Paint()..color = AppColors.surface);
    canvas.drawRRect(
      frameRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.outline,
    );
    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 5; c++) {
        final i = r * 5 + c;
        final bx = fx + c * (_bs + _gap);
        final by = fy + r * (_bs + _gap);
        if (i < filled) {
          final isHl = highlightStart != null && i >= highlightStart;
          _block(
            canvas,
            bx,
            by,
            isHl ? (highlightColor ?? fillColor) : fillColor,
          );
        } else {
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(bx, by, _bs, _bs),
            const Radius.circular(5),
          );
          canvas.drawRRect(rect, Paint()..color = AppColors.background);
          canvas.drawRRect(
            rect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = AppColors.outline,
          );
        }
      }
    }
  }

  void _label(
    Canvas canvas,
    String text,
    double x,
    double y, {
    double size = 13,
    Color? color,
    TextAlign align = TextAlign.center,
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? AppColors.textSecondary,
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

  void _paintSumBanner(Canvas canvas, double w, double h, String text) {
    final sumY = h - 46;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(20, sumY - 8, w - 40, 44),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = AppColors.primary.withValues(alpha: 0.12),
    );
    _label(
      canvas,
      text,
      w / 2,
      sumY + 14,
      size: 16,
      color: AppColors.primary,
      bold: true,
    );
  }

  void _paintMake10(Canvas canvas, double w) {
    final borrow = 10 - numA;
    final rem = numB - borrow;
    final result = numA + numB;
    final frameW = 5 * (_bs + _gap) - _gap + 10;
    final fx = (w - frameW) / 2;
    const fy = 30.0;

    if (step == 0) {
      _label(
        canvas,
        expTrf('{0} + {1} = ?  （点击"开始演示"）', [numA, numB]),
        w / 2,
        20,
        size: 14,
        bold: true,
      );
      const rowY1 = 55.0;
      final rowY2 = 55 + _bs + 28;
      _label(canvas, expTrf('第一组：{0}个（蓝）', [numA]), 30, rowY1 - 14, align: TextAlign.left);
      for (var i = 0; i < numA; i++) {
        _block(canvas, 30 + i * (_bs + _gap), rowY1, AppColors.primary);
      }
      _label(canvas, expTrf('第二组：{0}个（橙）', [numB]), 30, rowY2 - 14, align: TextAlign.left);
      for (var i = 0; i < numB; i++) {
        _block(canvas, 30 + i * (_bs + _gap), rowY2, AppColors.orange);
      }
    } else if (step == 1) {
      _label(
        canvas,
        expTr('把第一组放入十格框'),
        w / 2,
        18,
        size: 14,
        color: AppColors.textPrimary,
        bold: true,
      );
      _tenFrame(canvas, fx, fy, numA, fillColor: AppColors.primary);
      _label(
        canvas,
        expTrf('已放入 {0} 个，还差 {1} 个', [numA, borrow]),
        w / 2,
        fy + 2 * (_bs + _gap) + 20,
      );
      _label(
        canvas,
        expTrf('第二组 {0} 个等待移入：', [numB]),
        30,
        fy + 2 * (_bs + _gap) + 45,
        align: TextAlign.left,
      );
      for (var i = 0; i < numB; i++) {
        _block(
          canvas,
          30 + i * (_bs + _gap),
          fy + 2 * (_bs + _gap) + 60,
          AppColors.orange,
        );
      }
    } else if (step == 2) {
      final progress = t * borrow * 1.2;
      final moving = math.min(progress.floor(), borrow);
      final partial = progress - progress.floor();
      _tenFrame(
        canvas,
        fx,
        fy,
        numA + moving,
        highlightStart: numA,
        fillColor: AppColors.primary,
        highlightColor: AppColors.secondary,
      );
      _label(
        canvas,
        expTrf('凑十中……把 {0} 个移入框内', [borrow]),
        w / 2,
        18,
        size: 14,
        color: AppColors.secondary,
        bold: true,
      );
      final remY = fy + 2 * (_bs + _gap) + 55;
      final stillLeft = numB - moving;
      for (var i = 0; i < stillLeft; i++) {
        _block(canvas, 30 + i * (_bs + _gap), remY, AppColors.orange);
      }
      if (moving < borrow) {
        final targetSlot = numA + moving;
        final tc = targetSlot % 5;
        final tr = targetSlot ~/ 5;
        final tx = fx + tc * (_bs + _gap);
        final ty = fy + tr * (_bs + _gap);
        final sx = 30 + stillLeft * (_bs + _gap);
        final sy = remY;
        final bx = sx + (tx - sx) * partial;
        final by = sy + (ty - sy) * partial - math.sin(partial * math.pi) * 30;
        _block(canvas, bx, by, AppColors.secondary, alpha: 0.75);
      }
      _label(
        canvas,
        expTrf('十格框: {0} + {1}/{2} 个 → 还差 {3} 个', [numA, moving, borrow, 10 - numA - moving]),
        w / 2,
        fy + 2 * (_bs + _gap) + 35,
        size: 12,
        color: AppColors.textSecondary,
      );
    } else if (step == 3) {
      _tenFrame(
        canvas,
        fx,
        fy,
        10,
        highlightStart: numA,
        fillColor: AppColors.primary,
        highlightColor: AppColors.secondary,
      );
      _label(
        canvas,
        expTr('✓ 十格框满了！'),
        w / 2,
        18,
        size: 14,
        color: AppColors.secondary,
        bold: true,
      );
      if (rem > 0) {
        final remY = fy + 2 * (_bs + _gap) + 45;
        _label(canvas, expTrf('还剩 {0} 个（橙色）：', [rem]), 30, remY - 14, align: TextAlign.left);
        for (var i = 0; i < rem; i++) {
          _block(canvas, 30 + i * (_bs + _gap), remY, AppColors.orange);
        }
      }
      _paintSumBanner(
        canvas,
        w,
        300,
        '$numA + $numB = $numA + $borrow + $rem = 10 + $rem = $result',
      );
    }
  }

  void _paintBreak10(Canvas canvas, double w) {
    final ones = numA % 10;
    final rem10 = 10 - numB;
    final result = numA - numB;
    final frameW = 5 * (_bs + _gap) - _gap + 10;
    final fx = (w - frameW) / 2;
    const fy = 30.0;

    if (step == 0) {
      _label(
        canvas,
        expTrf('{0} − {1} = ?  个位 {2} 不够减 {3}，需要破十', [numA, numB, ones, numB]),
        w / 2,
        20,
        size: 13,
        bold: true,
      );
      const rowY = 55.0;
      _label(
        canvas,
        expTrf('把 {0} 看作 10 + {1}：', [numA, ones]),
        30,
        rowY - 14,
        align: TextAlign.left,
      );
      for (var i = 0; i < 10; i++) {
        _block(canvas, 30 + i * (_bs + _gap), rowY, AppColors.primary);
      }
      if (ones > 0) {
        _label(
          canvas,
          '+',
          30 + 10 * (_bs + _gap) + 4,
          rowY + _bs / 2,
          size: 22,
          color: AppColors.textSecondary,
          align: TextAlign.left,
          bold: true,
        );
        for (var i = 0; i < ones; i++) {
          _block(canvas, 30 + (11 + i) * (_bs + _gap), rowY, AppColors.orange);
        }
      }
    } else if (step == 1) {
      _label(
        canvas,
        expTrf('从10里减去 {0}（标红的格子）', [numB]),
        w / 2,
        18,
        size: 14,
        color: AppColors.textPrimary,
        bold: true,
      );
      _tenFrame(
        canvas,
        fx,
        fy,
        10,
        highlightStart: 10 - numB,
        fillColor: AppColors.primary,
        highlightColor: AppColors.orange.withValues(alpha: 0.7),
      );
      _label(
        canvas,
        '10 − $numB = $rem10',
        w / 2,
        fy + 2 * (_bs + _gap) + 22,
        size: 14,
        color: AppColors.secondary,
        bold: true,
      );
      if (ones > 0) {
        final onesY = fy + 2 * (_bs + _gap) + 50;
        _label(canvas, expTrf('个位还有 {0} 个：', [ones]), 30, onesY - 14, align: TextAlign.left);
        for (var i = 0; i < ones; i++) {
          _block(canvas, 30 + i * (_bs + _gap), onesY, AppColors.orange);
        }
      }
    } else if (step == 2) {
      final removing = math.min((t * numB * 1.2).floor(), numB);
      _tenFrame(canvas, fx, fy, 10 - removing, fillColor: AppColors.primary);
      _label(
        canvas,
        expTrf('从10里移走 {0}/{1} 个……', [removing, numB]),
        w / 2,
        18,
        size: 14,
        color: AppColors.orange,
        bold: true,
      );
      if (ones > 0) {
        final onesY = fy + 2 * (_bs + _gap) + 55;
        _label(
          canvas,
          expTrf('个位 {0} 个等待合并：', [ones]),
          30,
          onesY - 14,
          align: TextAlign.left,
        );
        for (var i = 0; i < ones; i++) {
          _block(canvas, 30 + i * (_bs + _gap), onesY, AppColors.orange);
        }
      }
    } else if (step == 3) {
      _tenFrame(canvas, fx, fy, rem10, fillColor: AppColors.primary);
      _label(
        canvas,
        expTrf('10 − {0} = {1}，再加个位 {2}', [numB, rem10, ones]),
        w / 2,
        18,
        size: 14,
        color: AppColors.secondary,
        bold: true,
      );
      if (ones > 0) {
        final onesY = fy + 2 * (_bs + _gap) + 45;
        _label(canvas, expTrf('个位 {0} 个：', [ones]), 30, onesY - 14, align: TextAlign.left);
        for (var i = 0; i < ones; i++) {
          _block(canvas, 30 + i * (_bs + _gap), onesY, AppColors.orange);
        }
      }
      _paintSumBanner(
        canvas,
        w,
        300,
        '$numA−$numB = 10−$numB+$ones = $rem10+$ones = $result',
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MakeBreakTenPainter oldDelegate) {
    return oldDelegate.isMake10 != isMake10 ||
        oldDelegate.step != step ||
        oldDelegate.t != t ||
        oldDelegate.numA != numA ||
        oldDelegate.numB != numB;
  }
}
