import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 面积铺砖模型（小学 · 面积 · 累积）。
class Primary23AreaTilingModel extends StatefulWidget {
  const Primary23AreaTilingModel({super.key});

  @override
  State<Primary23AreaTilingModel> createState() =>
      _Primary23AreaTilingModelState();
}

class _Primary23AreaTilingModelState extends State<Primary23AreaTilingModel> {
  int _cols = 5;
  int _rows = 4;
  int _filled = 0;
  bool _filling = false;
  bool _showFormula = false;
  bool _showFeedback = false;
  String _formulaText = expTr('5 × 4 = 20 个方格');
  Timer? _animTimer;

  int get _total => _cols * _rows;

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }

  void _resetFillInternal() {
    _animTimer?.cancel();
    _animTimer = null;
    _filled = 0;
    _filling = false;
    _showFormula = false;
    _showFeedback = false;
  }

  void _startFill() {
    if (_filling) return;
    if (_filled == _total) {
      _resetFill();
      return;
    }
    setState(() => _filling = true);
    final total = _total;
    final interval = total <= 20
        ? const Duration(milliseconds: 120)
        : total <= 35
        ? const Duration(milliseconds: 70)
        : const Duration(milliseconds: 40);
    void tick() {
      if (!mounted) return;
      final next = math.min(_filled + 1, total);
      setState(() => _filled = next);
      if (next < total) {
        _animTimer = Timer(interval, tick);
      } else {
        _animTimer = null;
        _onFillComplete();
      }
    }

    _animTimer = Timer(const Duration(milliseconds: 80), tick);
  }

  void _onFillComplete() {
    setState(() {
      _filling = false;
      _showFormula = true;
      _formulaText = expTrf('{0} × {1} = {2} 个方格', [_cols, _rows, _total]);
      _showFeedback = true;
    });
  }

  void _resetFill() {
    setState(_resetFillInternal);
  }

  void _onColsChanged(int v) {
    setState(() {
      _cols = v;
      _resetFillInternal();
    });
  }

  void _onRowsChanged(int v) {
    setState(() {
      _rows = v;
      _resetFillInternal();
    });
  }

  @override
  Widget build(BuildContext context) {
    final buttonLabel = _filling
        ? expTr('铺砖中…')
        : _filled == _total
        ? expTr('重新铺砖')
        : expTr('▶ 开始铺砖');
    final feedback =
        expTrf('你刚刚铺了 {0} 行，每行 {1} 格，共 {2} 格。\n这就是面积的本质：能容纳多少个单位正方形。\n所以这个矩形的面积 = 长 {3} × 宽 {4} = {5} 平方单位。', [_rows, _cols, _total, _cols, _rows, _total]);

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final colField = ExperimentSliderField(
                label: expTr('长度（列数）'),
                value: _cols,
                min: 1,
                max: 10,
                onChanged: _onColsChanged,
              );
              final rowField = ExperimentSliderField(
                label: expTr('宽度（行数）'),
                value: _rows,
                min: 1,
                max: 8,
                onChanged: _onRowsChanged,
              );
              if (constraints.maxWidth < 420) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [colField, rowField],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: colField),
                  const SizedBox(width: 14),
                  Expanded(child: rowField),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _CountBox(
                value: _filled,
                label: expTr('已铺方格'),
                color: const Color(0xFF2A5C8F),
              ),
              Container(width: 2, height: 50, color: AppColors.outline),
              const SizedBox(width: 14),
              _CountBox(
                value: _total,
                label: expTr('总格数'),
                color: const Color(0xFF0F6E56),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedOpacity(
                  opacity: _showFormula ? 1 : 0,
                  duration: const Duration(milliseconds: 500),
                  child: Text(
                    _formulaText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2A5C8F),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 320),
              child: SizedBox(
                height: 320,
                width: double.infinity,
                child: CustomPaint(
                  painter: _TilingPainter(
                    cols: _cols,
                    rows: _rows,
                    filled: _filled,
                  ),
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
                onPressed: _filling ? null : _startFill,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(buttonLabel),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: _resetFill,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(expTr('重置')),
              ),
            ),
          ],
        ),
        if (_showFeedback) ...[
          const SizedBox(height: 12),
          ExperimentFeedbackCard(text: feedback),
        ],
      ],
    );
  }
}

class _CountBox extends StatelessWidget {
  const _CountBox({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 36,
            height: 1.0,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _TilingPainter extends CustomPainter {
  const _TilingPainter({
    required this.cols,
    required this.rows,
    required this.filled,
  });

  final int cols;
  final int rows;
  final int filled;

  static const _blue = Color(0xFF2A5C8F);
  static const _teal = Color(0xFF0F6E56);
  static const _ink2 = Color(0xFF6B6860);
  static const _border = Color(0xFFE4E2DA);
  static const _bg = Color(0xFFF7F6F2);
  static const _surf = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const h = 320.0;

    final maxCellW = ((w - 60) / cols).floor();
    final maxCellH = ((h - 60) / rows).floor();
    final cellSize = math.min(math.min(maxCellW, maxCellH), 54).toDouble();
    final gridW = cols * cellSize;
    final gridH = rows * cellSize;
    final ox = (w - gridW) / 2;
    final oy = (h - gridH) / 2;

    _text(
      canvas,
      expTrf('← 长 {0} →', [cols]),
      ox + gridW / 2,
      oy - 18,
      color: _blue,
      size: 14,
      bold: true,
      middle: true,
    );

    canvas.save();
    canvas.translate(ox - 20, oy + gridH / 2);
    canvas.rotate(-math.pi / 2);
    _text(
      canvas,
      expTrf('↑ 宽 {0} ↓', [rows]),
      0,
      0,
      color: _teal,
      size: 14,
      bold: true,
      middle: true,
    );
    canvas.restore();

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final idx = r * cols + c;
        final x = ox + c * cellSize;
        final y = oy + r * cellSize;
        if (idx < filled) {
          final isNew = idx == filled - 1 && filled < cols * rows;
          final rect = Rect.fromLTWH(x + 1, y + 1, cellSize - 2, cellSize - 2);
          canvas.drawRect(
            rect,
            Paint()
              ..color = (isNew ? _teal : _blue).withValues(
                alpha: isNew ? 0.85 : 0.7,
              ),
          );
          canvas.drawRect(
            rect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = Colors.white.withValues(alpha: 0.6),
          );
          if (c == cols - 1 && idx < filled && r < (filled / cols).floor()) {
            _text(
              canvas,
              '$cols',
              x + cellSize / 2,
              y + cellSize / 2,
              color: _surf,
              size: math.max(10, cellSize / 3),
              bold: true,
              middle: true,
            );
          }
        } else {
          final rect = Rect.fromLTWH(x + 1, y + 1, cellSize - 2, cellSize - 2);
          canvas.drawRect(rect, Paint()..color = _bg);
          canvas.drawRect(
            rect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = _border,
          );
        }
      }
    }

    canvas.drawRect(
      Rect.fromLTWH(ox, oy, gridW, gridH),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _ink2,
    );

    final completedRows = filled ~/ cols;
    if (completedRows > 0 && completedRows <= rows) {
      _text(
        canvas,
        expTrf('{0}行 × {1}列 = {2}格', [completedRows, cols, completedRows * cols]),
        ox + gridW + 8,
        oy + completedRows * cellSize - cellSize / 2,
        color: _ink2,
        size: 12,
        middle: true,
        align: TextAlign.left,
      );
    }

    if (filled > 0 && filled < cols * rows) {
      _text(
        canvas,
        expTrf('正在铺第 {0} 格……', [filled]),
        w / 2,
        oy + gridH + 10,
        color: _teal.withValues(alpha: 0.667),
        size: 12,
      );
    }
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
    TextAlign align = TextAlign.center,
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
    painter.paint(canvas, Offset(dx, middle ? y - painter.height / 2 : y));
  }

  @override
  bool shouldRepaint(covariant _TilingPainter oldDelegate) {
    return oldDelegate.cols != cols ||
        oldDelegate.rows != rows ||
        oldDelegate.filled != filled;
  }
}
