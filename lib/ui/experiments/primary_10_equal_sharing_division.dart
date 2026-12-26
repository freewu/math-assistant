import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 平均分与除法（小学 · 除法 · 分解）。
class Primary10EqualSharingDivision extends StatefulWidget {
  const Primary10EqualSharingDivision({super.key});

  @override
  State<Primary10EqualSharingDivision> createState() =>
      _Primary10EqualSharingDivisionState();
}

class _Primary10EqualSharingDivisionState
    extends State<Primary10EqualSharingDivision>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _total = 12;
  int _groups = 3;
  int _distributed = 0;
  List<int> _bowls = List.filled(3, 0);
  bool _running = false;
  bool _completed = false;
  bool _flying = false;
  int _targetGroup = 0;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 400),
          )
          ..addListener(() => setState(() {}))
          ..addStatusListener((status) {
            if (status != AnimationStatus.completed) return;
            _onCandyLanded();
          });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String get _buttonLabel {
    if (_running) return expTr('分配中…');
    if (_completed) return expTr('重新分配');
    return expTr('▶ 开始分糖果');
  }

  int get _delayMs {
    if (_total <= 12) return 250;
    if (_total <= 20) return 180;
    return 120;
  }

  void _start() {
    if (_running) return;
    if (_completed) {
      _resetInternal();
    }
    setState(() {
      _running = true;
      _flying = true;
      _targetGroup = _distributed % _groups;
    });
    _controller.forward(from: 0);
  }

  void _onCandyLanded() {
    if (!_flying) return;
    _bowls[_targetGroup] = _bowls[_targetGroup] + 1;
    _distributed++;
    _flying = false;
    if (_distributed >= _total) {
      _controller.value = 0;
      setState(() {
        _running = false;
        _completed = true;
      });
      return;
    }
    setState(() {});
    _delayTimer?.cancel();
    _delayTimer = Timer(Duration(milliseconds: _delayMs), _launchNext);
  }

  void _launchNext() {
    if (!mounted) return;
    setState(() {
      _targetGroup = _distributed % _groups;
      _flying = true;
    });
    _controller.forward(from: 0);
  }

  void _resetInternal() {
    _delayTimer?.cancel();
    _delayTimer = null;
    _controller.stop();
    _controller.value = 0;
    _running = false;
    _completed = false;
    _flying = false;
    _distributed = 0;
    _bowls = List.filled(_groups, 0);
  }

  void _reset() {
    setState(_resetInternal);
  }

  void _changeTotal(int v) {
    setState(() {
      _total = v;
      _resetInternal();
    });
  }

  void _changeGroups(int v) {
    setState(() {
      _groups = v;
      _resetInternal();
      _bowls = List.filled(_groups, 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final quo = _total ~/ _groups;
    final rem = _total % _groups;

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ExperimentSliderField(
                  label: expTr('🍬 糖果总数'),
                  value: _total,
                  min: 2,
                  max: 24,
                  onChanged: _changeTotal,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ExperimentSliderField(
                  label: expTr('👧 小朋友人数'),
                  value: _groups,
                  min: 2,
                  max: 6,
                  onChanged: _changeGroups,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Center(
            child: Text(
              '$_total ÷ $_groups = ?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 320,
              width: double.infinity,
              child: CustomPaint(
                painter: _SharingPainter(
                  total: _total,
                  groups: _groups,
                  distributed: _distributed,
                  bowls: List.of(_bowls),
                  flying: _flying,
                  targetGroup: _targetGroup,
                  progress: _controller.value,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _running ? null : _start,
                child: Text(_buttonLabel),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(onPressed: _reset, child: Text(expTr('重置'))),
            ),
          ],
        ),
        if (_completed) ...[
          const SizedBox(height: 12),
          ExperimentPanel(
            child: Center(
              child: Text(
                rem == 0
                    ? '$_total ÷ $_groups = $quo'
                    : expTrf('{0} ÷ {1} = {2} ……余 {3}', [_total, _groups, quo, rem]),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ExperimentFeedbackCard(
            text: rem == 0
                ? expTrf('你把 {0} 颗糖平均分给了 {1} 人，每人得到 {2} 颗。\n除法的含义就是：把总量平均分成几份，每份是多少。\n{3} ÷ {4} = {5}，可以用乘法验算：{6} × {7} = {8}。', [_total, _groups, quo, _total, _groups, quo, _groups, quo, _total])
                : expTrf('你把 {0} 颗糖尽量平均分给了 {1} 人，每人得到 {2} 颗，还剩 {3} 颗分不下去（这叫余数）。\n{4} ÷ {5} = {6} 余 {7}', [_total, _groups, quo, rem, _total, _groups, quo, rem]),
          ),
        ],
      ],
    );
  }
}

class _SharingPainter extends CustomPainter {
  const _SharingPainter({
    required this.total,
    required this.groups,
    required this.distributed,
    required this.bowls,
    required this.flying,
    required this.targetGroup,
    required this.progress,
  });

  final int total;
  final int groups;
  final int distributed;
  final List<int> bowls;
  final bool flying;
  final int targetGroup;
  final double progress;

  static final _groupColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.orange,
    const Color(0xFF7B3FA0),
    const Color(0xFFB84040),
    const Color(0xFF1A7A8A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 320.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    const w = designWidth;
    const h = designHeight;

    final bps = <Offset>[];
    const bowlY = h - 70.0;
    for (var i = 0; i < groups; i++) {
      bps.add(Offset(w * (i + 1) / (groups + 1), bowlY));
    }
    final src = Offset(w / 2, 30);
    final remaining = total - distributed;

    // 标题
    String title;
    if (distributed == 0) {
      title = expTr('糖果堆好了，点"开始分糖果"');
    } else if (distributed < total) {
      final round = (distributed - 1) ~/ groups + 1;
      final totalRounds = (total / groups).ceil();
      title = expTrf('第 {0}/{1} 轮分配', [round, totalRounds]);
    } else {
      title = expTr('全部分完！');
    }
    _label(
      canvas,
      title,
      w / 2,
      6,
      color: AppColors.textSecondary,
      size: 13,
      align: TextAlign.center,
      top: true,
    );

    // 顶部糖果堆
    if (remaining > 0) {
      final pileX = w / 2;
      final pileY = src.dy + 20;
      _label(
        canvas,
        expTrf('剩余 {0} 颗', [remaining]),
        pileX,
        pileY - 5,
        color: AppColors.textSecondary,
        size: 13,
        bold: true,
        align: TextAlign.center,
        bottom: true,
      );
      _candyStack(
        canvas,
        pileX,
        pileY + 18,
        math.min(remaining, 15),
        AppColors.warning,
      );
      if (remaining > 15) {
        _label(
          canvas,
          '+${remaining - 15}',
          pileX,
          pileY + 42,
          color: AppColors.warning,
          size: 12,
          align: TextAlign.center,
          top: true,
        );
      }
    }

    // 碗
    for (var i = 0; i < bps.length; i++) {
      _bowl(
        canvas,
        bps[i].dx,
        bps[i].dy,
        bowls[i],
        _groupColors[i % _groupColors.length],
        i,
      );
    }

    // 飞行中的糖果
    if (flying && targetGroup < bps.length) {
      final target = bps[targetGroup];
      final candySrc = Offset(w / 2, 50);
      final p = progress;
      final ease = 1 - math.pow(1 - p, 2).toDouble();
      final x = candySrc.dx + (target.dx - candySrc.dx) * ease;
      final y =
          candySrc.dy +
          (target.dy - candySrc.dy) * ease -
          math.sin(p * math.pi) * 40;
      _candy(canvas, x, y, _groupColors[targetGroup % _groupColors.length], 13);
    }

    canvas.restore();
  }

  void _candyStack(Canvas canvas, double x, double y, int count, Color color) {
    const perRow = 5;
    const itemSize = 11.0;
    const gap = 3.0;
    var drawn = 0;
    for (var r = 0; r < (count / perRow).ceil(); r++) {
      for (var c = 0; c < perRow && drawn < count; c++, drawn++) {
        _candy(
          canvas,
          x - perRow * (itemSize + gap) / 2 + c * (itemSize + gap) + itemSize,
          y - r * (itemSize + gap * 1.5) - itemSize,
          color,
          itemSize,
        );
      }
    }
  }

  void _candy(Canvas canvas, double x, double y, Color color, double size) {
    canvas.drawCircle(Offset(x, y), size, Paint()..color = color);
    canvas.drawCircle(
      Offset(x - size * 0.25, y - size * 0.25),
      size * 0.3,
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );
    canvas.drawCircle(
      Offset(x, y),
      size,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.15),
    );
  }

  void _bowl(
    Canvas canvas,
    double x,
    double y,
    int count,
    Color color,
    int idx,
  ) {
    const w = 50.0;
    const h = 28.0;
    final rect = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
    final path = Path()..addArc(rect, 0, math.pi);
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.2));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
    canvas.drawLine(
      Offset(x - w / 2, y),
      Offset(x + w / 2, y),
      Paint()
        ..strokeWidth = 2
        ..color = color,
    );
    _label(
      canvas,
      '👧',
      x,
      y - h / 2 - 10,
      color: AppColors.textPrimary,
      size: 20,
      align: TextAlign.center,
      bottom: true,
    );
    _label(
      canvas,
      '$count',
      x,
      y + h * 0.2,
      color: color,
      size: 18,
      bold: true,
      align: TextAlign.center,
      middle: true,
    );
    _label(
      canvas,
      expTrf('第{0}人', [idx + 1]),
      x,
      y + 35,
      color: AppColors.textSecondary,
      size: 11,
      align: TextAlign.center,
      middle: true,
    );
  }

  void _label(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    TextAlign align = TextAlign.center,
    bool bold = false,
    bool top = false,
    bool bottom = false,
    bool middle = false,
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
    double dy;
    if (middle) {
      dy = y - painter.height / 2;
    } else if (bottom) {
      dy = y - painter.height;
    } else if (top) {
      dy = y;
    } else {
      dy = y - painter.height / 2;
    }
    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _SharingPainter oldDelegate) {
    return oldDelegate.total != total ||
        oldDelegate.groups != groups ||
        oldDelegate.distributed != distributed ||
        oldDelegate.flying != flying ||
        oldDelegate.targetGroup != targetGroup ||
        oldDelegate.progress != progress ||
        oldDelegate.bowls.toString() != bowls.toString();
  }
}
