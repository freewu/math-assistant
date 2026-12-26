import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 不等式数轴工具（初中 · 不等式 · 比较）。
class Junior03InequalityNumberLine extends StatefulWidget {
  const Junior03InequalityNumberLine({super.key});

  @override
  State<Junior03InequalityNumberLine> createState() =>
      _Junior03InequalityNumberLineState();
}

class _InequalitySolution {
  const _InequalitySolution({
    required this.val,
    required this.sign,
    required this.inclusive,
    required this.a,
    required this.bVal,
    required this.rhs,
    required this.originalIneq,
    required this.step1rhs,
  });

  final double val;
  final String sign;
  final bool inclusive;
  final double a;
  final double bVal;
  final double rhs;
  final String originalIneq;
  final double step1rhs;
}

class _Junior03InequalityNumberLineState
    extends State<Junior03InequalityNumberLine> {
  final TextEditingController _coeffCtrl = TextEditingController(text: '2');
  final TextEditingController _addCtrl = TextEditingController(text: '3');
  final TextEditingController _rhsCtrl = TextEditingController(text: '11');

  String _addSign = '+';
  String _ineqSign = '<';
  _InequalitySolution? _solution;
  String _solutionText = expTr('解集：等待输入');
  bool _showSteps = false;
  bool _showFeedback = false;

  @override
  void dispose() {
    _coeffCtrl.dispose();
    _addCtrl.dispose();
    _rhsCtrl.dispose();
    super.dispose();
  }

  static String _fmt(double v) {
    if (v == v.roundToDouble()) return '${v.toInt()}';
    return '$v';
  }

  static String _prettyIneq(String s) =>
      s.replaceAll('<=', '≤').replaceAll('>=', '≥');

  void _solve() {
    final parsedA = double.tryParse(_coeffCtrl.text.trim());
    final a = (parsedA == null || parsedA == 0) ? 1.0 : parsedA;
    final parsedB = double.tryParse(_addCtrl.text.trim());
    final b = parsedB ?? 0;
    final bVal = _addSign == '+' ? b : -b;
    final ineq = _ineqSign;
    final rhs = double.tryParse(_rhsCtrl.text.trim()) ?? 0;

    final step1rhs = rhs - bVal;

    if (a == 0) {
      setState(() {
        _solutionText = bVal <= rhs ? expTr('解集：所有实数') : expTr(' 无解');
      });
      return;
    }

    var finalIneq = ineq;
    if (a < 0) {
      const flips = {'<': '>', '>': '<', '<=': '>=', '>=': '<='};
      finalIneq = flips[ineq]!;
    }
    final xVal = step1rhs / a;
    final rounded = (xVal * 100).round() / 100;
    final sol = _InequalitySolution(
      val: rounded,
      sign: finalIneq,
      inclusive: finalIneq.contains('='),
      a: a,
      bVal: bVal,
      rhs: rhs,
      originalIneq: ineq,
      step1rhs: step1rhs,
    );

    setState(() {
      _solution = sol;
      _solutionText = expTrf('解集：x {0} {1}', [finalIneq, _fmt(rounded)]);
      _showSteps = true;
      _showFeedback = true;
    });
  }

  void _resetAll() {
    setState(() {
      _solution = null;
      _solutionText = expTr('解集：等待输入');
      _showSteps = false;
      _showFeedback = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2A5C8F);

    final sol = _solution;
    String? fbText;
    if (sol != null) {
      final setDesc = switch (sol.sign) {
        '<' => expTrf('小于 {0} 的所有实数', [_fmt(sol.val)]),
        '>' => expTrf('大于 {0} 的所有实数', [_fmt(sol.val)]),
        '<=' => expTrf('不超过 {0} 的所有实数', [_fmt(sol.val)]),
        _ => expTrf('不小于 {0} 的所有实数', [_fmt(sol.val)]),
      };
      fbText =
          expTrf('解集是：{0}，即数轴上 x {1} {2} 的区间（{3}）。{4}', [setDesc, sol.sign, _fmt(sol.val), sol.inclusive ? expTr('包含端点，用实心圆点') : expTr('不包含端点，用空心圆点'), sol.a < 0 ? expTr('\n⚠️ 注意：两边除以负数时，不等号方向必须改变！') : '']);
    }

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('输入一元一次不等式：'),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(width: 58, child: _NumInput(controller: _coeffCtrl)),
                  Text(
                    'x',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(
                    width: 54,
                    child: _MiniDropdown<String>(
                      value: _addSign,
                      items: const [('+', '+'), ('-', '−')],
                      onChanged: (v) => setState(() => _addSign = v),
                    ),
                  ),
                  SizedBox(width: 58, child: _NumInput(controller: _addCtrl)),
                  SizedBox(
                    width: 60,
                    child: _MiniDropdown<String>(
                      value: _ineqSign,
                      items: const [
                        ('<', '<'),
                        ('>', '>'),
                        ('<=', '≤'),
                        ('>=', '≥'),
                      ],
                      onChanged: (v) => setState(() => _ineqSign = v),
                    ),
                  ),
                  SizedBox(width: 58, child: _NumInput(controller: _rhsCtrl)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _solve,
                      child: Text(expTr('求解不等式')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _resetAll,
                      child: Text(expTr('重置')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(
            _solutionText,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: blue,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: CustomPaint(painter: _NumberLinePainter(solution: sol)),
            ),
          ),
        ),
        if (_showSteps && sol != null) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  expTr('解题步骤：'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ..._buildSteps(sol),
              ],
            ),
          ),
        ],
        if (_showFeedback && fbText != null) ...[
          const SizedBox(height: 12),
          ExperimentFeedbackCard(text: fbText),
        ],
      ],
    );
  }

  List<Widget> _buildSteps(_InequalitySolution sol) {
    final aStr = _fmt(sol.a);
    final bValStr = _fmt(sol.bVal);
    final rhsStr = _fmt(sol.rhs);
    final bStr = sol.bVal.abs() > 0
        ? (sol.bVal > 0 ? ' + $bValStr' : ' - ${_fmt(sol.bVal.abs())}')
        : '';
    final ineqStr = _prettyIneq(sol.originalIneq);
    final finalStr = _prettyIneq(sol.sign);
    final subTerm = sol.bVal > 0 ? bValStr : '($bValStr)';
    final divideNote = sol.a < 0 ? expTr('两边除以负数，不等号方向改变') : expTrf('两边除以 {0}', [aStr]);

    return [
      _StepRow(expr: '${aStr}x$bStr $ineqStr $rhsStr', note: expTr('原不等式')),
      _StepRow(
        expr: '${aStr}x $ineqStr $rhsStr − $subTerm = ${_fmt(sol.step1rhs)}',
        note: expTrf('两边减去 {0}', [bValStr]),
      ),
      _StepRow(
        expr: 'x $finalStr ${_fmt(sol.step1rhs)} ÷ $aStr = ${_fmt(sol.val)}',
        note: divideNote,
      ),
    ];
  }
}

class _NumInput extends StatelessWidget {
  const _NumInput({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: true,
      ),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _MiniDropdown<T> extends StatelessWidget {
  const _MiniDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline, width: 1.5),
        color: AppColors.surface,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          iconSize: 18,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(value: item.$1, child: Text(item.$2)),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.expr, required this.note});
  final String expr;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.outline, width: 0.8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              expr,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              note,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberLinePainter extends CustomPainter {
  const _NumberLinePainter({required this.solution});

  final _InequalitySolution? solution;

  static const _blue = Color(0xFF2A5C8F);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final s = solution;
    if (s == null) return;

    final w = size.width;
    const margin = 40.0;
    const axisY = 60.0;
    const minV = -10.0;
    const maxV = 10.0;
    final axisW = w - margin * 2;
    double toX(double v) => margin + (v - minV) / (maxV - minV) * axisW;

    final shadeRight = s.sign == '>' || s.sign == '>=';
    final shadeX = toX(s.val);
    final shadePaint = Paint()..color = _blue.withValues(alpha: 0.2);
    if (shadeRight) {
      canvas.drawRect(
        Rect.fromLTWH(shadeX, axisY - 18, w - margin - shadeX, 36),
        shadePaint,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(margin, axisY - 18, shadeX - margin, 36),
        shadePaint,
      );
    }

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 2;
    canvas.drawLine(
      const Offset(margin, axisY),
      Offset(w - margin, axisY),
      axisPaint,
    );
    final arrowPaint = Paint()..color = _ink2;
    canvas.drawPath(
      Path()
        ..moveTo(w - margin, axisY)
        ..lineTo(w - margin - 8, axisY - 5)
        ..lineTo(w - margin - 8, axisY + 5)
        ..close(),
      arrowPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(margin, axisY)
        ..lineTo(margin + 8, axisY - 5)
        ..lineTo(margin + 8, axisY + 5)
        ..close(),
      arrowPaint,
    );

    for (var v = minV.toInt(); v <= maxV.toInt(); v++) {
      final x = toX(v.toDouble());
      canvas.drawLine(
        Offset(x, axisY - 7),
        Offset(x, axisY + 7),
        Paint()
          ..color = v == 0 ? _ink : _ink3
          ..strokeWidth = v == 0 ? 2 : 1,
      );
      if (v % 2 == 0 || v.abs() <= 3) {
        _text(canvas, '$v', x, axisY + 10, color: _ink2, size: 11);
      }
    }

    final px = toX(s.val);
    if (s.inclusive) {
      canvas.drawCircle(Offset(px, axisY), 7, Paint()..color = _blue);
      canvas.drawCircle(Offset(px, axisY), 2, Paint()..color = Colors.white);
    } else {
      canvas.drawCircle(Offset(px, axisY), 7, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(px, axisY),
        7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _blue,
      );
    }

    final arrowX = shadeRight ? w - margin - 16 : margin + 16;
    final dirPaint = Paint()
      ..color = _blue
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(shadeRight ? px + 10 : px - 10, axisY),
      Offset(arrowX, axisY),
      dirPaint,
    );
    final dirFill = Paint()..color = _blue;
    if (shadeRight) {
      canvas.drawPath(
        Path()
          ..moveTo(arrowX + 8, axisY)
          ..lineTo(arrowX - 2, axisY - 5)
          ..lineTo(arrowX - 2, axisY + 5)
          ..close(),
        dirFill,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(arrowX - 8, axisY)
          ..lineTo(arrowX + 2, axisY - 5)
          ..lineTo(arrowX + 2, axisY + 5)
          ..close(),
        dirFill,
      );
    }

    _text(
      canvas,
      'x${s.sign}${_Junior03InequalityNumberLineState._fmt(s.val)}',
      px,
      axisY - 22,
      color: _blue,
      size: 13,
      bold: true,
      bottom: true,
    );
    _text(
      canvas,
      s.inclusive ? expTr('（包含）') : expTr('（不包含）'),
      px,
      axisY - 10,
      color: _blue,
      size: 11,
      bottom: true,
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
  bool shouldRepaint(covariant _NumberLinePainter oldDelegate) =>
      oldDelegate.solution != solution;
}
