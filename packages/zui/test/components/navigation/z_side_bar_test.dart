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

    testWidgets(
      'slides indicator smoothly between items and jumps instantly under disableAnimations',
      (tester) async {
        var activeIndex = 0;
        late StateSetter setHostState;

        await tester.pumpWidget(
          _wrap(
            child: StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZSideBar(
                  activeIndex: activeIndex,
                  onChanged: (i) => setState(() => activeIndex = i),
                  items: const [
                    ZSideBarItem(label: '推荐'),
                    ZSideBarItem(label: '机票'),
                    ZSideBarItem(label: '酒店'),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final initialTop =
            tester.getTopLeft(find.byKey(ZSideBar.indicatorKey(0))).dy;

        setHostState(() => activeIndex = 2);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 32));
        final midTop =
            tester.getTopLeft(find.byKey(ZSideBar.indicatorKey(2))).dy;

        await tester.pumpAndSettle();
        final finalTop =
            tester.getTopLeft(find.byKey(ZSideBar.indicatorKey(2))).dy;

        expect(finalTop, greaterThan(initialTop + 80));
        expect(midTop, greaterThan(initialTop));
        expect(midTop, lessThan(finalTop));

        // Under disableAnimations: jumps straight to final position.
        var reducedIndex = 0;
        late StateSetter setReducedState;
        await tester.pumpWidget(
          MaterialApp(
            locale: ZLocaleController.zhCN,
            supportedLocales: ZLocaleController.supported,
            localizationsDelegates: ZLocalizations.localizationsDelegates,
            theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F))
                .toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(400, 600),
                disableAnimations: true,
              ),
              child: Scaffold(
                body: SizedBox(
                  height: 400,
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      setReducedState = setState;
                      return ZSideBar(
                        activeIndex: reducedIndex,
                        onChanged: (i) => setState(() => reducedIndex = i),
                        items: const [
                          ZSideBarItem(label: '推荐'),
                          ZSideBarItem(label: '机票'),
                          ZSideBarItem(label: '酒店'),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        setReducedState(() => reducedIndex = 2);
        await tester.pump();
        await tester.pump();
        final instantTop =
            tester.getTopLeft(find.byKey(ZSideBar.indicatorKey(2))).dy;
        expect(instantTop, closeTo(finalTop, 1.0));
      },
    );
  });
}
