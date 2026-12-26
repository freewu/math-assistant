import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 合并同类项归类器（初中 · 代数式 · 分解）。
class Junior10CombineLikeTerms extends StatefulWidget {
  const Junior10CombineLikeTerms({super.key});

  @override
  State<Junior10CombineLikeTerms> createState() =>
      _Junior10CombineLikeTermsState();
}

class _Term {
  const _Term({required this.text, required this.type, required this.coeff});

  final String text;
  final String type;
  final int coeff;
}

class _ExprSet {
  const _ExprSet({required this.expr, required this.terms});

  final String expr;
  final List<_Term> terms;
}

class _DragData {
  const _DragData({required this.term, required this.origin});

  final _Term term;
  final String origin;
}

class _Junior10CombineLikeTermsState extends State<Junior10CombineLikeTerms> {
  static const _exprSets = [
    _ExprSet(
      expr: '3x + 2y - x + 5y + 4',
      terms: [
        _Term(text: '3x', type: 'x', coeff: 3),
        _Term(text: '-x', type: 'x', coeff: -1),
        _Term(text: '2y', type: 'y', coeff: 2),
        _Term(text: '5y', type: 'y', coeff: 5),
        _Term(text: '4', type: 'const', coeff: 4),
      ],
    ),
    _ExprSet(
      expr: '2x² + 3x - x² + 4x - 1',
      terms: [
        _Term(text: '2x²', type: 'x²', coeff: 2),
        _Term(text: '-x²', type: 'x²', coeff: -1),
        _Term(text: '3x', type: 'x', coeff: 3),
        _Term(text: '4x', type: 'x', coeff: 4),
        _Term(text: '-1', type: 'const', coeff: -1),
      ],
    ),
    _ExprSet(
      expr: '4ab - 2a + 3ab + 5a - ab',
      terms: [
        _Term(text: '4ab', type: 'ab', coeff: 4),
        _Term(text: '3ab', type: 'ab', coeff: 3),
        _Term(text: '-ab', type: 'ab', coeff: -1),
        _Term(text: '-2a', type: 'a', coeff: -2),
        _Term(text: '5a', type: 'a', coeff: 5),
      ],
    ),
    _ExprSet(
      expr: 'x² + 2xy - 3x² + xy + 7',
      terms: [
        _Term(text: 'x²', type: 'x²', coeff: 1),
        _Term(text: '-3x²', type: 'x²', coeff: -3),
        _Term(text: '2xy', type: 'xy', coeff: 2),
        _Term(text: 'xy', type: 'xy', coeff: 1),
        _Term(text: '7', type: 'const', coeff: 7),
      ],
    ),
  ];

  static const _typeColors = <String, Color>{
    'x': Color(0xFFC06000),
    'x²': Color(0xFF1A5CB5),
    'y': Color(0xFF0A7A50),
    'const': Color(0xFF7B3F9E),
    'xy': Color(0xFF854F0B),
    'ab': Color(0xFFB84040),
    'a': Color(0xFF0F6E56),
  };

  static const _typeBg = <String, Color>{
    'x': Color(0xFFFFF0D0),
    'x²': Color(0xFFE0ECFF),
    'y': Color(0xFFD0F0E0),
    'const': Color(0xFFF3E8FF),
    'xy': Color(0xFFFAEEDA),
    'ab': Color(0xFFFFF0F0),
    'a': Color(0xFFE1F5EE),
  };

  static final _defaultResult = expTr('将所有项归类后，结果将自动出现');
  static final _defaultFeedback = expTr('同类项：含有相同字母且字母的指数相同的项，可以合并（系数相加）。常数项也是同类。');

  int _exprIdx = 0;
  List<String> _types = [];
  Map<String, List<_Term>> _buckets = {};
  String _resultText = _defaultResult;
  String _fb = _defaultFeedback;

  @override
  void initState() {
    super.initState();
    _loadExpr();
  }

  _ExprSet get _current => _exprSets[_exprIdx];

  void _loadExpr() {
    final ex = _current;
    _types = <String>[];
    for (final t in ex.terms) {
      if (!_types.contains(t.type)) _types.add(t.type);
    }
    _buckets = {for (final t in _types) t: <_Term>[]};
    _resultText = _defaultResult;
  }

  void _reset() {
    setState(_loadExpr);
  }

  void _newExpr() {
    setState(() {
      _exprIdx = (_exprIdx + 1) % _exprSets.length;
      _loadExpr();
    });
  }

  static String _typeLabel(String type) => type == 'const' ? expTr('常数项') : expTrf('{0}类', [type]);

  List<_Term> get _placedTerms => [
    for (final items in _buckets.values) ...items,
  ];

  void _onDrop(_DragData data, String toType) {
    setState(() {
      if (data.origin != 'pool') {
        final originList = _buckets[data.origin] ?? <_Term>[];
        _buckets[data.origin] = [
          for (final t in originList)
            if (t.text != data.term.text) t,
        ];
      }
      final dest = [...?_buckets[toType]];
      _buckets.putIfAbsent(toType, () => <_Term>[]);
      if (!dest.any((t) => t.text == data.term.text)) {
        dest.add(data.term);
        _buckets[toType] = dest;
        if (data.term.type != toType) {
          _fb =
              expTrf('注意："{0}" 是 {1}，不是 {2}！应该放到正确的格子里。', [data.term.text, _typeLabel(data.term.type), _typeLabel(toType)]);
        }
      }
      _checkResult();
    });
  }

  void _checkResult() {
    final ex = _current;
    final totalPlaced = _placedTerms.length;
    if (totalPlaced < ex.terms.length) return;
    final parts = <String>[];
    for (final type in _types) {
      final items = _buckets[type] ?? <_Term>[];
      var sum = 0;
      for (final t in items) {
        sum += t.coeff;
      }
      if (sum == 0) continue;
      final varStr = type == 'const' ? '' : type;
      if (sum == 1 && varStr.isNotEmpty) {
        parts.add(varStr);
      } else if (sum == -1 && varStr.isNotEmpty) {
        parts.add('-$varStr');
      } else {
        parts.add('$sum$varStr');
      }
    }
    final joined = parts.join(' + ').replaceAll('+ -', '- ');
    final result = joined.isEmpty ? '0' : joined;
    _resultText = expTrf('化简结果：{0}', [result]);
    _fb =
        expTrf('化简完成！{0} = {1}\n合并同类项就是：相同字母（及次数）的项，把系数加起来，字母部分不变。', [ex.expr, result]);
  }

  String _bucketResult(String type, List<_Term> items) {
    var sum = 0;
    for (final t in items) {
      sum += t.coeff;
    }
    if (sum == 0) return '0';
    final prefix = sum == 1 ? '' : (sum == -1 ? '-' : '$sum');
    final suffix = type.replaceAll('const', '');
    return '$prefix$suffix';
  }

  Widget _termCard(_Term t, String origin) {
    final border = _typeColors[t.type] ?? const Color(0xFF888888);
    final bg = _typeBg[t.type] ?? const Color(0xFFF0F0F0);
    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 2),
      ),
      child: Text(
        t.text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1814),
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
    return Draggable<_DragData>(
      data: _DragData(term: t, origin: origin),
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(opacity: 0.85, child: card),
      ),
      childWhenDragging: Opacity(opacity: 0.5, child: card),
      child: card,
    );
  }

  Widget _buildBucket(String type) {
    final items = _buckets[type] ?? <_Term>[];
    return DragTarget<_DragData>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => _onDrop(details.data, type),
      builder: (context, candidate, rejected) {
        final over = candidate.isNotEmpty;
        return Container(
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: over ? const Color(0xFFE1F5EE) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: over ? const Color(0xFF0F6E56) : const Color(0xFFE4E2DA),
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type == 'const' ? expTr('常数项') : expTrf('{0} 类', [type]),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [for (final t in items) _termCard(t, type)],
              ),
              if (items.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: const Color(0xFFE4E2DA)),
                    ),
                  ),
                  child: Text(
                    '= ${_bucketResult(type, items)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _typeColors[type] ?? const Color(0xFF333333),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = _current;
    final placedTexts = _placedTerms.map((t) => t.text).toList();
    final remaining = [
      for (final t in ex.terms)
        if (!placedTexts.contains(t.text)) t,
    ];

    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('待化简的表达式：'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0F8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  ex.expr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2A5C8F),
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final t in remaining) _termCard(t, 'pool')],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expTr('第二步：把同类项拖到同一个框里'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 8.0;
                  final cols = math.max(
                    1,
                    math.min(4, ((constraints.maxWidth + gap) / 158).floor()),
                  );
                  final width =
                      (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final type in _types)
                        SizedBox(width: width, child: _buildBucket(type)),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFE1F5EE),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF0F6E56), width: 2),
          ),
          child: Text(
            _resultText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F6E56),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _reset,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  side: const BorderSide(color: Color(0xFFE4E2DA), width: 2),
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textSecondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  expTr('重新归类'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: _newExpr,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  backgroundColor: const Color(0xFF2A5C8F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  expTr('换题目'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ExperimentFeedbackCard(text: _fb),
      ],
    );
  }
}
