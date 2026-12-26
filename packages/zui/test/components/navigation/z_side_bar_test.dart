import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

Widget _wrap({
  required Widget child,
  Color primary = const Color(0xFF1EAD6F),
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    theme:
        ZTokens.fromPrimary(primary, brightness: brightness).toMaterialTheme(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 600),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: SizedBox(
          height: 400,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('ZSideBar', () {
    testWidgets('highlights active item, switches index, and ignores disabled',
        (tester) async {
      var activeIndex = 0;

      await tester.pumpWidget(
        _wrap(
          child: StatefulBuilder(
            builder: (context, setState) {
              return ZSideBar(
                activeIndex: activeIndex,
                onChanged: (index) => setState(() => activeIndex = index),
                items: const [
                  ZSideBarItem(label: '推荐', badgeDot: true),
                  ZSideBarItem(label: '机票', badgeCount: 3),
                  ZSideBarItem(label: '酒店', disabled: true),
                  ZSideBarItem(label: '火车', badgeText: '热'),
                ],
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ZSideBar.indicatorKey(0)), findsOneWidget);
      expect(find.byKey(ZSideBar.indicatorKey(1)), findsNothing);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('热'), findsOneWidget);

      await tester.tap(find.byKey(ZSideBar.itemKey(2)));
      await tester.pumpAndSettle();
      expect(activeIndex, 0);

      await tester.tap(find.byKey(ZSideBar.itemKey(1)));
      await tester.pumpAndSettle();
      expect(activeIndex, 1);
      expect(find.byKey(ZSideBar.indicatorKey(1)), findsOneWidget);
    });

    testWidgets('supports custom itemBuilder and renders at 1.5x textScale',
        (tester) async {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          _wrap(
            primary: const Color(0xFFFADB14),
            brightness: brightness,
            textScale: 1.5,
            child: ZSideBar(
              activeIndex: 0,
              onChanged: (_) {},
              items: const [
                ZSideBarItem(label: '全部服务'),
                ZSideBarItem(label: '差旅审批'),
              ],
              itemBuilder: (_, index, item, selected) => Text(
                '${selected ? '*' : ''}${item.label}',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('*全部服务'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
