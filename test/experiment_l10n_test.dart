import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_assistant/l10n/app_strings.dart';
import 'package:math_assistant/l10n/experiment_l10n.dart';
import 'package:math_assistant/theme/app_theme.dart';
import 'package:math_assistant/ui/experiments/primary_01_multiplication_array.dart';

void main() {
  tearDown(() {
    currentAppLanguage = AppLanguage.zh;
  });

  test('实验画布文案在中文下保持原文', () {
    currentAppLanguage = AppLanguage.zh;
    expect(expTr('重置'), '重置');
    expect(expTrf('第 {0} / {1} 题', <Object?>[2, 5]), '第 2 / 5 题');
  });

  test('实验画布文案在英文下翻译并替换占位符', () {
    currentAppLanguage = AppLanguage.en;
    expect(expTr('重置'), 'Reset');
    expect(
      expTrf('第 {0} / {1} 题', <Object?>[2, 5]),
      'Question 2 / 5',
    );
    expect(
      expTrf('直线①（蓝）', <Object?>[]),
      'Line ① (blue)',
    );
  });

  test('缺失翻译时回退中文且保留越界占位符', () {
    currentAppLanguage = AppLanguage.en;
    expect(expTr('这是一条不存在的文案'), '这是一条不存在的文案');
    expect(
      expTrf('第 {0} / {1} 题', <Object?>[2]),
      'Question 2 / {1}',
    );
  });

  testWidgets('英文模式下实验画布内部文案同步显示英文', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    currentAppLanguage = AppLanguage.en;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.of(kLightPalette),
        home: const Scaffold(body: Primary01MultiplicationArray()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('(3 rows, 4 per row)'), findsOneWidget);
    expect(find.textContaining('Rotate array'), findsOneWidget);
    expect(find.textContaining('旋转点阵'), findsNothing);
  });
}
