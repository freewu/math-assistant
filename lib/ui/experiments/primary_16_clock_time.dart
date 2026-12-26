import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 时间与钟表（小学 · 时间 · 变换）。
class Primary16ClockTime extends StatefulWidget {
  const Primary16ClockTime({super.key});

  @override
  State<Primary16ClockTime> createState() => _Primary16ClockTimeState();
}

class _Primary16ClockTimeState extends State<Primary16ClockTime> {
  static final _hourWords = [
    expTr('十二'),
    expTr('一'),
    expTr('二'),
    expTr('三'),
    expTr('四'),
    expTr('五'),
    expTr('六'),
    expTr('七'),
    expTr('八'),
    expTr('九'),
    expTr('十'),
    expTr('十一'),
    expTr('十二'),
  ];

  int _hour = 8;
  int _minute = 0;

  void _setTime(int h, int m) {
    setState(() {
      _hour = ((h - 1 + 12) % 12) + 1;
      _minute = m;
    });
  }

  void _onClockTap(Offset local) {
    final x = local.dx - 120;
    final y = local.dy - 120;
    final ang = math.atan2(y, x) + math.pi / 2;
    final frac = ((ang / (math.pi * 2)) % 1 + 1) % 1;
    final m = ((frac * 60 / 5).round() * 5) % 60;
    setState(() => _minute = m);
  }

  String get _timeText =>
      '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';

  String get _timeLabel {
    final hw = _hourWords[_hour % 12];
    if (_minute == 0) return expTrf('{0}点整', [hw]);
    if (_minute == 15) return expTrf('{0}点一刻（{1}点15分）', [hw, hw]);
    if (_minute == 30) return expTrf('{0}点半（{1}点30分）', [hw, hw]);
    if (_minute == 45) return expTrf('{0}点三刻（{1}点45分）', [hw, hw]);
    return expTrf('{0}点{1}分', [hw, _minute]);
  }

  ({String lead, String rest}) get _feedback {
    final hw = _hourWords[_hour % 12];
    final nextHw = _hourWords[(_hour % 12) + 1];
    if (_minute == 0) {
      return (lead: expTr('整点'), rest: expTrf('：分针指向12，时针指向数字{0}。', [hw]));
    }
    if (_minute == 15) {
      return (lead: expTr('一刻钟'), rest: expTr('：分针走了15分钟，转了四分之一圈，指向3。'));
    }
    if (_minute == 30) {
      return (lead: expTr('半小时'), rest: expTr('：分针走了30分钟，转了半圈，指向6。'));
    }
    if (_minute == 45) {
      return (lead: expTr('三刻钟'), rest: expTr('：分针走了45分钟，转了四分之三圈，指向9。'));
    }
    return (
      lead: '$_minute',
      rest: expTrf(' 分钟：分针走了 {0} 分钟，时针介于 {1} 和 {2} 之间。', [_minute, hw, nextHw]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fb = _feedback;
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            children: [
              GestureDetector(
                onTapDown: (d) => _onClockTap(d.localPosition),
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: CustomPaint(
                    painter: _ClockPainter(hour: _hour, minute: _minute),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _timeText,
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _timeLabel,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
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
                expTr('快速设置时刻（练习）：'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in const [
                    (6, 0),
                    (6, 30),
                    (7, 15),
                    (8, 45),
                    (12, 0),
                    (3, 30),
                  ])
                    OutlinedButton(
                      onPressed: () => _setTime(t.$1, t.$2),
                      child: Text(
                        '${t.$1}:${t.$2.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border(
                left: BorderSide(color: AppColors.secondary, width: 4),
              ),
            ),
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  height: 1.7,
                  color: AppColors.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: fb.lead,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: fb.rest),
                  TextSpan(text: expTr('\n时针走一圈=12小时；分针走一圈=60分钟=1小时。')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({required this.hour, required this.minute});

  final int hour;
  final int minute;

  @override
  void paint(Canvas canvas, Size size) {
    const cx = 120.0;
    const cy = 120.0;
    const r = 110.0;
    final scale = math.min(size.width, size.height) / 240;
    canvas.save();
    canvas.translate(
      (size.width - 240 * scale) / 2,
      (size.height - 240 * scale) / 2,
    );
    canvas.scale(scale, scale);

    canvas.drawCircle(const Offset(cx, cy), r, Paint()..color = Colors.white);
    canvas.drawCircle(
      const Offset(cx, cy),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF1A5CB5),
    );

    for (var i = 1; i <= 12; i++) {
      final ang = (i / 12) * math.pi * 2 - math.pi / 2;
      final mx = cx + math.cos(ang) * (r - 14);
      final my = cy + math.sin(ang) * (r - 14);
      _text(
        canvas,
        '$i',
        mx,
        my,
        color: const Color(0xFF2A1A00),
        size: 13,
        bold: true,
        middle: true,
      );
      canvas.drawLine(
        Offset(cx + math.cos(ang) * (r - 4), cy + math.sin(ang) * (r - 4)),
        Offset(cx + math.cos(ang) * (r - 28), cy + math.sin(ang) * (r - 28)),
        Paint()
          ..color = const Color(0xFFC06000)
          ..strokeWidth = 2,
      );
    }
    for (var i = 0; i < 60; i++) {
      if (i % 5 == 0) continue;
      final ang = (i / 60) * math.pi * 2 - math.pi / 2;
      canvas.drawLine(
        Offset(cx + math.cos(ang) * (r - 4), cy + math.sin(ang) * (r - 4)),
        Offset(cx + math.cos(ang) * (r - 12), cy + math.sin(ang) * (r - 12)),
        Paint()
          ..color = const Color(0xFFD0CAC0)
          ..strokeWidth = 1,
      );
    }

    // 分针
    final mAng = (minute / 60) * math.pi * 2 - math.pi / 2;
    canvas.drawLine(
      const Offset(cx, cy),
      Offset(cx + math.cos(mAng) * 78, cy + math.sin(mAng) * 78),
      Paint()
        ..color = const Color(0xFF1A5CB5)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // 时针
    final hAng = (((hour % 12) + minute / 60) / 12) * math.pi * 2 - math.pi / 2;
    canvas.drawLine(
      const Offset(cx, cy),
      Offset(cx + math.cos(hAng) * 52, cy + math.sin(hAng) * 52),
      Paint()
        ..color = const Color(0xFF2A1A00)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // 中心点
    canvas.drawCircle(
      const Offset(cx, cy),
      6,
      Paint()..color = const Color(0xFF2A1A00),
    );
    canvas.drawCircle(const Offset(cx, cy), 3, Paint()..color = Colors.white);

    canvas.restore();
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
      Offset(x - painter.width / 2, middle ? y - painter.height / 2 : y),
    );
  }

  @override
  bool shouldRepaint(covariant _ClockPainter oldDelegate) =>
      oldDelegate.hour != hour || oldDelegate.minute != minute;
}
