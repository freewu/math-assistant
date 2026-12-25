import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 原生 Dart 实验的通用页面骨架：居中、限宽、可滚动。
class ExperimentLayout extends StatelessWidget {
  const ExperimentLayout({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: children,
        ),
      ),
    );
  }
}

/// 实验内的卡片容器（参数面板、算式面板、画布等）。
class ExperimentPanel extends StatelessWidget {
  const ExperimentPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: child,
    );
  }
}

/// 实验参数滑杆：标签 + 当前值 + 滑杆。
class ExperimentSliderField extends StatelessWidget {
  const ExperimentSliderField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.outline,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withValues(alpha: 0.16),
            trackHeight: 4,
          ),
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: '$value',
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }
}

/// 概念反馈卡片：普通反馈（青绿）与关键发现（橙黄）。
class ExperimentFeedbackCard extends StatelessWidget {
  const ExperimentFeedbackCard({
    super.key,
    required this.text,
    this.insight = false,
  });

  final String text;
  final bool insight;

  @override
  Widget build(BuildContext context) {
    final accent = insight ? AppColors.warning : AppColors.secondary;
    final tint = insight
        ? AppColors.orange.withValues(alpha: 0.16)
        : AppColors.secondary.withValues(alpha: 0.14);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(tint, AppColors.surface),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          height: 1.7,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
