import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final _themes = <(String, ZTokens)>[
  ('green-light', ZTokens.fromPrimary(const Color(0xFF1EAD6F))),
  (
    'green-dark',
    ZTokens.fromPrimary(const Color(0xFF1EAD6F), brightness: Brightness.dark),
  ),
  ('blue-light', ZTokens.fromPrimary(const Color(0xFF5373DB))),
  (
    'blue-dark',
    ZTokens.fromPrimary(const Color(0xFF5373DB), brightness: Brightness.dark),
  ),
  ('yellow-light', ZTokens.fromPrimary(const Color(0xFFFADB14))),
  (
    'yellow-dark',
    ZTokens.fromPrimary(const Color(0xFFFADB14), brightness: Brightness.dark),
  ),
];

Widget _wrapApp({
  required WidgetBuilder homeBuilder,
  ZTokens? tokens,
  Locale locale = ZLocaleController.zhCN,
  double width = 375,
  double height = 812,
  double textScale = 1.0,
  EdgeInsets padding = EdgeInsets.zero,
  EdgeInsets viewPadding = EdgeInsets.zero,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: locale,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, height),
        textScaler: TextScaler.linear(textScale),
        padding: padding,
        viewPadding: viewPadding,
        viewInsets: viewInsets,
      ),
      child: child!,
    ),
    home: Scaffold(body: Builder(builder: homeBuilder)),
  );
}

void main() {
  group('ZDialog', () {
    testWidgets('alert displays message and closes on confirm', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '提示',
              autoInsertSpace: false,
              onPressed: () => ZDialog.alert(
                context: context,
                title: '出票提示',
                message: '已为您自动锁定席位',
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('提示'));
      await tester.pumpAndSettle();

      expect(find.text('出票提示'), findsOneWidget);
      expect(find.byKey(ZDialog.cancelButtonKey), findsNothing);
      final confirmSize = tester.getSize(find.byKey(ZDialog.confirmButtonKey));
      expect(confirmSize.height, greaterThanOrEqualTo(48));

      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('出票提示'), findsNothing);
    });

    testWidgets('confirm returns true/false and supports stacked danger layout',
        (tester) async {
      bool? result;
      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Open',
              onPressed: () async {
                result = await ZDialog.confirm(
                  context: context,
                  title: 'Cancel order',
                  message: 'This action cannot be undone.',
                  danger: true,
                  buttonLayout: ZDialogButtonLayout.stacked,
                  icon: const Icon(Icons.warning_amber_rounded),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.byKey(ZDialog.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('onBeforeConfirm shows loading and blocks premature close',
        (tester) async {
      final completer = Completer<bool>();
      bool? result;
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '提交',
              autoInsertSpace: false,
              onPressed: () async {
                result = await ZDialog.confirm(
                  context: context,
                  title: '确认提交',
                  onBeforeConfirm: () => completer.future,
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(true);
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('确认提交'), findsNothing);
    });

    testWidgets('tracks 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrapApp(
            tokens: tokens,
            homeBuilder: (_) => const ZDialog(
              title: '主题测试',
              message: '正文',
              confirmText: '确认',
            ),
          ),
        );
        await tester.pumpAndSettle();
        final confirm = tester.widget<Text>(find.text('确认'));
        expect(
          confirm.style?.color,
          tokens.dialog.confirmTextColor,
          reason: 'Theme $name confirm text mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrapApp(
            width: width,
            textScale: 1.3,
            homeBuilder: (_) => const ZDialog(
              title: '超长确认弹窗标题用于验证窄屏和字体放大场景',
              message: '当前行程超出企业差标标准，提交后将自动进入二级主管审批流程，请确认是否继续。',
              icon: Icon(Icons.info_outline),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
        'stays above soft keyboard without double bottom padding when viewInsets.bottom > 0',
        (tester) async {
      const screenWidth = 375.0;
      const screenHeight = 812.0;
      const keyboardHeight = 300.0;
      const topSafeArea = 44.0;
      const bottomIndicator = 34.0;

      tester.view.physicalSize = const Size(screenWidth, screenHeight);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapApp(
          width: screenWidth,
          height: screenHeight,
          // When keyboard is open, Flutter sets padding.bottom to 0 while
          // viewPadding.bottom keeps the physical bottom indicator inset.
          padding: const EdgeInsets.only(top: topSafeArea),
          viewPadding: const EdgeInsets.only(
            top: topSafeArea,
            bottom: bottomIndicator,
          ),
          viewInsets: const EdgeInsets.only(bottom: keyboardHeight),
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Open',
              onPressed: () => ZDialog.confirm(
                context: context,
                title: '填写审批意见',
                content: const SizedBox(height: 360, child: Text('表单区域')),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final dialogRect = tester.getRect(
        find
            .descendant(
              of: find.byType(ZDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      final confirmRect = tester.getRect(find.byKey(ZDialog.confirmButtonKey));
      const keyboardTop = screenHeight - keyboardHeight;

      expect(dialogRect.top, greaterThanOrEqualTo(topSafeArea));
      expect(dialogRect.bottom, lessThanOrEqualTo(keyboardTop));
      expect(confirmRect.bottom, lessThanOrEqualTo(keyboardTop));

      // Verify dialog is centered in [topSafeArea, keyboardTop] with no double
      // bottom padding from viewPadding.bottom.
      const expectedCenterY = (topSafeArea + keyboardTop) / 2;
      expect(dialogRect.center.dy, closeTo(expectedCenterY, 1.0));

      // Confirm button remains reachable and closes the dialog.
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('填写审批意见'), findsNothing);
    });

    testWidgets('respects top, bottom, and horizontal safe area padding',
        (tester) async {
      const screenWidth = 360.0;
      const screenHeight = 640.0;
      const topPad = 48.0;
      const bottomPad = 34.0;
      const sidePad = 48.0;

      tester.view.physicalSize = const Size(screenWidth, screenHeight);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapApp(
          width: screenWidth,
          height: screenHeight,
          padding: const EdgeInsets.fromLTRB(
            sidePad,
            topPad,
            sidePad,
            bottomPad,
          ),
          viewPadding: const EdgeInsets.fromLTRB(
            sidePad,
            topPad,
            sidePad,
            bottomPad,
          ),
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Open',
              onPressed: () => ZDialog.alert(
                context: context,
                title: '安全区测试',
                content: const SizedBox(height: 600, child: Text('长内容')),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final dialogRect = tester.getRect(
        find
            .descendant(
              of: find.byType(ZDialog),
              matching: find.byType(Material),
            )
            .first,
      );

      expect(dialogRect.top, greaterThanOrEqualTo(topPad));
      expect(dialogRect.bottom, lessThanOrEqualTo(screenHeight - bottomPad));
      expect(dialogRect.left, greaterThanOrEqualTo(sidePad));
      expect(dialogRect.right, lessThanOrEqualTo(screenWidth - sidePad));
    });

    testWidgets(
        'clamps height without overflow on short landscape viewport with open keyboard',
        (tester) async {
      const screenWidth = 667.0;
      const screenHeight = 375.0;
      const keyboardHeight = 200.0;
      const topPad = 20.0;
      // usableHeight = 375 - 200 - 20 - 48 = 107.0 (< 180.0).

      tester.view.physicalSize = const Size(screenWidth, screenHeight);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapApp(
          width: screenWidth,
          height: screenHeight,
          padding: const EdgeInsets.only(top: topPad, left: 44, right: 44),
          viewPadding: const EdgeInsets.only(
            top: topPad,
            bottom: 21,
            left: 44,
            right: 44,
          ),
          viewInsets: const EdgeInsets.only(bottom: keyboardHeight),
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Open',
              onPressed: () => ZDialog.confirm(
                context: context,
                title: '横屏输入',
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List<Widget>.generate(
                    10,
                    (i) => SizedBox(height: 32, child: Text('Row $i')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final dialogRect = tester.getRect(
        find
            .descendant(
              of: find.byType(ZDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      final confirmRect = tester.getRect(find.byKey(ZDialog.confirmButtonKey));

      expect(dialogRect.height, lessThanOrEqualTo(107.0 + 0.01));
      expect(dialogRect.top, greaterThanOrEqualTo(topPad));
      expect(
        confirmRect.bottom,
        lessThanOrEqualTo(screenHeight - keyboardHeight),
      );
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets(
        'reuses CurvedAnimation across rebuilds and disposes cleanly on close',
        (tester) async {
      final viewInsetsNotifier = ValueNotifier<EdgeInsets>(EdgeInsets.zero);
      addTearDown(viewInsetsNotifier.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<EdgeInsets>(
          valueListenable: viewInsetsNotifier,
          builder: (context, insets, _) => _wrapApp(
            viewInsets: insets,
            homeBuilder: (innerContext) => Center(
              child: ZBaseButton(
                label: 'Open',
                onPressed: () => ZDialog.alert(
                  context: innerContext,
                  title: '动画复用测试',
                  message: '重建时不应重复创建 CurvedAnimation',
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      FadeTransition findRouteFadeTransition() => tester.widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byType(ZDialog),
                  matching: find.byType(FadeTransition),
                )
                .first,
          );

      ScaleTransition findRouteScaleTransition() =>
          tester.widget<ScaleTransition>(
            find
                .ancestor(
                  of: find.byType(ZDialog),
                  matching: find.byType(ScaleTransition),
                )
                .first,
          );

      final initialOpacity = findRouteFadeTransition().opacity;
      final initialScale = findRouteScaleTransition().scale;
      expect(initialOpacity, isA<CurvedAnimation>());

      // Trigger multiple rebuilds while the route stays open.
      viewInsetsNotifier.value = const EdgeInsets.only(bottom: 120);
      await tester.pump();
      await tester.pump(ZMotion.fast);

      viewInsetsNotifier.value = const EdgeInsets.only(bottom: 280);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        identical(findRouteFadeTransition().opacity, initialOpacity),
        isTrue,
      );
      expect(
        identical(findRouteScaleTransition().scale, initialScale),
        isTrue,
      );

      // Closing the dialog disposes the route and its CurvedAnimation cleanly.
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('动画复用测试'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
