import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 数的分解与组成（小学 · 数与运算 · 分解）。
class Primary14NumberDecomposition extends StatefulWidget {
  const Primary14NumberDecomposition({super.key});

  @override
  State<Primary14NumberDecomposition> createState() =>
      _Primary14NumberDecompositionState();
}

class _Primary14NumberDecompositionState
    extends State<Primary14NumberDecomposition> {
  int _target = 7;
  int _splitAt = 3;
  bool _touched = false;
  int _stage = 1;
  final Set<String> _triedWays = {};

  void _setTarget(int n) {
    setState(() {
      _target = n;
      _splitAt = n ~/ 2;
      _triedWays.clear();
      _touched = false;
      _stage = 1;
    });
  }

  String get _feedback {
    if (_splitAt == 0 || _splitAt == _target) {
      return expTr('把分割线移到中间，把方块分成两组！');
    }
    final n = _triedWays.length;
    if (n == 1) {
      return expTrf('你把 {0} 分成了 {1} 和 {2}。再试试其他分法。', [_target, _splitAt, _target - _splitAt]);
    }
    if (n < _target ~/ 2) {
      return expTrf('你已经试了 {0} 种分法。不管怎么分，左边+右边总是等于 {1}。', [n, _target]);
    }
    // 达到足够探索时进入第 2 阶段
    _stage = 2;
    return expTrf('✨ 你探索了 {0} 种分法！无论把 {1} 分成哪两部分，加起来永远是 {2}。这就是"数的守恒"。', [n, _target, _target]);
  }

  void _updateSplit(int newSplit) {
    if (newSplit == _splitAt && _touched) return;
    setState(() {
      _splitAt = newSplit;
      _touched = true;
      if (_splitAt > 0 && _splitAt < _target) {
        _triedWays.add('$_splitAt+${_target - _splitAt}');
      }
    });
  }

  void _selectWay(int a) {
    setState(() {
      _splitAt = a;
      _touched = true;
      _triedWays.add('$a+${_target - a}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final feedback = _feedback;
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardLabel(expTr('选一个数')),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (var i = 2; i <= 10; i++)
                    _NumButton(
                      n: i,
                      selected: i == _target,
                      onTap: () => _setTarget(i),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardLabel(expTr('拖动中间的分割线，把方块分成两组')),
              SizedBox(
                height: 110,
                width: double.infinity,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final canvasW = constraints.maxWidth;
                    void onPointer(double localX) {
                      _updateSplit(_xToSplit(localX, canvasW));
                    }

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => onPointer(d.localPosition.dx),
                      onPanStart: (d) => onPointer(d.localPosition.dx),
                      onPanUpdate: (d) => onPointer(d.localPosition.dx),
                      child: CustomPaint(
                        painter: _DecompPainter(
                          target: _target,
                          splitAt: _splitAt,
                          touched: _touched,
                        ),
                      ),
                    );
                  },
                ),
              ),
              AnimatedOpacity(
                opacity: _touched ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$_splitAt',
                            style: TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(
                            text: ' + ',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          TextSpan(
                            text: '${_target - _splitAt}',
                            style: TextStyle(color: AppColors.secondary),
                          ),
                          TextSpan(
                            text: ' = ',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          TextSpan(
                            text: '$_target',
                            style: TextStyle(color: AppColors.warning),
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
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
              _CardLabel(expTr('探索步骤')),
              Row(
                children: [
                  Expanded(
                    child: _StageButton(
                      label: expTr('① 拖动分割'),
                      current: _stage == 1,
                      onTap: () => setState(() => _stage = 1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StageButton(
                      label: expTr('② 看所有分法'),
                      current: _stage == 2,
                      onTap: () {
                        if (_touched) setState(() => _stage = 2);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_stage == 2) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardLabel(expTr('你试过的分法')),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (var i = 1; i < _target; i++)
                      _WayTag(
                        label: '$i+${_target - i} = $_target',
                        current: _triedWays.contains('$i+${_target - i}'),
                        onTap: () => _selectWay(i),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: feedback, insight: true),
      ],
    );
  }

  int _xToSplit(double x, double w) {
    final block = math.min(44.0, (w - 60) / _target);
    const gap = 5.0;
    final totalW = _target * block + (_target - 1) * gap;
    final startX = (w - totalW) / 2;
    final n = ((x - startX) / (block + gap)).round();
    return math.max(0, math.min(_target, n));
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _NumButton extends StatelessWidget {
  const _NumButton({
    required this.n,
    required this.selected,
    required this.onTap,
  });

  final int n;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.warning.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? AppColors.warning : AppColors.outline,
            width: 2,
          ),
        ),
        child: Text(
          '$n',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.warning : AppColors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _StageButton extends StatelessWidget {
  const _StageButton({
    required this.label,
    required this.current,
    required this.onTap,
  });

  final String label;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: current
              ? AppColors.warning.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: current ? AppColors.warning : AppColors.outline,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: current ? AppColors.warning : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _WayTag extends StatelessWidget {
  const _WayTag({
    required this.label,
    required this.current,
    required this.onTap,
  });

  final String label;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: current
              ? AppColors.warning.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: current ? AppColors.warning : AppColors.outline,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: current ? FontWeight.w700 : FontWeight.w400,
            color: current ? AppColors.warning : AppColors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _DecompPainter extends CustomPainter {
  const _DecompPainter({
    required this.target,
    required this.splitAt,
    required this.touched,
  });

  final int target;
  final int splitAt;
  final bool touched;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 110.0;
    final block = math.min(44.0, (w - 60) / target);
    const gap = 5.0;
    final totalW = target * block + (target - 1) * gap;
    final startX = (w - totalW) / 2;
    final blockY = (h - block) / 2;

    for (var i = 0; i < target; i++) {
      final bx = startX + i * (block + gap);
      final isLeft = i < splitAt;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, blockY, block, block),
        const Radius.circular(7),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = isLeft ? const Color(0xFFBCD8F8) : const Color(0xFFB8F0D0),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = isLeft ? const Color(0xFF2A70C0) : const Color(0xFF1A9060),
      );
      _text(
        canvas,
        '${i + 1}',
        bx + block / 2,
        blockY + block / 2,
        color: isLeft ? const Color(0xFF1A4A90) : const Color(0xFF0A6040),
        size: (block * 0.45).roundToDouble(),
        bold: true,
        middle: true,
      );
    }

    final splitX = splitAt > 0
        ? startX + splitAt * (block + gap) - gap / 2
        : startX - 8;
    final handlePaint = Paint()
      ..color = const Color(0xFFC87820)
      ..strokeWidth = 3;
    var yy = blockY - 10;
    while (yy < blockY + block + 10) {
      final end = math.min(yy + 6, blockY + block + 10);
      canvas.drawLine(Offset(splitX, yy), Offset(splitX, end), handlePaint);
      yy += 10;
    }
    canvas.drawCircle(
      Offset(splitX, blockY + block / 2),
      8,
      Paint()..color = const Color(0xFFC87820),
    );
    _text(
      canvas,
      '⟺',
      splitX,
      blockY + block / 2,
      color: Colors.white,
      size: 10,
      bold: true,
      middle: true,
    );

    if (touched) {
      final countSize = (block * 0.42).roundToDouble();
      if (splitAt > 0) {
        _text(
          canvas,
          '$splitAt',
          startX + splitAt * (block + gap) / 2 - gap / 2,
          blockY + block + 6,
          color: const Color(0xFF1A4A90),
          size: countSize,
          bold: true,
        );
      }
      if (target - splitAt > 0) {
        final rStart = startX + splitAt * (block + gap);
        final rMid =
            rStart + (target - splitAt - 1) * (block + gap) / 2 + block / 2;
        _text(
          canvas,
          '${target - splitAt}',
          rMid,
          blockY + block + 6,
          color: const Color(0xFF0A6040),
          size: countSize,
          bold: true,
        );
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
    bool bold = false,
    bool middle = false,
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
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(x - painter.width / 2, middle ? y - painter.height / 2 : y),
    );
  }

  @override
  bool shouldRepaint(covariant _DecompPainter oldDelegate) {
    return oldDelegate.target != target ||
        oldDelegate.splitAt != splitAt ||
        oldDelegate.touched != touched;
  }
}
