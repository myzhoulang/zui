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
  Size size = const Size(375, 812),
  double textScale = 1.0,
  EdgeInsets viewPadding = EdgeInsets.zero,
  EdgeInsets viewInsets = EdgeInsets.zero,
  bool disableAnimations = false,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: locale,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        viewPadding: viewPadding,
        padding: viewPadding,
        viewInsets: viewInsets,
        disableAnimations: disableAnimations,
      ),
      child: child!,
    ),
    home: Scaffold(
      body: Builder(builder: homeBuilder),
    ),
  );
}

void main() {
  group('ZBottomSheet', () {
    testWidgets(
        'show opens with header actions, close button, and return value',
        (tester) async {
      String? result;
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开',
              autoInsertSpace: false,
              onPressed: () async {
                result = await ZBottomSheet.show<String>(
                  context: context,
                  title: '选择舱位',
                  subtitle: '按差规标准排序',
                  cancelText: '取消',
                  confirmText: '完成',
                  onConfirm: () => Navigator.of(context).pop('confirmed'),
                  builder: (_) => const Padding(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: Text('经济舱'),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();

      expect(find.text('选择舱位'), findsOneWidget);
      expect(find.text('按差规标准排序'), findsOneWidget);
      expect(find.text('经济舱'), findsOneWidget);

      final cancelSize =
          tester.getSize(find.byKey(ZBottomSheet.cancelButtonKey));
      final confirmSize =
          tester.getSize(find.byKey(ZBottomSheet.confirmButtonKey));
      expect(cancelSize.width, greaterThanOrEqualTo(44));
      expect(cancelSize.height, greaterThanOrEqualTo(44));
      expect(confirmSize.width, greaterThanOrEqualTo(44));
      expect(confirmSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
      await tester.pumpAndSettle();

      expect(result, 'confirmed');
      expect(find.text('选择舱位'), findsNothing);
    });

    testWidgets('close button meets 44x44 and barrier dismiss works',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开',
              autoInsertSpace: false,
              onPressed: () => showZBottomSheet<void>(
                context: context,
                title: '弹窗',
                builder: (_) => const SizedBox(height: 120),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();

      final closeSize = tester.getSize(find.byKey(ZBottomSheet.closeButtonKey));
      expect(closeSize.width, greaterThanOrEqualTo(44));
      expect(closeSize.height, greaterThanOrEqualTo(44));

      // Tap scrim area above the sheet to dismiss.
      await tester.tapAt(const Offset(180, 40));
      await tester.pumpAndSettle();
      expect(find.text('弹窗'), findsNothing);
    });

    testWidgets('small drag snaps back and large drag dismisses sheet',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开',
              autoInsertSpace: false,
              onPressed: () => ZBottomSheet.show<void>(
                context: context,
                title: '可拖拽标题',
                builder: (_) => const SizedBox(height: 240),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();

      // Small slow drag stays open.
      await tester.drag(find.text('可拖拽标题'), const Offset(0, 30));
      await tester.pumpAndSettle();
      expect(find.text('可拖拽标题'), findsOneWidget);

      // Large drag (> 35% of height) dismisses.
      await tester.drag(find.text('可拖拽标题'), const Offset(0, 180));
      await tester.pumpAndSettle();
      expect(find.text('可拖拽标题'), findsNothing);
    });

    testWidgets('drag and snap-back do not rebuild caller content subtree',
        (tester) async {
      var buildCount = 0;

      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开',
              autoInsertSpace: false,
              onPressed: () => ZBottomSheet.show<void>(
                context: context,
                title: '性能拖拽测试',
                builder: (_) {
                  buildCount += 1;
                  return const SizedBox(
                    height: 240,
                    child: Center(child: Text('内容主体')),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();

      final initialBuildCount = buildCount;
      expect(initialBuildCount, 1);

      final initialTop = tester.getTopLeft(find.text('性能拖拽测试')).dy;
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('性能拖拽测试')),
      );
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 5));
        await tester.pump(const Duration(milliseconds: 16));
      }

      final draggedTop = tester.getTopLeft(find.text('性能拖拽测试')).dy;
      expect(draggedTop, greaterThan(initialTop));

      await gesture.up();
      await tester.pumpAndSettle();

      // Caller content builder must not be re-invoked during drag or snap-back.
      expect(buildCount - initialBuildCount, 0);
      expect(find.text('性能拖拽测试'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('性能拖拽测试')).dy,
        closeTo(initialTop, 1.0),
      );

      // Large drag still dismisses the sheet as expected.
      await tester.drag(find.text('性能拖拽测试'), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(find.text('性能拖拽测试'), findsNothing);
    });

    testWidgets(
        'showActions supports selection, danger, disabled, loading, l10n',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      String? picked;
      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Open Actions',
              onPressed: () async {
                picked = await ZBottomSheet.showActions<String>(
                  context: context,
                  title: 'Order Actions',
                  actions: const [
                    ZBottomSheetAction<String>(
                      label: 'Modify',
                      value: 'modify',
                    ),
                    ZBottomSheetAction<String>(
                      label: 'Syncing',
                      value: 'sync',
                      loading: true,
                    ),
                    ZBottomSheetAction<String>(
                      label: 'Unavailable',
                      value: 'disabled',
                      disabled: true,
                    ),
                    ZBottomSheetAction<String>(
                      label: 'Cancel Order',
                      value: 'cancel',
                      danger: true,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Actions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Syncing'));
      await tester.tap(find.text('Unavailable'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Order Actions'), findsOneWidget);

      await tester.tap(find.text('Modify'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(picked, 'modify');
    });

    testWidgets(
        'applies smart single-source bottom inset (safeArea vs keyboard)',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // Case 1: keyboard closed -> viewPadding.bottom = 34
      await tester.pumpWidget(
        _wrapApp(
          viewPadding: const EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.zero,
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开',
              autoInsertSpace: false,
              onPressed: () => ZBottomSheet.show<void>(
                context: context,
                title: '安全区测试',
                builder: (_) => const SizedBox(
                  height: 100,
                  child: Text('内容区'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();
      final bottomClosed = tester.getBottomRight(find.text('内容区')).dy;
      expect(812 - bottomClosed, closeTo(34, 1.0));

      // Case 2: keyboard open (300) with viewPadding.bottom = 34 -> NO double gap
      await tester.pumpWidget(
        _wrapApp(
          viewPadding: const EdgeInsets.only(bottom: 34),
          viewInsets: const EdgeInsets.only(bottom: 300),
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开',
              autoInsertSpace: false,
              onPressed: () => ZBottomSheet.show<void>(
                context: context,
                title: '键盘测试',
                builder: (_) => const SizedBox(
                  height: 100,
                  child: Text('键盘内容区'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bottomKeyboard = tester.getBottomRight(find.text('内容区')).dy;
      expect(812 - bottomKeyboard, closeTo(300, 1.0));
    });

    testWidgets('respects 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrapApp(
            tokens: tokens,
            homeBuilder: (context) => const ZBottomSheet(
              title: '主题测试',
              confirmText: '确认',
              child: SizedBox(height: 60),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final confirmText = tester.widget<Text>(find.text('确认'));
        expect(
          confirmText.style?.color,
          tokens.primary,
          reason: 'Theme $name confirm text mismatch',
        );
      }
    });

    testWidgets(
        'zero overflow at 360/375/430 widths, 1.3x textScaler, and keyboard open',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrapApp(
            size: Size(width, 760),
            textScale: 1.3,
            viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
            viewInsets: const EdgeInsets.only(bottom: 300),
            homeBuilder: (context) => Center(
              child: ZBaseButton(
                label: '打开-$width',
                onPressed: () => ZBottomSheet.show<void>(
                  context: context,
                  title: '超长底部弹窗标题用于测试窄屏及字体放大场景',
                  subtitle: '超长副标题说明文字测试自动换行与截断保护',
                  confirmText: '确认',
                  builder: (_) => SingleChildScrollView(
                    child: Column(
                      children: [
                        for (var i = 0; i < 6; i++)
                          ZFormRow(
                            label: '行程选项 $i',
                            value: '杭州东站 → 上海虹桥站',
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('打开-$width'));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow detected at width=$width with keyboard open',
        );
        await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
        await tester.pumpAndSettle();
      }
    });

    testWidgets(
        'direct headless ZBottomSheet preserves top safe area while show() removes redundant top padding',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
          homeBuilder: (context) => const ZBottomSheet(
            showDragHandle: false,
            showCloseButton: false,
            child: SafeArea(
              child: Text('无头全屏内容'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('无头全屏内容')).dy, closeTo(44, 1.0));

      late EdgeInsets childPaddingInShow;
      await tester.pumpWidget(
        _wrapApp(
          viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开无头弹层',
              onPressed: () => ZBottomSheet.show<void>(
                context: context,
                showDragHandle: false,
                showCloseButton: false,
                builder: (innerCtx) {
                  childPaddingInShow = MediaQuery.paddingOf(innerCtx);
                  return const SizedBox(height: 100, child: Text('弹层内容'));
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('打开无头弹层'));
      await tester.pumpAndSettle();
      expect(childPaddingInShow.top, 0.0);
    });

    testWidgets(
        'uses FadeTransition and instant snap-back when disableAnimations is true',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          disableAnimations: true,
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '打开',
              autoInsertSpace: false,
              onPressed: () => ZBottomSheet.show<void>(
                context: context,
                title: '减弱动效弹层',
                builder: (_) => const SizedBox(
                  height: 220,
                  child: Center(child: Text('内容')),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();

      expect(find.byType(FadeTransition), findsWidgets);
      final initialTop = tester.getTopLeft(find.text('减弱动效弹层')).dy;
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('减弱动效弹层')),
      );
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('减弱动效弹层')).dy,
        greaterThan(initialTop),
      );

      await gesture.up();
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('减弱动效弹层')).dy,
        closeTo(initialTop, 0.5),
      );
    });
  });
}
