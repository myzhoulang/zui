import 'dart:ui' show Tristate;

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
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  testWidgets(
      'supports accordion toggle, disabled item, and expanded semantics',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZCollapse(
          accordion: true,
          initialExpandedIds: {'a'},
          card: true,
          items: [
            ZCollapseItem(
              id: 'a',
              title: '退改签规则',
              child: Text('起飞前 2 小时免费退票'),
            ),
            ZCollapseItem(
              id: 'b',
              title: '行李额说明',
              child: Text('免费托运 20kg'),
            ),
            ZCollapseItem(
              id: 'c',
              title: '禁用项',
              disabled: true,
              child: Text('不可展开'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('起飞前 2 小时免费退票'), findsOneWidget);
    expect(find.text('免费托运 20kg'), findsNothing);

    await tester.tap(find.byKey(ZCollapse.headerKey('b')));
    await tester.pumpAndSettle();
    expect(find.text('起飞前 2 小时免费退票'), findsNothing);
    expect(find.text('免费托运 20kg'), findsOneWidget);

    await tester.tap(find.byKey(ZCollapse.headerKey('c')));
    await tester.pumpAndSettle();
    expect(find.text('不可展开'), findsNothing);

    final handle = tester.ensureSemantics();
    final sem = tester.getSemantics(find.byKey(ZCollapse.headerKey('b')));
    expect(sem.flagsCollection.isExpanded, Tristate.isTrue);
    handle.dispose();
  });

  testWidgets('passes 6-theme 360px 1.3x textScaler and >=44px header height',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final primary in [
      const Color(0xFF1EAD6F),
      const Color(0xFF5373DB),
      const Color(0xFFFADB14),
    ]) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          wrap(
            const ZCollapse(
              initialExpandedIds: {'a'},
              card: true,
              items: [
                ZCollapseItem(
                  id: 'a',
                  title: '超长差旅政策说明与报销规范标题',
                  value: '查看详情',
                  child: Text('单笔酒店住宿超标需附直属主管审批说明并走个人补差支付流程。'),
                ),
              ],
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byKey(ZCollapse.headerKey('a'))).height,
          greaterThanOrEqualTo(44),
        );
      }
    }
  });
}
