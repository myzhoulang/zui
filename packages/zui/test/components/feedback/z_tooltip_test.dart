import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

Widget _wrap({
  required Widget child,
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F), brightness: brightness)
        .toMaterialTheme(),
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
  group('ZTooltip', () {
    testWidgets('shows on tap and dismisses on second tap', (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const ZTooltip(
            message: '含税费与基建燃油费',
            child: Icon(Icons.info_outline_rounded),
          ),
        ),
      );

      expect(find.byKey(ZTooltip.contentKey), findsNothing);

      await tester.tap(find.byKey(ZTooltip.triggerKey));
      await tester.pumpAndSettle();
      expect(find.text('含税费与基建燃油费'), findsOneWidget);

      await tester.tap(find.byKey(ZTooltip.triggerKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ZTooltip.contentKey), findsNothing);
    });

    testWidgets('supports long press trigger', (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const ZTooltip(
            message: '长按说明',
            triggerOnLongPress: true,
            child: Text('长按此处'),
          ),
        ),
      );

      await tester.tap(find.byKey(ZTooltip.triggerKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ZTooltip.contentKey), findsNothing);

      await tester.longPress(find.byKey(ZTooltip.triggerKey));
      await tester.pumpAndSettle();
      expect(find.text('长按说明'), findsOneWidget);
    });

    testWidgets('auto dismisses and cleans up timer on dispose',
        (tester) async {
      final controller = ZTooltipController();
      addTearDown(controller.dispose);
      var dismissed = 0;

      await tester.pumpWidget(
        _wrap(
          child: ZTooltip(
            controller: controller,
            message: '自动消失提示',
            autoDismissDuration: const Duration(milliseconds: 500),
            onDismissed: () => dismissed++,
            child: const Text('提示'),
          ),
        ),
      );

      controller.show();
      await tester.pump();
      expect(find.text('自动消失提示'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      expect(controller.isShowing, isFalse);
      await tester.pumpAndSettle();
      expect(find.byKey(ZTooltip.contentKey), findsNothing);
      expect(dismissed, 1);

      // Re-show and immediately dispose before timer fires.
      controller.show();
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders light and dark tooltips at 1.5x textScale',
        (tester) async {
      for (final brightness in Brightness.values) {
        for (final dark in const [true, false]) {
          final controller = ZTooltipController()..show();
          await tester.pumpWidget(
            _wrap(
              brightness: brightness,
              textScale: 1.5,
              child: ZTooltip(
                controller: controller,
                dark: dark,
                message: '一段较长的提示文本用于验证最大宽度约束与换行排版',
                child: const Text('问号'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byKey(ZTooltip.contentKey), findsOneWidget);
          controller.dispose();
        }
      }
    });
  });
}
