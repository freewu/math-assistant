import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 周长走边框（小学 · 周长 · 累积）。
class Primary07PerimeterWalk extends StatefulWidget {
  const Primary07PerimeterWalk({super.key});

  @override
  State<Primary07PerimeterWalk> createState() => _Primary07PerimeterWalkState();
}

class _Primary07PerimeterWalkState extends State<Primary07PerimeterWalk>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _len = 6;
  int _wid = 4;
  bool _walking = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 3000),
          )
          ..addListener(() => setState(() {}))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              setState(() {
                _walking = false;
                _completed = true;
              });
            }
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _perim => 2 * (_len + _wid);

  double get _walkT => _controller.value;

  void _startWalk() {
    if (_walking) return;
    if (_walkT >= 1) {
      _reset();
      return;
    }
    setState(() {
      _walking = true;
      _completed = false;
    });
    _controller.duration = Duration(milliseconds: 3000 + _perim * 100);
    _controller.forward(from: 0);
  }

  void _reset() {
    _controller.stop();
    _controller.value = 0;
    setState(() {
      _walking = false;
      _completed = false;
    });
  }

  void _changeLen(int v) {
    setState(() => _len = v);
    _reset();
  }

  void _changeWid(int v) {
    setState(() => _wid = v);
    _reset();
  }

  String get _buttonLabel {
    if (_walking) return expTr('爬行中…');
    if (_completed) return expTr('重新出发');
    return expTr('🐛 出发！');
  }

  String get _progressText {
    if (_walkT <= 0) return expTr('等待出发');
    final walked = _walkT * _perim;
    final pct = (_walkT * 100).round();
    final walkedLabel = (walked * 10).round() / 10;
    return expTrf('已走 {0} / {1} 步（{2}%）', [walkedLabel, _perim, pct]);
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _DimSlider(
                  label: expTr('长度'),
                  value: _len,
                  min: 2,
                  max: 10,
                  color: AppColors.primary,
                  onChanged: _changeLen,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _DimSlider(
                  label: expTr('宽度'),
                  value: _wid,
                  min: 1,
                  max: 8,
                  color: AppColors.secondary,
                  onChanged: _changeWid,
                ),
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
                expTrf('行走进度：{0}', [_progressText]),
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 12,
                  color: AppColors.background,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: _walkT.clamp(0.0, 1.0),
                    child: Container(color: AppColors.primary),
                  ),
                ),
              ),
              if (_walkT > 0) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: _segTags()),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 300,
              width: double.infinity,
              child: CustomPaint(
                painter: _PerimeterWalkPainter(
                  len: _len,
                  wid: _wid,
                  walkT: _walkT,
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
                onPressed: _walking ? null : _startWalk,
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
                expTrf('周长 = {0} + {1} + {2} + {3} = ({4}+{5})×2 = {6}', [_len, _wid, _len, _wid, _len, _wid, _perim]),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ExperimentFeedbackCard(
            text:
                expTrf('小虫绕矩形爬了一圈，一共走了 {0} 步。\n分解：上边 {1} + 右边 {2} + 下边 {3} + 左边 {4} = {5}。\n因为上下相等、左右相等，可以简写：({6} + {7}) × 2 = {8}。\n这就是周长——绕图形一圈的总长度。', [_perim, _len, _wid, _len, _wid, _perim, _len, _wid, _perim]),
          ),
        ],
      ],
    );
  }

  List<Widget> _segTags() {
    final lengths = [_len, _wid, _len, _wid];
    final names = [expTr('上边'), expTr('右边'), expTr('下边'), expTr('左边')];
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.orange,
      const Color(0xFF7B3FA0),
    ];
    final tags = <Widget>[];
    var cum = 0.0;
    for (var i = 0; i < 4; i++) {
      final segFrac = lengths[i] / _perim;
      final done = _walkT >= cum + segFrac - 1e-9;
      final inProg = !done && _walkT > cum + 1e-9;
      final suffix = done ? '✓' : (inProg ? '…' : '');
      final name = names[i];
      final segLen = lengths[i];
      final bg = done
          ? colors[i].withValues(alpha: 0.2)
          : (inProg ? colors[i].withValues(alpha: 0.07) : AppColors.background);
      tags.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: colors[i].withValues(alpha: done ? 1 : 0.27),
            ),
          ),
          child: Text(
            '$name:$segLen$suffix',
            style: TextStyle(
              fontSize: 12,
              color: colors[i],
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
      cum += segFrac;
    }
    return tags;
  }
}

class _DimSlider extends StatelessWidget {
  const _DimSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final Color color;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: AppColors.outline,
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.16),
            trackHeight: 4,
          ),
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }
}

class _PerimeterWalkPainter extends CustomPainter {
  const _PerimeterWalkPainter({
    required this.len,
    required this.wid,
    required this.walkT,
  });

  final int len;
  final int wid;
  final double walkT;

  static final _segColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.orange,
    Color(0xFF7B3FA0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 300.0;
    final fit = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * fit) / 2);
    canvas.scale(fit, fit);
    const w = designWidth;
    const h = designHeight;

    final scale = math.min(math.min((w - 80) / len, (h - 80) / wid), 40.0);
    final rw = len * scale;
    final rh = wid * scale;
    final cx = (w - rw) / 2;
    final cy = (h - rh) / 2;
    final perim = 2 * (len + wid);
    final segs = [
      _Seg(cx, cy, cx + rw, cy, len, _segColors[0]),
      _Seg(cx + rw, cy, cx + rw, cy + rh, wid, _segColors[1]),
      _Seg(cx + rw, cy + rh, cx, cy + rh, len, _segColors[2]),
      _Seg(cx, cy + rh, cx, cy, wid, _segColors[3]),
    ];

    // 走完的段与当前段
    final walk = _walkProgress(perim);
    for (final s in segs) {
      canvas.drawLine(
        Offset(s.x0, s.y0),
        Offset(s.x1, s.y1),
        Paint()
          ..color = AppColors.background
          ..strokeWidth = 8,
      );
    }
    for (var i = 0; i < walk.seg; i++) {
      final s = segs[i];
      canvas.drawLine(
        Offset(s.x0, s.y0),
        Offset(s.x1, s.y1),
        Paint()
          ..color = s.color
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
    }
    if (walk.seg < 4) {
      final s = segs[walk.seg];
      final ex = s.x0 + (s.x1 - s.x0) * walk.local;
      final ey = s.y0 + (s.y1 - s.y0) * walk.local;
      canvas.drawLine(
        Offset(s.x0, s.y0),
        Offset(ex, ey),
        Paint()
          ..color = s.color
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
    }

    // 虚线矩形
    final dash = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 1.5;
    _dashedLine(canvas, Offset(cx, cy), Offset(cx + rw, cy), dash);
    _dashedLine(canvas, Offset(cx + rw, cy), Offset(cx + rw, cy + rh), dash);
    _dashedLine(canvas, Offset(cx + rw, cy + rh), Offset(cx, cy + rh), dash);
    _dashedLine(canvas, Offset(cx, cy + rh), Offset(cx, cy), dash);

    // 尺寸标注
    _label(
      canvas,
      expTrf('长 = {0}', [len]),
      cx + rw / 2,
      cy - 10,
      color: AppColors.primary,
      size: 13,
      bold: true,
    );
    _label(
      canvas,
      expTrf('宽 = {0}', [wid]),
      cx + rw + 8,
      cy + rh / 2,
      color: AppColors.secondary,
      size: 13,
      bold: true,
      align: TextAlign.left,
    );

    // 小虫
    double bx;
    double by;
    if (walkT > 0) {
      final s = segs[walk.seg];
      bx = s.x0 + (s.x1 - s.x0) * walk.local;
      by = s.y0 + (s.y1 - s.y0) * walk.local;
    } else {
      bx = cx - 4;
      by = cy - 4;
    }
    _label(
      canvas,
      '🐛',
      bx,
      by,
      color: AppColors.textPrimary,
      size: 22,
      emojiFont: true,
    );

    // 出发前显示每条边的长度
    if (walkT <= 0) {
      for (final s in segs) {
        final mx = (s.x0 + s.x1) / 2;
        final my = (s.y0 + s.y1) / 2;
        final horizontal = s.y0 == s.y1;
        _label(
          canvas,
          '${s.length}',
          horizontal ? mx : mx + 20,
          horizontal ? my - 18 : my,
          color: s.color,
          size: 14,
          bold: true,
        );
      }
    }

    if (walkT > 0) {
      final walked = (walkT * perim * 10).round() / 10;
      _label(
        canvas,
        expTrf('已走 {0} 步', [walked]),
        w / 2,
        h - 8,
        color: AppColors.textPrimary,
        size: 16,
        bold: true,
      );
    }

    canvas.restore();
  }

  _WalkProgress _walkProgress(int perim) {
    final segs = [len, wid, len, wid];
    var cum = 0.0;
    for (var i = 0; i < 4; i++) {
      final segFrac = segs[i] / perim;
      if (walkT <= cum + segFrac || i == 3) {
        final local = ((walkT - cum) / segFrac).clamp(0.0, 1.0);
        return _WalkProgress(i, local);
      }
      cum += segFrac;
    }
    return const _WalkProgress(3, 1);
  }

  void _dashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist == 0) return;
    final ux = dx / dist;
    final uy = dy / dist;
    var d = 0.0;
    while (d < dist) {
      final end = math.min(d + 4, dist);
      canvas.drawLine(
        Offset(a.dx + ux * d, a.dy + uy * d),
        Offset(a.dx + ux * end, a.dy + uy * end),
        paint,
      );
      d += 7;
    }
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
    bool emojiFont = false,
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
    painter.paint(canvas, Offset(dx, y));
  }

  @override
  bool shouldRepaint(covariant _PerimeterWalkPainter oldDelegate) {
    return oldDelegate.len != len ||
        oldDelegate.wid != wid ||
        oldDelegate.walkT != walkT;
  }
}

class _Seg {
  const _Seg(this.x0, this.y0, this.x1, this.y1, this.length, this.color);
  final double x0, y0, x1, y1;
  final int length;
  final Color color;
}

class _WalkProgress {
  const _WalkProgress(this.seg, this.local);
  final int seg;
  final double local;
}
