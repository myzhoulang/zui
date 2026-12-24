import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      home: Scaffold(body: Column(children: [child])),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
    );
  }

  testWidgets('opens panel, selects option, switches tabs, closes on Esc/scrim',
      (tester) async {
    Object? sort = 'default';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZDropdownMenu(
            items: [
              ZDropdownMenuItem<Object?>(
                title: sort == 'default' ? '综合排序' : '价格最低',
                value: sort,
                options: const [
                  ZDropdownOption(value: 'default', label: '综合排序'),
                  ZDropdownOption(value: 'price', label: '价格最低'),
                ],
                onChanged: (v) => setState(() => sort = v),
              ),
              ZDropdownMenuItem<Object?>(
                title: '筛选条件',
                contentBuilder: (ctx, close) => Padding(
                  padding: const EdgeInsets.all(ZSpacing.s4),
                  child: ZBaseButton(label: '完成', onPressed: close),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(ZDropdownMenu.triggerKey(0)));
    await tester.pumpAndSettle();
    expect(find.byKey(ZDropdownMenu.panelKey), findsOneWidget);

    await tester.tap(find.text('价格最低'));
    await tester.pumpAndSettle();
    expect(sort, 'price');
    expect(find.byKey(ZDropdownMenu.panelKey), findsNothing);

    await tester.tap(find.byKey(ZDropdownMenu.triggerKey(1)));
    await tester.pumpAndSettle();
    expect(find.byKey(ZDropdownMenu.panelKey), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(ZDropdownMenu.panelKey), findsNothing);

    await tester.tap(find.byKey(ZDropdownMenu.triggerKey(0)));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(100, 400));
    await tester.pumpAndSettle();
    expect(find.byKey(ZDropdownMenu.panelKey), findsNothing);
  });

  testWidgets('passes 6-theme 360px 1.3x textScaler and >=44px bar height',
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
            ZDropdownMenu(
              items: const [
                ZDropdownMenuItem<Object?>(title: '综合排序'),
                ZDropdownMenuItem<Object?>(title: '出发时间'),
                ZDropdownMenuItem<Object?>(title: '舱位等级'),
              ],
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byKey(ZDropdownMenu.triggerKey(0))).height,
          greaterThanOrEqualTo(44),
        );
      }
    }
  });
}
