import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 乘法数组实验室（小学 · 乘法 · 比较）。
///
/// 点阵旋转动画演示乘法交换律：行列互换后点的总数不变。
class Primary01MultiplicationArray extends StatefulWidget {
  const Primary01MultiplicationArray({super.key});

  @override
  State<Primary01MultiplicationArray> createState() =>
      _Primary01MultiplicationArrayState();
}

class _Primary01MultiplicationArrayState
    extends State<Primary01MultiplicationArray>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  int _rows = 3;
  int _cols = 4;
  bool _rotated = false;
  bool _hasRotated = false;
  bool _showFeedback = false;
  bool _showInsight = false;
  int _exploredCount = 0;
  double _fromAngle = 0;
  double _toAngle = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addStatusListener(_onAnimationStatus);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    setState(() {
      _rotated = !_rotated;
      _hasRotated = true;
      _showFeedback = true;
      _showInsight = true;
    });
  }

  void _toggleRotate() {
    if (_controller.isAnimating) return;
    _fromAngle = _rotated ? 1 : 0;
    _toAngle = _rotated ? 0 : 1;
    _controller.forward(from: 0);
  }

  void _resetRotation() {
    _controller.stop();
    _controller.value = 0;
    _fromAngle = 0;
    _toAngle = 0;
    _rotated = false;
  }

  void _updateDimensions({int? rows, int? cols}) {
    setState(() {
      if (rows != null) _rows = rows;
      if (cols != null) _cols = cols;
      _resetRotation();
      _exploredCount++;
      if (_exploredCount >= 3 && _hasRotated) _showInsight = true;
    });
  }

  void _resetView() {
    setState(() {
      _resetRotation();
      _hasRotated = false;
      _showFeedback = false;
      _showInsight = false;
    });
  }

  String get _equation => '$_rows × $_cols = ${_rows * _cols}';

  String get _feedbackText {
    final total = _rows * _cols;
    if (_rotated) {
      return expTrf('旋转后变成了 {0} 行 × {1} 列，但总数还是 {2} 个。\n原来 {3} × {4} = {5} × {6} = {7}！', [_cols, _rows, total, _rows, _cols, _cols, _rows, total]);
    }
    return expTrf('转回来：{0} 行 × {1} 列 = {2}，和旋转后一样！', [_rows, _cols, total]);
  }

  String get _insightText {
    final total = _rows * _cols;
    return expTrf('🔍 你发现了乘法交换律：{0}×{1} = {2}×{3} = {4}\n无论怎么旋转点阵，点的总数永远不变。改变行列数再试试！', [_rows, _cols, _cols, _rows, total]);
  }

  @override
  Widget build(BuildContext context) {
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Row(
            children: [
              Expanded(
                child: ExperimentSliderField(
                  label: expTr('行数（几行）'),
                  value: _rows,
                  min: 1,
                  max: 9,
                  onChanged: (v) => _updateDimensions(rows: v),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: ExperimentSliderField(
                  label: expTr('列数（每行几个）'),
                  value: _cols,
                  min: 1,
                  max: 9,
                  onChanged: (v) => _updateDimensions(cols: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _equation,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                expTrf('（{0}行，每行{1}个）', [_rows, _cols]),
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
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
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final eased = Curves.easeOutCubic.transform(
                    _controller.value,
                  );
                  final angle = _fromAngle + (_toAngle - _fromAngle) * eased;
                  return CustomPaint(
                    painter: _DotArrayPainter(
                      rows: _rows,
                      cols: _cols,
                      angle: angle,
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
                onPressed: _toggleRotate,
                child: Text(expTr('↻ 旋转点阵（验证交换律）')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: _resetView,
                child: Text(expTr('重置')),
              ),
            ),
          ],
        ),
        if (_showFeedback) ...[
          const SizedBox(height: 12),
          ExperimentFeedbackCard(text: _feedbackText),
        ],
        if (_showInsight) ...[
          const SizedBox(height: 12),
          ExperimentFeedbackCard(text: _insightText, insight: true),
        ],
      ],
    );
  }
}

class _DotArrayPainter extends CustomPainter {
  const _DotArrayPainter({
    required this.rows,
    required this.cols,
    required this.angle,
  });

  final int rows;
  final int cols;

  /// 0 表示原始排列，1 表示旋转 90° 后的排列。
  final double angle;

  static const double _dotRadius = 13;
  static const double _dotGap = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final t = angle.clamp(0.0, 1.0);
    final stride = _dotRadius * 2 + _dotGap;
    final gridW = (cols - 1) * stride + _dotRadius * 2;
    final gridH = (rows - 1) * stride + _dotRadius * 2;
    final scale = math.min(
      1.0,
      math.min((size.width - 32) / gridW, (size.height - 56) / gridH),
    );
    final radius = _dotRadius * scale;
    final step = stride * scale;
    final cx = size.width / 2;
    final cy = size.height / 2 + 4;

    final paint = Paint()..style = PaintingStyle.fill;
    final startColor = AppColors.primary;
    final endColor = AppColors.secondary;

    for (var r = 0; r < rows; r++) {
      final rowCenter = r - (rows - 1) / 2;
      final color = Color.lerp(startColor, endColor, r / rows)!;
      paint.color = color;
      for (var c = 0; c < cols; c++) {
        final colCenter = c - (cols - 1) / 2;
        // 未旋转：rows × cols；旋转后：cols × rows。
        final x0 = cx + colCenter * step;
        final y0 = cy + rowCenter * step;
        final x1 = cx - rowCenter * step;
        final y1 = cy + colCenter * step;
        final px = x0 + (x1 - x0) * t;
        final py = y0 + (y1 - y0) * t;
        canvas.drawCircle(Offset(px, py), radius, paint);
      }
    }

    if (t < 0.5) {
      _paintText(
        canvas,
        expTrf('← {0} 列 →', [cols]),
        Offset(cx, 8),
        color: AppColors.textSecondary,
        fontSize: 13,
        align: TextAlign.center,
      );
      canvas.save();
      canvas.translate(18, cy);
      canvas.rotate(-math.pi / 2);
      _paintText(
        canvas,
        expTrf('↑{0}行↓', [rows]),
        Offset.zero,
        color: AppColors.textSecondary,
        fontSize: 13,
        align: TextAlign.center,
      );
      canvas.restore();
    }

    _paintText(
      canvas,
      expTrf('共 {0} 个', [rows * cols]),
      Offset(size.width - 18, size.height - 22),
      color: AppColors.primary,
      fontSize: 15,
      fontWeight: FontWeight.w700,
      align: TextAlign.right,
    );
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset position, {
    required Color color,
    required double fontSize,
    FontWeight? fontWeight,
    TextAlign align = TextAlign.left,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = switch (align) {
      TextAlign.center => Offset(position.dx - painter.width / 2, position.dy),
      TextAlign.right => Offset(
        position.dx - painter.width,
        position.dy - painter.height / 2,
      ),
      _ => position,
    };
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _DotArrayPainter oldDelegate) {
    return oldDelegate.rows != rows ||
        oldDelegate.cols != cols ||
        oldDelegate.angle != angle;
  }
}
