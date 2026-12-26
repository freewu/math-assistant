import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 数轴跳跃加减法（小学 · 数与运算 · 变换）。
class Primary15NumberlineJump extends StatefulWidget {
  const Primary15NumberlineJump({super.key});

  @override
  State<Primary15NumberlineJump> createState() =>
      _Primary15NumberlineJumpState();
}

class _Primary15NumberlineJumpState extends State<Primary15NumberlineJump>
    with SingleTickerProviderStateMixin {
  static const int _minVal = -10;
  static const int _maxVal = 20;
  static const int _hopDurationMs = 160;

  late final AnimationController _hopController;

  int _start = 5;
  int _steps = 3;
  String _op = 'add';
  int _currentPos = 5;
  bool _animating = false;

  List<int> _hopPath = [];
  int _animStart = 5;
  int _animSteps = 3;
  String _animOp = 'add';
  int _animResult = 0;

  bool _equationVisible = false;
  int _eqA = 0;
  int _eqB = 0;
  String _eqOp = 'add';
  int? _eqResult;

  bool _feedbackVisible = false;
  String _feedbackText = '';
  String _feedbackKind = '';

  final List<({int a, int b, String op, int result})> _history = [];

  @override
  void initState() {
    super.initState();
    _hopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _hopDurationMs),
    )..addStatusListener(_onAnimStatus);
  }

  @override
  void dispose() {
    _hopController.removeStatusListener(_onAnimStatus);
    _hopController.dispose();
    super.dispose();
  }

  void _onAnimStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() {
      _animating = false;
      _currentPos = _animResult;
      _equationResult(_animStart, _animSteps, _animOp, _animResult);
      final dir = _animOp == 'add' ? expTr('向右') : expTr('向左');
      final sym = _animOp == 'add' ? '+' : '−';
      _feedbackText =
          expTrf('你{0}跳了 {1} 格，从 {2} 到达了 {3}。所以 {4} {5} {6} = {7}。', [dir, _animSteps, _animStart, _animResult, _animStart, sym, _animSteps, _animResult]);
      _feedbackKind = _animOp;
      _feedbackVisible = true;
      _history.insert(0, (
        a: _animStart,
        b: _animSteps,
        op: _animOp,
        result: _animResult,
      ));
      if (_history.length > 8) _history.removeLast();
    });
  }

  void _equationResult(int a, int b, String op, int? result) {
    _equationVisible = true;
    _eqA = a;
    _eqB = b;
    _eqOp = op;
    _eqResult = result;
  }

  void _hideResultAreas() {
    _equationVisible = false;
    _feedbackVisible = false;
    _feedbackText = '';
    _feedbackKind = '';
  }

  void _onStartChanged(int v) {
    if (_animating) return;
    setState(() {
      _start = math.max(_minVal, math.min(_maxVal - 1, v));
      _currentPos = _start;
      _hideResultAreas();
    });
  }

  void _onStepsChanged(int v) {
    if (_animating) return;
    setState(() {
      _steps = math.max(1, math.min(10, v));
      _currentPos = _start;
      _hideResultAreas();
    });
  }

  void _setOp(String op) {
    if (_animating) return;
    setState(() {
      _op = op;
      _currentPos = _start;
      _hideResultAreas();
    });
  }

  void _resetAll() {
    if (_animating) return;
    _hopController.reset();
    setState(() {
      _start = 5;
      _steps = 3;
      _op = 'add';
      _currentPos = 5;
      _history.clear();
      _hopPath = [];
      _hideResultAreas();
    });
  }

  void _runAnimation() {
    if (_animating) return;
    final result = _op == 'add' ? _start + _steps : _start - _steps;
    if (result < _minVal || result > _maxVal) {
      setState(() {
        _feedbackText = expTr('结果超出数轴范围，请调整数字再试！');
        _feedbackKind = 'neutral';
        _feedbackVisible = true;
        _equationVisible = false;
      });
      return;
    }
    setState(() {
      _animating = true;
      _hideResultAreas();
      _equationResult(_start, _steps, _op, null);
      _animStart = _start;
      _animSteps = _steps;
      _animOp = _op;
      _animResult = result;
      _hopPath = [
        for (var i = 0; i <= _steps; i++)
          _op == 'add' ? _start + i : _start - i,
      ];
    });
    _hopController.duration = Duration(milliseconds: _steps * _hopDurationMs);
    _hopController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_animating;
    return ExperimentLayout(
      children: [
        // 数轴画布
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle(expTr('数轴')),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: _animating
                      ? AnimatedBuilder(
                          animation: _hopController,
                          builder: (context, _) {
                            final scaled = _hopController.value * _animSteps;
                            final step = math.min(
                              scaled.floor(),
                              math.max(0, _animSteps - 1),
                            );
                            final t = scaled - step;
                            final from = _hopPath[step];
                            final to = _hopPath[step + 1];
                            final interpX = from + (to - from) * t;
                            final interpY =
                                160 * 0.62 - 28 * 4 * t * (1 - t) - 4;
                            return CustomPaint(
                              painter: _NumberlinePainter(
                                startVal: _start,
                                currentPos: _currentPos,
                                op: _animOp,
                                frogValue: interpX,
                                frogY: interpY,
                                hopPath: _hopPath.sublist(0, step + 1),
                                highlightFrom: _animStart,
                                highlightTo: to,
                              ),
                            );
                          },
                        )
                      : CustomPaint(
                          painter: _NumberlinePainter(
                            startVal: _start,
                            currentPos: _currentPos,
                            op: _op,
                            frogValue: _currentPos.toDouble(),
                            frogY: null,
                            hopPath: const [],
                            highlightFrom: _equationVisible && _eqResult != null
                                ? _eqA
                                : null,
                            highlightTo: _equationVisible && _eqResult != null
                                ? _eqResult
                                : null,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 等式区域
        ExperimentPanel(
          child: AnimatedOpacity(
            opacity: _equationVisible ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: Center(
              child: _equationVisible
                  ? Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '$_eqA '),
                          TextSpan(
                            text: _eqOp == 'add' ? '＋' : '－',
                            style: TextStyle(
                              color: _eqOp == 'add'
                                  ? AppColors.secondary
                                  : const Color(0xFFC83020),
                            ),
                          ),
                          TextSpan(text: ' $_eqB ＝ '),
                          TextSpan(
                            text: _eqResult?.toString() ?? '？',
                            style: TextStyle(
                              color: _eqResult != null
                                  ? AppColors.warning
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    )
                  : const SizedBox(height: 32),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 控制区
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle(expTr('设置计算')),
              Row(
                children: [
                  Expanded(
                    child: _NumberStepper(
                      label: expTr('起始数字'),
                      value: _start,
                      enabled: enabled,
                      onChanged: _onStartChanged,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _NumberStepper(
                      label: expTr('跳跃步数'),
                      value: _steps,
                      enabled: enabled,
                      onChanged: _onStepsChanged,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                expTr('运算符'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _OpButton(
                      label: expTr('＋ 加法'),
                      selected: _op == 'add',
                      selectedColor: AppColors.secondary,
                      onTap: () => _setOp('add'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OpButton(
                      label: expTr('－ 减法'),
                      selected: _op == 'sub',
                      selectedColor: const Color(0xFFC83020),
                      onTap: () => _setOp('sub'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: enabled ? _runAnimation : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    expTr('🐸 出发跳跃！'),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: enabled ? _resetAll : null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  child: Text(expTr('↺ 重置')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 概念反馈
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle(expTr('你发现了什么？')),
              if (_feedbackVisible)
                _FeedbackBox(text: _feedbackText, kind: _feedbackKind)
              else
                const SizedBox(height: 8),
            ],
          ),
        ),

        // 历史记录
        if (_history.isNotEmpty) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardTitle(expTr('计算记录')),
                for (final h in _history)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${h.a} ${h.op == 'add' ? '＋' : '－'} ${h.b} ＝',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Text(
                          '${h.result}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _NumberStepper extends StatelessWidget {
  const _NumberStepper({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int value;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _StepButton(
              label: '−',
              onTap: enabled ? () => onChanged(value - 1) : null,
            ),
            Expanded(
              child: Container(
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.outline),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: enabled
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            _StepButton(
              label: '+',
              onTap: enabled ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: onTap == null ? AppColors.outline : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _OpButton extends StatelessWidget {
  const _OpButton({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? selectedColor.withValues(alpha: 0.15)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? selectedColor : AppColors.outline,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? selectedColor : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FeedbackBox extends StatelessWidget {
  const _FeedbackBox({required this.text, required this.kind});
  final String text;
  final String kind;

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      'add' => AppColors.secondary,
      'sub' => const Color(0xFFC83020),
      _ => AppColors.textSecondary,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          height: 1.7,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _NumberlinePainter extends CustomPainter {
  const _NumberlinePainter({
    required this.startVal,
    required this.currentPos,
    required this.op,
    required this.frogValue,
    required this.frogY,
    required this.hopPath,
    required this.highlightFrom,
    required this.highlightTo,
  });

  final int startVal;
  final int currentPos;
  final String op;
  final double frogValue;
  final double? frogY;
  final List<int> hopPath;
  final int? highlightFrom;
  final int? highlightTo;

  static const _minVal = -10;
  static const _maxVal = 20;

  double _valToX(double val, double w) {
    const pad = 32.0;
    return pad + ((val - _minVal) / (_maxVal - _minVal)) * (w - pad * 2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 160.0;
    final axisY = h * 0.62;

    // 背景渐变
    final bgRect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0F7FF), Color(0xFFE0EDFA)],
        ).createShader(bgRect),
    );

    // 高亮跳跃区间
    if (highlightFrom != null && highlightTo != null) {
      final x1 = _valToX(highlightFrom!.toDouble(), w);
      final x2 = _valToX(highlightTo!.toDouble(), w);
      final xL = math.min(x1, x2);
      final xR = math.max(x1, x2);
      final isAdd = op == 'add';
      canvas.drawRect(
        Rect.fromLTWH(xL, axisY - 22, xR - xL, 44),
        Paint()
          ..color = isAdd ? const Color(0x1F1A8C5A) : const Color(0x1AC83020),
      );
    }

    // 数轴主线
    final axisPaint = Paint()
      ..color = const Color(0xFF2A7BC8)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(_valToX(_minVal.toDouble(), w) - 6, axisY),
      Offset(_valToX(_maxVal.toDouble(), w) + 6, axisY),
      axisPaint,
    );

    // 箭头
    final arrowX = _valToX(_maxVal.toDouble(), w) + 6;
    final arrowPath = Path()
      ..moveTo(arrowX + 8, axisY)
      ..lineTo(arrowX - 2, axisY - 5)
      ..lineTo(arrowX - 2, axisY + 5)
      ..close();
    canvas.drawPath(arrowPath, Paint()..color = const Color(0xFF2A7BC8));

    // 刻度和数字
    for (var v = _minVal; v <= _maxVal; v++) {
      final x = _valToX(v.toDouble(), w);
      final isMajor = v % 5 == 0;
      final tickH = isMajor ? 10.0 : 5.0;
      canvas.drawLine(
        Offset(x, axisY - tickH),
        Offset(x, axisY + tickH),
        Paint()
          ..color = isMajor ? const Color(0xFF2A7BC8) : const Color(0xFF8AACCC)
          ..strokeWidth = isMajor ? 1.5 : 1.0,
      );
      if (isMajor || v % 2 == 0) {
        _text(
          canvas,
          '$v',
          x,
          axisY + tickH + 3,
          color: v == 0 ? const Color(0xFF1A5A9C) : const Color(0xFF4A6A8A),
          size: isMajor ? 12 : 10,
          bold: isMajor,
        );
      }
    }

    // 跳跃弧线
    if (hopPath.length > 1) {
      final isAdd = op == 'add';
      final hopPaint = Paint()
        ..color = isAdd ? const Color(0x801A8C5A) : const Color(0x80C83020)
        ..strokeWidth = 2;
      for (var i = 0; i < hopPath.length - 1; i++) {
        final x1 = _valToX(hopPath[i].toDouble(), w);
        final x2 = _valToX(hopPath[i + 1].toDouble(), w);
        final midX = (x1 + x2) / 2;
        final path = Path()
          ..moveTo(x1, axisY)
          ..quadraticBezierTo(midX, axisY - 28, x2, axisY);
        _drawDashedPath(canvas, path, hopPaint, dash: 5, gap: 4);
      }
    }

    // 起始位置标记
    canvas.drawCircle(
      Offset(_valToX(startVal.toDouble(), w), axisY),
      5,
      Paint()..color = const Color(0xFF8AACCC),
    );

    // 青蛙
    final fx = _valToX(frogValue, w);
    final fy = frogY ?? axisY - 4;
    _text(canvas, '🐸', fx, fy, color: Colors.black, size: 26, bottom: true);
    final label = frogValue == frogValue.roundToDouble()
        ? '${frogValue.round()}'
        : frogValue.toStringAsFixed(1);
    _text(
      canvas,
      label,
      fx,
      fy - 24,
      color: const Color(0xFF1A5A9C),
      size: 13,
      bold: true,
      bottom: true,
    );
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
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
    bool bottom = false,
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
      Offset(x - painter.width / 2, bottom ? y - painter.height : y),
    );
  }

  @override
  bool shouldRepaint(covariant _NumberlinePainter oldDelegate) {
    return oldDelegate.startVal != startVal ||
        oldDelegate.currentPos != currentPos ||
        oldDelegate.op != op ||
        oldDelegate.frogValue != frogValue ||
        oldDelegate.frogY != frogY ||
        oldDelegate.highlightFrom != highlightFrom ||
        oldDelegate.highlightTo != highlightTo ||
        oldDelegate.hopPath.length != hopPath.length ||
        (hopPath.isNotEmpty &&
            oldDelegate.hopPath.isNotEmpty &&
            oldDelegate.hopPath.last != hopPath.last);
  }
}
