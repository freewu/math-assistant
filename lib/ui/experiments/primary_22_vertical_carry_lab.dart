import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 进位加减法竖式实验室（小学 · 加减法 · 变换）。
class Primary22VerticalCarryLab extends StatefulWidget {
  const Primary22VerticalCarryLab({super.key});

  @override
  State<Primary22VerticalCarryLab> createState() =>
      _Primary22VerticalCarryLabState();
}

class _CalcStep {
  _CalcStep({
    required this.type,
    required this.a,
    required this.b,
    this.col,
    this.da,
    this.db,
    this.carry,
    this.sum,
    this.digit,
    this.carries = const [0, 0, 0],
    this.computed = const [],
    this.colName,
    this.overflow = false,
    this.borrow,
    this.diff,
    this.borrows = const [0, 0, 0],
    this.needBorrow = false,
    this.ans,
  });

  final String type; // setup | col | answer
  final int a;
  final int b;
  final int? col;
  final int? da;
  final int? db;
  final int? carry;
  final int? sum;
  final int? digit;
  final List<int> carries;
  final List<int> computed;
  final String? colName;
  final bool overflow;
  final int? borrow;
  final int? diff;
  final List<int> borrows;
  final bool needBorrow;
  final int? ans;
}

class _Primary22VerticalCarryLabState extends State<Primary22VerticalCarryLab> {
  static final _initialFeedback = expTr('输入两个数字，点击"开始演示"，逐步观察进位或退位的过程。');

  final TextEditingController _numACtrl = TextEditingController(text: '47');
  final TextEditingController _numBCtrl = TextEditingController(text: '35');

  String _mode = 'add';
  int _numA = 0;
  int _numB = 0;
  List<_CalcStep> _steps = [];
  int _curStep = -1;
  String _feedbackText = _initialFeedback;

  @override
  void dispose() {
    _numACtrl.dispose();
    _numBCtrl.dispose();
    super.dispose();
  }

  void _setMode(String m) {
    setState(() {
      _mode = m;
      _clearCalc();
    });
  }

  void _clearCalc() {
    _steps = [];
    _curStep = -1;
    _feedbackText = _initialFeedback;
  }

  int _digitAt(String s, int idx) => int.parse(s[idx]);

  List<_CalcStep> _buildAddSteps(int a, int b) {
    final sa = a.toString().padLeft(3, '0');
    final sb = b.toString().padLeft(3, '0');
    final result = <_CalcStep>[];
    final digits = [expTr('个位'), expTr('十位'), expTr('百位')];
    const pos = [2, 1, 0];

    result.add(
      _CalcStep(
        type: 'setup',
        a: a,
        b: b,
        computed: const [],
        carries: const [0, 0, 0],
      ),
    );
    var carryArr = [0, 0, 0];
    for (var col = 0; col < 3; col++) {
      final da = _digitAt(sa, pos[col]);
      final db = _digitAt(sb, pos[col]);
      final sum = da + db + carryArr[col];
      final digit = sum % 10;
      final newCarry = sum ~/ 10;
      final newCarries = List<int>.of(carryArr);
      if (col < 2) newCarries[col + 1] = newCarry;
      final prevComputed = result.isNotEmpty
          ? List<int>.of(result.last.computed)
          : <int>[];
      result.add(
        _CalcStep(
          type: 'col',
          a: a,
          b: b,
          col: col,
          da: da,
          db: db,
          carry: carryArr[col],
          sum: sum,
          digit: digit,
          carries: List<int>.of(newCarries),
          computed: [...prevComputed, digit],
          colName: digits[col],
          overflow: newCarry > 0,
        ),
      );
      carryArr = newCarries;
    }
    result.add(
      _CalcStep(
        type: 'answer',
        a: a,
        b: b,
        ans: a + b,
        carries: List<int>.of(carryArr),
        computed: const [],
      ),
    );
    return result;
  }

  List<_CalcStep> _buildSubSteps(int a, int b) {
    var aa = a;
    var bb = b;
    if (aa < bb) {
      final t = aa;
      aa = bb;
      bb = t;
    }
    final sa = aa.toString().padLeft(3, '0');
    final sb = bb.toString().padLeft(3, '0');
    final result = <_CalcStep>[];
    final digits = [expTr('个位'), expTr('十位'), expTr('百位')];
    const pos = [2, 1, 0];

    result.add(
      _CalcStep(
        type: 'setup',
        a: aa,
        b: bb,
        computed: const [],
        borrows: const [0, 0, 0],
      ),
    );
    var borrowArr = [0, 0, 0];
    for (var col = 0; col < 3; col++) {
      final origDa = _digitAt(sa, pos[col]);
      final db = _digitAt(sb, pos[col]);
      var da = origDa - borrowArr[col];
      var borrow = 0;
      if (da < db) {
        da += 10;
        borrow = 1;
      }
      final diff = da - db;
      final newBorrows = List<int>.of(borrowArr);
      if (col < 2) newBorrows[col + 1] = borrow;
      final prevComputed = result.isNotEmpty
          ? List<int>.of(result.last.computed)
          : <int>[];
      result.add(
        _CalcStep(
          type: 'col',
          a: aa,
          b: bb,
          col: col,
          da: origDa,
          db: db,
          borrow: borrowArr[col],
          diff: diff,
          borrows: List<int>.of(newBorrows),
          computed: [...prevComputed, diff],
          colName: digits[col],
          needBorrow: borrow > 0,
        ),
      );
      borrowArr = newBorrows;
    }
    result.add(
      _CalcStep(
        type: 'answer',
        a: aa,
        b: bb,
        ans: aa - bb,
        borrows: List<int>.of(borrowArr),
        computed: const [],
      ),
    );
    return result;
  }

  void _startCalc() {
    final a = int.tryParse(_numACtrl.text.trim()) ?? 0;
    final b = int.tryParse(_numBCtrl.text.trim()) ?? 0;
    if (a < 1 || a > 999 || b < 1 || b > 999) {
      setState(() {
        _feedbackText = expTr('请输入1到999之间的整数。');
      });
      return;
    }
    setState(() {
      _numA = a;
      _numB = b;
      _steps = _mode == 'add' ? _buildAddSteps(a, b) : _buildSubSteps(a, b);
      _curStep = 0;
      _feedbackText = _buildFeedback(0);
    });
  }

  void _nextStep() {
    if (_curStep >= _steps.length - 1) return;
    setState(() {
      _curStep++;
      _feedbackText = _buildFeedback(_curStep);
    });
  }

  void _prevStep() {
    if (_curStep <= 0) return;
    setState(() {
      _curStep--;
      _feedbackText = _buildFeedback(_curStep);
    });
  }

  String _buildFeedback(int idx) {
    final s = _steps[idx];
    if (s.type == 'setup') {
      final op = _mode == 'add' ? '+' : '−';
      return expTrf('准备计算 {0} {1} {2}。将每一位对齐，从个位开始逐列计算。', [s.a, op, s.b]);
    }
    if (s.type == 'col') {
      if (_mode == 'add') {
        var msg = '${s.colName}：${s.da} + ${s.db}';
        if ((s.carry ?? 0) > 0) msg += expTrf(' + 进位{0}', [s.carry]);
        msg += ' = ${s.sum}';
        if (s.overflow) {
          final place = [expTr('十'), expTr('百'), expTr('千')][s.col!];
          msg += expTrf('，向{0}位进1，本位写 {1}', [place, s.digit]);
        } else {
          msg += expTrf('，写下 {0}', [s.digit]);
        }
        return msg;
      } else {
        var msg = '${s.colName}：';
        if (s.needBorrow) {
          msg +=
              expTrf('上面的数字不够减，向高位借1（当10），{0} − {1} = {2}', [s.da! + 10, s.db, s.diff]);
        } else {
          msg +=
              '${s.da} − ${s.db}''${(s.borrow ?? 0) > 0 ? ' − 借走的1' : ''}';
        }
        if ((s.borrow ?? 0) > 0) msg += expTr('（已扣除借出的1）');
        msg += ' = ${s.diff}';
        return msg;
      }
    }
    final ans = _mode == 'add'
        ? _numA + _numB
        : math.max(_numA, _numB) - math.min(_numA, _numB);
    final eq = _mode == 'add'
        ? '$_numA + $_numB'
        : '${math.max(_numA, _numB)} − ${math.min(_numA, _numB)}';
    return expTrf('计算完成！{0} = {1}。\n进位的本质：10个低位 = 1个高位，退位的本质：向高位借1当10用。这就是十进制（逢十进一）的规律！', [eq, ans]);
  }

  @override
  Widget build(BuildContext context) {
    final canPrev = _curStep > 0;
    final canNext = _curStep >= 0 && _curStep < _steps.length - 1;
    final step = _curStep >= 0 && _curStep < _steps.length
        ? _steps[_curStep]
        : null;

    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _ModeButton(
                label: expTr('加法（进位）'),
                active: _mode == 'add',
                onTap: () => _setMode('add'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModeButton(
                label: expTr('减法（退位）'),
                active: _mode == 'sub',
                onTap: () => _setMode('sub'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(width: 84, child: _NumField(controller: _numACtrl)),
              SizedBox(
                width: 36,
                child: Center(
                  child: Text(
                    _mode == 'add' ? '＋' : '－',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 84, child: _NumField(controller: _numBCtrl)),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _startCalc,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                  ),
                  child: Text(expTr('开始演示')),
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
              height: 360,
              width: double.infinity,
              child: CustomPaint(
                painter: _VerticalFormPainter(
                  steps: _steps,
                  stepIndex: _curStep,
                  mode: _mode,
                  numA: _numA,
                  numB: _numB,
                  step: step,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _NavButton(
                label: expTr('← 上一步'),
                onTap: canPrev ? _prevStep : null,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _NavButton(
                label: expTr('下一步 →'),
                primary: true,
                onTap: canNext ? _nextStep : null,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _NavButton(label: expTr('重新开始'), onTap: _startCalc),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedbackText),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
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
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.14)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.outline,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _NumField extends StatelessWidget {
  const _NumField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.outline, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    if (primary) {
      return FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      );
    }
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}

class _VerticalFormPainter extends CustomPainter {
  const _VerticalFormPainter({
    required this.steps,
    required this.stepIndex,
    required this.mode,
    required this.numA,
    required this.numB,
    required this.step,
  });

  final List<_CalcStep> steps;
  final int stepIndex;
  final String mode;
  final int numA;
  final int numB;
  final _CalcStep? step;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _red = Color(0xFFB84040);
  static const _ink = Color(0xFF1A1814);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 360.0;
    final s = step;
    if (s == null) {
      _text(
        canvas,
        expTr('请输入数字后点击开始演示'),
        w / 2,
        h / 2,
        color: _ink3,
        size: 16,
        middle: true,
      );
      return;
    }

    final cx = w / 2;
    const colW = 54.0;
    const colGap = 10.0;
    const colsW = 3 * colW + 2 * colGap;
    final startX = cx - colsW / 2;
    const rowH = 64.0;
    const topY = 60.0;

    final colLabels = [expTr('百位'), expTr('十位'), expTr('个位')];
    const colColors = [_amber, _teal, _blue];
    for (var c = 0; c < 3; c++) {
      final cx2 = startX + c * (colW + colGap) + colW / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx2 - colW / 2, topY - 30, colW, h - 20),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = colColors[c].withValues(alpha: 0.2),
      );
      _text(
        canvas,
        colLabels[c],
        cx2,
        topY - 16,
        color: colColors[c],
        size: 12,
        bold: true,
        middle: true,
      );
    }

    final sa = s.a.toString().padLeft(3, '0');
    final sb = s.b.toString().padLeft(3, '0');

    if (s.type == 'col') {
      final hc = s.col!;
      final ci = 2 - hc;
      final cx2 = startX + ci * (colW + colGap) + colW / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx2 - colW / 2, topY - 30, colW, h - 20),
          const Radius.circular(6),
        ),
        Paint()..color = colColors[hc].withValues(alpha: 0.333),
      );
    }

    for (var c = 0; c < 3; c++) {
      final cx2 = startX + c * (colW + colGap) + colW / 2;
      final isActive = s.type == 'col' && (2 - s.col!) == c;
      _text(
        canvas,
        sa[c],
        cx2,
        topY + rowH * 0,
        color: isActive ? colColors[2 - c] : _ink,
        size: 32,
        bold: true,
        middle: true,
      );
    }

    _text(
      canvas,
      mode == 'add' ? '+' : '−',
      startX - 8,
      topY + rowH * 1,
      color: _ink2,
      size: 26,
      bold: true,
      middle: true,
      align: TextAlign.right,
    );

    for (var c = 0; c < 3; c++) {
      final cx2 = startX + c * (colW + colGap) + colW / 2;
      final isActive = s.type == 'col' && (2 - s.col!) == c;
      _text(
        canvas,
        sb[c],
        cx2,
        topY + rowH * 1,
        color: isActive ? colColors[2 - c] : _ink,
        size: 32,
        bold: true,
        middle: true,
      );
    }

    canvas.drawLine(
      Offset(startX - 14, topY + rowH * 1.5),
      Offset(startX + colsW + 4, topY + rowH * 1.5),
      Paint()
        ..color = _ink2
        ..strokeWidth = 2,
    );

    if (s.type == 'col' || s.type == 'answer') {
      final arr = mode == 'add' ? s.carries : s.borrows;
      for (var c = 0; c < 3; c++) {
        final ci = 2 - c;
        final cx2 = startX + ci * (colW + colGap) + colW / 2;
        if (arr[c] > 0) {
          _text(
            canvas,
            '¹',
            cx2 + colW / 2 - 4,
            topY + rowH * 0 - 20,
            color: _red,
            size: 18,
            bold: true,
            middle: true,
          );
          if (mode == 'sub') {
            _text(
              canvas,
              expTr('借1'),
              cx2,
              topY + rowH * 0 - 32,
              color: _red.withValues(alpha: 0.667),
              size: 12,
              middle: true,
            );
          }
        }
      }
    }

    final computed = s.computed;
    for (var c = 0; c < 3; c++) {
      if (computed.length > c) {
        final colIdx = 2 - c;
        final cx2 = startX + colIdx * (colW + colGap) + colW / 2;
        _text(
          canvas,
          '${computed[c]}',
          cx2,
          topY + rowH * 2.2,
          color: _teal,
          size: 32,
          bold: true,
          middle: true,
        );
      }
    }

    if (s.type == 'answer') {
      final ans = mode == 'add'
          ? numA + numB
          : math.max(numA, numB) - math.min(numA, numB);
      final ansS = ans.toString().padLeft(3, '0');
      for (var c = 0; c < 3; c++) {
        final cx2 = startX + c * (colW + colGap) + colW / 2;
        _text(
          canvas,
          ansS[c],
          cx2,
          topY + rowH * 2.2,
          color: _teal,
          size: 36,
          bold: true,
          middle: true,
        );
      }
      final eq = mode == 'add'
          ? '$numA + $numB = $ans'
          : '${math.max(numA, numB)} - ${math.min(numA, numB)} = $ans';
      _text(
        canvas,
        eq,
        cx,
        topY + rowH * 3.4,
        color: _blue,
        size: 18,
        bold: true,
        middle: true,
      );
    }

    _text(
      canvas,
      expTrf('步骤 {0} / {1}', [stepIndex + 1, steps.length]),
      w - 12,
      8,
      color: _ink3,
      size: 12,
      align: TextAlign.right,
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
    bool middle = false,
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
    painter.paint(canvas, Offset(dx, middle ? y - painter.height / 2 : y));
  }

  @override
  bool shouldRepaint(covariant _VerticalFormPainter oldDelegate) {
    return oldDelegate.step != step ||
        oldDelegate.stepIndex != stepIndex ||
        oldDelegate.steps.length != steps.length ||
        oldDelegate.mode != mode ||
        oldDelegate.numA != numA ||
        oldDelegate.numB != numB;
  }
}
