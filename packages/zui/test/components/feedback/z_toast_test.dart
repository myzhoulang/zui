import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_motion_primitives.dart';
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

Widget _wrap(
  Widget child, {
  ZTokens? tokens,
  double width = 375,
  double textScale = 1.0,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  tearDown(ZToast.clear);

  group('ZToast (Vant 4 Overlay)', () {
    testWidgets(
      'renders text toast with ZToastTokens, passes taps through, and auto-dismisses',
      (tester) async {
        var bgTapped = 0;
        final tokens = _themes[2].$2;

        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () => showZToast(
                      context,
                      '操作成功',
                      duration: const Duration(seconds: 2),
                    ),
                    child: const Text('Show'),
                  ),
                  ElevatedButton(
                    onPressed: () => bgTapped += 1,
                    child: const Text('Background'),
                  ),
                ],
              ),
            ),
            tokens: tokens,
          ),
        );

        await tester.tap(find.text('Show'));
        await tester.pump();
        await tester.pump(ZMotion.fast);

        final t = tokens.toast;
        final box = tester.widget<DecoratedBox>(find.byKey(ZToast.toastBoxKey));
        final deco = box.decoration as BoxDecoration;
        expect(deco.color, t.bg);
        expect(deco.borderRadius, BorderRadius.circular(t.radius));
        expect(tester.widget<Text>(find.text('操作成功')).style?.color, t.text);
        expect(find.byKey(ZToast.overlayKey), findsNothing);

        await tester.tap(find.text('Background'));
        expect(bgTapped, 1);

        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.byKey(ZToast.toastBoxKey), findsNothing);
      },
    );

    testWidgets('singleton replaces currently visible toast immediately', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => ZToast.show(context, '第一条'),
                  child: const Text('First'),
                ),
                ElevatedButton(
                  onPressed: () => ZToast.show(context, '第二条'),
                  child: const Text('Second'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('First'));
      await tester.pump();
      expect(find.text('第一条'), findsOneWidget);

      await tester.tap(find.text('Second'));
      await tester.pump();
      expect(find.text('第一条'), findsNothing);
      expect(find.text('第二条'), findsOneWidget);
    });

    testWidgets(
      'loading toast stays active, blocks background taps, supports spinner, and clears',
      (tester) async {
        var bgTapped = 0;

        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () => ZToast.loading(context, message: '加载中...'),
                    child: const Text('LoadCircular'),
                  ),
                  ElevatedButton(
                    onPressed: () => ZToast.loading(
                      context,
                      message: '同步中...',
                      loadingType: ZToastLoadingType.spinner,
                    ),
                    child: const Text('LoadSpinner'),
                  ),
                  ElevatedButton(
                    onPressed: () => bgTapped += 1,
                    child: const Text('Bg'),
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('LoadCircular'));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byKey(ZToast.overlayKey), findsOneWidget);

        await tester.tap(find.text('Bg'), warnIfMissed: false);
        expect(bgTapped, 0);

        await tester.pump(const Duration(seconds: 5));
        expect(find.text('加载中...'), findsOneWidget);

        ZToast.clear();
        await tester.pump();
        expect(find.byKey(ZToast.toastBoxKey), findsNothing);

        await tester.tap(find.text('LoadSpinner'));
        await tester.pump();
        expect(find.text('同步中...'), findsOneWidget);
        expect(find.byType(CustomPaint), findsWidgets);

        ZToast.clear();
        await tester.pump();
        expect(find.byKey(ZToast.toastBoxKey), findsNothing);
      },
    );

    testWidgets('success, fail, and custom icon render status icon box', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => ZToast.success(context, '成功文案'),
                  child: const Text('Success'),
                ),
                ElevatedButton(
                  onPressed: () => ZToast.fail(context, '失败文案'),
                  child: const Text('Fail'),
                ),
                ElevatedButton(
                  onPressed: () => ZToast.show(
                    context,
                    '已点赞',
                    icon: const Icon(Icons.thumb_up_outlined),
                  ),
                  child: const Text('Custom'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Success'));
      await tester.pump();
      expect(
        tester.widget<ZStrokePathIcon>(find.byType(ZStrokePathIcon)).preset,
        ZStrokePathPreset.check,
      );
      expect(find.text('成功文案'), findsOneWidget);

      await tester.tap(find.text('Fail'));
      await tester.pump();
      expect(
        tester.widget<ZStrokePathIcon>(find.byType(ZStrokePathIcon)).preset,
        ZStrokePathPreset.cross,
      );
      expect(find.text('失败文案'), findsOneWidget);

      await tester.tap(find.text('Custom'));
      await tester.pump();
      expect(find.byIcon(Icons.thumb_up_outlined), findsOneWidget);
      expect(find.text('已点赞'), findsOneWidget);
    });

    testWidgets('positions toast at top, middle, and bottom', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      showZToast(ctx, '顶部', position: ZToastPosition.top);
      await tester.pump();
      final topY = tester.getCenter(find.byKey(ZToast.toastBoxKey)).dy;

      showZToast(ctx, '居中', position: ZToastPosition.middle);
      await tester.pump();
      final midY = tester.getCenter(find.byKey(ZToast.toastBoxKey)).dy;

      showZToast(ctx, '底部', position: ZToastPosition.bottom);
      await tester.pump();
      final botY = tester.getCenter(find.byKey(ZToast.toastBoxKey)).dy;

      expect(topY, lessThan(midY));
      expect(midY, lessThan(botY));
    });

    testWidgets('ZToastController.update updates message and type in-place', (
      tester,
    ) async {
      late ZToastController ctrl;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  ctrl = ZToast.loading(context, message: '倒计时 3 秒'),
              child: const Text('Start'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('倒计时 3 秒'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      ctrl.update(
        message: '加载完成',
        type: ZToastType.success,
        duration: const Duration(seconds: 1),
      );
      await tester.pump();
      expect(find.text('加载完成'), findsOneWidget);
      expect(
        tester.widget<ZStrokePathIcon>(find.byType(ZStrokePathIcon)).preset,
        ZStrokePathPreset.check,
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(ZMotion.fast);
      await tester.pump();
      expect(find.byKey(ZToast.toastBoxKey), findsNothing);
    });

    testWidgets('closeOnClick and closeOnClickOverlay dismiss and fire onClose',
        (tester) async {
      var closedCount = 0;
      late BuildContext ctx;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      showZToast(
        ctx,
        '点我关闭',
        closeOnClick: true,
        duration: Duration.zero,
        onClose: () => closedCount += 1,
      );
      await tester.pump();
      await tester.tap(find.byKey(ZToast.toastBoxKey));
      await tester.pump();
      await tester.pump(ZMotion.fast);
      await tester.pump();
      expect(closedCount, 1);
      expect(find.byKey(ZToast.toastBoxKey), findsNothing);

      showZToast(
        ctx,
        '点遮罩关闭',
        overlay: true,
        closeOnClickOverlay: true,
        duration: Duration.zero,
        onClose: () => closedCount += 1,
      );
      await tester.pump();
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(ZMotion.fast);
      await tester.pump();
      expect(closedCount, 2);
      expect(find.byKey(ZToast.toastBoxKey), findsNothing);
    });

    testWidgets('respects 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        late BuildContext ctx;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.shrink();
              },
            ),
            tokens: tokens,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));

        ZToast.success(ctx, '主题校验');
        await tester.pump();

        final box = tester.widget<DecoratedBox>(find.byKey(ZToast.toastBoxKey));
        final deco = box.decoration as BoxDecoration;
        expect(deco.color, tokens.toast.bg, reason: 'Theme $name bg mismatch');
        expect(
          tester.widget<Text>(find.text('主题校验')).style?.color,
          tokens.toast.text,
          reason: 'Theme $name text mismatch',
        );
        ZToast.clear();
        await tester.pump();
      }
    });

    testWidgets(
      'zero overflow at 360/375/430 widths and 1.3x textScaler with long copy',
      (tester) async {
        for (final width in [360.0, 375.0, 430.0]) {
          tester.view.physicalSize = Size(width, 812);
          tester.view.devicePixelRatio = 1.0;

          late BuildContext ctx;
          await tester.pumpWidget(
            _wrap(
              Builder(
                builder: (context) {
                  ctx = context;
                  return const SizedBox.shrink();
                },
              ),
              width: width,
              textScale: 1.3,
            ),
          );

          ZToast.success(
            ctx,
            '当前所选舱位已超出所在部门的国内出差标准（上限 ¥800），请更换经济舱或填写超标说明后提交',
          );
          await tester.pump();

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow detected at width=$width, textScale=1.3',
          );
          ZToast.clear();
          await tester.pump();
        }
        tester.view.reset();
      },
    );

    testWidgets('renders above an open ZDialog in root Overlay', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                ZDialog.alert(
                  context: context,
                  title: '审批确认',
                  content: Builder(
                    builder: (dialogContext) => ElevatedButton(
                      onPressed: () => showZToast(
                        dialogContext,
                        '弹窗上方提示',
                        closeOnClick: true,
                        duration: Duration.zero,
                      ),
                      child: const Text('TriggerToast'),
                    ),
                  ),
                );
              },
              child: const Text('OpenDialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenDialog'));
      await tester.pumpAndSettle();
      expect(find.text('审批确认'), findsOneWidget);

      await tester.tap(find.text('TriggerToast'));
      await tester.pump();
      await tester.pump(ZMotion.fast);

      expect(find.byKey(ZToast.toastBoxKey), findsOneWidget);
      expect(find.text('弹窗上方提示'), findsOneWidget);

      // Tapping the toast hits the overlay toast above the dialog barrier.
      await tester.tap(find.byKey(ZToast.toastBoxKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ZToast.toastBoxKey), findsNothing);
      expect(find.text('审批确认'), findsOneWidget);
    });

    testWidgets('renders above an open ZBottomSheet in root Overlay', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showZBottomSheet<void>(
                  context: context,
                  title: '选择出行人',
                  builder: (sheetContext) => ElevatedButton(
                    onPressed: () => showZToast(
                      sheetContext,
                      '底部弹窗上方提示',
                      closeOnClick: true,
                      duration: Duration.zero,
                    ),
                    child: const Text('SheetToast'),
                  ),
                );
              },
              child: const Text('OpenSheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenSheet'));
      await tester.pumpAndSettle();
      expect(find.text('选择出行人'), findsOneWidget);

      await tester.tap(find.text('SheetToast'));
      await tester.pump();
      await tester.pump(ZMotion.fast);

      expect(find.byKey(ZToast.toastBoxKey), findsOneWidget);
      expect(find.text('底部弹窗上方提示'), findsOneWidget);

      // Tapping the toast hits the overlay toast above the bottom sheet route.
      await tester.tap(find.byKey(ZToast.toastBoxKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ZToast.toastBoxKey), findsNothing);
      expect(find.text('选择出行人'), findsOneWidget);
    });

    testWidgets(
      'works outside ScaffoldMessenger when only a bare Overlay exists',
      (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) {
                    ctx = context;
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        );

        final controller = showZToast(ctx, '无 ScaffoldMessenger 提示');
        await tester.pump();
        await tester.pump(ZMotion.fast);

        expect(controller.isActive, isTrue);
        expect(find.byKey(ZToast.toastBoxKey), findsOneWidget);
        expect(find.text('无 ScaffoldMessenger 提示'), findsOneWidget);
        expect(tester.takeException(), isNull);

        controller.close(immediate: true);
        await tester.pump();
        expect(find.byKey(ZToast.toastBoxKey), findsNothing);
      },
    );

    testWidgets(
      'falls back to ScaffoldMessenger when no Overlay ancestor exists',
      (tester) async {
        late BuildContext ctx;
        final tokens = _themes.first.$2;
        var closedCount = 0;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(375, 812)),
              child: Theme(
                data: tokens.toMaterialTheme(),
                child: ScaffoldMessenger(
                  child: Scaffold(
                    body: Builder(
                      builder: (context) {
                        ctx = context;
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final controller = showZToast(
          ctx,
          '降级提示',
          onClose: () => closedCount += 1,
        );
        await tester.pump();
        await tester.pump(ZMotion.fast);

        expect(controller.isActive, isTrue);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('降级提示'), findsOneWidget);
        final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(snackBar.backgroundColor, tokens.toast.bg);

        controller.close(immediate: true);
        await tester.pumpAndSettle();
        expect(controller.isActive, isFalse);
        expect(closedCount, 1);
      },
    );

    testWidgets(
      'returns safely without throwing when neither Overlay nor ScaffoldMessenger exists',
      (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        final controller = showZToast(ctx, '安全降级');
        await tester.pump();

        expect(controller.isActive, isFalse);
        expect(find.byKey(ZToast.toastBoxKey), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(() => controller.update(message: '更新'), returnsNormally);
        expect(controller.close, returnsNormally);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'morphs icon and size smoothly when updating from loading to success',
      (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        final controller = ZToast.loading(ctx, message: '提交中');
        await tester.pump();
        expect(find.byType(AnimatedSize), findsOneWidget);
        expect(find.byType(AnimatedSwitcher), findsOneWidget);

        controller.update(type: ZToastType.success, message: '提交成功');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('提交成功'), findsOneWidget);

        controller.close(immediate: true);
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'staggers stroke entry, triggers fail micro shake, supports loading->fail, and degrades under disableAnimations',
      (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        final failCtrl = ZToast.fail(ctx, '提交失败', duration: Duration.zero);
        await tester.pump();
        final iconState =
            tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
        // During initial 80ms stagger delay, stroke progress stays 0.
        expect(ZStrokePathIcon.debugProgressOf(iconState), 0.0);

        await tester.pump(const Duration(milliseconds: 80));
        await tester.pump(const Duration(milliseconds: 60));
        final midStroke = ZStrokePathIcon.debugProgressOf(iconState);
        expect(midStroke, greaterThan(0.0));
        expect(midStroke, lessThan(1.0));

        // Initial fail toast triggers ZMicroShake at stroke tail (~220ms).
        await tester.pump(const Duration(milliseconds: 110));
        await tester.pump(const Duration(milliseconds: 30));
        final shakeState =
            tester.state<State<ZMicroShake>>(find.byType(ZMicroShake));
        expect(
          ZMicroShake.debugCurrentOffsetOf(shakeState).abs(),
          greaterThan(0.0),
        );

        await tester.pump(const Duration(milliseconds: 280));
        expect(ZStrokePathIcon.debugProgressOf(iconState), 1.0);
        failCtrl.close(immediate: true);
        await tester.pump();
        expect(SchedulerBinding.instance.transientCallbackCount, 0);

        // loading -> fail -> success cancels pending fail shake.
        final loadingCtrl = ZToast.loading(ctx, message: '提交中');
        await tester.pump();
        loadingCtrl.update(type: ZToastType.fail, message: '网络错误');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        final failIconState =
            tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
        expect(
          ZStrokePathIcon.debugProgressOf(failIconState),
          greaterThan(0.0),
        );
        loadingCtrl.update(type: ZToastType.success, message: '重试成功');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          ZMicroShake.debugCurrentOffsetOf(
            tester.state<State<ZMicroShake>>(find.byType(ZMicroShake)),
          ),
          0.0,
        );
        loadingCtrl.close();
        await tester.pumpAndSettle();
        expect(SchedulerBinding.instance.transientCallbackCount, 0);

        // Local Theme motion scheme overrides root Overlay scheme.
        final rootTokens = ZTokens.fromPrimary(
          const Color(0xFF1EAD6F),
          motion: ZMotionScheme.standard.copyWith(
            micro: const Duration(milliseconds: 20),
            normal: const Duration(milliseconds: 100),
          ),
        );
        final localTokens = ZTokens.fromPrimary(
          const Color(0xFF5373DB),
          motion: ZMotionScheme.standard.copyWith(
            micro: const Duration(milliseconds: 120),
            normal: const Duration(milliseconds: 500),
            hapticsEnabled: false,
          ),
        );
        late BuildContext localCtx;
        await tester.pumpWidget(
          MaterialApp(
            themeAnimationDuration: Duration.zero,
            theme: rootTokens.toMaterialTheme(),
            home: Theme(
              data: localTokens.toMaterialTheme(),
              child: Scaffold(
                body: Builder(
                  builder: (context) {
                    localCtx = context;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );
        final localCtrl = ZToast.success(localCtx, '局部主题');
        await tester.pump();
        // Root micro is 20ms, local micro is 120ms -> still waiting at 60ms.
        await tester.pump(const Duration(milliseconds: 60));
        expect(
          ZStrokePathIcon.debugProgressOf(
            tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon)),
          ),
          0.0,
        );
        localCtrl.close(immediate: true);
        await tester.pump();

        // Reduced motion renders complete icon immediately with 0 stroke controller.
        late BuildContext reducedCtx;
        await tester.pumpWidget(
          MaterialApp(
            themeAnimationDuration: Duration.zero,
            theme: _themes.first.$2.toMaterialTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  reducedCtx = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        final reducedCtrl = ZToast.success(reducedCtx, '已完成');
        await tester.pump();
        final reducedIconState =
            tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
        expect(
          ZStrokePathIcon.debugAnimationControllerOf(reducedIconState),
          isNull,
        );
        expect(ZStrokePathIcon.debugProgressOf(reducedIconState), 1.0);
        reducedCtrl.close(immediate: true);
        await tester.pump();
        expect(SchedulerBinding.instance.transientCallbackCount, 0);
      },
    );
  });
}
