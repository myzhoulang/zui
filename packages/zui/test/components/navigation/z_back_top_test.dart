import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

Widget _wrap({
  required Widget child,
  bool disableAnimations = false,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 600),
        disableAnimations: disableAnimations,
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('ZBackTop', () {
    testWidgets('shows after scrolling past threshold and scrolls back to top',
        (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var tapped = 0;

      await tester.pumpWidget(
        _wrap(
          child: Stack(
            children: [
              ListView.builder(
                controller: controller,
                itemCount: 40,
                itemBuilder: (_, index) => SizedBox(
                  height: 60,
                  child: Text('Item $index'),
                ),
              ),
              ZBackTop(
                controller: controller,
                visibilityOffset: 180,
                label: '顶部',
                onTap: () => tapped++,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        0.0,
      );

      // Scroll beyond visibilityOffset.
      controller.jumpTo(360);
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        1.0,
      );

      await tester.tap(find.byKey(ZBackTop.buttonKey));
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(0.0, 0.5));
      expect(tapped, 1);
    });

    testWidgets('jumps immediately when reduced motion is enabled',
        (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          disableAnimations: true,
          textScale: 1.5,
          child: Stack(
            children: [
              ListView.builder(
                controller: controller,
                itemCount: 40,
                itemBuilder: (_, index) => SizedBox(
                  height: 60,
                  child: Text('Row $index'),
                ),
              ),
              ZBackTop(controller: controller),
            ],
          ),
        ),
      );

      controller.jumpTo(400);
      await tester.pump();
      await tester.tap(find.byKey(ZBackTop.buttonKey));
      await tester.pump();
      expect(controller.offset, 0.0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('works standalone with usePositioned false', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: 30,
                  itemBuilder: (_, index) => SizedBox(
                    height: 50,
                    child: Text('Line $index'),
                  ),
                ),
              ),
              ZBackTop(
                controller: controller,
                usePositioned: false,
                visibilityOffset: 50,
              ),
            ],
          ),
        ),
      );

      controller.jumpTo(150);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZBackTop.buttonKey));
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(0.0, 0.5));
    });
  });
}
