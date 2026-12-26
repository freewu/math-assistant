import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 一次函数滑杆实验室（初中 · 函数 · 变换）。
class Junior01LinearFunctionSlider extends StatefulWidget {
  const Junior01LinearFunctionSlider({super.key});

  @override
  State<Junior01LinearFunctionSlider> createState() =>
      _Junior01LinearFunctionSliderState();
}

class _Junior01LinearFunctionSliderState
    extends State<Junior01LinearFunctionSlider> {
  static final _initialFeedback = expTr('拖动左侧的 k 滑杆，观察直线如何旋转；拖动 b 滑杆，观察直线如何平移。');
  static const _challenges = <(double, double)>[
    (1, 2),
    (2, -1),
    (-1, 3),
    (0.5, -2),
    (-2, 0),
    (1.5, 1),
    (-0.5, 2),
    (2, 3),
    (-1, -2),
    (3, 0),
  ];

  final math.Random _rng = math.Random();

  double _k = 1;
  double _b = 0;
  String _mode = 'explore';
  double _challengeK = 0;
  double _challengeB = 0;
  bool _challengeSuccess = false;
  double _prevK = 1;
  double _prevB = 0;
  String _feedback = _initialFeedback;

  double? get _xIntercept => _k == 0 ? null : -_b / _k;

  static bool _isInt(double v) => v == v.roundToDouble();

  static String _fmtIntOr1(double v) =>
      _isInt(v) ? '${v.toInt()}' : v.toStringAsFixed(1);

  static String _fmtNum(double v) => _isInt(v) ? '${v.toInt()}' : v.toString();

  void _updateConceptFeedback() {
    final kChanged = (_k - _prevK).abs() > 0.05;
    final bChanged = (_b - _prevB).abs() > 0.05;
    if (kChanged) {
      if (_k > 0) {
        _feedback = expTrf('k = {0} > 0：直线从左下延伸到右上，x 越大，y 越大。', [_k.toStringAsFixed(1)]);
      } else if (_k < 0) {
        _feedback = expTrf('k = {0} < 0：直线从左上延伸到右下，x 越大，y 越小。', [_k.toStringAsFixed(1)]);
      } else {
        _feedback = expTr('k = 0：斜率为零，直线变成水平线——y 值不再随 x 变化。');
      }
    } else if (bChanged) {
      if (_b > 0) {
        _feedback = expTrf('b = {0} > 0：直线整体上移，纵截距在 y 轴正半轴。', [_b.toStringAsFixed(1)]);
      } else if (_b < 0) {
        _feedback = expTrf('b = {0} < 0：直线整体下移，纵截距在 y 轴负半轴。', [_b.toStringAsFixed(1)]);
      } else {
        _feedback = expTr('b = 0：直线过原点，纵截距为 0。');
      }
    }
    _prevK = _k;
    _prevB = _b;
  }

  void _onKChanged(double v) {
    setState(() {
      _k = (v * 10).round() / 10;
      _updateConceptFeedback();
    });
  }

  void _onBChanged(double v) {
    setState(() {
      _b = (v * 2).round() / 2;
      _updateConceptFeedback();
    });
  }

  void _setMode(String m) {
    setState(() {
      _mode = m;
      if (m == 'challenge') _newChallengeInternal();
    });
  }

  void _newChallenge() {
    setState(_newChallengeInternal);
  }

  void _newChallengeInternal() {
    final pick = _challenges[_rng.nextInt(_challenges.length)];
    _challengeK = pick.$1;
    _challengeB = pick.$2;
    _challengeSuccess = false;
  }

  void _checkChallenge() {
    setState(() {
      final kMatch = (_k - _challengeK).abs() < 0.2;
      final bMatch = (_b - _challengeB).abs() < 0.3;
      if (kMatch && bMatch) {
        _challengeSuccess = true;
        final kb = _fmtNum(_challengeK);
        final bb = _fmtNum(_challengeB);
        _feedback =
            expTrf('🎉 完全匹配！目标直线是 y = {0}x {1}。\n你调对了斜率 k = {2}，截距 b = {3}。', [kb, _challengeB >= 0 ? '+ $bb' : bb, kb, bb]);
      } else {
        _challengeSuccess = false;
        if (!kMatch && !bMatch) {
          _feedback = expTr('斜率和截距都需要调整。');
        } else if (!kMatch) {
          _feedback = expTr('斜率 k 还需要调整，注意直线的倾斜方向。');
        } else {
          _feedback = expTr('截距 b 还需要调整，注意直线与 y 轴的交点。');
        }
      }
    });
  }

  void _resetAll() {
    setState(() {
      _k = 1;
      _b = 0;
      _mode = 'explore';
      _challengeSuccess = false;
      _feedback = _initialFeedback;
      _updateConceptFeedback();
    });
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2A5C8F);
    const blueDark = Color(0xFF1A4A7C);
    const green = Color(0xFF0F6E56);
    const greenDark = Color(0xFF0A5040);
    const orange = Color(0xFFC87820);
    const orangeDark = Color(0xFF9A5810);
    const orangeLight = Color(0xFFFAEEDA);
    const purple = Color(0xFF6B3FB8);
    const purpleLight = Color(0xFFF0E8FB);

    final xi = _xIntercept;
    final kpY = '(0, ${_fmtIntOr1(_b)})';
    final kpX = xi == null
        ? expTr('无零点（k=0）')
        : 'x = ${_isInt(xi) ? '${xi.toInt()}' : xi.toStringAsFixed(2)}';
    final kpMono = _k > 0
        ? expTr('k > 0，单调递增')
        : _k < 0
        ? expTr('k < 0，单调递减')
        : expTr('k = 0，水平线（常数函数）');

    final String slopeExplain;
    final String slopeExtra;
    if (_k == 0) {
      slopeExplain = expTrf('k = 0：直线水平，y 值恒为 {0}，x 怎么变 y 都不变。', [_b.toStringAsFixed(1)]);
      slopeExtra = '';
    } else {
      final absK = _k.abs().toStringAsFixed(1);
      final dir = _k > 0 ? expTr('增大') : expTr('减小');
      final side = _k > 0 ? expTr('向右上') : expTr('向右下');
      slopeExplain =
          expTrf('k = {0}：x 每增加 1，y 就{1} {2}。\n直线走向：{3}方向。', [_k.toStringAsFixed(1), dir, absK, side]);
      if (_k.abs() > 2) {
        slopeExtra = expTr('斜率绝对值较大，直线较陡。');
      } else if (_k.abs() < 0.5) {
        slopeExtra = expTr('斜率绝对值较小，直线较平。');
      } else {
        slopeExtra = '';
      }
    }

    final challengeHint =
        expTrf('找到一条直线，使它与目标线重合。\n提示：目标线过 (0, {0}) 点。', [_fmtNum(_challengeB)]);

    final headerSpans = <InlineSpan>[];
    if (_k == 0) {
      headerSpans.addAll([
        const TextSpan(text: 'y = '),
        TextSpan(
          text: _b.toStringAsFixed(1),
          style: const TextStyle(color: greenDark),
        ),
      ]);
    } else if (_b == 0) {
      headerSpans.addAll([
        const TextSpan(text: 'y = '),
        TextSpan(
          text: _k.toStringAsFixed(1),
          style: const TextStyle(color: blueDark),
        ),
        const TextSpan(text: 'x'),
      ]);
    } else {
      headerSpans.addAll([
        const TextSpan(text: 'y = '),
        TextSpan(
          text: _k.toStringAsFixed(1),
          style: const TextStyle(color: blueDark),
        ),
        const TextSpan(text: 'x '),
        if (_b >= 0) const TextSpan(text: '＋'),
        TextSpan(
          text: _b.toStringAsFixed(1),
          style: const TextStyle(color: greenDark),
        ),
      ]);
    }

    final xVals = [-3, -2, -1, 0, 1, 2, 3];

    return ExperimentLayout(
      children: [
        Center(
          child: Text.rich(
            TextSpan(children: headerSpans),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CardTitle(expTr('参数调节')),
              _ParamBlock(
                name: 'k',
                meaning: expTr('斜率'),
                value: _k.toStringAsFixed(1),
                nameColor: blue,
                valueColor: blueDark,
                slider: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: blue,
                    inactiveTrackColor: AppColors.outline,
                    thumbColor: AppColors.surface,
                    overlayColor: blue.withValues(alpha: 0.16),
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 10,
                      elevation: 1,
                    ),
                  ),
                  child: Slider(
                    value: _k,
                    min: -3,
                    max: 3,
                    divisions: 60,
                    onChanged: _onKChanged,
                  ),
                ),
                range: const ['−3', '0', '+3'],
              ),
              const SizedBox(height: 14),
              _ParamBlock(
                name: 'b',
                meaning: expTr('纵截距'),
                value: _b.toStringAsFixed(1),
                nameColor: green,
                valueColor: greenDark,
                slider: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: green,
                    inactiveTrackColor: AppColors.outline,
                    thumbColor: AppColors.surface,
                    overlayColor: green.withValues(alpha: 0.16),
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 10,
                      elevation: 1,
                    ),
                  ),
                  child: Slider(
                    value: _b,
                    min: -5,
                    max: 5,
                    divisions: 20,
                    onChanged: _onBChanged,
                  ),
                ),
                range: const ['−5', '0', '+5'],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CardTitle(expTr('关键点')),
              _KeypointRow(label: expTr('纵截距（x=0）'), value: kpY, color: greenDark),
              _KeypointRow(label: expTr('零点（y=0）'), value: kpX, color: purple),
              _KeypointRow(label: expTr('单调性'), value: kpMono, color: blueDark),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CardTitle(expTr('模式')),
              Row(
                children: [
                  Expanded(
                    child: _ModeTab(
                      label: expTr('自由探索'),
                      active: _mode == 'explore',
                      onTap: () => _setMode('explore'),
                      activeColor: orange,
                      activeBg: orangeLight,
                      activeText: orangeDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _ModeTab(
                      label: expTr('挑战模式'),
                      active: _mode == 'challenge',
                      onTap: () => _setMode('challenge'),
                      activeColor: orange,
                      activeBg: orangeLight,
                      activeText: orangeDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_mode == 'challenge') ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CardTitle(expTr('挑战：匹配目标直线')),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: orange,
                      style: BorderStyle.solid,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    challengeHint,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _checkChallenge,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _challengeSuccess
                              ? const Color(0xFFD4F5E3)
                              : AppColors.surface,
                          side: BorderSide(
                            color: _challengeSuccess
                                ? green
                                : AppColors.outline,
                            width: 1.5,
                          ),
                          foregroundColor: _challengeSuccess
                              ? greenDark
                              : AppColors.textSecondary,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: Text(expTr('验证匹配')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _newChallenge,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: AppColors.outline,
                            width: 1.5,
                          ),
                          foregroundColor: AppColors.textSecondary,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: Text(expTr('新题目')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _resetAll,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 10),
            side: BorderSide(color: AppColors.outline, width: 1.5),
            foregroundColor: AppColors.textSecondary,
            textStyle: const TextStyle(fontSize: 12),
          ),
          child: Text(expTr('↺ 重置为默认值')),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final side = math.max(
                  200.0,
                  math.min(constraints.maxWidth, 420.0),
                );
                return Center(
                  child: SizedBox(
                    width: side,
                    height: side,
                    child: CustomPaint(
                      painter: _LinearGraphPainter(
                        k: _k,
                        b: _b,
                        mode: _mode,
                        challengeK: _challengeK,
                        challengeB: _challengeB,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedback),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _CardTitle(expTr('数值表')),
                  const SizedBox(width: 6),
                  Text(
                    'y = kx + b',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.outline),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.outline,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Center(
                              child: Text(
                                'x',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                'y',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: orangeDark,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (var i = 0; i < xVals.length; i++)
                      Builder(
                        builder: (context) {
                          final x = xVals[i];
                          final y = _k * x + _b;
                          final isZero = xi != null && (x - xi).abs() < 0.01;
                          final bg = isZero ? purpleLight : Colors.transparent;
                          final yText = _isInt(y)
                              ? '${y.toInt()}'
                              : y.toStringAsFixed(1);
                          return Container(
                            key: ValueKey('linear-table-row-$x'),
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            decoration: BoxDecoration(
                              color: bg,
                              border: Border(
                                bottom: BorderSide(
                                  color: i == xVals.length - 1
                                      ? Colors.transparent
                                      : AppColors.outline,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      '$x',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isZero
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color: isZero
                                            ? purple
                                            : AppColors.textSecondary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      yText,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isZero ? purple : orangeDark,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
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
              _CardTitle(expTr('斜率含义')),
              Text(
                slopeExtra.isEmpty
                    ? slopeExplain
                    : '$slopeExplain\n$slopeExtra',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.7,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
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
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _ParamBlock extends StatelessWidget {
  const _ParamBlock({
    required this.name,
    required this.meaning,
    required this.value,
    required this.nameColor,
    required this.valueColor,
    required this.slider,
    required this.range,
  });

  final String name;
  final String meaning;
  final String value;
  final Color nameColor;
  final Color valueColor;
  final Widget slider;
  final List<String> range;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: nameColor,
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                meaning,
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: valueColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        slider,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final r in range)
              Text(
                r,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _KeypointRow extends StatelessWidget {
  const _KeypointRow({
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
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.outline, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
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

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.active,
    required this.onTap,
    required this.activeColor,
    required this.activeBg,
    required this.activeText,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;
  final Color activeBg;
  final Color activeText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? activeBg : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? activeColor : AppColors.outline,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: active ? activeText : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _LinearGraphPainter extends CustomPainter {
  const _LinearGraphPainter({
    required this.k,
    required this.b,
    required this.mode,
    required this.challengeK,
    required this.challengeB,
  });

  final double k;
  final double b;
  final String mode;
  final double challengeK;
  final double challengeB;

  static const _gridRange = 6.0;
  static const _orange = Color(0xFFC87820);
  static const _green = Color(0xFF0F6E56);
  static const _purple = Color(0xFF6B3FB8);
  static const _axis = Color(0xFF4A4640);
  static const _tick = Color(0xFFA8A49C);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final w = size.width;
    final h = size.height;
    final pad = 36.0;
    final gridW = w - pad * 2;
    final gridH = h - pad * 2;
    final unit = math.min(gridW / (_gridRange * 2), gridH / (_gridRange * 2));
    final ox = w / 2;
    final oy = h / 2;

    Offset toCanvas(double x, double y) => Offset(ox + x * unit, oy - y * unit);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFAFAF8),
    );

    final gridPaint = Paint()
      ..color = const Color(0xFFEDE9E0)
      ..strokeWidth = 1;
    for (var v = -_gridRange.toInt(); v <= _gridRange.toInt(); v++) {
      final xc = ox + v * unit;
      final yc = oy - v * unit;
      canvas.drawLine(Offset(xc, 0), Offset(xc, h), gridPaint);
      canvas.drawLine(Offset(0, yc), Offset(w, yc), gridPaint);
    }

    if (mode == 'challenge') {
      _drawLine(
        canvas,
        challengeK,
        challengeB,
        const Color(0xFFB0A89A),
        2,
        const [8, 5],
        toCanvas,
        unit,
        w,
      );
    }

    final axisPaint = Paint()
      ..color = _axis
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, oy), Offset(w, oy), axisPaint);
    canvas.drawLine(Offset(ox, 0), Offset(ox, h), axisPaint);

    final arrowPaint = Paint()..color = _axis;
    final rightArrow = Path()
      ..moveTo(w - 2, oy)
      ..lineTo(w - 10, oy - 5)
      ..lineTo(w - 10, oy + 5)
      ..close();
    canvas.drawPath(rightArrow, arrowPaint);
    final upArrow = Path()
      ..moveTo(ox, 2)
      ..lineTo(ox - 5, 10)
      ..lineTo(ox + 5, 10)
      ..close();
    canvas.drawPath(upArrow, arrowPaint);

    for (var v = -_gridRange.toInt(); v <= _gridRange.toInt(); v++) {
      if (v == 0) continue;
      final xc = ox + v * unit;
      _text(
        canvas,
        '$v',
        xc,
        oy + 4,
        color: _tick,
        size: 10,
        align: TextAlign.center,
      );
    }
    for (var v = -_gridRange.toInt(); v <= _gridRange.toInt(); v++) {
      if (v == 0) continue;
      final yc = oy - v * unit;
      _text(
        canvas,
        '$v',
        ox - 5,
        yc,
        color: _tick,
        size: 10,
        align: TextAlign.right,
        middle: true,
      );
    }
    _text(canvas, 'x', w - 18, oy + 4, color: _tick, size: 10);
    _text(
      canvas,
      'y',
      ox + 5,
      2,
      color: _tick,
      size: 10,
      align: TextAlign.left,
    );
    _text(canvas, 'O', ox - 10, oy + 10, color: _tick, size: 10, middle: true);

    _drawLine(canvas, k, b, _orange, 2.5, const [], toCanvas, unit, w);

    final yInt = toCanvas(0, b);
    _drawPoint(canvas, yInt, _green);
    if (k != 0) {
      final xi = -b / k;
      if (xi.abs() <= _gridRange + 0.5) {
        _drawPoint(canvas, toCanvas(xi, 0), _purple);
      }
    }
  }

  void _drawLine(
    Canvas canvas,
    double kv,
    double bv,
    Color color,
    double width,
    List<double> dash,
    Offset Function(double x, double y) toCanvas,
    double unit,
    double w,
  ) {
    final halfW = w / 2 + 20;
    final x1 = -halfW / unit;
    final x2 = halfW / unit;
    final y1 = kv * x1 + bv;
    final y2 = kv * x2 + bv;
    final p1 = toCanvas(x1, y1);
    final p2 = toCanvas(x2, y2);
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    if (dash.isEmpty) {
      canvas.drawLine(p1, p2, paint);
    } else {
      final total = (p2 - p1).distance;
      if (total == 0) return;
      final dir = (p2 - p1) / total;
      var dist = 0.0;
      var i = 0;
      while (dist < total) {
        final seg = dash[i % dash.length];
        final end = math.min(dist + seg, total);
        if (i.isEven) {
          canvas.drawLine(p1 + dir * dist, p1 + dir * end, paint);
        }
        dist = end;
        i++;
      }
    }
  }

  void _drawPoint(Canvas canvas, Offset p, Color color) {
    canvas.drawCircle(p, 7, Paint()..color = color);
    canvas.drawCircle(
      p,
      7,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    TextAlign align = TextAlign.center,
    bool middle = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w500,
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
  bool shouldRepaint(covariant _LinearGraphPainter oldDelegate) {
    return oldDelegate.k != k ||
        oldDelegate.b != b ||
        oldDelegate.mode != mode ||
        oldDelegate.challengeK != challengeK ||
        oldDelegate.challengeB != challengeB;
  }
}
