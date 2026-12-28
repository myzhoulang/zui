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

    testWidgets(
        'onBeforeConfirm catches thrown error, shows fallback inline error, and allows retry',
        (tester) async {
      var attempts = 0;
      Completer<bool>? secondAttempt;
      bool? result;
      final tokens = _themes.first.$2;

      await tester.pumpWidget(
        _wrapApp(
          tokens: tokens,
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '提交',
              autoInsertSpace: false,
              onPressed: () async {
                result = await ZDialog.confirm(
                  context: context,
                  title: '确认提交',
                  message: '提交后不可撤销',
                  onBeforeConfirm: () async {
                    attempts++;
                    if (attempts == 1) {
                      throw StateError('network timeout');
                    }
                    secondAttempt = Completer<bool>();
                    return secondAttempt!.future;
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();

      // Error must be caught rather than escaping to the test zone.
      expect(tester.takeException(), isNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('确认提交'), findsOneWidget);
      expect(find.byKey(ZDialog.errorTextKey), findsOneWidget);

      final errorWidget = tester.widget<Text>(find.byKey(ZDialog.errorTextKey));
      expect(errorWidget.data, isNotEmpty);
      expect(errorWidget.style?.color, tokens.dialog.dangerTextColor);

      // Retrying clears the inline error while loading and closes on success.
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byKey(ZDialog.errorTextKey), findsNothing);

      secondAttempt!.complete(true);
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('确认提交'), findsNothing);
    });

    testWidgets(
        'onConfirmError formats inline error and omits slot when returning null or empty',
        (tester) async {
      Object? capturedError;
      StackTrace? capturedStack;
      String? callbackReturn = '提交失败：网络异常';

      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '提交',
              autoInsertSpace: false,
              onPressed: () async {
                await ZDialog.confirm(
                  context: context,
                  title: '确认提交',
                  onBeforeConfirm: () async {
                    throw StateError('boom');
                  },
                  onConfirmError: (error, stackTrace) {
                    capturedError = error;
                    capturedStack = stackTrace;
                    return callbackReturn;
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(capturedError, isA<StateError>());
      expect(capturedStack, isNotNull);
      expect(find.byKey(ZDialog.errorTextKey), findsOneWidget);
      expect(find.text('提交失败：网络异常'), findsOneWidget);

      // Returning null (e.g. caller displays a toast) omits the inline slot.
      callbackReturn = null;
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(ZDialog.errorTextKey), findsNothing);
      expect(find.text('确认提交'), findsOneWidget);

      // Returning empty string also omits the inline slot.
      callbackReturn = '';
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(ZDialog.errorTextKey), findsNothing);
      expect(find.text('确认提交'), findsOneWidget);
    });

    testWidgets(
        'onBeforeConfirm returning false keeps dialog open without error',
        (tester) async {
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
                  onBeforeConfirm: () async => false,
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(ZDialog.errorTextKey), findsNothing);
      expect(find.text('确认提交'), findsOneWidget);
      expect(result, isNull);

      await tester.tap(find.byKey(ZDialog.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets(
        'onBeforeConfirm handles unmount before completion or error safely',
        (tester) async {
      final completer = Completer<bool>();
      late NavigatorState navigator;

      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) {
            navigator = Navigator.of(context);
            return Center(
              child: ZBaseButton(
                label: '提交',
                autoInsertSpace: false,
                onPressed: () => ZDialog.confirm(
                  context: context,
                  title: '确认提交',
                  onBeforeConfirm: () => completer.future,
                ),
              ),
            );
          },
        ),
      );

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Force-pop dialog while async confirmation is still in flight.
      navigator.pop(false);
      await tester.pumpAndSettle();
      expect(find.text('确认提交'), findsNothing);

      completer.completeError(StateError('late failure'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'scrim taps do not dismiss danger or async confirm dialogs by default',
        (tester) async {
      final completer = Completer<bool>();
      bool? dangerResult;
      bool? asyncResult;
      bool? simpleResult;

      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ZBaseButton(
                label: 'Danger',
                onPressed: () async {
                  dangerResult = await ZDialog.confirm(
                    context: context,
                    title: '危险操作',
                    danger: true,
                  );
                },
              ),
              ZBaseButton(
                label: 'Async',
                onPressed: () async {
                  asyncResult = await ZDialog.confirm(
                    context: context,
                    title: '异步确认',
                    onBeforeConfirm: () => completer.future,
                  );
                },
              ),
              ZBaseButton(
                label: 'Simple',
                onPressed: () async {
                  simpleResult = await ZDialog.confirm(
                    context: context,
                    title: '普通确认',
                  );
                },
              ),
            ],
          ),
        ),
      );

      // 1. danger: true blocks idle scrim tap by default.
      await tester.tap(find.text('Danger'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('危险操作'), findsOneWidget);
      expect(dangerResult, isNull);

      await tester.tap(find.byKey(ZDialog.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(dangerResult, isFalse);

      // 2. onBeforeConfirm blocks scrim tap while idle and while loading.
      await tester.tap(find.text('Async'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('异步确认'), findsOneWidget);

      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(find.text('异步确认'), findsOneWidget);
      expect(asyncResult, isNull);

      completer.complete(true);
      await tester.pumpAndSettle();
      expect(asyncResult, isTrue);

      // 3. Simple sync non-danger confirm still allows scrim dismissal.
      await tester.tap(find.text('Simple'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('普通确认'), findsNothing);
      expect(simpleResult, isFalse);
    });

    testWidgets(
        'explicit barrierDismissible: true allows idle scrim tap but blocks while loading',
        (tester) async {
      final completer = Completer<bool>();
      bool? result;

      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Open',
              onPressed: () async {
                result = await ZDialog.confirm(
                  context: context,
                  title: '可点遮罩异步确认',
                  danger: true,
                  barrierDismissible: true,
                  onBeforeConfirm: () => completer.future,
                );
              },
            ),
          ),
        ),
      );

      // Idle scrim tap dismisses when explicitly enabled.
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('可点遮罩异步确认'), findsNothing);
      expect(result, isFalse);

      // While loading, PopScope still blocks scrim dismissal.
      result = null;
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(find.text('可点遮罩异步确认'), findsOneWidget);
      expect(result, isNull);

      completer.complete(true);
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('ZDialog renders errorText cleanly and omits empty errorText',
        (tester) async {
      final tokens = _themes.first.$2;
      await tester.pumpWidget(
        _wrapApp(
          width: 360,
          textScale: 1.3,
          tokens: tokens,
          homeBuilder: (_) => const ZDialog(
            title: '提交失败',
            message: '请检查网络后重试',
            errorText: '服务器响应超时，请稍后再试',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(ZDialog.errorTextKey), findsOneWidget);
      final errorWidget = tester.widget<Text>(find.byKey(ZDialog.errorTextKey));
      expect(errorWidget.style?.color, tokens.dialog.dangerTextColor);

      await tester.pumpWidget(
        _wrapApp(
          tokens: tokens,
          homeBuilder: (_) => const ZDialog(
            title: '无错误',
            errorText: '',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ZDialog.errorTextKey), findsNothing);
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

    testWidgets('route transition reads custom ZMotionScheme durations',
        (tester) async {
      final customTokens = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        motion: ZMotionScheme.standard.copyWith(
          fast: const Duration(milliseconds: 280),
          exitFast: const Duration(milliseconds: 200),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: customTokens.toMaterialTheme(),
          locale: ZLocaleController.zhCN,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => ZBaseButton(
                label: 'OpenCustom',
                onPressed: () => ZDialog.alert(
                  context: context,
                  title: '自定义弹窗',
                  message: '验证 ZMotionScheme 时长生效',
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenCustom'));
      await tester.pump();
      // Sample past default 150ms fast duration so only custom 280ms stays mid-flight.
      await tester.pump(const Duration(milliseconds: 200));
      final routeOpacity = tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byType(ZDialog),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity;
      expect(routeOpacity.value, lessThan(1.0));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
    });

    testWidgets('route transition uses caller local Theme curves',
        (tester) async {
      final rootTokens = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        motion: ZMotionScheme.standard.copyWith(enter: Curves.linear),
      );
      final localTokens = ZTokens.fromPrimary(
        const Color(0xFF5373DB),
        motion: ZMotionScheme.standard.copyWith(
          fast: const Duration(milliseconds: 200),
          enter: Curves.easeInExpo,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: rootTokens.toMaterialTheme(),
          locale: ZLocaleController.zhCN,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          home: Theme(
            data: localTokens.toMaterialTheme(),
            child: Scaffold(
              body: Builder(
                builder: (context) => ZBaseButton(
                  label: 'OpenLocal',
                  onPressed: () => ZDialog.alert(
                    context: context,
                    title: '局部主题弹窗',
                    message: '验证曲线与时长同源',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenLocal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final routeOpacity = tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byType(ZDialog),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity;
      // easeInExpo at t=0.5 is << 0.5, whereas root linear would be ~0.5.
      expect(routeOpacity.value, lessThan(0.2));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
    });
  });
}
