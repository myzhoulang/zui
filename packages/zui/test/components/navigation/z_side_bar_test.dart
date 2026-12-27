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
            theme:
                ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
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

    testWidgets(
      'inherits PrimaryScrollController when scrollController is omitted',
      (tester) async {
        final primaryController = ScrollController();
        addTearDown(primaryController.dispose);

        await tester.pumpWidget(
          _wrap(
            child: PrimaryScrollController(
              controller: primaryController,
              child: ZSideBar(
                activeIndex: 0,
                onChanged: (_) {},
                items: List<ZSideBarItem>.generate(
                  20,
                  (i) => ZSideBarItem(label: '分类 $i'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(primaryController.hasClients, isTrue);
        primaryController.jumpTo(120);
        await tester.pumpAndSettle();
        expect(primaryController.offset, closeTo(120, 0.5));
      },
    );

    testWidgets(
      'handles non-zero initialScrollOffset, dynamic item height changes, and scrolling off-screen active item into view',
      (tester) async {
        // 1. Non-zero initialScrollOffset
        final offsetController = ScrollController(initialScrollOffset: 200);
        addTearDown(offsetController.dispose);

        await tester.pumpWidget(
          _wrap(
            child: ZSideBar(
              scrollController: offsetController,
              activeIndex: 5,
              itemMinHeight: 52,
              onChanged: (_) {},
              items: List<ZSideBarItem>.generate(
                30,
                (i) => ZSideBarItem(label: '项 $i'),
              ),
              itemBuilder: (_, index, item, selected) => SizedBox(
                height: 80,
                child: Center(child: Text(item.label)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        double indicatorCenterY(int idx) =>
            tester.getCenter(find.byKey(ZSideBar.indicatorKey(idx))).dy;
        double itemCenterY(int idx) =>
            tester.getCenter(find.byKey(ZSideBar.itemKey(idx))).dy;

        expect(indicatorCenterY(5), closeTo(itemCenterY(5), 1.5));

        offsetController.jumpTo(260);
        await tester.pumpAndSettle();
        expect(indicatorCenterY(5), closeTo(itemCenterY(5), 1.5));

        // 2. Dynamic item height change (52 -> 100)
        var rowHeight = 52.0;
        late StateSetter setHeightState;
        await tester.pumpWidget(
          _wrap(
            child: StatefulBuilder(
              builder: (context, setState) {
                setHeightState = setState;
                return ZSideBar(
                  key: const ValueKey<String>('dynamic_height'),
                  activeIndex: 2,
                  itemMinHeight: 52,
                  onChanged: (_) {},
                  items: const [
                    ZSideBarItem(label: 'A'),
                    ZSideBarItem(label: 'B'),
                    ZSideBarItem(label: 'C'),
                  ],
                  itemBuilder: (_, index, item, selected) => SizedBox(
                    height: rowHeight,
                    child: Center(child: Text(item.label)),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(indicatorCenterY(2), closeTo(itemCenterY(2), 1.5));

        setHeightState(() => rowHeight = 100.0);
        await tester.pumpAndSettle();
        expect(indicatorCenterY(2), closeTo(itemCenterY(2), 1.5));

        // 3. Off-screen activeIndex measured accurately once scrolled into view
        final farController = ScrollController();
        addTearDown(farController.dispose);
        await tester.pumpWidget(
          _wrap(
            child: ZSideBar(
              key: const ValueKey<String>('far_active'),
              scrollController: farController,
              activeIndex: 20,
              itemMinHeight: 52,
              onChanged: (_) {},
              items: List<ZSideBarItem>.generate(
                35,
                (i) => ZSideBarItem(label: '远端 $i'),
              ),
              itemBuilder: (_, index, item, selected) => SizedBox(
                height: 100,
                child: Center(child: Text(item.label)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        farController.jumpTo(1900);
        await tester.pumpAndSettle();
        expect(indicatorCenterY(20), closeTo(itemCenterY(20), 1.5));
      },
    );

    testWidgets(
      'snaps indicator immediately when disableAnimations toggles true mid-flight',
      (tester) async {
        final disableNotifier = ValueNotifier<bool>(false);
        addTearDown(disableNotifier.dispose);
        var activeIndex = 0;
        late StateSetter setHostState;

        await tester.pumpWidget(
          ValueListenableBuilder<bool>(
            valueListenable: disableNotifier,
            builder: (context, disable, _) => MaterialApp(
              locale: ZLocaleController.zhCN,
              supportedLocales: ZLocaleController.supported,
              localizationsDelegates: ZLocalizations.localizationsDelegates,
              theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F))
                  .toMaterialTheme(),
              home: MediaQuery(
                data: MediaQueryData(
                  size: const Size(400, 600),
                  disableAnimations: disable,
                ),
                child: Scaffold(
                  body: SizedBox(
                    height: 400,
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        setHostState = setState;
                        return ZSideBar(
                          activeIndex: activeIndex,
                          onChanged: (i) => setState(() => activeIndex = i),
                          items: const [
                            ZSideBarItem(label: '一'),
                            ZSideBarItem(label: '二'),
                            ZSideBarItem(label: '三'),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        setHostState(() => activeIndex = 2);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));

        disableNotifier.value = true;
        await tester.pump();
        final indicatorY =
            tester.getCenter(find.byKey(ZSideBar.indicatorKey(2))).dy;
        final targetY = tester.getCenter(find.byKey(ZSideBar.itemKey(2))).dy;
        expect(indicatorY, closeTo(targetY, 1.5));
      },
    );

    testWidgets(
      'shared sliding pill animates height for unequal items, inherits velocity on rapid retarget, and does not rebuild list items during ticks',
      (tester) async {
        var activeIndex = 0;
        var itemBuildCount = 0;
        late StateSetter setHostState;
        const heights = <double>[48, 96, 64];

        await tester.pumpWidget(
          _wrap(
            child: SizedBox(
              height: 400,
              child: StatefulBuilder(
                builder: (context, setState) {
                  setHostState = setState;
                  return ZSideBar(
                    activeIndex: activeIndex,
                    itemMinHeight: 48,
                    onChanged: (i) => setState(() => activeIndex = i),
                    itemBuilder: (context, index, item, selected) {
                      itemBuildCount++;
                      return SizedBox(
                        height: heights[index],
                        child: Center(child: Text(item.label)),
                      );
                    },
                    items: const [
                      ZSideBarItem(label: '矮项'),
                      ZSideBarItem(label: '高项'),
                      ZSideBarItem(label: '中项'),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final indicatorFinder = find.byKey(ZSideBar.indicatorKey(0));
        final pillFinder = find
            .ancestor(
              of: indicatorFinder,
              matching: find.byType(SizedBox),
            )
            .first;
        expect(tester.getSize(pillFinder).height, closeTo(48, 1.0));

        setHostState(() => activeIndex = 1);
        await tester.pump();
        await tester.pump();
        final buildsBeforeTicks = itemBuildCount;

        await tester.pump(const Duration(milliseconds: 32));
        final midHeight = tester
            .getSize(
              find
                  .ancestor(
                    of: find.byKey(ZSideBar.indicatorKey(1)),
                    matching: find.byType(SizedBox),
                  )
                  .first,
            )
            .height;
        expect(midHeight, greaterThan(48));
        expect(midHeight, lessThan(100));
        // Spring tick must NOT rebuild ListView item widgets.
        expect(itemBuildCount, buildsBeforeTicks);

        // Rapidly retarget mid-flight to index 2.
        setHostState(() => activeIndex = 2);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 32));
        await tester.pumpAndSettle();
        final finalPill = find
            .ancestor(
              of: find.byKey(ZSideBar.indicatorKey(2)),
              matching: find.byType(SizedBox),
            )
            .first;
        expect(tester.getSize(finalPill).height, closeTo(64, 1.0));
        expect(
          tester.getCenter(find.byKey(ZSideBar.indicatorKey(2))).dy,
          closeTo(tester.getCenter(find.byKey(ZSideBar.itemKey(2))).dy, 1.5),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
