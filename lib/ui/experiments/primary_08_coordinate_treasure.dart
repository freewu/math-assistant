import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 坐标寻宝初步（小学 · 坐标系 · 投影）。
class Primary08CoordinateTreasure extends StatefulWidget {
  const Primary08CoordinateTreasure({super.key});

  @override
  State<Primary08CoordinateTreasure> createState() =>
      _Primary08CoordinateTreasureState();
}

class _ClickMark {
  const _ClickMark(this.x, this.y, this.correct);
  final int x;
  final int y;
  final bool correct;
}

class _Primary08CoordinateTreasureState
    extends State<Primary08CoordinateTreasure> {
  static const _gridMax = 8;

  final math.Random _rng = math.Random();
  int _level = 1;
  int _chances = 3;
  int _score = 0;
  int _targetX = 0;
  int _targetY = 0;
  final List<_ClickMark> _clicks = [];
  bool _showProjection = true;
  bool _revealTreasure = false;
  bool _finished = false;
  int? _hoverX;
  int? _hoverY;
  Timer? _roundTimer;
  String _feedback = expTr('坐标 (x, y) 表示横向x格、纵向y格的位置。先数横（x轴），再数纵（y轴）！');

  int get _hi => math.min(2 + _level, _gridMax);

  @override
  void initState() {
    super.initState();
    _newTarget();
  }

  @override
  void dispose() {
    _roundTimer?.cancel();
    super.dispose();
  }

  void _newTarget() {
    final hi = _hi;
    _targetX = _rng.nextInt(hi + 1);
    _targetY = _rng.nextInt(hi + 1);
  }

  void _newGame() {
    _roundTimer?.cancel();
    setState(() {
      _level = 1;
      _chances = 3;
      _score = 0;
      _clicks.clear();
      _revealTreasure = false;
      _finished = false;
      _newTarget();
      _feedback = expTr('坐标 (x, y) 表示横向x格、纵向y格的位置。先数横（x轴），再数纵（y轴）！');
    });
  }

  void _newRound() {
    setState(() {
      _clicks.clear();
      _revealTreasure = false;
      _newTarget();
    });
  }

  void _onTapGrid(int gx, int gy) {
    if (_finished) return;
    final hi = _hi;
    if (gx < 0 || gx > hi || gy < 0 || gy > hi) return;

    final correct = gx == _targetX && gy == _targetY;
    if (correct) {
      final earned = _chances * 10;
      _score += earned;
      _level++;
      _chances = 3;
      setState(() {
        _clicks.add(_ClickMark(gx, gy, true));
        _revealTreasure = false;
        final base =
            expTrf('🎉 找到了！宝藏在 ({0}, {1})，x = 横向 {2} 格，y = 纵向 {3} 格。\n坐标就是先数横（x），再数纵（y）的门牌号！得分 +{4}', [_targetX, _targetY, _targetX, _targetY, earned]);
        if (_level > 8) {
          _finished = true;
          _feedback = expTrf('{0}\n🏆 恭喜通关！你已掌握坐标系！', [base]);
        } else {
          _feedback = base;
          _roundTimer?.cancel();
          _roundTimer = Timer(const Duration(milliseconds: 1500), _newRound);
        }
      });
      return;
    }

    _chances--;
    if (_chances <= 0) {
      setState(() {
        _clicks.add(_ClickMark(gx, gy, false));
        _revealTreasure = true;
        _feedback =
            expTrf('宝藏在 ({0}, {1})，机会用完了。x = {2} 格（横），y = {3} 格（纵）。再试一次！', [_targetX, _targetY, _targetX, _targetY]);
        _chances = 3;
        _roundTimer?.cancel();
        _roundTimer = Timer(const Duration(milliseconds: 2000), _newRound);
      });
      return;
    }

    final hints = <String>[];
    final diffX = gx - _targetX;
    final diffY = gy - _targetY;
    if (diffX > 0) {
      hints.add(expTr('再往左（x减小）'));
    } else if (diffX < 0) {
      hints.add(expTr('再往右（x增大）'));
    }
    if (diffY > 0) {
      hints.add(expTr('再往下（y减小）'));
    } else if (diffY < 0) {
      hints.add(expTr('再往上（y增大）'));
    }
    setState(() {
      _clicks.add(_ClickMark(gx, gy, false));
      _feedback = expTrf('你点了 ({0}, {1})，不对！{2}。还有 {3} 次机会。', [gx, gy, hints.join('，'), _chances]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: expTr('关卡'),
                value: '$_level',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: expTr('剩余机会'),
                value: '$_chances',
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: expTr('总分'),
                value: '$_score',
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: expTr('🗺️ 宝藏在 ')),
                TextSpan(
                  text: '($_targetX, $_targetY)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                TextSpan(text: expTr('，点击找到它！')),
              ],
            ),
            style: const TextStyle(fontSize: 14),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              height: 380,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  const designWidth = 520.0;
                  const designHeight = 380.0;
                  final scale = math.min(1.0, size.width / designWidth);
                  final yOffset = (size.height - designHeight * scale) / 2;
                  int? toGridX(double localX) {
                    const marginLeft = 40.0;
                    const marginRight = 20.0;
                    const plotW = designWidth - marginLeft - marginRight;
                    final dx = localX / scale;
                    final cellW = plotW / _hi;
                    final gx = ((dx - marginLeft) / cellW).round();
                    return gx;
                  }

                  int? toGridY(double localY) {
                    const top = 20.0;
                    const bottom = 40.0;
                    const plotH = designHeight - top - bottom;
                    final dy = (localY - yOffset) / scale;
                    final cellH = plotH / _hi;
                    final gy = ((top + plotH - dy) / cellH).round();
                    return gy;
                  }

                  void updateHover(Offset local) {
                    final gx = toGridX(local.dx);
                    final gy = toGridY(local.dy);
                    if (gx == null || gy == null) return;
                    if (gx >= 0 && gx <= _hi && gy >= 0 && gy <= _hi) {
                      if (_hoverX != gx || _hoverY != gy) {
                        setState(() {
                          _hoverX = gx;
                          _hoverY = gy;
                        });
                      }
                    } else if (_hoverX != null || _hoverY != null) {
                      setState(() {
                        _hoverX = null;
                        _hoverY = null;
                      });
                    }
                  }

                  return MouseRegion(
                    onHover: (event) => updateHover(event.localPosition),
                    onExit: (_) => setState(() {
                      _hoverX = null;
                      _hoverY = null;
                    }),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final gx = toGridX(details.localPosition.dx);
                        final gy = toGridY(details.localPosition.dy);
                        if (gx == null || gy == null) return;
                        _onTapGrid(gx, gy);
                      },
                      child: CustomPaint(
                        size: size,
                        painter: _CoordTreasurePainter(
                          hi: _hi,
                          targetX: _targetX,
                          targetY: _targetY,
                          clicks: _clicks,
                          showProjection: _showProjection,
                          revealTreasure: _revealTreasure,
                          hoverX: _hoverX,
                          hoverY: _hoverY,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _newGame,
                child: Text(expTr('新游戏')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    setState(() => _showProjection = !_showProjection),
                child: Text(expTr('显示/隐藏投影线')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExperimentFeedbackCard(text: _feedback),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExperimentPanel(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoordTreasurePainter extends CustomPainter {
  const _CoordTreasurePainter({
    required this.hi,
    required this.targetX,
    required this.targetY,
    required this.clicks,
    required this.showProjection,
    required this.revealTreasure,
    required this.hoverX,
    required this.hoverY,
  });

  final int hi;
  final int targetX;
  final int targetY;
  final List<_ClickMark> clicks;
  final bool showProjection;
  final bool revealTreasure;
  final int? hoverX;
  final int? hoverY;

  static const double _designWidth = 520;
  static const double _designHeight = 380;
  static const double _ml = 40;
  static const double _mr = 20;
  static const double _mt = 20;
  static const double _mb = 40;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(1.0, size.width / _designWidth);
    canvas.save();
    canvas.translate(0, (size.height - _designHeight * scale) / 2);
    canvas.scale(scale, scale);

    const w = _designWidth;
    const h = _designHeight;
    final plotW = w - _ml - _mr;
    final plotH = h - _mt - _mb;
    final cellW = plotW / hi;
    final cellH = plotH / hi;

    // 棋盘格
    for (var gx = 0; gx < hi; gx++) {
      for (var gy = 0; gy < hi; gy++) {
        final px = _ml + gx * cellW;
        final py = _mt + (hi - 1 - gy) * cellH;
        canvas.drawRect(
          Rect.fromLTWH(px, py, cellW, cellH),
          Paint()
            ..color = (gx + gy) % 2 == 0
                ? AppColors.surfaceHigh
                : AppColors.surface,
        );
      }
    }

    // 网格线
    final gridPaint = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 0.8;
    for (var i = 0; i <= hi; i++) {
      canvas.drawLine(
        Offset(_ml + i * cellW, _mt),
        Offset(_ml + i * cellW, _mt + plotH),
        gridPaint,
      );
      canvas.drawLine(
        Offset(_ml, _mt + i * cellH),
        Offset(_ml + plotW, _mt + i * cellH),
        gridPaint,
      );
    }

    // 坐标轴
    final axisPaint = Paint()
      ..color = AppColors.textSecondary
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(_ml, _mt + plotH),
      Offset(_ml + plotW + 10, _mt + plotH),
      axisPaint,
    );
    canvas.drawLine(
      Offset(_ml, _mt + plotH),
      const Offset(_ml, _mt - 10),
      axisPaint,
    );
    // 箭头
    final arrowPaint = Paint()..color = AppColors.textSecondary;
    final arrowX = Path()
      ..moveTo(_ml + plotW + 10, _mt + plotH)
      ..lineTo(_ml + plotW + 4, _mt + plotH - 5)
      ..lineTo(_ml + plotW + 4, _mt + plotH + 5)
      ..close();
    canvas.drawPath(arrowX, arrowPaint);
    final arrowY = Path()
      ..moveTo(_ml, _mt - 10)
      ..lineTo(_ml - 5, _mt - 4)
      ..lineTo(_ml + 5, _mt - 4)
      ..close();
    canvas.drawPath(arrowY, arrowPaint);

    _label(
      canvas,
      'x',
      _ml + plotW + 20,
      _mt + plotH,
      color: AppColors.textSecondary,
      size: 14,
      bold: true,
    );
    _label(
      canvas,
      'y',
      _ml,
      _mt - 20,
      color: AppColors.textSecondary,
      size: 14,
      bold: true,
    );

    // 刻度
    for (var i = 0; i <= hi; i++) {
      _label(
        canvas,
        '$i',
        _ml + i * cellW,
        _mt + plotH + 14,
        color: AppColors.textSecondary,
        size: 13,
      );
      _label(
        canvas,
        '$i',
        _ml - 12,
        _mt + (hi - i) * cellH,
        color: AppColors.textSecondary,
        size: 13,
        align: TextAlign.right,
      );
    }

    Offset toCanvas(int gx, int gy) {
      return Offset(_ml + gx * cellW, _mt + plotH - gy * cellH);
    }

    // 投影线
    if (hoverX != null && hoverY != null && showProjection) {
      final hp = toCanvas(hoverX!, hoverY!);
      final projPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.4)
        ..strokeWidth = 1.5;
      _dashed(canvas, hp, Offset(hp.dx, _mt + plotH), projPaint);
      _dashed(canvas, hp, Offset(_ml, hp.dy), projPaint);
      final dotPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.66);
      canvas.drawCircle(Offset(hp.dx, _mt + plotH), 5, dotPaint);
      canvas.drawCircle(Offset(_ml, hp.dy), 5, dotPaint);
    }

    // 历史点击
    for (final cl in clicks) {
      final p = toCanvas(cl.x, cl.y);
      canvas.drawCircle(
        p,
        10,
        Paint()
          ..color = cl.correct
              ? AppColors.secondary
              : const Color(0xFFB84040).withValues(alpha: 0.66),
      );
      _label(
        canvas,
        cl.correct ? '✓' : '✗',
        p.dx,
        p.dy,
        color: Colors.white,
        size: 12,
        bold: true,
      );
    }

    // 机会用尽时揭示宝藏
    if (revealTreasure) {
      final p = toCanvas(targetX, targetY);
      canvas.drawCircle(p, 14, Paint()..color = AppColors.warning);
      _label(
        canvas,
        '💎',
        p.dx,
        p.dy,
        color: Colors.white,
        size: 18,
        emojiFont: true,
      );
    }

    // 悬停点
    if (hoverX != null && hoverY != null) {
      final hp = toCanvas(hoverX!, hoverY!);
      canvas.drawCircle(
        hp,
        12,
        Paint()..color = AppColors.primary.withValues(alpha: 0.27),
      );
      canvas.drawCircle(
        hp,
        12,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.primary,
      );
      _label(
        canvas,
        '($hoverX,$hoverY)',
        hp.dx,
        hp.dy,
        color: AppColors.primary,
        size: 12,
        bold: true,
      );
    }

    canvas.restore();
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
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
    painter.paint(canvas, Offset(dx, y - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CoordTreasurePainter oldDelegate) {
    return oldDelegate.hi != hi ||
        oldDelegate.targetX != targetX ||
        oldDelegate.targetY != targetY ||
        oldDelegate.showProjection != showProjection ||
        oldDelegate.revealTreasure != revealTreasure ||
        oldDelegate.hoverX != hoverX ||
        oldDelegate.hoverY != hoverY ||
        oldDelegate.clicks.length != clicks.length;
  }
}
