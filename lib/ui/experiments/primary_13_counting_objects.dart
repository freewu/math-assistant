import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 数数与数量对应（小学 · 数与运算 · 比较）。
class Primary13CountingObjects extends StatefulWidget {
  const Primary13CountingObjects({super.key});

  @override
  State<Primary13CountingObjects> createState() =>
      _Primary13CountingObjectsState();
}

class _Primary13CountingObjectsState extends State<Primary13CountingObjects> {
  static final _sets = [
    (emoji: '🍎', name: expTr('苹果')),
    (emoji: '🐱', name: expTr('小猫')),
    (emoji: '⭐', name: expTr('星星')),
    (emoji: '🌸', name: expTr('花朵')),
    (emoji: '🐟', name: expTr('小鱼')),
    (emoji: '🍭', name: expTr('糖果')),
    (emoji: '🐶', name: expTr('小狗')),
    (emoji: '🎈', name: expTr('气球')),
  ];
  static final _words = [expTr('零'), expTr('一'), expTr('二'), expTr('三'), expTr('四'), expTr('五'), expTr('六'), expTr('七'), expTr('八'), expTr('九'), expTr('十')];

  final math.Random _rng = math.Random();
  int _setIdx = 0;
  int _total = 5;
  int _counted = 0;
  final Set<int> _countedSet = {};

  void _newSet() {
    setState(() {
      _setIdx = (_setIdx + 1) % _sets.length;
      _total = _rng.nextInt(7) + 3;
      _counted = 0;
      _countedSet.clear();
    });
  }

  void _reset() {
    setState(() {
      _counted = 0;
      _countedSet.clear();
    });
  }

  void _countObj(int i) {
    if (_countedSet.contains(i)) return;
    setState(() {
      _countedSet.add(i);
      _counted++;
    });
  }

  String get _feedback {
    final s = _sets[_setIdx];
    if (_counted == 0) {
      return expTrf('一共有 {0} 个{1}，请从左到右逐个点击，点一个数一个。', [_total, s.name]);
    }
    if (_counted < _total) {
      return expTrf('已经数了 {0} 个{1}，还剩 {2} 个没数。', [_counted, s.name, _total - _counted]);
    }
    return expTrf('数完了！一共有 {0} 个{1}。"{2}"这个数字就代表了这 {3} 个物体——这就是数字与数量的对应。', [_total, s.name, _total, _total]);
  }

  @override
  Widget build(BuildContext context) {
    final s = _sets[_setIdx];
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            children: [
              Text(
                '$_counted',
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _counted == 0 ? expTr('（点击物体开始数）') : expTrf('第 {0} 个', [_words[_counted]]),
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _total; i++)
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _counted
                            ? AppColors.primary
                            : Colors.transparent,
                        border: Border.all(
                          color: i < _counted
                              ? AppColors.primary
                              : AppColors.outline,
                          width: 2,
                        ),
                      ),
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
              Text(
                expTr('点击下面的物体，一个一个数清楚：'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 8.0;
                  final itemW = (constraints.maxWidth - spacing * 4) / 5;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (var i = 0; i < _total; i++)
                        _ObjectButton(
                          emoji: s.emoji,
                          counted: _countedSet.contains(i),
                          width: itemW,
                          onTap: () => _countObj(i),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton(onPressed: _reset, child: Text(expTr('重新数'))),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.warning,
                foregroundColor: Colors.white,
              ),
              onPressed: _newSet,
              child: Text(expTr('换一批')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedback),
      ],
    );
  }
}

class _ObjectButton extends StatelessWidget {
  const _ObjectButton({
    required this.emoji,
    required this.counted,
    required this.width,
    required this.onTap,
  });

  final String emoji;
  final bool counted;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 60,
      child: Material(
        color: counted
            ? AppColors.secondary.withValues(alpha: 0.14)
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: counted ? AppColors.secondary : AppColors.outline,
            width: 3,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 30)),
              if (counted)
                Positioned(
                  top: 2,
                  right: 4,
                  child: Text(
                    '✓',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
