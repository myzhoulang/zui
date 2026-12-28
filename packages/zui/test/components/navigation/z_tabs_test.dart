import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final _greenTokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
final _blueTokens = ZTokens.fromPrimary(const Color(0xFF5373DB));

Widget _wrap(Widget child, {ZTokens? tokens}) {
  return MaterialApp(
    theme: ThemeData(extensions: [tokens ?? _greenTokens]),
    home: Scaffold(body: child),
  );
}

void main() {
  group('ZTabs basic & Vant features', () {
    testWidgets('renders line tabs, switches content, and fires callbacks', (
      tester,
    ) async {
      int? changedTo;
      (int, String?, String)? clicked;

      await tester.pumpWidget(
        _wrap(
          ZTabs(
            alignment: ZTabsAlignment.spaceBetween,
            onChange: (i) => changedTo = i,
            onClickTab: (i, name, title) => clicked = (i, name, title),
            tabs: const [
              ZTabPane(title: '单程', name: 'one', content: Text('单程内容')),
              ZTabPane(title: '往返', name: 'round', content: Text('往返内容')),
              ZTabPane(title: '多程', name: 'multi', content: Text('多程内容')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('单程内容'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('单程')).style?.fontWeight,
        FontWeight.w600,
      );
      expect(
        tester.widget<Text>(find.text('往返')).style?.fontWeight,
        FontWeight.w400,
      );

      await tester.tap(find.text('往返'));
      await tester.pumpAndSettle();

      expect(changedTo, 1);
      expect(clicked, (1, 'round', '往返'));
      expect(find.text('往返内容'), findsOneWidget);
    });

    testWidgets('matches initial active tab by name', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ZTabs(
            initialName: 'b',
            tabs: [
              ZTabPane(title: 'A', name: 'a', content: Text('Content A')),
              ZTabPane(title: 'B', name: 'b', content: Text('Content B')),
              ZTabPane(title: 'C', name: 'c', content: Text('Content C')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Content B'), findsOneWidget);
      expect(find.text('Content A'), findsNothing);
    });

    testWidgets('disabled tab invokes onDisabledTap and does not switch', (
      tester,
    ) async {
      String? disabledTitle;
      var changed = false;

      await tester.pumpWidget(
        _wrap(
          ZTabs(
            onDisabledTap: (i, name, title) => disabledTitle = title,
            onChange: (_) => changed = true,
            tabs: const [
              ZTabPane(title: '可用', content: Text('可用内容')),
              ZTabPane(
                title: '禁用',
                disabled: true,
                content: Text('禁用内容'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('禁用'));
      await tester.pumpAndSettle();

      expect(disabledTitle, '禁用');
      expect(changed, isFalse);
      expect(find.text('可用内容'), findsOneWidget);
    });

    testWidgets('card type renders active fill and white text', (tester) async {
      final t = _greenTokens.tabs;
      await tester.pumpWidget(
        _wrap(
          const ZTabs(
            type: ZTabsType.card,
            tabs: [
              ZTabPane(title: '全部', content: Text('All')),
              ZTabPane(title: '待付', content: Text('Pending')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.text('全部')).style?.color,
        t.cardActiveText,
      );
      expect(
        tester.widget<Text>(find.text('待付')).style?.color,
        t.cardInactiveText,
      );

      final clipFinder = find.descendant(
        of: find.byType(ZTabs),
        matching: find.byType(ClipRRect),
      );
      expect(clipFinder, findsOneWidget);
      final outerContainer = tester.widget<Container>(
        find.ancestor(of: clipFinder, matching: find.byType(Container)).first,
      );
      expect(outerContainer.foregroundDecoration, isA<BoxDecoration>());
      expect(outerContainer.decoration, isNull);
    });

    testWidgets('renders badges, custom titleBuilder, navLeft and navRight', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ZTabs(
            navLeft: const Text('LEFT'),
            navRight: const Text('RIGHT'),
            tabs: [
              const ZTabPane(
                title: '通知',
                dot: true,
                badge: '5',
                content: Text('Body 1'),
              ),
              ZTabPane(
                title: '自定义',
                titleBuilder: (ctx, active) => const Text('CUSTOM'),
                content: const Text('Body 2'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('LEFT'), findsOneWidget);
      expect(find.text('RIGHT'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('CUSTOM'), findsOneWidget);
    });

    testWidgets('lazyRender builds tab builder only when visited', (
      tester,
    ) async {
      final built = <int>{};
      await tester.pumpWidget(
        _wrap(
          ZTabs(
            lazyRender: true,
            tabs: [
              ZTabPane(
                title: 'T1',
                builder: (_) {
                  built.add(0);
                  return const Text('B1');
                },
              ),
              ZTabPane(
                title: 'T2',
                builder: (_) {
                  built.add(1);
                  return const Text('B2');
                },
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(built, {0});
      await tester.tap(find.text('T2'));
      await tester.pumpAndSettle();
      expect(built, {0, 1});
    });

    testWidgets('async beforeChange blocks false and allows true', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ZTabs(
            beforeChange: (target, name) async {
              await Future<void>.delayed(const Duration(milliseconds: 50));
              return target != 1;
            },
            tabs: const [
              ZTabPane(title: 'First', content: Text('C1')),
              ZTabPane(title: 'Blocked', content: Text('C2')),
              ZTabPane(title: 'Allowed', content: Text('C3')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Blocked'));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();
      expect(find.text('C1'), findsOneWidget);

      await tester.tap(find.text('Allowed'));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();
      expect(find.text('C3'), findsOneWidget);
    });

    testWidgets('swipeable PageView switches tab on horizontal drag', (
      tester,
    ) async {
      int? active;
      await tester.pumpWidget(
        _wrap(
          ZTabs(
            swipeable: true,
            contentHeight: 120,
            onChange: (i) => active = i,
            tabs: const [
              ZTabPane(
                title: 'P1',
                content: SizedBox(height: 120, child: Text('Page 1')),
              ),
              ZTabPane(
                title: 'P2',
                content: SizedBox(height: 120, child: Text('Page 2')),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(active, 1);
      expect(find.text('Page 2'), findsOneWidget);
    });
  });

  group('ZTabs scrollspy & vertical direction', () {
    testWidgets(
      'horizontal scrollspy auto-highlights tab on scroll and scrolls on tap',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var active = 0;

        await tester.pumpWidget(
          _wrap(
            ZTabs(
              scrollspy: true,
              sticky: true,
              scrollController: controller,
              contentHeight: 200,
              onChange: (i) => active = i,
              tabs: const [
                ZTabPane(
                  title: 'S1',
                  content: SizedBox(height: 180, child: Text('Section 1')),
                ),
                ZTabPane(
                  title: 'S2',
                  content: SizedBox(height: 180, child: Text('Section 2')),
                ),
                ZTabPane(
                  title: 'S3',
                  content: SizedBox(height: 180, child: Text('Section 3')),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(active, 0);

        // Scroll past Section 1 into Section 2.
        controller.jumpTo(200);
        await tester.pumpAndSettle();
        expect(active, 1);

        // Scroll to bottom -> highlights last tab S3.
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(active, 2);

        // Tap S1 -> scrolls back to top.
        await tester.tap(find.text('S1'));
        await tester.pumpAndSettle();
        expect(active, 0);
        expect(controller.offset, closeTo(0, 1));
      },
    );

    testWidgets(
      'vertical direction + scrollspy highlights left tab on scroll and scrolls on tap',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var active = 0;

        await tester.pumpWidget(
          _wrap(
            ZTabs(
              direction: ZTabsDirection.vertical,
              scrollspy: true,
              scrollController: controller,
              contentHeight: 240,
              onChange: (i) => active = i,
              tabs: const [
                ZTabPane(
                  title: '机票',
                  content: SizedBox(height: 200, child: Text('机票区块')),
                ),
                ZTabPane(
                  title: '酒店',
                  content: SizedBox(height: 200, child: Text('酒店区块')),
                ),
                ZTabPane(
                  title: '火车',
                  content: SizedBox(height: 200, child: Text('火车区块')),
                ),
                ZTabPane(
                  title: '用车',
                  content: SizedBox(height: 200, child: Text('用车区块')),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(active, 0);

        // Left rail sits to the left of right content.
        expect(
          tester.getCenter(find.text('机票')).dx,
          lessThan(tester.getCenter(find.text('机票区块')).dx),
        );

        // Scroll right content down past 机票 & 酒店 -> highlights 火车 (index 2).
        controller.jumpTo(410);
        await tester.pumpAndSettle();
        expect(active, 2);
        expect(
          tester.widget<Text>(find.text('火车')).style?.fontWeight,
          FontWeight.w600,
        );

        // Scroll to bottom -> highlights 用车 (index 3).
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(active, 3);

        // Tap 酒店 -> scrolls smoothly back to 酒店 section.
        await tester.tap(find.text('酒店'));
        await tester.pumpAndSettle();
        expect(active, 1);
        expect(controller.offset, closeTo(200, 2));
      },
    );

    testWidgets('updates colors when theme switches between brands', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ZTabs(
            type: ZTabsType.card,
            tabs: [
              ZTabPane(title: 'A', content: Text('CA')),
              ZTabPane(title: 'B', content: Text('CB')),
            ],
          ),
          tokens: _greenTokens,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('B')).style?.color,
        _greenTokens.tabs.cardInactiveText,
      );

      await tester.pumpWidget(
        _wrap(
          const ZTabs(
            type: ZTabsType.card,
            tabs: [
              ZTabPane(title: 'A', content: Text('CA')),
              ZTabPane(title: 'B', content: Text('CB')),
            ],
          ),
          tokens: _blueTokens,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('B')).style?.color,
        _blueTokens.tabs.cardInactiveText,
      );
    });

    testWidgets('skips disabled initialIndex and picks first enabled tab', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ZTabs(
            initialIndex: 0,
            tabs: [
              ZTabPane(title: '禁用', disabled: true, content: Text('禁用内容')),
              ZTabPane(title: '可用', content: Text('可用内容')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('可用内容'), findsOneWidget);
      expect(find.text('禁用内容'), findsNothing);
    });

    testWidgets('controlled mode does not advance page without parent update', (
      tester,
    ) async {
      int? reported;
      await tester.pumpWidget(
        _wrap(
          ZTabs(
            activeIndex: 0,
            swipeable: true,
            onChange: (i) => reported = i,
            tabs: const [
              ZTabPane(title: 'A', content: Text('Pane A')),
              ZTabPane(title: 'B', content: Text('Pane B')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();

      expect(reported, 1);
      expect(find.text('Pane A'), findsOneWidget);
      expect(find.text('Pane B'), findsNothing);
    });

    testWidgets('spaceBetween nav applies horizontal padding', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ZTabs(
            alignment: ZTabsAlignment.spaceBetween,
            tabs: [
              ZTabPane(title: '首项', content: Text('C1')),
              ZTabPane(title: '末项', dot: true, content: Text('C2')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('首项')).dx, greaterThan(0));
    });

    testWidgets(
      'line indicator stretches like a caterpillar forward/backward, redirects mid-flight, and snaps under disableAnimations',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const ZTabs(
              tabs: [
                ZTabPane(title: '一', content: Text('C1')),
                ZTabPane(title: '二', content: Text('C2')),
                ZTabPane(title: '三', content: Text('C3')),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final indicatorFinder = find.byKey(ZTabs.indicatorKey);
        final baseWidth = tester.getSize(indicatorFinder).width;
        final initialLeft = tester.getTopLeft(indicatorFinder).dx;

        // Forward switch: mid-animation width stretches beyond baseWidth.
        await tester.tap(find.text('三'));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 90));
        final midWidth = tester.getSize(indicatorFinder).width;
        expect(midWidth, greaterThan(baseWidth));

        // Rapid mid-flight reversal back to tab 0 without jump/exception.
        final leftBeforeReverse = tester.getTopLeft(indicatorFinder).dx;
        await tester.tap(find.text('一'));
        await tester.pump();
        await tester.pump();
        final leftAfterReverse = tester.getTopLeft(indicatorFinder).dx;
        expect((leftAfterReverse - leftBeforeReverse).abs(), lessThan(40.0));

        await tester.pumpAndSettle();
        expect(tester.getSize(indicatorFinder).width, closeTo(baseWidth, 0.5));
        expect(
          tester.getTopLeft(indicatorFinder).dx,
          closeTo(initialLeft, 0.5),
        );

        // Under disableAnimations: jumps instantaneously.
        await tester.pumpWidget(
          MaterialApp(
            theme: _greenTokens.toMaterialTheme(),
            home: const MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: ZTabs(
                  tabs: [
                    ZTabPane(title: '一', content: Text('C1')),
                    ZTabPane(title: '二', content: Text('C2')),
                    ZTabPane(title: '三', content: Text('C3')),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.tap(find.text('三'));
        await tester.pump();
        await tester.pump();
        expect(tester.getSize(indicatorFinder).width, closeTo(baseWidth, 0.5));
        expect(tester.getTopLeft(indicatorFinder).dx, greaterThan(initialLeft));

        // Instant reverse before first frame advances must not stay stuck on tab 2.
        await tester.pumpWidget(
          _wrap(
            const ZTabs(
              tabs: [
                ZTabPane(title: '一', content: Text('C1')),
                ZTabPane(title: '二', content: Text('C2')),
                ZTabPane(title: '三', content: Text('C3')),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        final startLeft = tester.getTopLeft(indicatorFinder).dx;
        await tester.tap(find.text('三'));
        await tester.pump();
        await tester.pump();
        await tester.tap(find.text('一'));
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(indicatorFinder).dx,
          closeTo(startLeft, 0.5),
        );
      },
    );
  });
}
