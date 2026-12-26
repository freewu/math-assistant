import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 勾股定理拼图证明器（初中 · 几何 · 分解）。
class Junior08PythagorasPuzzleProof extends StatefulWidget {
  const Junior08PythagorasPuzzleProof({super.key});

  @override
  State<Junior08PythagorasPuzzleProof> createState() =>
      _Junior08PythagorasPuzzleProofState();
}

class _Junior08PythagorasPuzzleProofState
    extends State<Junior08PythagorasPuzzleProof>
    with SingleTickerProviderStateMixin {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);

  double _a = 3;
  double _b = 4;
  int _stage = 1;
  int _arrangement = 1;
  double _animProgress = 0;
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 700),
        )..addListener(() {
          setState(() => _animProgress = _animCtrl.value);
        });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  static String _jsNum(double v, [int digits = 2]) {
    final s = v.toStringAsFixed(digits);
    if (!s.contains('.')) return s;
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  double get _c => math.sqrt(_a * _a + _b * _b);

  void _goStage(int n) {
    if (n > _stage + 1) return;
    _animCtrl.stop();
    setState(() {
      _stage = n;
      _arrangement = 1;
      _animProgress = 0;
    });
    if (n == 1) return;
    _animCtrl.duration = Duration(milliseconds: n == 4 ? 900 : 700);
    _animCtrl.forward(from: 0);
  }

  void _setArrangement(int n) {
    _animCtrl.stop();
    setState(() {
      _arrangement = n;
      _animProgress = 0;
    });
    _animCtrl.duration = const Duration(milliseconds: 900);
    _animCtrl.forward(from: 0);
  }

  void _updateA(double v) {
    _animCtrl.stop();
    setState(() {
      _a = v;
      _animProgress = _stage <= 1 ? 0 : 1;
    });
  }

  void _updateB(double v) {
    _animCtrl.stop();
    setState(() {
      _b = v;
      _animProgress = _stage <= 1 ? 0 : 1;
    });
  }

  void _resetAll() {
    _animCtrl.stop();
    setState(() {
      _a = 3;
      _b = 4;
      _stage = 1;
      _arrangement = 1;
      _animProgress = 0;
    });
  }

  String _feedbackText() {
    if (_stage == 4) {
      if (_arrangement == 1) {
        return expTr('排列一：把4个（黄色）三角形放在大正方形四角，\n中间空出来的区域恰好是斜边的正方形 c²。\n\n↑ 点击"排列二"，看同样4个三角形换一种摆法。');
      }
      return expTr('排列二：同样4个三角形拼成两个矩形（上右+左下），\n剩余空间变成了 a²（左上，蓝色）+ b²（右下，绿色）。\n\n两次都是：大正方形 − 4个三角形\n∴ c² = a² + b²，这就是为什么！');
    }
    switch (_stage) {
      case 1:
        return expTr('先看这个直角三角形。拖动滑杆改变 a（蓝）和 b（绿）的长度，观察斜边 c 的变化。');
      case 2:
        return expTr('在三条边上各建一个正方形。蓝色=a²，绿色=b²，橙色=c²。调整滑杆，再进入第3步。');
      default:
        return expTr('你看到了：数字上 a²＋b² = c²。但这只是验证了结果——为什么会相等？点击第四步看证明。');
    }
  }

  @override
  Widget build(BuildContext context) {
    final stageLabels = [
      '',
      expTr('第一步：认识三角形'),
      expTr('第二步：建立正方形'),
      expTr('第三步：面积数字相等'),
      expTr('第四步：拼图证明（为什么相等）'),
    ];
    final a2 = _a * _a;
    final b2 = _b * _b;
    final c2 = _c * _c;

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 1; i <= 4; i++) ...[
                    Container(
                      width: i == _stage ? 12 : 9,
                      height: i == _stage ? 12 : 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _stage
                            ? _amber
                            : i < _stage
                            ? _teal
                            : const Color(0xFFE0DDD6),
                      ),
                    ),
                    if (i < 4) const SizedBox(width: 6),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      stageLabels[_stage],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_stage == 4) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ArrangementButton(
                      label: expTr('排列一：露出 c²'),
                      active: _arrangement == 1,
                      onTap: () => _setArrangement(1),
                    ),
                    const SizedBox(width: 8),
                    _ArrangementButton(
                      label: expTr('排列二：露出 a²＋b²'),
                      active: _arrangement == 2,
                      onTap: () => _setArrangement(2),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Container(
                height: 420,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAF8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE0DDD6),
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: CustomPaint(
                    painter: _PythagorasPainter(
                      a: _a,
                      b: _b,
                      stage: _stage,
                      arrangement: _arrangement,
                      animProgress: _animProgress,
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('调整直角三角形'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              _AbSlider(
                label: 'a',
                value: _a,
                color: _blue,
                onChanged: _updateA,
              ),
              _AbSlider(
                label: 'b',
                value: _b,
                color: _teal,
                onChanged: _updateB,
              ),
            ],
          ),
        ),
        if (_stage >= 2) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  expTr('面积验证'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                _VerifyRow(label: 'a² =', value: _jsNum(a2), color: _blue),
                _VerifyRow(label: 'b² =', value: _jsNum(b2), color: _teal),
                _VerifyRow(
                  label: 'a² + b² =',
                  value: _jsNum(a2 + b2),
                  color: _amber,
                ),
                _VerifyRow(
                  label: 'c² =',
                  value: _jsNum(double.parse(c2.toStringAsFixed(2))),
                  color: _amber,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _amber, width: 2),
                  ),
                  child: Text(
                    '✓ a² + b² = c²',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF633806),
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('探索步骤'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              _StageButton(
                numText: '1',
                label: expTr('认识直角三角形'),
                current: _stage == 1,
                completed: _stage > 1,
                why: false,
                onTap: () => _goStage(1),
              ),
              const SizedBox(height: 7),
              _StageButton(
                numText: '2',
                label: expTr('三边各建一个正方形'),
                current: _stage == 2,
                completed: _stage > 2,
                why: false,
                onTap: () => _goStage(2),
              ),
              const SizedBox(height: 7),
              _StageButton(
                numText: '3',
                label: expTr('面积数字相等了……'),
                current: _stage == 3,
                completed: _stage > 3,
                why: false,
                onTap: () => _goStage(3),
              ),
              const SizedBox(height: 7),
              _StageButton(
                numText: '?',
                label: expTr('但为什么相等？（证明）'),
                current: _stage == 4,
                completed: false,
                why: true,
                onTap: () => _goStage(4),
              ),
            ],
          ),
        ),
        if (_stage >= 3) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAEEDA),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFC87820), width: 2),
            ),
            child: Column(
              children: [
                const Text(
                  'a² + b² = c²',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF633806),
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  expTr('对所有直角三角形恒成立'),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _stage == 4 ? const Color(0xFFFFF8E6) : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(
                width: 4,
                color: _stage == 4
                    ? const Color(0xFFC87820)
                    : _stage == 3
                    ? _amber
                    : const Color(0xFFE0DDD6),
              ),
            ),
          ),
          child: Text(
            _feedbackText(),
            style: TextStyle(
              fontSize: 12,
              height: 1.8,
              color: _stage == 4
                  ? const Color(0xFF5A3800)
                  : AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _resetAll,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 10),
            side: BorderSide(color: AppColors.outline, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            foregroundColor: AppColors.textSecondary,
          ),
          child: Text(expTr('↺ 重置'), style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

class _AbSlider extends StatelessWidget {
  const _AbSlider({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final fmt = value == value.roundToDouble() ? '${value.toInt()}' : '$value';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                inactiveTrackColor: const Color(0xFFE0DDD6),
                thumbColor: AppColors.surface,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 9,
                  elevation: 1,
                ),
                overlayColor: color.withValues(alpha: 0.16),
                trackHeight: 4,
              ),
              child: Slider(
                value: value,
                min: 1,
                max: 7,
                divisions: 12,
                onChanged: onChanged,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              fmt,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifyRow extends StatelessWidget {
  const _VerifyRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: const Color(0xFFE0DDD6))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrangementButton extends StatelessWidget {
  const _ArrangementButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFAEEDA) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? const Color(0xFF854F0B) : const Color(0xFFE0DDD6),
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? const Color(0xFF633806) : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _StageButton extends StatelessWidget {
  const _StageButton({
    required this.numText,
    required this.label,
    required this.current,
    required this.completed,
    required this.why,
    required this.onTap,
  });

  final String numText;
  final String label;
  final bool current;
  final bool completed;
  final bool why;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.surface;
    Color border = const Color(0xFFE0DDD6);
    Color fg = AppColors.textSecondary;
    Color numBg = const Color(0xFFE0DDD6);
    Color numFg = AppColors.textPrimary;
    if (why && current) {
      bg = const Color(0xFFFFF8E6);
      border = const Color(0xFFC87820);
      fg = const Color(0xFF7A4A00);
      numBg = const Color(0xFFC87820);
      numFg = Colors.white;
    } else if (current) {
      bg = const Color(0xFFFAEEDA);
      border = const Color(0xFF854F0B);
      fg = const Color(0xFF633806);
      numBg = const Color(0xFF854F0B);
      numFg = Colors.white;
    } else if (completed) {
      bg = const Color(0xFFD4F5E3);
      border = const Color(0xFF0F6E56);
      fg = const Color(0xFF0F6E56);
      numBg = const Color(0xFF0F6E56);
      numFg = Colors.white;
    }
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: numBg),
              child: Text(
                numText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: numFg,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: current ? FontWeight.w600 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PythagorasPainter extends CustomPainter {
  const _PythagorasPainter({
    required this.a,
    required this.b,
    required this.stage,
    required this.arrangement,
    required this.animProgress,
  });

  final double a;
  final double b;
  final int stage;
  final int arrangement;
  final double animProgress;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _triStroke = Color(0xFF7A5C2A);
  static const _triFill = Color(0xFFB48C3C);

  double get _c => math.sqrt(a * a + b * b);

  static double _easeInOut(double t) =>
      t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t;

  static String _fmt(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}' : '$v';

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFAFAF8),
    );
    if (stage <= 3) {
      _drawTriangleView(canvas, w, h);
    } else {
      _drawProofView(canvas, w, h);
    }
  }

  void _drawTriangleView(Canvas canvas, double w, double h) {
    final c = _c;
    final maxDim = math.max(a + c, b + c) + 1.5;
    final unit = math.min(w, h) / (maxDim + 2);
    final cx = w * 0.42;
    final cy = h * 0.54;
    final right = Offset(cx, cy);
    final bottom = Offset(cx + a * unit, cy);
    final top = Offset(cx, cy - b * unit);

    if (stage >= 2) {
      final p = _easeInOut(math.min(animProgress, 1).toDouble());
      _drawSquare(
        canvas,
        right,
        bottom,
        1,
        p,
        a * unit,
        const Color(0xFFDCEEFF),
        _blue,
        'a²',
        (a * a).toStringAsFixed(0),
      );
      _drawSquare(
        canvas,
        top,
        right,
        -1,
        p,
        b * unit,
        const Color(0xFFD4F5E3),
        _teal,
        'b²',
        (b * b).toStringAsFixed(0),
      );
      if (stage == 3) {
        _drawCSquare(canvas, bottom, top, c, unit, p);
      }
    }

    final triPath = Path()
      ..moveTo(right.dx, right.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(top.dx, top.dy)
      ..close();
    canvas.drawPath(
      triPath,
      Paint()..color = const Color(0xFFC8A03C).withValues(alpha: 0.15),
    );
    canvas.drawPath(
      triPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _triStroke,
    );

    const sz = 9.0;
    final rightPath = Path()
      ..moveTo(right.dx + sz, right.dy)
      ..lineTo(right.dx + sz, right.dy - sz)
      ..lineTo(right.dx, right.dy - sz);
    canvas.drawPath(
      rightPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _triStroke,
    );

    final fs = math.max(10.0, unit * 0.42);
    _text(
      canvas,
      'a=${_fmt(a)}',
      (right.dx + bottom.dx) / 2,
      right.dy + 15,
      color: _blue,
      size: fs,
      weight: FontWeight.w600,
      middle: true,
    );
    _text(
      canvas,
      'b=${_fmt(b)}',
      right.dx - 26,
      (right.dy + top.dy) / 2,
      color: _teal,
      size: fs,
      weight: FontWeight.w600,
      middle: true,
    );
    final mx = (bottom.dx + top.dx) / 2;
    final my = (bottom.dy + top.dy) / 2;
    final dx = top.dx - bottom.dx;
    final dy = top.dy - bottom.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    _text(
      canvas,
      'c≈${c.toStringAsFixed(2)}',
      mx + dy / len * 22,
      my - dx / len * 22,
      color: _amber,
      size: fs,
      weight: FontWeight.w600,
      middle: true,
    );
  }

  void _drawSquare(
    Canvas canvas,
    Offset p1,
    Offset p2,
    int dir,
    double progress,
    double sideLen,
    Color fill,
    Color stroke,
    String label,
    String areaStr,
  ) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final nx = -dy * dir / sideLen;
    final ny = dx * dir / sideLen;
    final p3 = Offset(
      p2.dx + nx * sideLen * progress,
      p2.dy + ny * sideLen * progress,
    );
    final p4 = Offset(
      p1.dx + nx * sideLen * progress,
      p1.dy + ny * sideLen * progress,
    );
    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(p4.dx, p4.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = fill.withValues(
          alpha: (progress * 0.85).clamp(0, 1).toDouble(),
        ),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = stroke,
    );
    if (progress > 0.6) {
      final mx = (p1.dx + p2.dx + p3.dx + p4.dx) / 4;
      final my = (p1.dy + p2.dy + p3.dy + p4.dy) / 4;
      final alpha = (progress - 0.6) / 0.4;
      _text(
        canvas,
        label,
        mx,
        my - 7,
        color: stroke,
        size: 13,
        weight: FontWeight.w700,
        middle: true,
        opacity: alpha,
      );
      _text(
        canvas,
        '= $areaStr',
        mx,
        my + 9,
        color: stroke,
        size: 11,
        weight: FontWeight.w500,
        middle: true,
        opacity: alpha,
      );
    }
  }

  void _drawCSquare(
    Canvas canvas,
    Offset bottom,
    Offset top,
    double c,
    double unit,
    double progress,
  ) {
    final x1 = bottom.dx;
    final y1 = bottom.dy;
    final x2 = top.dx;
    final y2 = top.dy;
    final sideLen = c * unit;
    final dx = x2 - x1;
    final dy = y2 - y1;
    final len = math.sqrt(dx * dx + dy * dy);
    final nx = -dy / len;
    final ny = dx / len;
    final p3x = x2 + nx * sideLen * progress;
    final p3y = y2 + ny * sideLen * progress;
    final p4x = x1 + nx * sideLen * progress;
    final p4y = y1 + ny * sideLen * progress;
    final path = Path()
      ..moveTo(x1, y1)
      ..lineTo(x2, y2)
      ..lineTo(p3x, p3y)
      ..lineTo(p4x, p4y)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFAEEDA)
            .withValues(alpha: (progress * 0.8).clamp(0, 1).toDouble()),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _amber,
    );
    if (progress > 0.6) {
      final mx = (x1 + x2 + p3x + p4x) / 4;
      final my = (y1 + y2 + p3y + p4y) / 4;
      final alpha = (progress - 0.6) / 0.4;
      _text(
        canvas,
        'c²',
        mx,
        my - 14,
        color: _amber,
        size: 13,
        weight: FontWeight.w700,
        middle: true,
        opacity: alpha,
      );
      _text(
        canvas,
        '= ${(c * c).toStringAsFixed(1)}',
        mx,
        my,
        color: _amber,
        size: 11,
        weight: FontWeight.w500,
        middle: true,
        opacity: alpha,
      );
      _text(
        canvas,
        '= ${(a * a).toStringAsFixed(0)}+${(b * b).toStringAsFixed(0)}',
        mx,
        my + 14,
        color: _amber,
        size: 11,
        weight: FontWeight.w500,
        middle: true,
        opacity: alpha,
      );
    }
  }

  void _drawProofView(Canvas canvas, double w, double h) {
    final s = a + b;
    final prog = _easeInOut(math.min(animProgress, 1).toDouble());
    final maxSq = math.min(w * 0.88, h * 0.88);
    final u = maxSq / s;
    final ox = (w - s * u) / 2;
    final oy = (h - s * u) / 2;

    final framePaint = Paint()
      ..color = const Color(0xFF9A8A78)
      ..strokeWidth = 2;
    _dashedSegment(canvas, Offset(ox, oy), Offset(ox + s * u, oy), framePaint);
    _dashedSegment(
      canvas,
      Offset(ox + s * u, oy),
      Offset(ox + s * u, oy + s * u),
      framePaint,
    );
    _dashedSegment(
      canvas,
      Offset(ox + s * u, oy + s * u),
      Offset(ox, oy + s * u),
      framePaint,
    );
    _dashedSegment(canvas, Offset(ox, oy + s * u), Offset(ox, oy), framePaint);

    _text(
      canvas,
      expTr('大正方形 = (a+b)²'),
      ox + s * u / 2,
      oy - 4,
      color: const Color(0xFFA8A49C),
      size: 11,
      weight: FontWeight.w500,
      bottom: true,
    );

    if (arrangement == 1) {
      _drawArrangement1(canvas, ox, oy, u, s, prog);
    } else {
      _drawArrangement2(canvas, ox, oy, u, s, prog);
    }
  }

  void _drawArrangement1(
    Canvas canvas,
    double ox,
    double oy,
    double u,
    double s,
    double prog,
  ) {
    _fillTri(
      canvas,
      Offset(ox, oy + s * u),
      Offset(ox + a * u, oy + s * u),
      Offset(ox, oy + b * u),
      prog,
    );
    _fillTri(
      canvas,
      Offset(ox + a * u, oy + s * u),
      Offset(ox + s * u, oy + s * u),
      Offset(ox + s * u, oy + b * u),
      prog,
    );
    _fillTri(
      canvas,
      Offset(ox + s * u, oy + b * u),
      Offset(ox + s * u, oy),
      Offset(ox + a * u, oy),
      prog,
    );
    _fillTri(
      canvas,
      Offset(ox + a * u, oy),
      Offset(ox, oy),
      Offset(ox, oy + b * u),
      prog,
    );

    if (prog > 0.3) {
      final alpha = math.min((prog - 0.3) / 0.5, 1.0);
      final path = Path()
        ..moveTo(ox + a * u, oy + s * u)
        ..lineTo(ox + s * u, oy + b * u)
        ..lineTo(ox + b * u, oy)
        ..lineTo(ox, oy + b * u)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFFAEEDA)
              .withValues(alpha: (alpha * 0.7).clamp(0, 1).toDouble()),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = _amber,
      );
      if (alpha > 0.7) {
        final lx = (ox + a * u + ox + s * u + ox + b * u + ox) / 4;
        final ly = (oy + s * u + oy + b * u + oy + oy + b * u) / 4;
        final labelAlpha = (alpha - 0.7) / 0.3;
        _text(
          canvas,
          'c²',
          lx,
          ly - 8,
          color: _amber,
          size: math.max(13, u * 0.5),
          weight: FontWeight.w700,
          middle: true,
          opacity: labelAlpha,
        );
        _text(
          canvas,
          '= ${(_c * _c).toStringAsFixed(1)}',
          lx,
          ly + 10,
          color: _amber,
          size: math.max(11, u * 0.4),
          weight: FontWeight.w500,
          middle: true,
          opacity: labelAlpha,
        );
      }
    }

    if (prog > 0.5) {
      _smallRightAngle(canvas, ox, oy + s * u, 1, -1);
      _smallRightAngle(canvas, ox + s * u, oy + s * u, -1, -1);
      _smallRightAngle(canvas, ox + s * u, oy, -1, 1);
      _smallRightAngle(canvas, ox, oy, 1, 1);
    }

    if (prog > 0.8) {
      final alpha = (prog - 0.8) / 0.2;
      _labelEdge(
        canvas,
        Offset(ox, oy + s * u),
        Offset(ox + a * u, oy + s * u),
        'a=${_fmt(a)}',
        _blue,
        14,
        alpha,
      );
      _labelEdge(
        canvas,
        Offset(ox, oy + b * u),
        Offset(ox, oy + s * u),
        'b=${_fmt(b)}',
        _teal,
        -18,
        alpha,
      );
    }
  }

  void _drawArrangement2(
    Canvas canvas,
    double ox,
    double oy,
    double u,
    double s,
    double prog,
  ) {
    _fillTri(
      canvas,
      Offset(ox, oy + a * u),
      Offset(ox + a * u, oy + a * u),
      Offset(ox, oy + s * u),
      prog,
    );
    _fillTri(
      canvas,
      Offset(ox + a * u, oy + a * u),
      Offset(ox + a * u, oy + s * u),
      Offset(ox, oy + s * u),
      prog,
    );
    _fillTri(
      canvas,
      Offset(ox + a * u, oy),
      Offset(ox + s * u, oy),
      Offset(ox + s * u, oy + a * u),
      prog,
    );
    _fillTri(
      canvas,
      Offset(ox + a * u, oy),
      Offset(ox + s * u, oy + a * u),
      Offset(ox + a * u, oy + a * u),
      prog,
    );

    if (prog > 0.2) {
      final alpha = math.min((prog - 0.2) / 0.5, 1.0);
      final rect = Rect.fromLTWH(ox, oy, a * u, a * u);
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFFDCEEFF)
              .withValues(alpha: (alpha * 0.75).clamp(0, 1).toDouble()),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _blue,
      );
      if (alpha > 0.7) {
        final labelAlpha = (alpha - 0.7) / 0.3;
        _text(
          canvas,
          'a²',
          ox + a * u / 2,
          oy + a * u / 2 - 7,
          color: _blue,
          size: math.max(13, u * 0.55),
          weight: FontWeight.w700,
          middle: true,
          opacity: labelAlpha,
        );
        _text(
          canvas,
          '= ${(a * a).toStringAsFixed(0)}',
          ox + a * u / 2,
          oy + a * u / 2 + 9,
          color: _blue,
          size: math.max(11, u * 0.42),
          weight: FontWeight.w500,
          middle: true,
          opacity: labelAlpha,
        );
      }
    }

    if (prog > 0.3) {
      final alpha = math.min((prog - 0.3) / 0.5, 1.0);
      final rect = Rect.fromLTWH(ox + a * u, oy + a * u, b * u, b * u);
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFFD4F5E3)
              .withValues(alpha: (alpha * 0.75).clamp(0, 1).toDouble()),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _teal,
      );
      if (alpha > 0.7) {
        final labelAlpha = (alpha - 0.7) / 0.3;
        _text(
          canvas,
          'b²',
          ox + a * u + b * u / 2,
          oy + a * u + b * u / 2 - 7,
          color: _teal,
          size: math.max(13, u * 0.55),
          weight: FontWeight.w700,
          middle: true,
          opacity: labelAlpha,
        );
        _text(
          canvas,
          '= ${(b * b).toStringAsFixed(0)}',
          ox + a * u + b * u / 2,
          oy + a * u + b * u / 2 + 9,
          color: _teal,
          size: math.max(11, u * 0.42),
          weight: FontWeight.w500,
          middle: true,
          opacity: labelAlpha,
        );
      }
    }

    if (prog > 0.7) {
      final alpha = ((prog - 0.7) / 0.3 * 0.4).clamp(0, 1).toDouble();
      final paint = Paint()
        ..color = const Color(0xFFC0B8A8).withValues(alpha: alpha)
        ..strokeWidth = 1.5;
      _dashedSegment(
        canvas,
        Offset(ox + a * u, oy),
        Offset(ox + a * u, oy + s * u),
        paint,
        dash: 4,
        gap: 3,
      );
      _dashedSegment(
        canvas,
        Offset(ox, oy + a * u),
        Offset(ox + s * u, oy + a * u),
        paint,
        dash: 4,
        gap: 3,
      );
    }

    if (prog > 0.8) {
      final alpha = (prog - 0.8) / 0.2;
      _labelEdge(
        canvas,
        Offset(ox, oy + s * u),
        Offset(ox + a * u, oy + s * u),
        'a=${_fmt(a)}',
        _blue,
        14,
        alpha,
      );
      _labelEdge(
        canvas,
        Offset(ox + a * u, oy + s * u),
        Offset(ox + s * u, oy + s * u),
        'b=${_fmt(b)}',
        _teal,
        14,
        alpha,
      );
      _labelEdge(
        canvas,
        Offset(ox, oy + b * u),
        Offset(ox, oy + s * u),
        'a=${_fmt(a)}',
        _blue,
        -16,
        alpha,
      );
      _labelEdge(
        canvas,
        Offset(ox, oy),
        Offset(ox, oy + b * u),
        'b=${_fmt(b)}',
        _teal,
        -16,
        alpha,
      );
    }
  }

  void _fillTri(Canvas canvas, Offset p1, Offset p2, Offset p3, double alpha) {
    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = _triFill.withValues(
          alpha: (0.28 * alpha * 0.85).clamp(0, 1).toDouble(),
        ),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _triStroke,
    );
  }

  void _smallRightAngle(
    Canvas canvas,
    double x,
    double y,
    double dx,
    double dy,
  ) {
    const sz = 7.0;
    final path = Path()
      ..moveTo(x + dx * sz, y)
      ..lineTo(x + dx * sz, y + dy * sz)
      ..lineTo(x, y + dy * sz);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF9A8060),
    );
  }

  void _labelEdge(
    Canvas canvas,
    Offset p1,
    Offset p2,
    String text,
    Color color,
    double offset,
    double opacity,
  ) {
    final mx = (p1.dx + p2.dx) / 2;
    final my = (p1.dy + p2.dy) / 2;
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    final nx = -dy / len;
    final ny = dx / len;
    _text(
      canvas,
      text,
      mx + nx * offset,
      my + ny * offset,
      color: color,
      size: 11,
      weight: FontWeight.w600,
      middle: true,
      opacity: opacity,
    );
  }

  void _dashedSegment(
    Canvas canvas,
    Offset a0,
    Offset b0,
    Paint paint, {
    double dash = 6,
    double gap = 4,
  }) {
    final dx = b0.dx - a0.dx;
    final dy = b0.dy - a0.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist <= 0) return;
    var t = 0.0;
    while (t < dist) {
      final t2 = math.min(t + dash, dist);
      canvas.drawLine(
        Offset(a0.dx + dx / dist * t, a0.dy + dy / dist * t),
        Offset(a0.dx + dx / dist * t2, a0.dy + dy / dist * t2),
        paint,
      );
      t += dash + gap;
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
    bool bottom = false,
    double opacity = 1,
  }) {
    final alpha = opacity.clamp(0, 1).toDouble();
    if (alpha <= 0) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: alpha),
          fontSize: size,
          fontWeight: weight,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    final dy = middle
        ? y - painter.height / 2
        : bottom
        ? y - painter.height
        : y;
    painter.paint(canvas, Offset(x - painter.width / 2, dy));
  }

  @override
  bool shouldRepaint(covariant _PythagorasPainter oldDelegate) =>
      oldDelegate.a != a ||
      oldDelegate.b != b ||
      oldDelegate.stage != stage ||
      oldDelegate.arrangement != arrangement ||
      oldDelegate.animProgress != animProgress;
}
