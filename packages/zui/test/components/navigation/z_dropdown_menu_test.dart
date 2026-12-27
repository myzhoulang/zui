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

  testWidgets(
      'aligns panel bounds flush with anchor in inset-16, full-width, and upward modes',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final (name, padding, direction) in [
      (
        'inset-down',
        const EdgeInsets.symmetric(horizontal: 16),
        ZDropdownDirection.down,
      ),
      ('full-down', EdgeInsets.zero, ZDropdownDirection.down),
      (
        'inset-up',
        const EdgeInsets.symmetric(horizontal: 16),
        ZDropdownDirection.up,
      ),
    ]) {
      final menu = ZDropdownMenu(
        direction: direction,
        items: const [
          ZDropdownMenuItem<Object?>(
            title: '综合排序',
            value: 'default',
            options: [
              ZDropdownOption(value: 'default', label: '综合排序'),
              ZDropdownOption(value: 'price', label: '价格最低'),
            ],
          ),
          ZDropdownMenuItem<Object?>(
            title: '舱位等级',
            options: [
              ZDropdownOption(value: 'all', label: '全部舱位'),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        wrap(
          Padding(
            key: ValueKey(name),
            padding: padding,
            child: direction == ZDropdownDirection.up
                ? Padding(
                    padding: const EdgeInsets.only(top: 300),
                    child: menu,
                  )
                : menu,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ZDropdownMenu.triggerKey(0)));
      await tester.pumpAndSettle();

      final anchorRect = tester.getRect(find.byType(ZDropdownMenu));
      final panelRect = tester.getRect(find.byKey(ZDropdownMenu.panelKey));

      expect(
        (panelRect.left - anchorRect.left).abs(),
        lessThanOrEqualTo(1.0),
        reason: '$name left mismatch',
      );
      expect(
        (panelRect.right - anchorRect.right).abs(),
        lessThanOrEqualTo(1.0),
        reason: '$name right mismatch',
      );
      if (direction == ZDropdownDirection.down) {
        expect(
          (panelRect.top - anchorRect.bottom).abs(),
          lessThanOrEqualTo(1.0),
          reason: '$name top mismatch',
        );
      } else {
        expect(
          (panelRect.bottom - anchorRect.top).abs(),
          lessThanOrEqualTo(1.0),
          reason: '$name bottom mismatch',
        );
      }
    }
  });

  testWidgets(
      'uses clean panel background, primary text, and checkmark for selected option',
      (tester) async {
    final tokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    await tester.pumpWidget(
      wrap(
        ZDropdownMenu(
          items: const [
            ZDropdownMenuItem<Object?>(
              title: '综合排序',
              value: 'default',
              options: [
                ZDropdownOption(value: 'default', label: '综合排序'),
                ZDropdownOption(value: 'price', label: '价格最低'),
              ],
            ),
          ],
        ),
        tokens: tokens,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ZDropdownMenu.triggerKey(0)));
    await tester.pumpAndSettle();

    final panel = find.byKey(ZDropdownMenu.panelKey);
    final panelBox = tester.widget<DecoratedBox>(panel);
    final panelDec = panelBox.decoration as BoxDecoration;
    expect(panelDec.boxShadow, isNull);

    final selectedText = tester.widget<Text>(
      find.descendant(of: panel, matching: find.text('综合排序')),
    );
    expect(selectedText.style?.color, tokens.dropdownMenu.activeColor);
    expect(selectedText.style?.fontWeight, FontWeight.w600);

    final checkIcon = tester.widget<Icon>(
      find.descendant(of: panel, matching: find.byIcon(Icons.check_rounded)),
    );
    expect(checkIcon.color, tokens.dropdownMenu.activeColor);

    final unselectedText = tester.widget<Text>(
      find.descendant(of: panel, matching: find.text('价格最低')),
    );
    expect(unselectedText.style?.color, tokens.dropdownMenu.optionTextColor);

    // Ensure no DecoratedBox inside panel uses primarySoft fill.
    final panelDecorations = tester
        .widgetList<DecoratedBox>(
          find.descendant(of: panel, matching: find.byType(DecoratedBox)),
        )
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .map((b) => b.color)
        .toList();
    expect(panelDecorations, isNot(contains(tokens.primarySoft)));
  });

  testWidgets('full-width open dropdown panel follows viewport width changes',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        ZDropdownMenu(
          items: const [
            ZDropdownMenuItem<Object?>(
              title: '综合排序',
              value: 'default',
              options: [
                ZDropdownOption(value: 'default', label: '综合排序'),
                ZDropdownOption(value: 'price', label: '价格最低'),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ZDropdownMenu.triggerKey(0)));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(ZDropdownMenu.panelKey)).width, 360.0);

    tester.view.physicalSize = const Size(600, 800);
    await tester.pumpAndSettle();

    final panelRect = tester.getRect(find.byKey(ZDropdownMenu.panelKey));
    final anchorRect = tester.getRect(find.byType(ZDropdownMenu));
    expect((panelRect.width - anchorRect.width).abs(), lessThanOrEqualTo(1.0));
    expect(panelRect.width, 600.0);
  });

  testWidgets(
      'keeps panel content rendered during exit reveal animation and removes it after settle',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        ZDropdownMenu(
          items: const [
            ZDropdownMenuItem<Object?>(
              title: '综合排序',
              value: 'default',
              options: [
                ZDropdownOption(value: 'default', label: '综合排序'),
                ZDropdownOption(value: 'price', label: '价格最低'),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ZDropdownMenu.triggerKey(0)));
    await tester.pumpAndSettle();
    expect(find.byKey(ZDropdownMenu.panelKey), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.byKey(ZDropdownMenu.panelKey), findsOneWidget);
    expect(find.text('价格最低'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byKey(ZDropdownMenu.panelKey), findsNothing);
  });
}
