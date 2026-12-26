import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 平行四边形/三角形面积剪拼（小学 · 面积 · 分解）。
class Primary11AreaCutPaste extends StatefulWidget {
  const Primary11AreaCutPaste({super.key});

  @override
  State<Primary11AreaCutPaste> createState() => _Primary11AreaCutPasteState();
}

class _Primary11AreaCutPasteState extends State<Primary11AreaCutPaste>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  String _mode = 'para';

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1400),
          )
          ..addListener(() => setState(() {}))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) setState(() {});
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _t => _controller.value;

  bool get _playing => _controller.isAnimating;

  bool get _completed => _t >= 1;

  void _setMode(String mode) {
    if (_mode == mode) return;
    setState(() => _mode = mode);
    _reset();
  }

  void _play() {
    if (_playing) return;
    if (_completed) _controller.value = 0;
    _controller.forward();
  }

  void _reset() {
    _controller.stop();
    _controller.value = 0;
    setState(() {});
  }

  String get _stepLabel {
    if (_t <= 0) return expTr('第1步：观察原图形');
    if (_t < 0.5) return expTr('第2步：剪切三角形');
    return _mode == 'para' ? expTr('第3步：拼成长方形') : expTr('第3步：拼成平行四边形');
  }

  String get _formula {
    if (!_completed) return expTr('面积 = 底 × 高');
    return _mode == 'para'
        ? expTr('S平行四边形 = 底 × 高 = b × h')
        : expTr('S三角形 = ½ × 底 × 高 = ½bh');
  }

  String get _feedback {
    if (_mode == 'para') {
      return expTr('发现了什么？\n平行四边形被剪去左边的三角形，拼到右边，变成了一个长方形！\n面积没有变化，所以：S = 底 × 高（跟长方形公式一样）\n注意："高"是两条平行边之间的垂直距离，不是斜边！');
    }
    return expTr('发现了什么？\n把三角形沿中线剪开，上半部分翻转180°拼到右边，变成了平行四边形！\n三角形面积 = 平行四边形面积的一半，所以：S = ½ × 底 × 高\n任意三角形都适用，无论是锐角、直角还是钝角三角形！');
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _ModeTab(
                label: expTr('平行四边形 → 长方形'),
                active: _mode == 'para',
                onTap: () => _setMode('para'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModeTab(
                label: expTr('三角形 → 平行四边形'),
                active: _mode == 'tri',
                onTap: () => _setMode('tri'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 340,
              width: double.infinity,
              child: CustomPaint(
                painter: _AreaCutPainter(mode: _mode, t: _t),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Center(
            child: Text(
              _formula,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _playing ? null : _play,
                child: Text(_playing ? expTr('播放中…') : expTr('▶ 播放剪拼动画')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: _reset,
                child: Text(expTr('↺ 重置')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            _stepLabel,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        if (_completed) ...[
          const SizedBox(height: 8),
          ExperimentFeedbackCard(text: _feedback),
        ],
      ],
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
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
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _AreaCutPainter extends CustomPainter {
  const _AreaCutPainter({required this.mode, required this.t});

  final String mode;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 520.0;
    const designHeight = 340.0;
    final scale = math.min(1.0, size.width / designWidth);
    canvas.save();
    canvas.translate(0, (size.height - designHeight * scale) / 2);
    canvas.scale(scale, scale);
    const w = designWidth;
    const h = designHeight;

    if (mode == 'para') {
      _drawPara(canvas, w, h);
    } else {
      _drawTri(canvas, w, h);
    }
    canvas.restore();
  }

  void _drawPara(Canvas canvas, double w, double h) {
    final cx = w / 2;
    final cy = h / 2;
    final base = math.min(w * 0.36, 160.0);
    const height = 90.0;
    const slant = 40.0;

    final bl = Offset(cx - base / 2 - slant / 2, cy + height / 2);
    final br = Offset(cx + base / 2 - slant / 2, cy + height / 2);
    final tr = Offset(cx + base / 2 + slant / 2, cy - height / 2);
    final tl = Offset(cx - base / 2 + slant / 2, cy - height / 2);
    final foot = Offset(tl.dx, bl.dy);

    // 虚线辅助线
    final dash = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    _dashed(canvas, bl, Offset(tl.dx, tl.dy), dash);
    _dashed(canvas, Offset(bl.dx, bl.dy + 16), Offset(br.dx, br.dy + 16), dash);

    _label(
      canvas,
      expTr('底 (b)'),
      (bl.dx + br.dx) / 2,
      bl.dy + 28,
      color: AppColors.textSecondary,
      size: 12,
    );
    _label(
      canvas,
      expTr('高 (h)'),
      bl.dx - 6,
      (bl.dy + tl.dy) / 2,
      color: AppColors.textSecondary,
      size: 12,
      align: TextAlign.right,
    );

    final fillPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.16);
    final strokePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (t < 0.5) {
      final path = Path()
        ..moveTo(bl.dx, bl.dy)
        ..lineTo(br.dx, br.dy)
        ..lineTo(tr.dx, tr.dy)
        ..lineTo(tl.dx, tl.dy)
        ..close();
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);

      final alpha = math.min(1.0, t * 4);
      final cutPaint = Paint()
        ..color = AppColors.warning.withValues(alpha: alpha)
        ..strokeWidth = 2;
      _dashed(canvas, tl, foot, cutPaint);
      if (alpha > 0.5) {
        _label(
          canvas,
          '✂',
          tl.dx - 12,
          (tl.dy + foot.dy) / 2,
          color: AppColors.warning,
          size: 16,
        );
      }
      _label(
        canvas,
        t == 0 ? expTr('平行四边形 — 剪掉左边三角形，拼到右边') : expTr('沿高度线 ✂ 切开...'),
        w / 2,
        20,
        color: AppColors.textPrimary,
        size: 14,
        bold: true,
      );
    } else {
      final p2 = ((t - 0.5) * 2).clamp(0.0, 1.0);
      final dx = p2 * base;

      // 剩余梯形
      final trap = Path()
        ..moveTo(foot.dx, foot.dy)
        ..lineTo(br.dx, br.dy)
        ..lineTo(tr.dx, tr.dy)
        ..lineTo(tl.dx, tl.dy)
        ..close();
      canvas.drawPath(trap, fillPaint);
      canvas.drawPath(trap, strokePaint);

      // 移动的三角形
      final tri = Path()
        ..moveTo(bl.dx + dx, bl.dy)
        ..lineTo(foot.dx + dx, foot.dy)
        ..lineTo(tl.dx + dx, tl.dy)
        ..close();
      canvas.drawPath(
        tri,
        Paint()..color = AppColors.warning.withValues(alpha: 0.2),
      );
      canvas.drawPath(
        tri,
        Paint()
          ..color = AppColors.warning
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );

      if (p2 > 0.95) {
        canvas.drawRect(
          Rect.fromLTWH(tl.dx, tl.dy, base, height),
          Paint()
            ..color = AppColors.secondary
            ..strokeWidth = 3
            ..style = PaintingStyle.stroke,
        );
      } else if (p2 < 0.9) {
        _label(
          canvas,
          '→',
          tl.dx + dx + 20,
          (tl.dy + foot.dy) / 2,
          color: AppColors.warning,
          size: 18,
          bold: true,
        );
      }
      _label(
        canvas,
        expTr('将三角形向右平移，拼成长方形！'),
        w / 2,
        20,
        color: AppColors.textPrimary,
        size: 14,
        bold: true,
      );
    }
  }

  void _drawTri(Canvas canvas, double w, double h) {
    final cx = w / 2;
    final cy = h / 2 + 10;
    final base = math.min(w * 0.36, 150.0);
    const height = 80.0;
    final a = Offset(cx - base / 2, cy + height / 2);
    final b = Offset(cx + base / 2, cy + height / 2);
    final c = Offset(cx + 20, cy - height / 2);
    final mac = Offset((a.dx + c.dx) / 2, (a.dy + c.dy) / 2);
    final mbc = Offset((b.dx + c.dx) / 2, (b.dy + c.dy) / 2);

    final dash = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    _dashed(canvas, c, Offset(c.dx, a.dy), dash);
    _dashed(canvas, Offset(a.dx, a.dy + 16), Offset(b.dx, b.dy + 16), dash);

    _label(
      canvas,
      expTr('底 (b)'),
      cx,
      a.dy + 28,
      color: AppColors.textSecondary,
      size: 12,
    );
    _label(
      canvas,
      expTr('高 (h)'),
      c.dx - 6,
      (c.dy + a.dy) / 2,
      color: AppColors.textSecondary,
      size: 12,
      align: TextAlign.right,
    );

    if (t < 0.4) {
      final alpha = math.min(1.0, t * 5);
      final tri = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(c.dx, c.dy)
        ..close();
      canvas.drawPath(
        tri,
        Paint()..color = AppColors.primary.withValues(alpha: 0.16),
      );
      canvas.drawPath(
        tri,
        Paint()
          ..color = AppColors.primary
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      _dashed(
        canvas,
        mac,
        mbc,
        Paint()
          ..color = AppColors.warning.withValues(alpha: alpha)
          ..strokeWidth = 2,
      );
      if (alpha > 0.6) {
        _label(
          canvas,
          expTr('✂ 沿中线切开'),
          cx,
          (mac.dy + mbc.dy) / 2 - 12,
          color: AppColors.warning,
          size: 13,
          bold: true,
        );
      }
      _label(
        canvas,
        t == 0 ? expTr('三角形 — 沿中线切开，翻转后拼成平行四边形') : expTr('沿中线 ✂ 切开...'),
        w / 2,
        20,
        color: AppColors.textPrimary,
        size: 14,
        bold: true,
      );
    } else {
      final p2 = ((t - 0.4) / 0.6).clamp(0.0, 1.0);

      // 下方梯形保持不动
      final trap = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(mbc.dx, mbc.dy)
        ..lineTo(mac.dx, mac.dy)
        ..close();
      canvas.drawPath(
        trap,
        Paint()..color = AppColors.primary.withValues(alpha: 0.16),
      );
      canvas.drawPath(
        trap,
        Paint()
          ..color = AppColors.primary
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );

      // 上半小三角形绕 mbc 旋转 180°
      canvas.save();
      canvas.translate(mbc.dx, mbc.dy);
      canvas.rotate(math.pi * p2);
      canvas.translate(-mbc.dx, -mbc.dy);
      final top = Path()
        ..moveTo(mac.dx, mac.dy)
        ..lineTo(mbc.dx, mbc.dy)
        ..lineTo(c.dx, c.dy)
        ..close();
      canvas.drawPath(
        top,
        Paint()..color = AppColors.secondary.withValues(alpha: 0.22),
      );
      canvas.drawPath(
        top,
        Paint()
          ..color = AppColors.secondary
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      canvas.restore();

      if (p2 > 0.95) {
        _label(
          canvas,
          expTr('两个相同三角形 = 一个平行四边形！'),
          w / 2,
          22,
          color: AppColors.secondary,
          size: 15,
          bold: true,
        );
      } else {
        _label(
          canvas,
          expTr('将上半部分旋转180°拼到右边！'),
          w / 2,
          20,
          color: AppColors.textPrimary,
          size: 14,
          bold: true,
        );
      }
    }
  }

  void _dashed(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint, {
    double dash = 4,
    double gap = 3,
  }) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist == 0) return;
    final ux = dx / dist;
    final uy = dy / dist;
    var d = 0.0;
    while (d < dist) {
      final end = math.min(d + dash, dist);
      canvas.drawLine(
        Offset(a.dx + ux * d, a.dy + uy * d),
        Offset(a.dx + ux * end, a.dy + uy * end),
        paint,
      );
      d += dash + gap;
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
    painter.paint(canvas, Offset(dx, y - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _AreaCutPainter oldDelegate) {
    return oldDelegate.mode != mode || oldDelegate.t != t;
  }
}
