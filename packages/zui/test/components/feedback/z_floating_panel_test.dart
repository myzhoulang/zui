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
          width: 400,
          height: 600,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('ZFloatingPanel', () {
    testWidgets('starts at initialAnchorIndex and snaps on drag',
        (tester) async {
      final anchorChanges = <int>[];
      final heightChanges = <double>[];

      await tester.pumpWidget(
        _wrap(
          child: ZFloatingPanel(
            anchors: const [120, 300, 480],
            initialAnchorIndex: 0,
            onAnchorChanged: anchorChanges.add,
            onHeightChanged: heightChanges.add,
            child: const Center(child: Text('面板内容')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height,
        closeTo(120, 0.5),
      );

      // Drag handle upward to snap to middle anchor (300).
      await tester.drag(
        find.byKey(ZFloatingPanel.handleKey),
        const Offset(0, -170),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height,
        closeTo(300, 1.0),
      );
      expect(anchorChanges.last, 1);
      expect(heightChanges, isNotEmpty);

      // Fast upward fling moves to next higher anchor (480).
      await tester.fling(
        find.byKey(ZFloatingPanel.handleKey),
        const Offset(0, -80),
        800,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height,
        closeTo(480, 1.0),
      );
      expect(anchorChanges.last, 2);
    });

    testWidgets(
        'controller animates height/anchor and respects contentDraggable',
        (tester) async {
      final controller = ZFloatingPanelController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          child: ZFloatingPanel(
            controller: controller,
            anchors: const [100, 260, 440],
            contentDraggable: false,
            child: const Center(child: Text('仅把手可拖')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Dragging content when contentDraggable is false keeps height unchanged.
      await tester.drag(find.text('仅把手可拖'), const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height,
        closeTo(100, 0.5),
      );

      // Controller animates to anchor index 2 (440).
      controller.animateToAnchor(2);
      await tester.pumpAndSettle();
      expect(controller.anchorIndex, 2);
      expect(
        tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height,
        closeTo(440, 1.0),
      );

      // Controller animates to custom height (260).
      controller.animateToHeight(260);
      await tester.pumpAndSettle();
      expect(controller.height, closeTo(260, 1.0));
    });

    testWidgets('renders cleanly across brands, brightness, and 1.5x textScale',
        (tester) async {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          _wrap(
            primary: const Color(0xFFFADB14),
            brightness: brightness,
            textScale: 1.5,
            child: const ZFloatingPanel(
              header: Padding(
                padding: EdgeInsets.all(ZSpacing.s3),
                child: Text('当前附近 8 辆车'),
              ),
              child: Center(child: Text('车辆列表')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
        'lazy-allocates controller, rubber-bands beyond bounds, springs back, and supports interruptible drag',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const ZFloatingPanel(
            anchors: [120, 300, 480],
            initialAnchorIndex: 2,
            child: Center(child: Text('弹性面板')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final state =
          tester.state<State<ZFloatingPanel>>(find.byType(ZFloatingPanel));
      expect(ZFloatingPanel.debugAnimationControllerOf(state), isNull);

      // Drag upward past max anchor (480) -> rubber-banded height strictly between 480 and 580.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(ZFloatingPanel.handleKey)),
      );
      await gesture.moveBy(const Offset(0, -100));
      await tester.pump();
      final overHeight =
          tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height;
      expect(overHeight, greaterThan(480));
      expect(overHeight, lessThan(580));

      // Release -> spring snaps back to 480.
      await gesture.up();
      await tester.pump();
      expect(ZFloatingPanel.debugAnimationControllerOf(state), isNotNull);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height,
        closeTo(480, 1.0),
      );

      // Interrupt mid-flight snap with a new drag.
      final ctrlDrag = await tester.startGesture(
        tester.getCenter(find.byKey(ZFloatingPanel.handleKey)),
      );
      await ctrlDrag.moveBy(const Offset(0, 120));
      await tester.pump();
      await ctrlDrag.up();
      await tester.pump(const Duration(milliseconds: 32));
      final midGesture = await tester.startGesture(
        tester.getCenter(find.byKey(ZFloatingPanel.handleKey)),
      );
      await midGesture.moveBy(const Offset(0, 10));
      await tester.pump();
      await midGesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('snaps immediately when disableAnimations is true',
        (tester) async {
      final controller = ZFloatingPanelController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          locale: ZLocaleController.zhCN,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 600),
              disableAnimations: true,
            ),
            child: Scaffold(
              body: SizedBox(
                width: 400,
                height: 600,
                child: ZFloatingPanel(
                  controller: controller,
                  anchors: const [120, 300, 480],
                  child: const Center(child: Text('无动效')),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final state =
          tester.state<State<ZFloatingPanel>>(find.byType(ZFloatingPanel));
      controller.animateToAnchor(2);
      await tester.pump();
      expect(
        tester.getSize(find.byKey(ZFloatingPanel.rootKey)).height,
        closeTo(480, 0.5),
      );
      expect(ZFloatingPanel.debugAnimationControllerOf(state), isNull);
    });
  });
}
