import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 天平方程模型（初中 · 方程 · 变换）。
class Junior12BalanceEquationModel extends StatefulWidget {
  const Junior12BalanceEquationModel({super.key});

  @override
  State<Junior12BalanceEquationModel> createState() =>
      _Junior12BalanceEquationModelState();
}

class _Problem {
  const _Problem({required this.coeff, required this.add, required this.rhs});

  final int coeff;
  final int add;
  final int rhs;
}

class _Junior12BalanceEquationModelState
    extends State<Junior12BalanceEquationModel> {
  static const _problems = [
    _Problem(coeff: 2, add: 3, rhs: 11),
    _Problem(coeff: 3, add: 0, rhs: 12),
    _Problem(coeff: 1, add: 5, rhs: 13),
    _Problem(coeff: 4, add: 2, rhs: 18),
    _Problem(coeff: 2, add: -1, rhs: 7),
    _Problem(coeff: 5, add: 3, rhs: 23),
  ];

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);

  final math.Random _rng = math.Random();
  final ScrollController _stepsScroll = ScrollController();

  _Problem _prob = _problems[0];
  int _coeff = 2;
  int _constant = 3;
  int _rhs = 11;
  double _tiltAngle = 0;
  bool _isSolved = false;
  bool _fbVisible = false;
  String _fbText = '';
  List<({String eq, String op})> _steps = [];
  Timer? _tiltTimer;

  @override
  void initState() {
    super.initState();
    _initProblem();
  }

  @override
  void dispose() {
    _tiltTimer?.cancel();
    _stepsScroll.dispose();
    super.dispose();
  }

  String _stateToString() {
    var left = '';
    if (_coeff == 1) {
      left = 'x';
    } else if (_coeff == 0) {
      left = '0';
    } else {
      left = '${_coeff}x';
    }
    if (_constant > 0) {
      left += ' + $_constant';
    } else if (_constant < 0) {
      left += ' - ${_constant.abs()}';
    }
    return '$left = $_rhs';
  }

  int _imbalance() => _coeff * 4 + _constant - _rhs;

  void _initProblem() {
    _coeff = _prob.coeff;
    _constant = _prob.add;
    _rhs = _prob.rhs;
    _steps = [(eq: _stateToString(), op: '')];
    _isSolved = false;
    _fbVisible = false;
    _fbText = '';
    _tiltAngle = 0;
    _tiltTimer?.cancel();
  }

  void _scrollSteps() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_stepsScroll.hasClients) return;
      _stepsScroll.jumpTo(_stepsScroll.position.maxScrollExtent);
    });
  }

  void _addStep(String eq, String opLabel) {
    _steps = [..._steps, (eq: eq, op: opLabel)];
    _scrollSteps();
  }

  void _showFeedback() {
    final ans = _rhs;
    _fbText =
        expTrf('🎉 解出来了！x = {0}\n你一步步对方程两边做了相同操作，天平始终保持平衡。\n这就是解方程的核心：等式的两边可以同加、同减、同乘、同除同一个数，等式仍然成立。\n验算：将 x={1} 代回原式：{2}×{3}+{4} = {5} = {6} ✓', [ans, ans, _prob.coeff, ans, _prob.add, _prob.coeff * ans + _prob.add, _prob.rhs]);
    _fbVisible = true;
  }

  void _operate(String op, String label) {
    if (_isSolved) return;
    var coeff = _coeff;
    var constant = _constant;
    var rhs = _rhs;
    String opDesc;
    if (op == '-3') {
      coeff = coeff;
      constant -= 3;
      rhs -= 3;
      opDesc = expTr('两边 −3');
    } else if (op == '+3') {
      constant += 3;
      rhs += 3;
      opDesc = expTr('两边 +3');
    } else if (op == '/2') {
      if (coeff % 2 != 0 || constant % 2 != 0 || rhs % 2 != 0) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        messenger?.showSnackBar(
          SnackBar(content: Text(expTr('这步无法整除，请选择其他操作'))),
        );
        return;
      }
      coeff = coeff ~/ 2;
      constant = constant ~/ 2;
      rhs = rhs ~/ 2;
      opDesc = expTr('两边 ÷2');
    } else if (op == '*2') {
      coeff *= 2;
      constant *= 2;
      rhs *= 2;
      opDesc = expTr('两边 ×2');
    } else {
      final numVal = int.tryParse(op) ?? double.tryParse(op);
      if (numVal == null) return;
      final int n = numVal is int ? numVal : numVal.toInt();
      constant += n;
      rhs += n;
      opDesc = expTrf('两边 {0}{1}', [n > 0 ? '+' : '', n]);
    }

    setState(() {
      _coeff = coeff;
      _constant = constant;
      _rhs = rhs;
      _addStep(_stateToString(), opDesc);
      if (_coeff == 1 && _constant == 0) {
        _isSolved = true;
        _showFeedback();
      }
      final imb = _imbalance();
      _tiltAngle = imb != 0 ? 0.06 * (imb > 0 ? 1 : -1) : 0;
      _tiltTimer?.cancel();
      _tiltTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _tiltAngle = 0);
      });
    });
  }

  void _operateDiv(int d) {
    if (_rhs % d != 0) return;
    setState(() {
      _coeff = (_coeff / d).floor();
      _constant = (_constant / d).floor();
      _rhs = (_rhs / d).floor();
      _addStep(_stateToString(), expTrf('两边÷{0}', [d]));
      if (_coeff == 1 && _constant == 0) {
        _isSolved = true;
        _showFeedback();
      }
    });
  }

  void _newProblem() {
    final p = _problems[_rng.nextInt(_problems.length)];
    setState(() {
      _prob = p;
      _initProblem();
    });
  }

  void _resetAll() {
    setState(_initProblem);
  }

  List<({String? op, String? action, String label})> _generateOps() {
    final ops = <({String? op, String? action, String label})>[];
    if (_constant != 0) {
      final v = -_constant;
      ops.add((op: '$v', action: null, label: expTrf('两边 {0}{1}', [v > 0 ? '+' : '', v])));
    }
    if (_coeff > 1) {
      ops.add((op: null, action: 'div$_coeff', label: expTrf('两边 ÷{0}', [_coeff])));
    }
    if (ops.length < 4) {
      const adds = [-5, -3, -2, 3, 5, 10];
      for (final a in adds) {
        if (ops.length >= 4) break;
        if (a == 0 || a == _constant) continue;
        final opStr = '$a';
        if (!ops.any((o) => o.op == opStr)) {
          ops.add((op: opStr, action: null, label: expTrf('两边 {0}{1}', [a > 0 ? '+' : '', a])));
        }
      }
    }
    return ops.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final ops = _generateOps();
    final hasWorkingDiv = _coeff > 1 && _constant == 0;

    return ExperimentLayout(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0F8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _blue, width: 2),
          ),
          child: Text(
            _stateToString(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _blue,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 260,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE4E2DA)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: CustomPaint(
              painter: _BalancePainter(
                coeff: _coeff,
                constant: _constant,
                rhs: _rhs,
                tilt: _tiltAngle,
                isSolved: _isSolved,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                  children: [
                    TextSpan(text: expTr('在方程')),
                    TextSpan(
                      text: expTr('两边同时进行操作'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextSpan(text: expTr('（保持天平平衡）：')),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth <= 500 ? 2 : 4;
                  const gap = 8.0;
                  final width =
                      (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final o in ops)
                        SizedBox(
                          width: width,
                          child: _OpButton(
                            label: o.label,
                            onTap: () =>
                                _operate(o.action ?? o.op ?? '', o.label),
                          ),
                        ),
                      if (hasWorkingDiv)
                        SizedBox(
                          width: width,
                          child: _OpButton(
                            label: expTrf('两边÷{0}', [_coeff]),
                            onTap: () {
                              _operate('divCoeff', expTrf('两边÷{0}', [_coeff]));
                              _operateDiv(_coeff);
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 150),
            child: SingleChildScrollView(
              controller: _stepsScroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _steps.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: i == _steps.length - 1
                                ? Colors.transparent
                                : const Color(0xFFE4E2DA),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            child: Text(
                              i == 0 ? expTr('起始') : '$i',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFA8A69F),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              _steps[i].eq,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1814),
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          if (_steps[i].op.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              _steps[i].op,
                              style: const TextStyle(
                                fontSize: 11,
                                color: _teal,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AnimatedOpacity(
          opacity: _fbVisible ? 1 : 0,
          duration: const Duration(milliseconds: 500),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFE1F5EE),
              borderRadius: BorderRadius.all(Radius.circular(8)),
              border: Border(left: BorderSide(color: _teal, width: 4)),
            ),
            child: Text(
              _fbText,
              style: const TextStyle(
                fontSize: 14,
                height: 1.7,
                color: Color(0xFF1A1814),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _newProblem,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  expTr('新题目'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: _resetAll,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  backgroundColor: AppColors.surface,
                  foregroundColor: _blue,
                  side: const BorderSide(color: _blue, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  expTr('重置'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OpButton extends StatelessWidget {
  const _OpButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE4E2DA), width: 2),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _BalancePainter extends CustomPainter {
  const _BalancePainter({
    required this.coeff,
    required this.constant,
    required this.rhs,
    required this.tilt,
    required this.isSolved,
  });

  final int coeff;
  final int constant;
  final int rhs;
  final double tilt;
  final bool isSolved;

  static const _blue = Color(0xFF2A5C8F);
  static const _blueL = Color(0xFFE8F0F8);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final cx = w / 2;
    const pivotY = 80.0;
    final armLen = w * 0.38;
    final t = math.max(-0.12, math.min(0.12, tilt));

    final fulcrum = Path()
      ..moveTo(cx - 14, pivotY + 20)
      ..lineTo(cx + 14, pivotY + 20)
      ..lineTo(cx, pivotY)
      ..close();
    canvas.drawPath(fulcrum, Paint()..color = _ink2);
    final f1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 20, pivotY + 20, 40, 12),
      const Radius.circular(4),
    );
    canvas.drawRRect(f1, Paint()..color = _border);
    final f2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 30, pivotY + 32, 60, 8),
      const Radius.circular(3),
    );
    canvas.drawRRect(f2, Paint()..color = _ink2);

    canvas.save();
    canvas.translate(cx, pivotY);
    canvas.rotate(t);

    canvas.drawLine(
      Offset(-armLen, 0),
      Offset(armLen, 0),
      Paint()
        ..color = const Color(0xFF1A1814)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    const panY = 60.0;
    canvas.drawLine(
      Offset(-armLen, 0),
      Offset(-armLen, panY),
      Paint()
        ..color = _ink2
        ..strokeWidth = 2,
    );
    final leftPan = RRect.fromRectAndRadius(
      Rect.fromLTWH(-armLen - 45, panY, 90, 35),
      const Radius.circular(6),
    );
    canvas.drawRRect(leftPan, Paint()..color = _blueL);
    canvas.drawRRect(
      leftPan,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _blue,
    );
    var leftTxt = coeff > 0 ? '${coeff == 1 ? '' : '$coeff'}x' : '0';
    if (constant > 0) {
      leftTxt += '+$constant';
    } else if (constant < 0) {
      leftTxt += '$constant';
    }
    _text(
      canvas,
      leftTxt,
      -armLen,
      panY + 17,
      color: _blue,
      size: 15,
      weight: FontWeight.w700,
      middle: true,
    );
    _text(
      canvas,
      expTr('左边（未知数）'),
      -armLen,
      panY + 38,
      color: _ink2,
      size: 11,
      middle: true,
    );

    canvas.drawLine(
      Offset(armLen, 0),
      Offset(armLen, panY),
      Paint()
        ..color = _ink2
        ..strokeWidth = 2,
    );
    final rightPan = RRect.fromRectAndRadius(
      Rect.fromLTWH(armLen - 45, panY, 90, 35),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      rightPan,
      Paint()..color = _amber.withValues(alpha: 0x33 / 255),
    );
    canvas.drawRRect(
      rightPan,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _amber,
    );
    _text(
      canvas,
      '$rhs',
      armLen,
      panY + 17,
      color: _amber,
      size: 15,
      weight: FontWeight.w700,
      middle: true,
    );
    _text(
      canvas,
      expTr('右边（已知数）'),
      armLen,
      panY + 38,
      color: _ink2,
      size: 11,
      middle: true,
    );
    canvas.restore();

    final balanced =
        (coeff == 0 || coeff * 4 + constant - rhs == 0) || isSolved;
    final balanceText = balanced
        ? expTr('⚖️ 天平平衡')
        : t < 0
        ? expTr('← 左边重')
        : t > 0
        ? expTr('右边重 →')
        : '⚖️';
    _text(
      canvas,
      balanceText,
      cx,
      pivotY + 150,
      color: balanced ? _teal : _amber,
      size: 13,
      weight: FontWeight.w700,
    );

    if (isSolved && coeff == 1 && constant == 0) {
      _text(
        canvas,
        '✓ x = $rhs',
        cx,
        pivotY + 170,
        color: _teal,
        size: 18,
        weight: FontWeight.w700,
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
    bool middle = false,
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
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    final dy = middle ? y - painter.height / 2 : y;
    painter.paint(canvas, Offset(x - painter.width / 2, dy));
  }

  @override
  bool shouldRepaint(covariant _BalancePainter oldDelegate) =>
      oldDelegate.coeff != coeff ||
      oldDelegate.constant != constant ||
      oldDelegate.rhs != rhs ||
      oldDelegate.tilt != tilt ||
      oldDelegate.isSolved != isSolved;
}
