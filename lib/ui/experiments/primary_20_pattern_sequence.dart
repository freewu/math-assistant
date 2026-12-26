import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 规律接龙（小学 · 规律 · 比较）。
class Primary20PatternSequence extends StatefulWidget {
  const Primary20PatternSequence({super.key});

  @override
  State<Primary20PatternSequence> createState() =>
      _Primary20PatternSequenceState();
}

class _Primary20PatternSequenceState extends State<Primary20PatternSequence> {
  static final _questions = [
    (
      seq: <Object>[2, 4, 6, 8, '?'],
      answer: 10,
      rule: expTr('等差数列，每次 +2'),
      type: 'arithmetic',
      d: 2,
      r: 0.0,
      choices: [8, 10, 12, 11],
    ),
    (
      seq: <Object>[1, 3, 9, 27, '?'],
      answer: 81,
      rule: expTr('等比数列，每次 ×3'),
      type: 'geometric',
      d: 0,
      r: 3.0,
      choices: [54, 81, 90, 72],
    ),
    (
      seq: <Object>[1, 1, 2, 3, 5, '?'],
      answer: 8,
      rule: expTr('斐波那契数列：前两项之和'),
      type: 'fib',
      d: 0,
      r: 0.0,
      choices: [7, 8, 9, 10],
    ),
    (
      seq: <Object>[100, 90, 80, 70, '?'],
      answer: 60,
      rule: expTr('等差数列，每次 −10'),
      type: 'arithmetic',
      d: -10,
      r: 0.0,
      choices: [55, 65, 60, 50],
    ),
    (
      seq: <Object>[2, 4, 8, 16, '?'],
      answer: 32,
      rule: expTr('等比数列，每次 ×2'),
      type: 'geometric',
      d: 0,
      r: 2.0,
      choices: [24, 28, 32, 36],
    ),
    (
      seq: <Object>[5, 10, 15, 20, '?'],
      answer: 25,
      rule: expTr('等差数列，每次 +5（5的倍数）'),
      type: 'arithmetic',
      d: 5,
      r: 0.0,
      choices: [22, 24, 25, 30],
    ),
    (
      seq: <Object>[81, 27, 9, 3, '?'],
      answer: 1,
      rule: expTr('等比数列，每次 ÷3'),
      type: 'geometric',
      d: 0,
      r: 1 / 3,
      choices: [0, 1, 2, 3],
    ),
    (
      seq: <Object>[3, 6, 11, 18, '?'],
      answer: 27,
      rule: expTr('差递增：+3,+5,+7,+9'),
      type: 'quad',
      d: 0,
      r: 0.0,
      choices: [25, 26, 27, 29],
    ),
  ];

  final math.Random _rng = math.Random();
  int _currentQ = 0;
  int _score = 0;
  bool _answered = false;
  bool _finished = false;
  int? _selected;
  bool? _correct;
  List<int> _choices = [];

  @override
  void initState() {
    super.initState();
    _renderQ(0);
  }

  void _renderQ(int index) {
    final q = _questions[index];
    final shuffled = List.of(q.choices)..shuffle(_rng);
    _currentQ = index;
    _answered = false;
    _selected = null;
    _correct = null;
    _choices = shuffled;
  }

  void _choose(int val) {
    if (_answered) return;
    final q = _questions[_currentQ];
    setState(() {
      _answered = true;
      _selected = val;
      _correct = val == q.answer;
      if (_correct!) _score++;
    });
  }

  void _nextQ() {
    final next = _currentQ + 1;
    if (next >= _questions.length) {
      setState(() => _finished = true);
    } else {
      setState(() => _renderQ(next));
    }
  }

  String _formatR(double r) => r == r.roundToDouble() ? '${r.round()}' : '$r';

  String _feedback(bool correct, q) {
    final buffer = StringBuffer(correct ? expTr('✓ 答对了！') : expTrf('答案是 {0}。', [q.answer]));
    buffer.write(expTrf('\n规律：{0}。', [q.rule]));
    if (q.type == 'arithmetic') {
      buffer.write(expTrf('\n等差数列：相邻两项的差固定为 {0}，这叫"公差"。', [q.d]));
    } else if (q.type == 'geometric') {
      buffer.write(expTrf('\n等比数列：相邻两项的比固定为 {0}，这叫"公比"。', [_formatR(q.r)]));
    } else if (q.type == 'fib') {
      buffer.write(expTr('\n斐波那契数列：每一项 = 前两项之和。1,1,2,3,5,8,13...自然界中经常出现！'));
    } else {
      buffer.write(expTr('\n差不固定，但差的差是固定的（等差的等差），这是"二阶等差"。'));
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_currentQ];
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                expTrf('第 {0} / {1} 题', [_finished ? _questions.length : _currentQ + 1, _questions.length]),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: expTr('得分：'),
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextSpan(
                      text: '$_score',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_finished)
          ExperimentPanel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Center(
              child: Text(
                expTrf('🎉 全部完成！你答对了 {0}/{1} 题。', [_score, _questions.length]),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ),
          )
        else ...[
          ExperimentPanel(
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < q.seq.length; i++) ...[
                      if (i > 0)
                        Text(
                          '→',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      _SeqItem(
                        value: q.seq[i].toString(),
                        isBlank: q.seq[i] == '?',
                        answered: _answered,
                        answer: q.answer,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final v in _choices)
                      _ChoiceButton(
                        value: v,
                        answered: _answered,
                        selected: _selected,
                        answer: q.answer,
                        onTap: () => _choose(v),
                      ),
                  ],
                ),
                if (_answered) ...[
                  const SizedBox(height: 14),
                  Text(
                    expTrf('规律：{0}', [q.rule]),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_answered) ...[
            const SizedBox(height: 12),
            ExperimentFeedbackCard(text: _feedback(_correct ?? false, q)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _nextQ,
                child: Text(
                  _currentQ == _questions.length - 1 ? expTr('完成！查看成绩 🎉') : expTr('下一题 →'),
                ),
              ),
            ),
          ],
        ],
        if (_finished) ...[
          const SizedBox(height: 12),
          ExperimentFeedbackCard(
            text:
                expTr('规律是数学中最基础的思维之一。等差数列的差是常数，等比数列的比是常数——这两种规律在初高中数学中非常重要。'),
          ),
        ],
      ],
    );
  }
}

class _SeqItem extends StatelessWidget {
  const _SeqItem({
    required this.value,
    required this.isBlank,
    required this.answered,
    required this.answer,
  });

  final String value;
  final bool isBlank;
  final bool answered;
  final int answer;

  @override
  Widget build(BuildContext context) {
    final showCorrect = isBlank && answered;
    final text = showCorrect ? '$answer' : value;
    final isQuestion = isBlank && !answered;
    final bg = showCorrect
        ? AppColors.secondary.withValues(alpha: 0.14)
        : AppColors.surface;
    final border = showCorrect
        ? AppColors.secondary
        : (isQuestion ? AppColors.primary : AppColors.outline);
    final fg = showCorrect
        ? AppColors.secondary
        : (isQuestion ? AppColors.primary : AppColors.textPrimary);
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 2),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: fg,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.value,
    required this.answered,
    required this.selected,
    required this.answer,
    required this.onTap,
  });

  final int value;
  final bool answered;
  final int? selected;
  final int answer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.surface;
    Color border = AppColors.outline;
    Color fg = AppColors.textPrimary;
    if (answered) {
      if (value == answer) {
        bg = AppColors.secondary;
        border = AppColors.secondary;
        fg = Colors.white;
      } else if (value == selected) {
        bg = const Color(0xFFC0392B);
        border = const Color(0xFFC0392B);
        fg = Colors.white;
      }
    }
    return InkWell(
      onTap: answered ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minWidth: 68),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border, width: 2),
        ),
        child: Text(
          '$value',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: answered && value != answer && value != selected
                ? AppColors.textSecondary
                : fg,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
