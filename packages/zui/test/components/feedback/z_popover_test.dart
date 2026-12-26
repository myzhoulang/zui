import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        size: const Size(800, 600),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('ZPopover', () {
    testWidgets('opens on tap, fires action callback, and closes',
        (tester) async {
      var selectedIndex = -1;
      var actionTapped = 0;

      await tester.pumpWidget(
        _wrap(
          child: ZPopover(
            actions: [
              ZPopoverAction(
                text: '复制链接',
                icon: const Icon(Icons.copy_rounded),
                onTap: () => actionTapped++,
              ),
              const ZPopoverAction(
                text: '禁用操作',
                disabled: true,
              ),
            ],
            onSelect: (index) => selectedIndex = index,
            child: const Text('打开菜单'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ZPopover.contentKey), findsNothing);

      await tester.tap(find.byKey(ZPopover.triggerKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ZPopover.contentKey), findsOneWidget);
      expect(find.text('复制链接'), findsOneWidget);

      // Tapping disabled action does nothing and keeps popover open.
      await tester.tap(find.byKey(ZPopover.actionKey(1)));
      await tester.pumpAndSettle();
      expect(actionTapped, 0);
      expect(selectedIndex, -1);
      expect(find.byKey(ZPopover.contentKey), findsOneWidget);

      // Tapping enabled action invokes callbacks and closes.
      await tester.tap(find.byKey(ZPopover.actionKey(0)));
      await tester.pumpAndSettle();
      expect(actionTapped, 1);
      expect(selectedIndex, 0);
      expect(find.byKey(ZPopover.contentKey), findsNothing);
    });

    testWidgets('supports controller, custom contentBuilder, Esc & outside tap',
        (tester) async {
      final controller = ZPopoverController();
      addTearDown(controller.dispose);
      var dismissedCount = 0;

      await tester.pumpWidget(
        _wrap(
          child: ZPopover(
            controller: controller,
            theme: ZPopoverTheme.dark,
            onDismissed: () => dismissedCount++,
            contentBuilder: (context, close) => Padding(
              padding: const EdgeInsets.all(ZSpacing.s3),
              child: TextButton(
                onPressed: close,
                child: const Text('自定义关闭'),
              ),
            ),
            child: const Text('锚点'),
          ),
        ),
      );

      controller.show();
      await tester.pumpAndSettle();
      expect(find.text('自定义关闭'), findsOneWidget);

      // Escape dismisses once and syncs controller.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(controller.isShowing, isFalse);
      expect(dismissedCount, 1);
      expect(find.text('自定义关闭'), findsNothing);

      // Re-open and tap outside.
      controller.show();
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 500));
      await tester.pumpAndSettle();
      expect(controller.isShowing, isFalse);
      expect(dismissedCount, 2);

      // Re-open and close via contentBuilder close callback.
      controller.show();
      await tester.pumpAndSettle();
      await tester.tap(find.text('自定义关闭'));
      await tester.pumpAndSettle();
      expect(controller.isShowing, isFalse);
      expect(find.text('自定义关闭'), findsNothing);
    });

    testWidgets('renders cleanly across brands, brightness, and 1.5x textScale',
        (tester) async {
      const primaries = [
        Color(0xFF1EAD6F),
        Color(0xFF5373DB),
        Color(0xFF722ED1),
        Color(0xFFFADB14),
      ];

      for (final primary in primaries) {
        for (final brightness in Brightness.values) {
          for (final theme in ZPopoverTheme.values) {
            final controller = ZPopoverController()..show();
            await tester.pumpWidget(
              _wrap(
                primary: primary,
                brightness: brightness,
                textScale: 1.5,
                child: ZPopover(
                  controller: controller,
                  theme: theme,
                  actions: const [
                    ZPopoverAction(text: '分享行程'),
                    ZPopoverAction(text: '导出凭证'),
                  ],
                  child: const Text('触发'),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.byKey(ZPopover.contentKey), findsOneWidget);
            controller.dispose();
          }
        }
      }
    });
  });
}
