import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_anchored_overlay.dart';
import 'package:zui/zui.dart';

void main() {
  group('resolveAnchoredPlacement', () {
    const overlaySize = Size(360, 800);
    const safeInsets = EdgeInsets.fromLTRB(0, 24, 0, 24);

    test('flips bottom to top when bottom space is insufficient', () {
      const anchor = Rect.fromLTWH(20, 720, 120, 40);
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.bottom,
          anchorRect: anchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.top,
      );
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.bottomStart,
          anchorRect: anchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.topStart,
      );
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.bottomEnd,
          anchorRect: anchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.topEnd,
      );
    });

    test('flips top to bottom when top space is insufficient', () {
      const anchor = Rect.fromLTWH(20, 30, 120, 40);
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.top,
          anchorRect: anchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.bottom,
      );
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.topStart,
          anchorRect: anchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.bottomStart,
      );
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.topEnd,
          anchorRect: anchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.bottomEnd,
      );
    });

    test('flips left and right when preferred side is cramped', () {
      const leftAnchor = Rect.fromLTWH(8, 300, 60, 40);
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.left,
          anchorRect: leftAnchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.right,
      );

      const rightAnchor = Rect.fromLTWH(300, 300, 52, 40);
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.right,
          anchorRect: rightAnchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: true,
        ),
        ZOverlayPlacement.left,
      );
    });

    test('respects allowFlip = false', () {
      const anchor = Rect.fromLTWH(20, 740, 120, 40);
      expect(
        resolveAnchoredPlacement(
          preferred: ZOverlayPlacement.bottomStart,
          anchorRect: anchor,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: 4,
          allowFlip: false,
        ),
        ZOverlayPlacement.bottomStart,
      );
    });
  });

  group('ZAnchoredOverlay widget behaviors', () {
    const anchorKey = ValueKey<String>('test_anchor');
    const popupKey = ValueKey<String>('test_popup');

    Widget buildHost({
      required Widget child,
      Size size = const Size(360, 800),
      EdgeInsets padding = EdgeInsets.zero,
      EdgeInsets viewInsets = EdgeInsets.zero,
      double textScale = 1.0,
      ZTokens? tokens,
    }) {
      final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
      return MaterialApp(
        theme: t.toMaterialTheme(),
        locale: ZLocaleController.zhCN,
        supportedLocales: ZLocaleController.supported,
        localizationsDelegates: ZLocalizations.localizationsDelegates,
        builder: (context, inner) => MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: padding,
            viewInsets: viewInsets,
            textScaler: TextScaler.linear(textScale),
          ),
          child: inner!,
        ),
        home: Scaffold(
          resizeToAvoidBottomInset: false,
          body: child,
        ),
      );
    }

    testWidgets('shifts wide overlay inside safe viewport on left/right edges',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = ZAnchoredOverlayController();
      addTearDown(controller.dispose);

      // Anchor near left edge with wide centered overlay
      await tester.pumpWidget(
        buildHost(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 100, left: 4),
              child: ZAnchoredOverlay(
                controller: controller,
                placement: ZOverlayPlacement.bottom,
                offset: 6,
                overlayBuilder: (context, metrics) => const SizedBox(
                  key: popupKey,
                  width: 240,
                  height: 60,
                ),
                child: const SizedBox(
                  key: anchorKey,
                  width: 40,
                  height: 36,
                ),
              ),
            ),
          ),
        ),
      );

      controller.show();
      await tester.pumpAndSettle();

      final leftRect = tester.getRect(find.byKey(popupKey));
      expect(leftRect.left, greaterThanOrEqualTo(12.0));
      expect(leftRect.right, lessThanOrEqualTo(348.0));

      // Anchor near right edge with wide overlay
      await tester.pumpWidget(
        buildHost(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 100, right: 4),
              child: ZAnchoredOverlay(
                controller: controller,
                placement: ZOverlayPlacement.bottom,
                offset: 6,
                overlayBuilder: (context, metrics) => const SizedBox(
                  key: popupKey,
                  width: 240,
                  height: 60,
                ),
                child: const SizedBox(
                  key: anchorKey,
                  width: 40,
                  height: 36,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rightRect = tester.getRect(find.byKey(popupKey));
      expect(rightRect.right, lessThanOrEqualTo(348.0));
      expect(rightRect.left, greaterThanOrEqualTo(12.0));
    });

    testWidgets('flips bottom to top when soft keyboard shrinks viewport',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = ZAnchoredOverlayController();
      addTearDown(controller.dispose);
      ZOverlayPlacement? resolved;

      await tester.pumpWidget(
        buildHost(
          viewInsets: const EdgeInsets.only(bottom: 320),
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 420, left: 20),
              child: ZAnchoredOverlay(
                controller: controller,
                placement: ZOverlayPlacement.bottomStart,
                offset: 4,
                overlayBuilder: (context, metrics) {
                  resolved = metrics.resolvedPlacement;
                  return const SizedBox(
                    key: popupKey,
                    width: 140,
                    height: 80,
                  );
                },
                child: const SizedBox(
                  key: anchorKey,
                  width: 100,
                  height: 40,
                ),
              ),
            ),
          ),
        ),
      );

      controller.show();
      await tester.pumpAndSettle();

      final anchorRect = tester.getRect(find.byKey(anchorKey));
      final popupRect = tester.getRect(find.byKey(popupKey));
      expect(resolved, ZOverlayPlacement.topStart);
      expect(popupRect.bottom, lessThanOrEqualTo(anchorRect.top));
    });

    testWidgets('follow mode tracks scrollable anchor position',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = ZAnchoredOverlayController();
      addTearDown(controller.dispose);
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      await tester.pumpWidget(
        buildHost(
          child: ListView(
            controller: scrollController,
            children: [
              const SizedBox(height: 150),
              Align(
                alignment: Alignment.centerLeft,
                child: ZAnchoredOverlay(
                  controller: controller,
                  placement: ZOverlayPlacement.bottomStart,
                  scrollBehavior: ZOverlayScrollBehavior.follow,
                  offset: 4,
                  overlayBuilder: (context, metrics) => const SizedBox(
                    key: popupKey,
                    width: 120,
                    height: 48,
                  ),
                  child: const SizedBox(
                    key: anchorKey,
                    width: 120,
                    height: 40,
                  ),
                ),
              ),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      );

      controller.show();
      await tester.pumpAndSettle();

      final beforeAnchor = tester.getRect(find.byKey(anchorKey));
      final beforePopup = tester.getRect(find.byKey(popupKey));
      expect((beforePopup.top - (beforeAnchor.bottom + 4)).abs(), lessThan(1));

      scrollController.jumpTo(80);
      await tester.pumpAndSettle();

      final afterAnchor = tester.getRect(find.byKey(anchorKey));
      final afterPopup = tester.getRect(find.byKey(popupKey));
      expect(afterAnchor.top, lessThan(beforeAnchor.top));
      expect((afterPopup.top - (afterAnchor.bottom + 4)).abs(), lessThan(1));
    });

    testWidgets('dismiss mode closes overlay on scroll and fires onDismissed',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = ZAnchoredOverlayController();
      addTearDown(controller.dispose);
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      var dismissedCount = 0;

      await tester.pumpWidget(
        buildHost(
          child: ListView(
            controller: scrollController,
            children: [
              const SizedBox(height: 150),
              Align(
                alignment: Alignment.centerLeft,
                child: ZAnchoredOverlay(
                  controller: controller,
                  scrollBehavior: ZOverlayScrollBehavior.dismiss,
                  onDismissed: () => dismissedCount++,
                  overlayBuilder: (context, metrics) => const SizedBox(
                    key: popupKey,
                    width: 120,
                    height: 48,
                  ),
                  child: const SizedBox(
                    key: anchorKey,
                    width: 120,
                    height: 40,
                  ),
                ),
              ),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      );

      controller.show();
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsOneWidget);

      scrollController.jumpTo(40);
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsNothing);
      expect(controller.isShowing, isFalse);
      expect(dismissedCount, 1);
    });

    testWidgets('closes on Escape and outside tap and cleans up on dispose',
        (tester) async {
      final controller = ZAnchoredOverlayController();
      addTearDown(controller.dispose);
      var dismissedCount = 0;

      await tester.pumpWidget(
        buildHost(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 100),
              child: ZAnchoredOverlay(
                controller: controller,
                onDismissed: () => dismissedCount++,
                overlayBuilder: (context, metrics) => const SizedBox(
                  key: popupKey,
                  width: 160,
                  height: 80,
                ),
                child: const SizedBox(
                  key: anchorKey,
                  width: 120,
                  height: 40,
                ),
              ),
            ),
          ),
        ),
      );

      controller.show();
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsNothing);
      expect(dismissedCount, 1);

      controller.toggle();
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsOneWidget);

      await tester.tapAt(const Offset(10, 500));
      await tester.pumpAndSettle();
      expect(find.byKey(popupKey), findsNothing);
      expect(dismissedCount, 2);

      // Re-open then unmount to verify safe dispose
      controller.show();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });

    testWidgets('matchAnchorWidth tracks viewport resize 360 -> 600',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = ZAnchoredOverlayController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        buildHost(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZAnchoredOverlay(
                controller: controller,
                matchAnchorWidth: true,
                allowFlip: false,
                overlayBuilder: (context, metrics) => const SizedBox(
                  key: popupKey,
                  height: 100,
                ),
                child: const SizedBox(
                  key: anchorKey,
                  height: 44,
                ),
              ),
            ],
          ),
        ),
      );

      controller.show();
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(popupKey)).width, 360.0);

      tester.view.physicalSize = const Size(600, 800);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(popupKey)).width, 600.0);
    });

    testWidgets('renders cleanly across 4 brands x light/dark x 1.5x textScale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = ZAnchoredOverlayController();
      addTearDown(controller.dispose);

      const primaries = <Color>[
        Color(0xFF1EAD6F),
        Color(0xFF5373DB),
        Color(0xFFFADB14),
        Color(0xFF722ED1),
      ];

      for (final primary in primaries) {
        for (final brightness in Brightness.values) {
          final t = ZTokens.fromPrimary(primary, brightness: brightness);
          await tester.pumpWidget(
            buildHost(
              tokens: t,
              textScale: 1.5,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ZAnchoredOverlay(
                    controller: controller,
                    placement: ZOverlayPlacement.bottomEnd,
                    offset: 6,
                    overlayBuilder: (context, metrics) => DecoratedBox(
                      key: popupKey,
                      decoration: BoxDecoration(
                        color: t.surface,
                        border: Border.all(color: t.border),
                        borderRadius: BorderRadius.circular(ZRadius.md),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(ZSpacing.s3),
                        child: Text(
                          '浮层内容示例：支持多品牌与大字号自动避让不溢出',
                          style:
                              ZTextStyles.body.copyWith(color: t.textPrimary),
                        ),
                      ),
                    ),
                    child: DecoratedBox(
                      key: anchorKey,
                      decoration: BoxDecoration(
                        color: t.primary,
                        borderRadius: BorderRadius.circular(ZRadius.sm),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ZSpacing.s3,
                          vertical: ZSpacing.s2,
                        ),
                        child: Text(
                          '触发器',
                          style: ZTextStyles.body.copyWith(color: t.onPrimary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          controller.show();
          await tester.pumpAndSettle();

          final rect = tester.getRect(find.byKey(popupKey));
          final anchorRect = tester.getRect(find.byKey(anchorKey));
          expect(rect.left, greaterThanOrEqualTo(0.0));
          expect(rect.right, lessThanOrEqualTo(360.0));
          expect(rect.bottom, lessThanOrEqualTo(anchorRect.top));
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets(
      'lazy-allocates transition controller, ignores pointers during exit, and supports interruptible re-open',
      (tester) async {
        final controller = ZAnchoredOverlayController();
        addTearDown(controller.dispose);
        var overlayTapCount = 0;

        await tester.pumpWidget(
          buildHost(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 100),
                child: ZAnchoredOverlay(
                  controller: controller,
                  transition: ZOverlayTransition.anchoredPop,
                  overlayBuilder: (context, metrics) => GestureDetector(
                    key: popupKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: () => overlayTapCount++,
                    child: const SizedBox(width: 140, height: 60),
                  ),
                  child: const SizedBox(
                    key: anchorKey,
                    width: 120,
                    height: 40,
                  ),
                ),
              ),
            ),
          ),
        );

        final overlayState = tester
            .state<State<ZAnchoredOverlay>>(find.byType(ZAnchoredOverlay));
        expect(
          ZAnchoredOverlay.debugTransitionControllerOf(overlayState),
          isNull,
        );

        controller.show();
        await tester.pump();
        final anim = ZAnchoredOverlay.debugTransitionControllerOf(overlayState);
        expect(anim, isNotNull);
        expect(anim!.status, AnimationStatus.forward);

        await tester.pumpAndSettle();
        expect(anim.value, 1.0);
        await tester.tap(find.byKey(popupKey));
        expect(overlayTapCount, 1);

        // Start exit animation: logically hidden, visually still mounted and ignoring taps.
        controller.hide();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(controller.isShowing, isFalse);
        expect(find.byKey(popupKey), findsOneWidget);
        expect(anim.status, AnimationStatus.reverse);
        expect(anim.value, lessThan(1.0));
        expect(anim.value, greaterThan(0.0));

        await tester.tap(find.byKey(popupKey), warnIfMissed: false);
        expect(overlayTapCount, 1);

        // Interrupt exit mid-flight by re-opening.
        final midExitValue = anim.value;
        controller.show();
        await tester.pump();
        expect(controller.isShowing, isTrue);
        expect(anim.status, AnimationStatus.forward);
        expect(anim.value, greaterThanOrEqualTo(midExitValue));

        await tester.pumpAndSettle();
        expect(anim.value, 1.0);
        await tester.tap(find.byKey(popupKey));
        expect(overlayTapCount, 2);

        // Complete exit cleanly.
        controller.hide();
        await tester.pumpAndSettle();
        expect(find.byKey(popupKey), findsNothing);
      },
    );

    testWidgets(
      'disableAnimations shows and hides immediately with zero allocated transition controller',
      (tester) async {
        final controller = ZAnchoredOverlayController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme:
                ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 800),
                disableAnimations: true,
              ),
              child: Scaffold(
                body: ZAnchoredOverlay(
                  controller: controller,
                  overlayBuilder: (context, metrics) => const SizedBox(
                    key: popupKey,
                    width: 120,
                    height: 48,
                  ),
                  child: const SizedBox(
                    key: anchorKey,
                    width: 100,
                    height: 40,
                  ),
                ),
              ),
            ),
          ),
        );

        final overlayState = tester
            .state<State<ZAnchoredOverlay>>(find.byType(ZAnchoredOverlay));

        controller.show();
        await tester.pump();
        expect(find.byKey(popupKey), findsOneWidget);
        expect(
          ZAnchoredOverlay.debugTransitionControllerOf(overlayState),
          isNull,
        );

        controller.hide();
        await tester.pump();
        expect(find.byKey(popupKey), findsNothing);
      },
    );
  });
}
