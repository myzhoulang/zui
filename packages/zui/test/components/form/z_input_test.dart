import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: ZLocaleController.zhCN,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  testWidgets('ZInput supports variants, clear button without height jump',
      (tester) async {
    var value = '';
    var cleared = 0;

    await tester.pumpWidget(
      wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZInput(
              placeholder: '请输入手机号',
              clearable: true,
              onChanged: (v) => value = v,
              onClear: () => cleared++,
            ),
            const SizedBox(height: 12),
            const ZInput(
              variant: ZInputVariant.filled,
              placeholder: '填充样式',
              errorText: '格式不正确',
            ),
            const SizedBox(height: 12),
            const ZInput(
              variant: ZInputVariant.underline,
              initialValue: '禁用内容',
              disabled: true,
            ),
          ],
        ),
      ),
    );

    final beforeHeight = tester.getSize(find.byType(ZInput).first).height;
    expect(find.byKey(ZInput.clearButtonKey), findsNothing);

    await tester.enterText(find.byType(TextField).first, '13800138000');
    await tester.pump();
    final afterHeight = tester.getSize(find.byType(ZInput).first).height;
    expect(afterHeight, beforeHeight);
    expect(value, '13800138000');
    expect(find.byKey(ZInput.clearButtonKey), findsOneWidget);

    await tester.tap(find.byKey(ZInput.clearButtonKey));
    await tester.pump();
    expect(value, '');
    expect(cleared, 1);
    expect(find.text('格式不正确'), findsOneWidget);
  });

  testWidgets('ZTextArea tracks character count and highlights limit',
      (tester) async {
    final t = ZTokens.fromPrimary(
      const Color(0xFF5373DB),
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(
      wrap(
        const ZTextArea(
          placeholder: '填写备注',
          maxLength: 5,
        ),
        tokens: t,
        textScale: 1.5,
      ),
    );

    expect(find.text('0/5'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '出差审批!');
    await tester.pump();
    expect(find.text('5/5'), findsOneWidget);
    final counter = tester.widget<Text>(find.text('5/5'));
    expect(counter.style?.color, t.danger);
    expect(tester.takeException(), isNull);
  });
}
