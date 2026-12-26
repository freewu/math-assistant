import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 掷骰子抽球概率模拟器（初中 · 概率 · 模拟）。
class Junior16ProbabilitySimulator extends StatefulWidget {
  const Junior16ProbabilitySimulator({super.key});

  @override
  State<Junior16ProbabilitySimulator> createState() =>
      _Junior16ProbabilitySimulatorState();
}

class _ExpData {
  _ExpData({
    required this.name,
    required this.outcomes,
    required this.probs,
    required this.target,
    required this.targetFn,
    required this.theory,
    this.uniqueOutcomes,
    this.uniqueProbs,
  });

  final String name;
  final List<String> outcomes;
  final List<double> probs;
  final String target;
  final bool Function(String) targetFn;
  final double theory;
  final List<String>? uniqueOutcomes;
  final List<double>? uniqueProbs;

  List<String> get displayOutcomes => uniqueOutcomes ?? outcomes;
  List<double> get displayProbs => uniqueProbs ?? probs;
}

final List<_ExpData> _exps = [
  _ExpData(
    name: expTr('掷骰子'),
    outcomes: const ['1', '2', '3', '4', '5', '6'],
    probs: const [1 / 6, 1 / 6, 1 / 6, 1 / 6, 1 / 6, 1 / 6],
    target: expTr('点数≤3'),
    targetFn: (o) => int.parse(o) <= 3,
    theory: 0.5,
  ),
  _ExpData(
    name: expTr('抽彩球'),
    outcomes: [expTr('红'), expTr('红'), expTr('红'), expTr('白'), expTr('白'), expTr('蓝')],
    probs: const [3 / 6, 1 / 6, 1 / 6, 1 / 6, 1 / 6, 1 / 6],
    target: expTr('红球'),
    targetFn: (o) => o == expTr('红'),
    theory: 3 / 6,
    uniqueOutcomes: [expTr('红'), expTr('白'), expTr('蓝')],
    uniqueProbs: const [3 / 6, 2 / 6, 1 / 6],
  ),
  _ExpData(
    name: expTr('抛硬币'),
    outcomes: [expTr('正'), expTr('反')],
    probs: const [0.5, 0.5],
    target: expTr('正面'),
    targetFn: (o) => o == expTr('正'),
    theory: 0.5,
  ),
  _ExpData(
    name: expTr('抽牌花色'),
    outcomes: const ['♠', '♥', '♦', '♣'],
    probs: const [0.25, 0.25, 0.25, 0.25],
    target: expTr('红色(♥♦)'),
    targetFn: (o) => o == '♥' || o == '♦',
    theory: 0.5,
  ),
];

class _Junior16ProbabilitySimulatorState
    extends State<Junior16ProbabilitySimulator> {
  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _amber = Color(0xFF854F0B);
  static const _ink = Color(0xFF1A1814);

  final math.Random _rng = math.Random();
  int _expIdx = 0;
  Map<String, int> _counts = {};
  int _total = 0;
  List<double> _freqHistory = [];

  _ExpData get _exp => _exps[_expIdx];

  @override
  void initState() {
    super.initState();
    _counts = {for (final o in _exp.displayOutcomes) o: 0};
  }

  void _resetInternal() {
    _counts = {for (final o in _exp.displayOutcomes) o: 0};
    _total = 0;
    _freqHistory = [];
  }

  void _setExp(int i) {
    setState(() {
      _expIdx = i;
      _resetInternal();
    });
  }

  void _reset() {
    setState(_resetInternal);
  }

  String _sample(_ExpData e) {
    final r = _rng.nextDouble();
    var cum = 0.0;
    for (var i = 0; i < e.outcomes.length; i++) {
      cum += e.probs[i];
      if (r < cum) return e.outcomes[i];
    }
    return e.outcomes[e.outcomes.length - 1];
  }

  int _targetCount(_ExpData e) {
    var sum = 0;
    for (final entry in _counts.entries) {
      if (e.targetFn(entry.key)) sum += entry.value;
    }
    return sum;
  }

  void _runN(int n) {
    final e = _exp;
    final step = math.max(1, n ~/ 200);
    final history = [..._freqHistory];
    for (var i = 0; i < n; i++) {
      final o = _sample(e);
      _counts[o] = (_counts[o] ?? 0) + 1;
      _total++;
      final targetCount = _targetCount(e);
      if (i % step == 0 || i == n - 1) {
        history.add(_total > 0 ? targetCount / _total : 0);
      }
    }
    if (history.length > 500) {
      _freqHistory = history.sublist(history.length - 500);
    } else {
      _freqHistory = history;
    }
    setState(() {});
  }

  TextSpan _bold(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  Widget _buildFeedback({
    required int targetCount,
    required double freq,
    required double theory,
    required double diff,
  }) {
    final freqStr = _total > 0 ? '${(freq * 100).toStringAsFixed(2)}%' : '—';
    final diffStr = _total > 0
        ? expTrf('偏差 = {0}%。', [(diff * 100).toStringAsFixed(2)])
        : expTr('尚未开始实验。');
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 14, height: 1.7, color: _ink),
        children: [
          TextSpan(
            text:
                expTrf('目标事件"{0}"，理论概率 = {1}%。\n当前 {2} 次实验，频率 = ', [_exp.target, (theory * 100).toStringAsFixed(1), _total]),
          ),
          _bold(freqStr),
          TextSpan(text: '，$diffStr\n'),
          _bold(expTr('频率稳定性：')),
          TextSpan(text: expTr('实验次数越多，频率越接近理论概率——这是概率的统计定义基础。\n')),
          TextSpan(
            text: _total >= 100
                ? expTr('次数已足够多，频率开始稳定。继续增加看收敛效果。')
                : expTr('建议先掷100次，再掷1000次，对比频率的稳定性。'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = _exp;
    final theory = e.theory;
    final targetCount = _targetCount(e);
    final freq = _total > 0 ? targetCount / _total : 0.0;
    final diff = (freq - theory).abs();
    final historyView = List<double>.unmodifiable(_freqHistory);
    final countsView = Map<String, int>.unmodifiable(_counts);

    return ExperimentLayout(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final cols = math.max(1, math.min(4, ((w + 6) / 106).floor()));
            final labels = [
              expTr('🎲 掷骰子（1~6）'),
              expTr('🔴 抽彩球（红白蓝）'),
              expTr('🪙 抛硬币（正反）'),
              expTr('🃏 抽牌（花色）'),
            ];
            final rows = <Widget>[];
            for (var start = 0; start < 4; start += cols) {
              final end = math.min(start + cols, 4);
              rows.add(
                Row(
                  children: [
                    for (var i = start; i < end; i++) ...[
                      if (i > start) const SizedBox(width: 6),
                      Expanded(
                        child: _ModeBtn(
                          label: labels[i],
                          active: _expIdx == i,
                          onTap: () => _setExp(i),
                        ),
                      ),
                    ],
                  ],
                ),
              );
              if (end < 4) rows.add(const SizedBox(height: 6));
            }
            return Column(children: rows);
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatBox(label: expTr('总次数'), value: '$_total', color: _blue),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatBox(
                label: expTr('目标事件'),
                value: '$targetCount',
                color: _teal,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatBox(
                label: expTr('实验频率'),
                value: _total > 0 ? '${(freq * 100).toStringAsFixed(1)}%' : '—',
                color: _amber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatBox(
                label: expTr('理论概率'),
                value: '${(theory * 100).toStringAsFixed(1)}%',
                color: _ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 300,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE4E2DA)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: CustomPaint(
              painter: _ProbabilityPainter(
                expIdx: _expIdx,
                total: _total,
                counts: countsView,
                freqHistory: historyView,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in [1, 10, 100, 1000])
              _ActionButton(
                label: expTrf('掷 {0} 次', [n]),
                outline: false,
                onTap: () => _runN(n),
              ),
            _ActionButton(label: expTr('重置'), outline: true, onTap: _reset),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color(0xFFE1F5EE),
            borderRadius: BorderRadius.all(Radius.circular(8)),
            border: Border(left: BorderSide(color: _teal, width: 4)),
          ),
          child: _buildFeedback(
            targetCount: targetCount,
            freq: freq,
            theory: theory,
            diff: diff,
          ),
        ),
      ],
    );
  }
}

class _ModeBtn extends StatelessWidget {
  const _ModeBtn({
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
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF0F6E56) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? const Color(0xFF0F6E56) : const Color(0xFFE4E2DA),
            width: 2,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: active ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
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
                fontSize: 18,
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
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.outline,
    required this.onTap,
  });

  final String label;
  final bool outline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: outline ? AppColors.surface : const Color(0xFF2A5C8F),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF2A5C8F), width: 2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: outline ? const Color(0xFF2A5C8F) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ProbabilityPainter extends CustomPainter {
  const _ProbabilityPainter({
    required this.expIdx,
    required this.total,
    required this.counts,
    required this.freqHistory,
  });

  final int expIdx;
  final int total;
  final Map<String, int> counts;
  final List<double> freqHistory;

  static const _blue = Color(0xFF2A5C8F);
  static const _amberD = Color(0xFFC47A0E);
  static const _ink2 = Color(0xFF6B6860);
  static const _ink3 = Color(0xFFA8A69F);
  static const _border = Color(0xFFE4E2DA);
  static const _outcomeColors = [
    Color(0xFF2A5C8F),
    Color(0xFF0F6E56),
    Color(0xFF854F0B),
    Color(0xFF7B3F9E),
    Color(0xFFB84040),
    Color(0xFF0A7A8A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const h = 300.0;
    final w = size.width;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final e = _exps[expIdx];
    final outs = e.displayOutcomes;
    final probs = e.displayProbs;
    final theory = e.theory;

    final divX = w * 0.45;
    const marginLeft = 12.0;
    const marginRight = 12.0;
    const marginTop = 24.0;
    const marginBottom = 36.0;
    final barW = divX - marginLeft - marginRight;
    final lineW = w - divX - marginRight;

    final n = outs.length;
    final bw = barW / (n * 1.4);
    final maxProb = probs.reduce(math.max) * 1.2;
    const barH = h - marginTop - marginBottom;
    double bToY(double p) => marginTop + (1 - p / maxProb) * barH;

    for (var i = 0; i < n; i++) {
      final x = marginLeft + (i + 0.2) * barW / n;
      final theoryY = bToY(probs[i]);
      final color = _outcomeColors[i % _outcomeColors.length];
      final bottom = marginTop + barH;
      canvas.drawRect(
        Rect.fromLTRB(x, theoryY, x + bw, bottom),
        Paint()..color = color.withValues(alpha: 0x22 / 255),
      );
      final strokePaint = Paint()
        ..color = color
        ..strokeWidth = 1.5;
      _dashedLine(
        canvas,
        Offset(x, theoryY),
        Offset(x + bw, theoryY),
        strokePaint,
        3,
        2,
      );
      _dashedLine(
        canvas,
        Offset(x + bw, theoryY),
        Offset(x + bw, bottom),
        strokePaint,
        3,
        2,
      );
      _dashedLine(
        canvas,
        Offset(x + bw, bottom),
        Offset(x, bottom),
        strokePaint,
        3,
        2,
      );
      _dashedLine(
        canvas,
        Offset(x, bottom),
        Offset(x, theoryY),
        strokePaint,
        3,
        2,
      );
    }

    for (var i = 0; i < n; i++) {
      final x = marginLeft + (i + 0.2) * barW / n;
      final cnt = counts[outs[i]] ?? 0;
      final freq = total > 0 ? cnt / total : 0.0;
      final fy = bToY(freq);
      final color = _outcomeColors[i % _outcomeColors.length];
      final bottom = marginTop + barH;
      canvas.drawRect(
        Rect.fromLTRB(x, fy, x + bw, bottom),
        Paint()..color = color,
      );
      if (freq > 0.02) {
        _text(
          canvas,
          '${(freq * 100).toStringAsFixed(0)}%',
          x + bw / 2,
          bottom - 2,
          color: Colors.white,
          size: 12,
          weight: FontWeight.w700,
          align: TextAlign.center,
          baseline: 'bottom',
        );
      }
      _text(
        canvas,
        outs[i],
        x + bw / 2,
        bottom + 4,
        color: color,
        size: 13,
        align: TextAlign.center,
        baseline: 'top',
      );
    }

    final axisPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(marginLeft, marginTop + barH),
      Offset(divX - 4, marginTop + barH),
      axisPaint,
    );
    _text(
      canvas,
      expTr('各结果频率（实际 vs 理论）'),
      marginLeft + barW / 2,
      marginTop - 18,
      color: _ink2,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'top',
    );

    final lx = divX + 8;
    final lw = lineW - 8;
    const lh = h - marginTop - marginBottom;
    final gridPaint = Paint()
      ..color = _border
      ..strokeWidth = 0.5;
    for (var i = 0; i <= 5; i++) {
      final y = marginTop + i * (lh / 5);
      canvas.drawLine(Offset(lx, y), Offset(lx + lw, y), gridPaint);
      _text(
        canvas,
        '${(5 - i) * 20}%',
        lx + 2,
        y,
        color: _ink3,
        size: 10,
        align: TextAlign.left,
        baseline: 'middle',
      );
    }

    final ty = marginTop + lh * (1 - theory);
    final theoryPaint = Paint()
      ..color = _ink2
      ..strokeWidth = 1.5;
    _dashedLine(canvas, Offset(lx, ty), Offset(lx + lw, ty), theoryPaint, 6, 4);
    _text(
      canvas,
      expTrf('理论{0}%', [(theory * 100).toStringAsFixed(0)]),
      lx + lw,
      ty - 10,
      color: _ink2,
      size: 11,
      align: TextAlign.right,
      baseline: 'middle',
    );

    if (freqHistory.length > 1) {
      final path = Path();
      for (var i = 0; i < freqHistory.length; i++) {
        final x = lx + (i / (freqHistory.length - 1)) * lw;
        final y = marginTop + lh * (1 - freqHistory[i]);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _blue,
      );
      final lastF = freqHistory.last;
      canvas.drawCircle(
        Offset(lx + lw, marginTop + lh * (1 - lastF)),
        5,
        Paint()..color = _amberD,
      );
    }

    _text(
      canvas,
      expTrf('"{0}"频率变化', [e.target]),
      lx + lw / 2,
      marginTop - 18,
      color: _blue,
      size: 11,
      weight: FontWeight.w700,
      align: TextAlign.center,
      baseline: 'top',
    );
    _text(
      canvas,
      expTr('次数增加→'),
      lx + lw / 2,
      marginTop + lh + 4,
      color: _ink3,
      size: 10,
      align: TextAlign.center,
      baseline: 'top',
    );
  }

  void _dashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint,
    double dash,
    double gap,
  ) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len <= 0) return;
    var t = 0.0;
    while (t < len) {
      final t2 = math.min(t + dash, len);
      canvas.drawLine(
        Offset(p1.dx + dx / len * t, p1.dy + dy / len * t),
        Offset(p1.dx + dx / len * t2, p1.dy + dy / len * t2),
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
  bool shouldRepaint(covariant _ProbabilityPainter oldDelegate) =>
      oldDelegate.expIdx != expIdx ||
      oldDelegate.total != total ||
      !identical(oldDelegate.counts, counts) ||
      !identical(oldDelegate.freqHistory, freqHistory);
}
