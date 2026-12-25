import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  const longCopy = '企业差旅标准说明：出发前请在审批系统提交完整行程与费用预估，超标部分支持个人补差支付，'
      '改签与退票规则以承运航司或铁路官方实时规定为准，行程结束后系统将自动归集电子发票并推送报销单。';

  Widget wrap(
    Widget child, {
    Locale locale = ZLocaleController.zhCN,
    double textScale = 1.0,
    double width = 280,
  }) {
    final t = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: locale,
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
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  testWidgets('short text does not show expand action', (tester) async {
    await tester.pumpWidget(
      wrap(const ZTextEllipsis(text: '简短提示文案', rows: 2)),
    );
    expect(find.text('展开'), findsNothing);
    expect(find.text('简短提示文案'), findsOneWidget);
  });

  testWidgets('long text truncates and toggles expand/collapse uncontrolled',
      (tester) async {
    await tester.pumpWidget(
      wrap(const ZTextEllipsis(text: longCopy, rows: 2)),
    );

    expect(find.text('展开'), findsOneWidget);
    expect(find.text('收起'), findsNothing);

    await tester.tap(find.text('展开'));
    await tester.pump();
    expect(find.text('收起'), findsOneWidget);
    expect(find.text('展开'), findsNothing);

    await tester.tap(find.text('收起'));
    await tester.pump();
    expect(find.text('展开'), findsOneWidget);
  });

  testWidgets('supports controlled mode, English locale, and 1.5x textScaler',
      (tester) async {
    var expanded = false;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZTextEllipsis(
            text: longCopy,
            rows: 2,
            expanded: expanded,
            onExpandedChanged: (v) => setState(() => expanded = v),
          ),
          locale: ZLocaleController.enUS,
          textScale: 1.5,
        ),
      ),
    );

    expect(find.text('Expand'), findsOneWidget);
    await tester.tap(find.text('Expand'));
    await tester.pump();
    expect(expanded, isTrue);
    expect(find.text('Collapse'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
