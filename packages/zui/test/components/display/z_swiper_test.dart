import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    final t = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
        ),
        child: inner!,
      ),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('supports controller navigation and onPageChanged callback',
      (tester) async {
    final controller = ZSwiperController();
    addTearDown(controller.dispose);
    final visited = <int>[];

    await tester.pumpWidget(
      wrap(
        ZSwiper(
          controller: controller,
          onPageChanged: visited.add,
          children: const [
            Center(child: Text('页 1')),
            Center(child: Text('页 2')),
            Center(child: Text('页 3')),
          ],
        ),
      ),
    );

    expect(find.text('页 1'), findsOneWidget);
    controller.jumpToPage(2);
    await tester.pumpAndSettle();
    expect(find.text('页 3'), findsOneWidget);
    expect(controller.currentIndex, 2);

    controller.previous();
    await tester.pumpAndSettle();
    expect(find.text('页 2'), findsOneWidget);
    expect(visited, containsAllInOrder([2, 1]));
  });

  testWidgets('autoplay advances pages and stops cleanly on dispose',
      (tester) async {
    final controller = ZSwiperController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      wrap(
        ZSwiper(
          controller: controller,
          autoplay: true,
          loop: true,
          autoplayInterval: const Duration(seconds: 2),
          children: const [
            Center(child: Text('A')),
            Center(child: Text('B')),
          ],
        ),
      ),
    );

    expect(controller.currentIndex, 0);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.currentIndex, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('disableAnimations pauses autoplay', (tester) async {
    final controller = ZSwiperController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      wrap(
        ZSwiper(
          controller: controller,
          autoplay: true,
          autoplayInterval: const Duration(milliseconds: 200),
          children: const [
            Center(child: Text('A')),
            Center(child: Text('B')),
          ],
        ),
        disableAnimations: true,
      ),
    );

    await tester.pump(const Duration(milliseconds: 600));
    expect(controller.currentIndex, 0);
  });
}
