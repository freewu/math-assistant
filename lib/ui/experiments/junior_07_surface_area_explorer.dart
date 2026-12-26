import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 几何体表面积探索器（初中 · 立体几何 · 变换）。
class Junior07SurfaceAreaExplorer extends StatefulWidget {
  const Junior07SurfaceAreaExplorer({super.key});

  @override
  State<Junior07SurfaceAreaExplorer> createState() =>
      _Junior07SurfaceAreaExplorerState();
}

class _Junior07SurfaceAreaExplorerState
    extends State<Junior07SurfaceAreaExplorer>
    with SingleTickerProviderStateMixin {
  String _shape = 'cuboid';
  String _mode = '3d';
  Map<String, int> _params = {
    'l': 5,
    'w': 3,
    'h': 4,
    'r': 3,
    'h2': 6,
    'rc': 3,
    'hc': 4,
  };

  double _rotX = 0.45;
  double _rotY = 0.6;
  double _scale3d = 1;
  bool _dragging3d = false;
  Offset _last3d = Offset.zero;

  double _netOffX = 0;
  double _netOffY = 0;
  bool _netDragging = false;
  Offset _lastNet = Offset.zero;
  double _netScale = 1;

  late final AnimationController _netAnimCtrl;
  double _animProgress = 0;

  final math.Random _rng = math.Random();
  final TextEditingController _quizInputCtrl = TextEditingController();
  double _quizAnswer = 0;
  String _quizQ = '';
  List<(String, String)> _quizParams = [];
  String _quizInputState = '';
  String _quizFeedback = '';
  int _quizFeedbackKind = 0;

  static final _defs = {
    'cuboid': [('l', expTr('长 l'), 1, 10), ('w', expTr('宽 w'), 1, 10), ('h', expTr('高 h'), 1, 10)],
    'cylinder': [('r', expTr('半径 r'), 1, 8), ('h2', expTr('高 h'), 1, 10)],
    'cone': [('rc', expTr('底面半径 r'), 1, 8), ('hc', expTr('高 h'), 1, 10)],
  };

  static final _hints = {
    'cuboid': expTr('长方体有6个面：顶面、底面、前面、后面、左面、右面。每对相对的面面积相等。'),
    'cylinder': expTr('圆柱体侧面展开后是一个矩形，长 = 2πr（底面周长），宽 = h（高）。'),
    'cone': expTr('圆锥体侧面展开后是一个扇形，母线 l = √(r²+h²) 是扇形的半径。'),
  };

  @override
  void initState() {
    super.initState();
    _netAnimCtrl =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 800),
          )
          ..addListener(_onNetTick)
          ..addStatusListener(_onNetStatus);
    _generateQuizFields();
  }

  @override
  void dispose() {
    _netAnimCtrl.dispose();
    _quizInputCtrl.dispose();
    super.dispose();
  }

  void _onNetTick() {
    final t = _netAnimCtrl.value;
    final p = t < 0.5 ? 2 * t * t : (4 - 2 * t) * t - 1;
    setState(() => _animProgress = p);
  }

  void _onNetStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      setState(() => _animProgress = 1);
    }
  }

  void _startNetAnim() {
    _netAnimCtrl.forward(from: 0);
  }

  void _setShape(String s) {
    _netAnimCtrl.stop();
    setState(() {
      _shape = s;
      _netOffX = 0;
      _netOffY = 0;
      _netScale = 1;
      _animProgress = 0;
      _generateQuizFields();
    });
    if (_mode == 'net') _startNetAnim();
  }

  void _setMode(String m) {
    _netAnimCtrl.stop();
    setState(() {
      _mode = m;
      if (m == 'net') _animProgress = 0;
    });
    if (m == 'net') _startNetAnim();
  }

  void _updateParam(String key, int val) {
    setState(() => _params = {..._params, key: val});
  }

  int _randInt(int a, int b) =>
      math.min(a, b) + _rng.nextInt((b - a).abs() + 1);

  static double _parse1(double v) => double.parse(v.toStringAsFixed(1));

  void _generateQuizFields() {
    final qShape = _shape;
    late String q;
    late double a;
    late List<(String, String)> ps;
    if (qShape == 'cuboid') {
      final l = _randInt(2, 8);
      final w = _randInt(2, 6);
      final h = _randInt(2, 8);
      final pick = _rng.nextInt(3);
      if (pick == 0) {
        q = expTrf('一个长方体，长{0}、宽{1}、高{2}，表面积是多少？', [l, w, h]);
        a = (2 * (l * w + l * h + w * h)).toDouble();
        ps = [(expTr('长'), '$l'), (expTr('宽'), '$w'), (expTr('高'), '$h')];
      } else if (pick == 1) {
        q = expTr('长方体前面和后面的面积之和是多少？');
        a = (2 * l * h).toDouble();
        ps = [(expTr('长'), '$l'), (expTr('高'), '$h')];
      } else {
        q = expTr('长方体顶面和底面的面积之和是多少？');
        a = (2 * l * w).toDouble();
        ps = [(expTr('长'), '$l'), (expTr('宽'), '$w')];
      }
    } else if (qShape == 'cylinder') {
      final r = _randInt(2, 6);
      final h2 = _randInt(3, 8);
      final pick = _rng.nextInt(3);
      if (pick == 0) {
        q = expTrf('一个圆柱体，半径{0}、高{1}，侧面展开面积是多少？（π≈3.14，答案保留1位小数）', [r, h2]);
        a = _parse1(2 * 3.14 * r * h2);
        ps = [(expTr('半径r'), '$r'), (expTr('高h'), '$h2')];
      } else if (pick == 1) {
        q = expTr('圆柱体底面圆的面积是多少？（π≈3.14，保留1位小数）');
        a = _parse1(3.14 * r * r);
        ps = [(expTr('半径r'), '$r')];
      } else {
        q = expTr('圆柱体总表面积是多少？（π≈3.14，保留1位小数）');
        a = _parse1(2 * 3.14 * r * r + 2 * 3.14 * r * h2);
        ps = [(expTr('半径r'), '$r'), (expTr('高h'), '$h2')];
      }
    } else {
      final rc = _randInt(2, 5);
      final hc = _randInt(3, 8);
      final l = math.sqrt(rc * rc + hc * hc);
      final pick = _rng.nextInt(3);
      if (pick == 0) {
        q = expTr('圆锥体侧面积是多少？（π≈3.14，母线l=√(r²+h²)，保留1位小数）');
        a = _parse1(3.14 * rc * l);
        ps = [(expTr('底面半径r'), '$rc'), (expTr('高h'), '$hc'), (expTr('母线l'), l.toStringAsFixed(2))];
      } else if (pick == 1) {
        q = expTr('圆锥体总表面积是多少？（π≈3.14，保留1位小数）');
        a = _parse1(3.14 * rc * rc + 3.14 * rc * l);
        ps = [(expTr('底面半径r'), '$rc'), (expTr('高h'), '$hc'), (expTr('母线l'), l.toStringAsFixed(2))];
      } else {
        q = expTr('圆锥体底面圆的面积是多少？（π≈3.14，保留1位小数）');
        a = _parse1(3.14 * rc * rc);
        ps = [(expTr('底面半径r'), '$rc')];
      }
    }
    _quizAnswer = a;
    _quizQ = q;
    _quizParams = ps;
    _quizInputCtrl.text = '';
    _quizInputState = '';
    _quizFeedback = '';
    _quizFeedbackKind = 0;
  }

  void _newQuiz() {
    setState(_generateQuizFields);
  }

  static String _fmtAnswer(double v) {
    if (v == v.roundToDouble()) return '${v.toInt()}';
    return '$v';
  }

  void _checkQuiz() {
    final raw = _quizInputCtrl.text.trim();
    final userVal = double.tryParse(raw);
    if (userVal == null || userVal.isNaN) {
      setState(() {
        _quizFeedback = expTr('请输入一个数字。');
        _quizFeedbackKind = 0;
      });
      return;
    }
    final diff = (userVal - _quizAnswer).abs();
    final tol = _quizAnswer.abs() * 0.02 + 0.15;
    setState(() {
      if (diff <= tol) {
        _quizInputState = 'correct';
        _quizFeedback = expTr('正确！换一题试试？点击右上角 ↻');
        _quizFeedbackKind = 1;
      } else {
        _quizInputState = 'wrong';
        _quizFeedback = expTrf('还差一点，正确答案是 {0}。再想想公式？', [_fmtAnswer(_quizAnswer)]);
        _quizFeedbackKind = 2;
      }
    });
  }

  static String _piStr(double v) => v.toStringAsFixed(1);

  String _formulaMain() {
    if (_shape == 'cuboid') return 'S = 2(lw + lh + wh)';
    if (_shape == 'cylinder') return 'S = 2πr² + 2πrh';
    return 'S = πr² + πrl';
  }

  String? _formulaSub() {
    if (_shape != 'cone') return null;
    final rc = _params['rc']!;
    final hc = _params['hc']!;
    final l = math.sqrt(rc * rc + hc * hc);
    return expTrf('母线 l = √(r²+h²) ≈ {0}', [l.toStringAsFixed(2)]);
  }

  List<(String, String, int)> _formulaParts() {
    if (_shape == 'cuboid') {
      final l = _params['l']!;
      final w = _params['w']!;
      final h = _params['h']!;
      return [
        (expTr('顶面 + 底面'), '2×$l×$w = ${2 * l * w}', 0),
        (expTr('前面 + 后面'), '2×$l×$h = ${2 * l * h}', 1),
        (expTr('左面 + 右面'), '2×$w×$h = ${2 * w * h}', 2),
      ];
    }
    if (_shape == 'cylinder') {
      final r = _params['r']!;
      final h2 = _params['h2']!;
      return [
        (expTr('顶面 + 底面'), '2π×$r² ≈ ${_piStr(2 * math.pi * r * r)}', 0),
        (expTr('侧面（矩形）'), '2π×$r×$h2 ≈ ${_piStr(2 * math.pi * r * h2)}', 1),
      ];
    }
    final rc = _params['rc']!;
    final hc = _params['hc']!;
    final l = math.sqrt(rc * rc + hc * hc);
    return [
      (expTr('底面'), 'π×$rc² ≈ ${_piStr(math.pi * rc * rc)}', 0),
      (
        expTr('侧面（扇形）'),
        'π×$rc×${l.toStringAsFixed(2)} ≈ ${_piStr(math.pi * rc * l)}',
        1,
      ),
    ];
  }

  String _totalValue() {
    if (_shape == 'cuboid') {
      final l = _params['l']!;
      final w = _params['w']!;
      final h = _params['h']!;
      return '${2 * (l * w + l * h + w * h)}';
    }
    if (_shape == 'cylinder') {
      final r = _params['r']!;
      final h2 = _params['h2']!;
      final top2 = 2 * math.pi * r * r;
      final side = 2 * math.pi * r * h2;
      return '≈ ${_piStr(top2 + side)}';
    }
    final rc = _params['rc']!;
    final hc = _params['hc']!;
    final l = math.sqrt(rc * rc + hc * hc);
    return '≈ ${_piStr(math.pi * rc * rc + math.pi * rc * l)}';
  }

  @override
  Widget build(BuildContext context) {
    final defs = _defs[_shape]!;
    return ExperimentLayout(
      children: [
        Row(
          children: [
            Expanded(
              child: _ShapeTab(
                label: expTr('长方体'),
                active: _shape == 'cuboid',
                onTap: () => _setShape('cuboid'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ShapeTab(
                label: expTr('圆柱体'),
                active: _shape == 'cylinder',
                onTap: () => _setShape('cylinder'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ShapeTab(
                label: expTr('圆锥体'),
                active: _shape == 'cone',
                onTap: () => _setShape('cone'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ModeTab(
                label: expTr('立体图'),
                active: _mode == '3d',
                onTap: () => _setMode('3d'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ModeTab(
                label: expTr('展开图'),
                active: _mode == 'net',
                onTap: () => _setMode('net'),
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
              height: 460,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _mode == '3d' ? _build3D() : _buildNet(),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Text(
                        _mode == '3d' ? expTr('拖动旋转 · 滚轮缩放') : expTr('拖动平移 · 滚轮缩放'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFFA8A69F),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('参数调整'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              for (final d in defs)
                _ParamSlider(
                  label: d.$2,
                  value: _params[d.$1]!,
                  min: d.$3,
                  max: d.$4,
                  onChanged: (v) => _updateParam(d.$1, v),
                ),
              const SizedBox(height: 8),
              Divider(color: AppColors.outline, height: 1),
              const SizedBox(height: 10),
              Text(
                expTr('提示'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _hints[_shape]!,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.8,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('表面积公式'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _formulaMain(),
                style: TextStyle(
                  fontSize: 15,
                  height: 1.8,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (_formulaSub() != null)
                Text(
                  _formulaSub()!,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              const SizedBox(height: 12),
              for (final part in _formulaParts()) ...[
                _FormulaPart(label: part.$1, value: part.$2, kind: part.$3),
                const SizedBox(height: 8),
              ],
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.outline)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        expTr('表面积 S ='),
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      _totalValue(),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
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
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      expTr('随堂测验'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: expTr('换一题'),
                    visualDensity: VisualDensity.compact,
                    onPressed: _newQuiz,
                    icon: Icon(
                      Icons.refresh,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Text(
                _quizQ,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.7,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in _quizParams)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            p.$1,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            p.$2,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _quizInputCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                      ],
                      onSubmitted: (_) => _checkQuiz(),
                      decoration: InputDecoration(
                        hintText: expTr('输入答案'),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: _quizInputState == 'correct'
                                ? _teal
                                : _quizInputState == 'wrong'
                                ? _amber
                                : AppColors.outline,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: _quizInputState == 'correct'
                                ? _teal
                                : _quizInputState == 'wrong'
                                ? _amber
                                : AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _checkQuiz, child: Text(expTr('检查'))),
                ],
              ),
              if (_quizFeedback.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _quizFeedback,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: _quizFeedbackKind == 1
                        ? _teal
                        : _quizFeedbackKind == 2
                        ? _amber
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _build3D() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) {
            _dragging3d = true;
            _last3d = e.localPosition;
          },
          onPointerMove: (e) {
            if (!_dragging3d) return;
            final dx = e.localPosition.dx - _last3d.dx;
            final dy = e.localPosition.dy - _last3d.dy;
            _last3d = e.localPosition;
            setState(() {
              _rotY += dx * 0.012;
              _rotX += dy * 0.012;
            });
          },
          onPointerUp: (_) => _dragging3d = false,
          onPointerCancel: (_) => _dragging3d = false,
          onPointerSignal: (e) {
            if (e is PointerScrollEvent) {
              setState(() {
                _scale3d = math.max(
                  0.5,
                  math.min(2.5, _scale3d - e.scrollDelta.dy * 0.001),
                );
              });
            }
          },
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _Solid3DPainter(
              shape: _shape,
              params: _params,
              rotX: _rotX,
              rotY: _rotY,
              scale3d: _scale3d,
            ),
          ),
        );
      },
    );
  }

  Widget _buildNet() {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _netDragging = true;
        _lastNet = e.localPosition;
      },
      onPointerMove: (e) {
        if (!_netDragging) return;
        final dx = e.localPosition.dx - _lastNet.dx;
        final dy = e.localPosition.dy - _lastNet.dy;
        _lastNet = e.localPosition;
        setState(() {
          _netOffX += dx;
          _netOffY += dy;
        });
      },
      onPointerUp: (_) => _netDragging = false,
      onPointerCancel: (_) => _netDragging = false,
      onPointerSignal: (e) {
        if (e is PointerScrollEvent) {
          setState(() {
            _netScale = math.max(
              0.4,
              math.min(3.0, _netScale - e.scrollDelta.dy * 0.001),
            );
          });
        }
      },
      child: CustomPaint(
        painter: _NetPainter(
          shape: _shape,
          params: _params,
          progress: _animProgress,
          offX: _netOffX,
          offY: _netOffY,
          scale: _netScale,
        ),
      ),
    );
  }
}

const _teal = Color(0xFF0F6E56);
const _amber = Color(0xFF854F0B);

class _ShapeTab extends StatelessWidget {
  const _ShapeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.surface : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? AppColors.outline : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? AppColors.textPrimary : AppColors.outline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: active ? AppColors.surface : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ParamSlider extends StatelessWidget {
  const _ParamSlider({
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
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
              trackHeight: 3,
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
      ),
    );
  }
}

class _FormulaPart extends StatelessWidget {
  const _FormulaPart({
    required this.label,
    required this.value,
    required this.kind,
  });

  final String label;
  final String value;
  final int kind;

  @override
  Widget build(BuildContext context) {
    final bg = kind == 0
        ? const Color(0xFFE8F0F8)
        : kind == 1
        ? const Color(0xFFE1F5EE)
        : const Color(0xFFFAEEDA);
    final fg = kind == 0
        ? const Color(0xFF0C447C)
        : kind == 1
        ? const Color(0xFF085041)
        : const Color(0xFF633806);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

typedef _P3 = ({double x, double y, double z});

class _Solid3DPainter extends CustomPainter {
  const _Solid3DPainter({
    required this.shape,
    required this.params,
    required this.rotX,
    required this.rotY,
    required this.scale3d,
  });

  final String shape;
  final Map<String, int> params;
  final double rotX;
  final double rotY;
  final double scale3d;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final cx = size.width / 2;
    final cy = size.height / 2;
    if (shape == 'cuboid') {
      _renderCuboid(canvas, cx, cy);
    } else if (shape == 'cylinder') {
      _renderCylinder(canvas, cx, cy);
    } else {
      _renderCone(canvas, cx, cy);
    }
  }

  _P3 _proj(_P3 p, double cx, double cy) {
    final cosX = math.cos(rotX);
    final sinX = math.sin(rotX);
    final cosY = math.cos(rotY);
    final sinY = math.sin(rotY);
    final x = p.x;
    final y = p.y;
    final z = p.z;
    final y2 = y * cosX - z * sinX;
    final z2 = y * sinX + z * cosX;
    final x3 = x * cosY + z2 * sinY;
    final z3 = -x * sinY + z2 * cosY;
    final persp = 1 + z3 * 0.002;
    return (x: cx + x3 * scale3d / persp, y: cy - y2 * scale3d / persp, z: z3);
  }

  List<_P3>? _drawFace(
    Canvas canvas,
    List<_P3> pts3d,
    Color fill,
    Color stroke,
    double cx,
    double cy,
  ) {
    final proj = [for (final p in pts3d) _proj(p, cx, cy)];
    final ax = proj[1].x - proj[0].x;
    final ay = proj[1].y - proj[0].y;
    final bx = proj[2].x - proj[0].x;
    final by = proj[2].y - proj[0].y;
    if (ax * by - ay * bx > 0) return null;
    final path = Path()..moveTo(proj[0].x, proj[0].y);
    for (var i = 1; i < proj.length; i++) {
      path.lineTo(proj[i].x, proj[i].y);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = stroke,
    );
    return proj;
  }

  void _labelFace(
    Canvas canvas,
    List<_P3>? proj,
    String text,
    String sub,
    Color color,
  ) {
    if (proj == null) return;
    var sx = 0.0;
    var sy = 0.0;
    for (final p in proj) {
      sx += p.x;
      sy += p.y;
    }
    final cx = sx / proj.length;
    final cy = sy / proj.length;
    _text(
      canvas,
      text,
      cx,
      cy - 7,
      color: color,
      size: 11,
      weight: FontWeight.w500,
    );
    _text(canvas, sub, cx, cy + 7, color: color, size: 10);
  }

  void _renderCuboid(Canvas canvas, double cx, double cy) {
    final l = params['l']!;
    final w = params['w']!;
    final h = params['h']!;
    const s = 36.0;
    final hl = l * s / 2;
    final hw = w * s / 2;
    final hh = h * s / 2;
    final corners = <_P3>[
      (x: -hl, y: -hh, z: -hw),
      (x: hl, y: -hh, z: -hw),
      (x: hl, y: hh, z: -hw),
      (x: -hl, y: hh, z: -hw),
      (x: -hl, y: -hh, z: hw),
      (x: hl, y: -hh, z: hw),
      (x: hl, y: hh, z: hw),
      (x: -hl, y: hh, z: hw),
    ];
    final faces = <(List<int>, Color, Color, Color, String, String)>[
      (
        [4, 5, 6, 7],
        const Color(0xFFE1F5EE),
        const Color(0xFF0F6E56),
        const Color(0xFF085041),
        expTr('前面'),
        '$l×$h=${l * h}',
      ),
      (
        [1, 0, 3, 2],
        const Color(0xFFE1F5EE),
        const Color(0xFF0F6E56),
        const Color(0xFF085041),
        expTr('后面'),
        '$l×$h=${l * h}',
      ),
      (
        [0, 1, 5, 4],
        const Color(0xFFFAEEDA),
        const Color(0xFF854F0B),
        const Color(0xFF633806),
        expTr('底面'),
        '$l×$w=${l * w}',
      ),
      (
        [3, 7, 6, 2],
        const Color(0xFFE6F1FB),
        const Color(0xFF185FA5),
        const Color(0xFF0C447C),
        expTr('顶面'),
        '$l×$w=${l * w}',
      ),
      (
        [0, 4, 7, 3],
        const Color(0xFFF5E8FB),
        const Color(0xFF7040A0),
        const Color(0xFF4A2080),
        expTr('左面'),
        '$w×$h=${w * h}',
      ),
      (
        [1, 2, 6, 5],
        const Color(0xFFF5E8FB),
        const Color(0xFF7040A0),
        const Color(0xFF4A2080),
        expTr('右面'),
        '$w×$h=${w * h}',
      ),
    ];
    final projs = <List<_P3>?>[];
    for (final f in faces) {
      projs.add(
        _drawFace(
          canvas,
          [for (final i in f.$1) corners[i]],
          f.$2,
          f.$3,
          cx,
          cy,
        ),
      );
    }
    for (var i = 0; i < faces.length; i++) {
      _labelFace(canvas, projs[i], faces[i].$5, faces[i].$6, faces[i].$4);
    }
  }

  void _renderCylinder(Canvas canvas, double cx, double cy) {
    final r = params['r']!;
    final h2 = params['h2']!;
    final rBig = r * 32.0;
    final height = h2 * 28.0;
    final ry = rBig * 0.35;
    final top = -height / 2;
    final bot = height / 2;
    const segs = 48;
    final pts = <Offset>[
      for (var i = 0; i < segs; i++)
        () {
          final a = i / segs * 2 * math.pi;
          return Offset(math.cos(a) * rBig, math.sin(a) * ry);
        }(),
    ];
    final topPts = <_P3>[for (final p in pts) (x: p.dx, y: top, z: p.dy)];
    final botPts = <_P3>[for (final p in pts) (x: p.dx, y: bot, z: p.dy)];

    final projBot = [for (final p in botPts) _proj(p, cx, cy)];
    final botPath = Path()..moveTo(projBot[0].x, projBot[0].y);
    for (var i = 1; i < projBot.length; i++) {
      botPath.lineTo(projBot[i].x, projBot[i].y);
    }
    botPath.close();
    canvas.drawPath(botPath, Paint()..color = const Color(0xFFFAEEDA));
    canvas.drawPath(
      botPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF854F0B),
    );
    final bc = _avg(projBot);
    _text(
      canvas,
      expTr('底面'),
      bc.dx,
      bc.dy - 6,
      color: const Color(0xFF633806),
      size: 11,
      weight: FontWeight.w500,
    );
    _text(
      canvas,
      'πr²≈${(math.pi * r * r).toStringAsFixed(1)}',
      bc.dx,
      bc.dy + 7,
      color: const Color(0xFF633806),
      size: 10,
    );

    final lBot = _proj(botPts[24], cx, cy);
    final lTop = _proj(topPts[24], cx, cy);
    final rBot = _proj(botPts[0], cx, cy);
    final rTop = _proj(topPts[0], cx, cy);
    final sidePath = Path()
      ..moveTo(lBot.x, lBot.y)
      ..lineTo(lTop.x, lTop.y)
      ..lineTo(rTop.x, rTop.y)
      ..lineTo(rBot.x, rBot.y)
      ..close();
    canvas.drawPath(sidePath, Paint()..color = const Color(0xFFE1F5EE));
    canvas.drawPath(
      sidePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF0F6E56),
    );
    final sc = _avg([lBot, lTop, rTop, rBot]);
    _text(
      canvas,
      expTr('侧面'),
      sc.dx,
      sc.dy - 6,
      color: const Color(0xFF085041),
      size: 11,
      weight: FontWeight.w500,
    );
    _text(
      canvas,
      '2πr·h≈${(2 * math.pi * r * h2).toStringAsFixed(1)}',
      sc.dx,
      sc.dy + 7,
      color: const Color(0xFF085041),
      size: 10,
    );

    final projTop = [for (final p in topPts) _proj(p, cx, cy)];
    final topPath = Path()..moveTo(projTop[0].x, projTop[0].y);
    for (var i = 1; i < projTop.length; i++) {
      topPath.lineTo(projTop[i].x, projTop[i].y);
    }
    topPath.close();
    canvas.drawPath(topPath, Paint()..color = const Color(0xFFE6F1FB));
    canvas.drawPath(
      topPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF185FA5),
    );
    final tc = _avg(projTop);
    _text(
      canvas,
      expTr('顶面'),
      tc.dx,
      tc.dy - 6,
      color: const Color(0xFF0C447C),
      size: 11,
      weight: FontWeight.w500,
    );
    _text(
      canvas,
      'πr²≈${(math.pi * r * r).toStringAsFixed(1)}',
      tc.dx,
      tc.dy + 7,
      color: const Color(0xFF0C447C),
      size: 10,
    );
  }

  void _renderCone(Canvas canvas, double cx, double cy) {
    final rc = params['rc']!;
    final hc = params['hc']!;
    final rBig = rc * 32.0;
    final height = hc * 28.0;
    final ry = rBig * 0.35;
    final apex = (x: 0.0, y: -height / 2, z: 0.0);
    const segs = 48;
    final basePts = <_P3>[
      for (var i = 0; i < segs; i++)
        () {
          final a = i / segs * 2 * math.pi;
          return (x: math.cos(a) * rBig, y: height / 2, z: math.sin(a) * ry);
        }(),
    ];
    final projBase = [for (final p in basePts) _proj(p, cx, cy)];
    final basePath = Path()..moveTo(projBase[0].x, projBase[0].y);
    for (var i = 1; i < projBase.length; i++) {
      basePath.lineTo(projBase[i].x, projBase[i].y);
    }
    basePath.close();
    canvas.drawPath(basePath, Paint()..color = const Color(0xFFFAEEDA));
    canvas.drawPath(
      basePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF854F0B),
    );
    final bc = _avg(projBase);
    _text(
      canvas,
      expTr('底面'),
      bc.dx,
      bc.dy,
      color: const Color(0xFF633806),
      size: 11,
      weight: FontWeight.w500,
    );
    _text(
      canvas,
      'πr²≈${(math.pi * rc * rc).toStringAsFixed(1)}',
      bc.dx,
      bc.dy + 14,
      color: const Color(0xFF633806),
      size: 10,
    );

    final projApex = _proj(apex, cx, cy);
    final projL = _proj(basePts[24], cx, cy);
    final projR = _proj(basePts[0], cx, cy);
    final sidePath = Path()..moveTo(projApex.x, projApex.y);
    for (final p in projBase) {
      sidePath.lineTo(p.x, p.y);
    }
    sidePath.close();
    canvas.drawPath(sidePath, Paint()..color = const Color(0xFFE1F5EE));
    canvas.drawPath(
      sidePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF0F6E56),
    );
    final l = math.sqrt(rc * rc + hc * hc);
    final scx = (projApex.x + projL.x + projR.x) / 3;
    final scy = (projApex.y + projL.y + projR.y) / 3 - 10;
    _text(
      canvas,
      expTr('侧面'),
      scx,
      scy,
      color: const Color(0xFF085041),
      size: 11,
      weight: FontWeight.w500,
    );
    _text(
      canvas,
      'πrl≈${(math.pi * rc * l).toStringAsFixed(1)}',
      scx,
      scy + 13,
      color: const Color(0xFF085041),
      size: 10,
    );
  }

  Offset _avg(List<_P3> pts) {
    var sx = 0.0;
    var sy = 0.0;
    for (final p in pts) {
      sx += p.x;
      sy += p.y;
    }
    return Offset(sx / pts.length, sy / pts.length);
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    FontWeight weight = FontWeight.w400,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(x - painter.width / 2, y - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _Solid3DPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.params != params ||
      oldDelegate.rotX != rotX ||
      oldDelegate.rotY != rotY ||
      oldDelegate.scale3d != scale3d;
}

class _NetPainter extends CustomPainter {
  const _NetPainter({
    required this.shape,
    required this.params,
    required this.progress,
    required this.offX,
    required this.offY,
    required this.scale,
  });

  final String shape;
  final Map<String, int> params;
  final double progress;
  final double offX;
  final double offY;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2 + offX, size.height / 2 + offY);
    canvas.scale(scale);
    final p = progress;
    if (shape == 'cuboid') {
      _netCuboid(canvas, p);
    } else if (shape == 'cylinder') {
      _netCylinder(canvas, p);
    } else {
      _netCone(canvas, p);
    }
    canvas.restore();
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  void _rect(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    Color fill,
    Color stroke,
  ) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      const Radius.circular(3),
    );
    canvas.drawRRect(r, Paint()..color = fill);
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = stroke,
    );
  }

  void _ellipse(
    Canvas canvas,
    double cx,
    double cy,
    double rx,
    double ry,
    Color fill,
    Color stroke,
  ) {
    final rect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: rx * 2,
      height: ry * 2,
    );
    canvas.drawOval(rect, Paint()..color = fill);
    canvas.drawOval(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = stroke,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    double opacity = 1,
    FontWeight weight = FontWeight.w400,
  }) {
    if (opacity <= 0) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: opacity.clamp(0.0, 1.0).toDouble()),
          fontSize: size,
          fontWeight: weight,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(x - painter.width / 2, y - painter.height / 2),
    );
  }

  void _faceLabel(
    Canvas canvas,
    double cx,
    double cy,
    String name,
    String dim,
    Color color,
    double opacity,
  ) {
    _text(
      canvas,
      name,
      cx,
      cy - 7,
      color: color,
      size: 11,
      weight: FontWeight.w500,
      opacity: opacity,
    );
    _text(canvas, dim, cx, cy + 7, color: color, size: 10, opacity: opacity);
  }

  void _netCuboid(Canvas canvas, double p) {
    final l = params['l']!;
    final w = params['w']!;
    final h = params['h']!;
    const s = 28.0;
    final gap = 4 * p;
    final lS = l * s;
    final wS = w * s;
    final hS = h * s;
    const ox = 0.0;
    const oy = 0.0;
    final op = p > 0.5 ? (p - 0.5) * 2 : 0.0;
    final faces =
        <(double, double, double, double, Color, Color, Color, String, String)>[
          (
            ox,
            oy - wS - gap,
            lS,
            wS,
            const Color(0xFFE6F1FB),
            const Color(0xFF185FA5),
            const Color(0xFF0C447C),
            expTr('顶面'),
            '$l×$w=${l * w}',
          ),
          (
            ox,
            oy,
            lS,
            hS,
            const Color(0xFFE1F5EE),
            const Color(0xFF0F6E56),
            const Color(0xFF085041),
            expTr('前面'),
            '$l×$h=${l * h}',
          ),
          (
            ox,
            oy + hS + gap,
            lS,
            wS,
            const Color(0xFFFAEEDA),
            const Color(0xFF854F0B),
            const Color(0xFF633806),
            expTr('底面'),
            '$l×$w=${l * w}',
          ),
          (
            ox - wS - gap,
            oy,
            wS,
            hS,
            const Color(0xFFF5E8FB),
            const Color(0xFF7040A0),
            const Color(0xFF4A2080),
            expTr('左面'),
            '$w×$h=${w * h}',
          ),
          (
            ox + lS + gap,
            oy,
            wS,
            hS,
            const Color(0xFFF5E8FB),
            const Color(0xFF7040A0),
            const Color(0xFF4A2080),
            expTr('右面'),
            '$w×$h=${w * h}',
          ),
          (
            ox,
            oy + hS + wS + gap * 2,
            lS,
            hS,
            const Color(0xFFE1F5EE),
            const Color(0xFF0F6E56),
            const Color(0xFF085041),
            expTr('后面'),
            '$l×$h=${l * h}',
          ),
        ];
    final startCY = 0 + hS / 2;
    for (final f in faces) {
      final fy = _lerp(startCY - f.$4 / 2, f.$2, p);
      _rect(canvas, f.$1, fy, f.$3, f.$4, f.$5, f.$6);
      _faceLabel(canvas, f.$1 + f.$3 / 2, fy + f.$4 / 2, f.$8, f.$9, f.$7, op);
    }
  }

  void _netCylinder(Canvas canvas, double p) {
    final r = params['r']!;
    final h2 = params['h2']!;
    final rw = r * 20.0;
    final rh = r * 10.0;
    final rectW = (2 * math.pi * r * 18).roundToDouble();
    final rectH = h2 * 20.0;
    final gap = 5 * p;
    final op = p > 0.4 ? (p - 0.4) / 0.6 : 0.0;
    final topY = -rh - rectH / 2 - gap;
    final midY = -rectH / 2;
    final botY = rectH / 2 + gap;
    final topCurY = _lerp(-rectH / 2, topY + rh, p);
    _rect(
      canvas,
      -rectW / 2,
      midY,
      rectW,
      rectH,
      const Color(0xFFE1F5EE),
      const Color(0xFF0F6E56),
    );
    final op2 = p > 0.3 ? (p - 0.3) / 0.7 : 0.0;
    _text(
      canvas,
      expTr('侧面（展开矩形）'),
      0,
      0,
      color: const Color(0xFF085041),
      size: 11,
      weight: FontWeight.w500,
      opacity: op2,
    );
    _text(
      canvas,
      '2πr×h≈${(2 * math.pi * r * h2).toStringAsFixed(1)}',
      0,
      14,
      color: const Color(0xFF085041),
      size: 10,
      opacity: op2,
    );
    _ellipse(
      canvas,
      0,
      topCurY,
      rw,
      rh,
      const Color(0xFFE6F1FB),
      const Color(0xFF185FA5),
    );
    _text(
      canvas,
      expTr('顶面'),
      0,
      topCurY - 6,
      color: const Color(0xFF0C447C),
      size: 11,
      weight: FontWeight.w500,
      opacity: op,
    );
    _text(
      canvas,
      'πr²≈${(math.pi * r * r).toStringAsFixed(1)}',
      0,
      topCurY + 8,
      color: const Color(0xFF0C447C),
      size: 10,
      opacity: op,
    );
    final botCurY = _lerp(rectH / 2, botY + rh, p);
    _ellipse(
      canvas,
      0,
      botCurY,
      rw,
      rh,
      const Color(0xFFFAEEDA),
      const Color(0xFF854F0B),
    );
    _text(
      canvas,
      expTr('底面'),
      0,
      botCurY - 6,
      color: const Color(0xFF633806),
      size: 11,
      weight: FontWeight.w500,
      opacity: op,
    );
    _text(
      canvas,
      'πr²≈${(math.pi * r * r).toStringAsFixed(1)}',
      0,
      botCurY + 8,
      color: const Color(0xFF633806),
      size: 10,
      opacity: op,
    );
  }

  void _netCone(Canvas canvas, double p) {
    final rc = params['rc']!;
    final hc = params['hc']!;
    final slant = math.sqrt(rc * rc + hc * hc);
    final rBig = slant * 24;
    final theta = rc / slant;
    final sectorAngle = 2 * math.pi * theta;
    final startA = -math.pi / 2 - sectorAngle / 2;
    final endA = -math.pi / 2 + sectorAngle / 2;
    final large = sectorAngle > math.pi;
    final spread = p * 70;
    final scy = -spread / 2;
    final x1 = rBig * math.cos(startA);
    final y1 = rBig * math.sin(startA) + scy;
    final x2 = rBig * math.cos(endA);
    final y2 = rBig * math.sin(endA) + scy;
    final path = Path()
      ..moveTo(0, scy)
      ..lineTo(x1, y1)
      ..arcToPoint(
        Offset(x2, y2),
        radius: Radius.circular(rBig),
        largeArc: large,
        clockwise: true,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFE1F5EE));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF0F6E56),
    );
    final op = p > 0.4 ? (p - 0.4) / 0.6 : 0.0;
    _text(
      canvas,
      expTr('侧面（扇形）'),
      0,
      scy + rBig * 0.45,
      color: const Color(0xFF085041),
      size: 11,
      weight: FontWeight.w500,
      opacity: op,
    );
    _text(
      canvas,
      'πrl≈${(math.pi * rc * slant).toStringAsFixed(1)}',
      0,
      scy + rBig * 0.45 + 14,
      color: const Color(0xFF085041),
      size: 10,
      opacity: op,
    );
    final bRw = rc * 22.0;
    final bRh = rc * 11.0;
    final botCY = scy + rBig * 0.85 + spread * 0.3;
    _ellipse(
      canvas,
      0,
      botCY,
      bRw,
      bRh,
      const Color(0xFFFAEEDA),
      const Color(0xFF854F0B),
    );
    final opBot = p > 0.5 ? (p - 0.5) * 2 : 0.0;
    _text(
      canvas,
      expTr('底面'),
      0,
      botCY - 6,
      color: const Color(0xFF633806),
      size: 11,
      weight: FontWeight.w500,
      opacity: opBot,
    );
    _text(
      canvas,
      'πr²≈${(math.pi * rc * rc).toStringAsFixed(1)}',
      0,
      botCY + 8,
      color: const Color(0xFF633806),
      size: 10,
      opacity: opBot,
    );
  }

  @override
  bool shouldRepaint(covariant _NetPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.params != params ||
      oldDelegate.progress != progress ||
      oldDelegate.offX != offX ||
      oldDelegate.offY != offY ||
      oldDelegate.scale != scale;
}
