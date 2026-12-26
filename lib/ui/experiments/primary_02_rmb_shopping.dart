import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'experiment_kit.dart';
import '../../l10n/experiment_l10n.dart';

/// 人民币购物找零模拟（小学 · 人民币 · 模拟）。
class Primary02RmbShopping extends StatefulWidget {
  const Primary02RmbShopping({super.key});

  @override
  State<Primary02RmbShopping> createState() => _Primary02RmbShoppingState();
}

class _GoodsItem {
  const _GoodsItem(this.emoji, this.name, this.price);
  final String emoji;
  final String name;
  final double price;
}

class _MoneyItem {
  const _MoneyItem(this.label, this.value);
  final String label;
  final double value;
}

class _ChangeItem {
  const _ChangeItem(this.label, this.value, this.count);
  final String label;
  final double value;
  final int count;
}

class _PayResult {
  const _PayResult(this.total, this.paid, this.change, this.breakdown);
  final double total;
  final double paid;
  final double change;
  final List<_ChangeItem> breakdown;
}

final _goods = [
  _GoodsItem('🍎', expTr('苹果'), 2.5),
  _GoodsItem('🍌', expTr('香蕉'), 3.0),
  _GoodsItem('🥛', expTr('牛奶'), 4.5),
  _GoodsItem('🍞', expTr('面包'), 5.0),
  _GoodsItem('🧃', expTr('果汁'), 3.5),
  _GoodsItem('🥚', expTr('鸡蛋'), 6.0),
  _GoodsItem('🍬', expTr('糖果'), 1.0),
  _GoodsItem('📏', expTr('铅笔'), 1.5),
];

const _money = [
  _MoneyItem('¥100', 100),
  _MoneyItem('¥50', 50),
  _MoneyItem('¥20', 20),
  _MoneyItem('¥10', 10),
  _MoneyItem('¥5', 5),
  _MoneyItem('¥2', 2),
  _MoneyItem('¥1', 1),
  _MoneyItem('¥0.5', 0.5),
  _MoneyItem('¥0.1', 0.1),
  _MoneyItem('¥0.01', 0.01),
];

class _Primary02RmbShoppingState extends State<Primary02RmbShopping> {
  final List<_GoodsItem> _cart = [];
  final List<_MoneyItem> _paid = [];
  int? _highlightedGood;
  Timer? _highlightTimer;
  _PayResult? _result;
  String _feedback = expTr('选好商品，付款后会显示找零过程。');

  @override
  void dispose() {
    _highlightTimer?.cancel();
    super.dispose();
  }

  double get _cartTotal => _cart.fold(0, (sum, item) => sum + item.price);

  double get _paidTotal => _paid.fold(0, (sum, item) => sum + item.value);

  static double _round2(double v) => (v * 100).round() / 100;

  static String _yuan(double v) => '¥${v.toStringAsFixed(2)}';

  static String _paidLabel(double v) {
    final digits = v < 1 ? 2 : (v < 10 ? 1 : 0);
    return '¥${v.toStringAsFixed(digits)}';
  }

  void _addGood(int index) {
    final goods = _goods[index];
    setState(() {
      _cart.add(goods);
      _highlightedGood = index;
    });
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() => _highlightedGood = null);
    });
  }

  void _addMoney(_MoneyItem item) {
    setState(() => _paid.add(item));
  }

  void _clearPaid() {
    setState(() {
      _paid.clear();
      _result = null;
    });
  }

  void _pay() {
    final total = _round2(_cartTotal);
    final paid = _round2(_paidTotal);
    if (_cart.isEmpty) {
      setState(() {
        _result = null;
        _feedback = expTr('请先选择商品！');
      });
      return;
    }
    if (paid == 0) {
      setState(() {
        _result = null;
        _feedback = expTr('请先选择要付的钱！');
      });
      return;
    }
    if (paid < total) {
      setState(() {
        _result = null;
        _feedback =
            expTrf('钱不够！需要 {0}，已付 {1}，还差 {2}', [_yuan(total), _yuan(paid), _yuan(_round2(total - paid))]);
      });
      return;
    }

    final change = _round2(paid - total);
    var rem = change;
    final breakdown = <_ChangeItem>[];
    for (final m in _money) {
      final count = (rem / m.value).floor();
      if (count > 0) {
        breakdown.add(_ChangeItem(m.label, m.value, count));
        rem = _round2(rem - count * m.value);
      }
    }

    final buffer = StringBuffer();
    buffer.write(
      expTrf('购物完成！\n总价：{0}，已付：{1}，找零：{2}\n', [_yuan(total), _yuan(paid), _yuan(change)]),
    );
    buffer.write(
      change == 0
          ? expTr('恰好！')
          : expTrf('找零 = 付款 - 总价 = {0} - {1} = {2} 元\n', [paid.toStringAsFixed(2), total.toStringAsFixed(2), change.toStringAsFixed(2)]),
    );
    if (breakdown.isNotEmpty) {
      buffer.write(
        expTrf('找零组合：{0}', [breakdown.map((b) => '${b.label}×${b.count}').join('，')]),
      );
    }

    setState(() {
      _result = _PayResult(total, paid, change, breakdown);
      _feedback = buffer.toString();
      _cart.clear();
      _paid.clear();
      _highlightedGood = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _round2(_cartTotal);
    final paid = _round2(_paidTotal);
    return ExperimentLayout(
      children: [
        ExperimentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(expTr('第一步：选择要买的商品')),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 0.92,
                children: [
                  for (var i = 0; i < _goods.length; i++)
                    _GoodsButton(
                      item: _goods[i],
                      highlighted: _highlightedGood == i,
                      onTap: () => _addGood(i),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _cart.isEmpty
                    ? [
                        Text(
                          expTr('（购物车为空）'),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ]
                    : [
                        for (final g in _cart)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${g.emoji}${g.name} ¥${g.price.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                      ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  expTrf('总价：{0}', [_yuan(total)]),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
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
              _SectionTitle(expTr('第二步：选择要付的钱')),
              GridView.count(
                crossAxisCount: 5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 2.0,
                children: [
                  for (final m in _money)
                    OutlinedButton(
                      onPressed: () => _addMoney(m),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      child: Text(m.label),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_paid.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final m in _paid)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.5),
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _paidLabel(m.value),
                          style: const TextStyle(
                            fontSize: 12,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      expTrf('已付：{0}', [_yuan(paid)]),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  TextButton(onPressed: _clearPaid, child: Text(expTr('清空'))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _ChangeArea(result: _result),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: _pay,
          child: Text(
            expTr('付款并找零'),
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        ExperimentFeedbackCard(text: _feedback),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _GoodsButton extends StatelessWidget {
  const _GoodsButton({
    required this.item,
    required this.highlighted,
    required this.onTap,
  });

  final _GoodsItem item;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: highlighted
              ? AppColors.orange.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: highlighted ? AppColors.orange : AppColors.outline,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 2),
            Text(item.name, style: const TextStyle(fontSize: 12)),
            Text(
              '¥${item.price.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.warning,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangeArea extends StatelessWidget {
  const _ChangeArea({required this.result});

  final _PayResult? result;

  @override
  Widget build(BuildContext context) {
    final data = result;
    if (data == null) {
      return const SizedBox(height: 100);
    }
    return Container(
      height: 100,
      width: double.infinity,
      alignment: Alignment.center,
      child: data.change == 0
          ? Text(
              expTr('刚好！不用找零 ✓'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.secondary,
              ),
            )
          : Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  expTrf('找零 ¥{0}：', [data.change.toStringAsFixed(2)]),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                for (final item in data.breakdown)
                  for (var i = 0; i < item.count; i++)
                    Container(
                      width: 36,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: item.value >= 10
                            ? const Color(0xFFD4A017)
                            : (item.value >= 1
                                  ? const Color(0xFFC0C0C0)
                                  : const Color(0xFFB87333)),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        item.label.replaceFirst('¥', ''),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}
