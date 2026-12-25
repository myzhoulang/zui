import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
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

Widget _wrap(
  Widget child, {
  ZTokens? tokens,
  double width = 375,
  double textScale = 1.0,
  bool disableAnimations = false,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('ZSkeleton & ZSkeletonGroup', () {
    testWidgets('renders static and animated bones and transitions to child',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ZSkeleton(
            loading: true,
            animate: false,
            width: 120,
            height: 20,
            child: Text('真实内容'),
          ),
        ),
      );
      expect(find.text('真实内容'), findsNothing);

      await tester.pumpWidget(
        _wrap(
          const ZSkeleton(
            loading: false,
            animate: false,
            width: 120,
            height: 20,
            child: Text('真实内容'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('真实内容'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          const ZSkeleton(
            loading: true,
            animate: true,
            shape: ZSkeletonShape.circle,
            height: 44,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders all presets cleanly across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.listItem,
                  count: 1,
                  animate: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.card,
                  count: 1,
                  animate: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.form,
                  count: 2,
                  animate: false,
                ),
              ],
            ),
            tokens: tokens,
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Theme $name skeleton failed',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            const Padding(
              padding: EdgeInsets.all(ZSpacing.s4),
              child: ZSkeletonGroup(
                preset: ZSkeletonPreset.card,
                count: 2,
                animate: false,
              ),
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
        'ZSkeletonGroup crossfades via AnimatedSwitcher with ZMotion.fast and Duration.zero under reduced motion',
        (tester) async {
      final loadingNotifier = ValueNotifier<bool>(true);
      addTearDown(loadingNotifier.dispose);

      await tester.pumpWidget(
        _wrap(
          ValueListenableBuilder<bool>(
            valueListenable: loadingNotifier,
            builder: (context, loading, _) => ZSkeletonGroup(
              loading: loading,
              preset: ZSkeletonPreset.listItem,
              count: 2,
              child: const Text('真实列表内容'),
            ),
          ),
        ),
      );

      final switcher = tester.widget<AnimatedSwitcher>(
        find.descendant(
          of: find.byType(ZSkeletonGroup),
          matching: find.byType(AnimatedSwitcher),
        ),
      );
      expect(switcher.duration, ZMotion.fast);
      expect(find.text('真实列表内容'), findsNothing);

      loadingNotifier.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));

      expect(find.text('真实列表内容'), findsOneWidget);
      final fadeTransitions = tester
          .widgetList<FadeTransition>(
            find.descendant(
              of: find.byType(AnimatedSwitcher),
              matching: find.byType(FadeTransition),
            ),
          )
          .toList();
      expect(fadeTransitions.length, greaterThanOrEqualTo(2));
      expect(
        fadeTransitions.any(
          (f) => f.opacity.value > 0 && f.opacity.value < 1,
        ),
        isTrue,
      );

      await tester.pumpAndSettle();
      expect(find.text('真实列表内容'), findsOneWidget);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);

      // Reduced motion: AnimatedSwitcher uses Duration.zero and settles immediately.
      loadingNotifier.value = true;
      await tester.pumpWidget(
        _wrap(
          ValueListenableBuilder<bool>(
            key: const ValueKey<String>('reduced_motion_group'),
            valueListenable: loadingNotifier,
            builder: (context, loading, _) => ZSkeletonGroup(
              loading: loading,
              preset: ZSkeletonPreset.listItem,
              count: 2,
              child: const Text('真实列表内容'),
            ),
          ),
          disableAnimations: true,
        ),
      );

      final reducedSwitcher = tester.widget<AnimatedSwitcher>(
        find.descendant(
          of: find.byType(ZSkeletonGroup),
          matching: find.byType(AnimatedSwitcher),
        ),
      );
      expect(reducedSwitcher.duration, Duration.zero);

      loadingNotifier.value = false;
      await tester.pump();
      await tester.pump();
      expect(find.text('真实列表内容'), findsOneWidget);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets(
        '3-item ZSkeletonGroup runs a single shared ticker while loading and zero after loading ends',
        (tester) async {
      for (final preset in ZSkeletonPreset.values) {
        final loadingNotifier = ValueNotifier<bool>(true);
        addTearDown(loadingNotifier.dispose);

        await tester.pumpWidget(
          _wrap(
            ValueListenableBuilder<bool>(
              key: ValueKey<ZSkeletonPreset>(preset),
              valueListenable: loadingNotifier,
              builder: (context, loading, _) => ZSkeletonGroup(
                loading: loading,
                preset: preset,
                count: 3,
                animate: true,
                child: Text('已加载-${preset.name}'),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          SchedulerBinding.instance.transientCallbackCount,
          1,
          reason: 'Preset ${preset.name} should share exactly 1 ticker',
        );

        loadingNotifier.value = false;
        await tester.pumpAndSettle();

        expect(find.text('已加载-${preset.name}'), findsOneWidget);
        expect(
          SchedulerBinding.instance.transientCallbackCount,
          0,
          reason: 'Preset ${preset.name} should stop all tickers after loading',
        );
        expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      }
    });

    testWidgets(
        'renders static baseColor bones with zero active tickers when disableAnimations is true',
        (tester) async {
      final tokens = _themes.first.$2;

      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              ZSkeleton(
                width: 120,
                height: 16,
                animate: true,
                loading: true,
              ),
              SizedBox(height: ZSpacing.s3),
              ZSkeletonGroup(
                preset: ZSkeletonPreset.listItem,
                count: 3,
                animate: true,
                loading: true,
              ),
            ],
          ),
          tokens: tokens,
          disableAnimations: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);

      final boneBoxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(ZSkeleton),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(boneBoxes, isNotEmpty);
      for (final box in boneBoxes) {
        final decoration = box.decoration as BoxDecoration;
        expect(decoration.color, tokens.skeletonTokens.baseColor);
        expect(decoration.gradient, isNull);
      }
    });

    testWidgets('ZMotion helpers reflect MediaQuery.disableAnimationsOf',
        (tester) async {
      late bool reduced;
      late Duration resolved;

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              reduced = ZMotion.isReduced(context);
              resolved = ZMotion.resolve(context, ZMotion.fast);
              return const SizedBox.shrink();
            },
          ),
          disableAnimations: false,
        ),
      );
      expect(reduced, isFalse);
      expect(resolved, ZMotion.fast);

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              reduced = ZMotion.isReduced(context);
              resolved = ZMotion.resolve(context, ZMotion.fast);
              return const SizedBox.shrink();
            },
          ),
          disableAnimations: true,
        ),
      );
      expect(reduced, isTrue);
      expect(resolved, Duration.zero);
    });

    testWidgets(
        'ZSkeleton and ZSkeletonGroup toggle shimmer tickers dynamically with disableAnimations',
        (tester) async {
      final disableAnimationsNotifier = ValueNotifier<bool>(true);
      addTearDown(disableAnimationsNotifier.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: disableAnimationsNotifier,
          builder: (context, disableAnimations, _) => _wrap(
            const Column(
              children: [
                ZSkeleton(
                  loading: true,
                  animate: true,
                  width: 120,
                  height: 20,
                ),
                SizedBox(height: ZSpacing.s3),
                ZSkeletonGroup(
                  loading: true,
                  preset: ZSkeletonPreset.card,
                  count: 2,
                  animate: true,
                ),
              ],
            ),
            disableAnimations: disableAnimations,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);

      // Turning reduced motion off starts shimmer tickers (1 standalone + 1 shared group).
      disableAnimationsNotifier.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(SchedulerBinding.instance.transientCallbackCount, 2);
      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);

      // Turning reduced motion back on stops all repeating tickers cleanly.
      disableAnimationsNotifier.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets(
        'highlightColor is strictly brighter than baseColor and animated presets render across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        final st = tokens.skeletonTokens;
        expect(
          st.highlightColor.computeLuminance(),
          greaterThan(st.baseColor.computeLuminance()),
          reason: 'Theme $name highlightColor must be brighter than baseColor',
        );

        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.listItem,
                  count: 1,
                  animate: true,
                ),
                SizedBox(height: ZSpacing.s3),
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.card,
                  count: 1,
                  animate: true,
                ),
                SizedBox(height: ZSpacing.s3),
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.form,
                  count: 2,
                  animate: true,
                ),
              ],
            ),
            tokens: tokens,
          ),
        );
        await tester.pump(const Duration(milliseconds: 630));
        expect(
          tester.takeException(),
          isNull,
          reason: 'Theme $name animated skeleton failed',
        );
      }
    });

    testWidgets(
        'zero pixel jump across t = 1 -> 0 wrap boundary with quiet rest and bright mid-sweep in Light and Dark',
        (tester) async {
      void configureViewport() {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
      }

      configureViewport();

      final cases = <(String, ZTokens, bool)>[
        ('standalone-light', _themes[0].$2, false),
        ('standalone-dark', _themes[1].$2, false),
        ('group-light', _themes[0].$2, true),
        ('group-dark', _themes[1].$2, true),
      ];

      for (final (label, tokens, isGroup) in cases) {
        final key = GlobalKey();
        final base = tokens.skeletonTokens.baseColor;
        final baseR = (base.r * 255.0).round();
        final baseG = (base.g * 255.0).round();
        final baseB = (base.b * 255.0).round();

        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey<String>(label),
            themeAnimationDuration: Duration.zero,
            theme: tokens.toMaterialTheme(),
            home: Scaffold(
              backgroundColor: tokens.surface,
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: isGroup ? 358 : 300,
                  child: RepaintBoundary(
                    key: key,
                    child: isGroup
                        ? const ZSkeletonGroup(
                            preset: ZSkeletonPreset.listItem,
                            count: 1,
                            animate: true,
                          )
                        : const ZSkeleton(
                            width: 300,
                            height: 18,
                            shape: ZSkeletonShape.rect,
                            animate: true,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );

        // t = 0.00
        await tester.pump(Duration.zero);
        final imgStart = await _captureBoundary(tester, key);
        // t ≈ 0.35 (630ms): mid-sweep highlight
        await tester.pump(const Duration(milliseconds: 630));
        final imgMid = await _captureBoundary(tester, key);
        // t ≈ 0.85 (1530ms): quiet rest interval
        await tester.pump(const Duration(milliseconds: 900));
        final imgRest = await _captureBoundary(tester, key);
        // t ≈ 0.991 (1784ms): just before wrap
        await tester.pump(const Duration(milliseconds: 254));
        final imgBeforeWrap = await _captureBoundary(tester, key);
        // t = 0.00 (1800ms): exact wrap
        await tester.pump(const Duration(milliseconds: 16));
        final imgAtWrap = await _captureBoundary(tester, key);
        // t ≈ 0.009 (1816ms): just after wrap (still offscreen)
        await tester.pump(const Duration(milliseconds: 16));
        final imgAfterWrap = await _captureBoundary(tester, key);

        // Cross-wrap jump must be strictly 0 across the entire captured surface.
        expect(
          _maxRgbDelta(imgBeforeWrap.bytes, imgAtWrap.bytes),
          0,
          reason: '$label jumped across t = 1 -> 0 boundary',
        );
        // Allow <=1 LSB for Skia rotated-gradient clamp rounding vs solid baseColor.
        expect(
          _maxRgbDelta(imgAtWrap.bytes, imgAfterWrap.bytes),
          lessThanOrEqualTo(1),
          reason: '$label jumped immediately after wrap',
        );

        // Sample interior bone pixels (avoiding anti-aliased rounded corners).
        final samplePts = isGroup
            ? const <(int, int)>[(22, 22), (80, 33), (200, 33), (320, 33)]
            : const <(int, int)>[(10, 9), (150, 9), (290, 9)];

        for (final (x, y) in samplePts) {
          final pStart = _pixelAt(imgStart.bytes, imgStart.width, x, y);
          final pRest = _pixelAt(imgRest.bytes, imgRest.width, x, y);
          expect(
            (pStart.$1, pStart.$2, pStart.$3),
            (baseR, baseG, baseB),
            reason: '$label t=0.0 interior ($x,$y) must equal baseColor',
          );
          expect(
            (pRest.$1, pRest.$2, pRest.$3),
            (baseR, baseG, baseB),
            reason: '$label rest interior ($x,$y) must equal baseColor',
          );
        }

        // At least one interior sample must brighten visibly during mid-sweep.
        final brightestGain = samplePts.fold<int>(0, (best, pt) {
          final p = _pixelAt(imgMid.bytes, imgMid.width, pt.$1, pt.$2);
          final gain = math.min(
            p.$1 - baseR,
            math.min(p.$2 - baseG, p.$3 - baseB),
          );
          return math.max(best, gain);
        });
        expect(
          brightestGain,
          greaterThanOrEqualTo(5),
          reason: '$label mid-sweep should visibly brighten above baseColor',
        );
      }
    });

    testWidgets(
        'ZSkeletonGroup uses unified coordinate space, leaves card background untouched, and triggers zero per-frame rebuilds',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tokens = _themes.first.$2;

      // 1. Peak arrival order: avatar(x=22) < barLeft(x=80) < barRight(x=320)
      final listKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: tokens.toMaterialTheme(),
          home: Scaffold(
            backgroundColor: tokens.surface,
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 358,
                child: RepaintBoundary(
                  key: listKey,
                  child: const ZSkeletonGroup(
                    preset: ZSkeletonPreset.listItem,
                    count: 1,
                    animate: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(Duration.zero);

      var maxAvatar = -1, tAvatar = -1;
      var maxLeft = -1, tLeft = -1;
      var maxRight = -1, tRight = -1;
      for (var ms = 0; ms < 1800; ms += 30) {
        if (ms > 0) await tester.pump(const Duration(milliseconds: 30));
        final img = await _captureBoundary(tester, listKey);
        final a = _pixelAt(img.bytes, img.width, 22, 22).$1;
        final l = _pixelAt(img.bytes, img.width, 80, 33).$1;
        final r = _pixelAt(img.bytes, img.width, 320, 33).$1;
        if (a > maxAvatar) {
          maxAvatar = a;
          tAvatar = ms;
        }
        if (l > maxLeft) {
          maxLeft = l;
          tLeft = ms;
        }
        if (r > maxRight) {
          maxRight = r;
          tRight = ms;
        }
      }
      expect(tAvatar, lessThan(tLeft));
      expect(tLeft, lessThan(tRight));

      // 2. Card preset background surface must not be polluted by shimmer
      final cardKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: tokens.toMaterialTheme(),
          home: Scaffold(
            backgroundColor: tokens.bgPage,
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 358,
                child: RepaintBoundary(
                  key: cardKey,
                  child: const ZSkeletonGroup(
                    preset: ZSkeletonPreset.card,
                    count: 1,
                    animate: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(Duration.zero);
      await tester.pump(const Duration(milliseconds: 600));
      final cardImg = await _captureBoundary(tester, cardKey);
      final bg = tokens.skeletonTokens.bg;
      final bgPx = _pixelAt(cardImg.bytes, cardImg.width, 340, 8);
      expect(
        (bgPx.$1, bgPx.$2, bgPx.$3),
        ((bg.r * 255).round(), (bg.g * 255).round(), (bg.b * 255).round()),
      );

      // 3. 6-item animated ZSkeletonGroup triggers 0 dirty rebuilds across 10 frames with 1 ticker
      final scopeKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: tokens.toMaterialTheme(),
          home: Scaffold(
            body: KeyedSubtree(
              key: scopeKey,
              child: const SingleChildScrollView(
                child: ZSkeletonGroup(
                  preset: ZSkeletonPreset.listItem,
                  count: 6,
                  animate: true,
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(SchedulerBinding.instance.transientCallbackCount, 1);

      final scope = scopeKey.currentContext! as Element;
      var rebuilds = 0;
      final prev = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        prev?.call(element, builtOnce);
        var cur = element;
        while (true) {
          if (identical(cur, scope)) {
            rebuilds++;
            break;
          }
          Element? parent;
          cur.visitAncestorElements((p) {
            parent = p;
            return false;
          });
          if (parent == null) break;
          cur = parent!;
        }
      };
      try {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      } finally {
        debugOnRebuildDirtyWidget = prev;
      }
      expect(rebuilds, 0);
      expect(SchedulerBinding.instance.transientCallbackCount, 1);
    });

    testWidgets(
        'loading: true -> false freezes shimmer frame during fade-out without flashing baseColor and stops all tickers',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tokens = _themes.first.$2;
      final base = tokens.skeletonTokens.baseColor;
      final baseR = (base.r * 255.0).round();

      for (final isGroup in [true, false]) {
        final loading = ValueNotifier<bool>(true);
        addTearDown(loading.dispose);
        final key = GlobalKey();

        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey<String>('fade-$isGroup'),
            themeAnimationDuration: Duration.zero,
            theme: tokens.toMaterialTheme(),
            home: Scaffold(
              backgroundColor: tokens.surface,
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 358,
                  child: RepaintBoundary(
                    key: key,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: loading,
                      builder: (context, isLoading, _) => isGroup
                          ? ZSkeletonGroup(
                              loading: isLoading,
                              preset: ZSkeletonPreset.listItem,
                              count: 1,
                              animate: true,
                              child: const Text('已加载内容'),
                            )
                          : ZSkeleton(
                              loading: isLoading,
                              width: 300,
                              height: 18,
                              shape: ZSkeletonShape.rect,
                              animate: true,
                              child: const Text('已加载内容'),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        // Advance to peak shimmer over bone interior.
        await tester.pump(Duration.zero);
        await tester.pump(const Duration(milliseconds: 630));
        final before = await _captureBoundary(tester, key);
        final probe = isGroup ? (200, 33) : (150, 9);
        final beforePx =
            _pixelAt(before.bytes, before.width, probe.$1, probe.$2);
        expect(
          beforePx.$1,
          greaterThan(baseR + 5),
          reason:
              '${isGroup ? "group" : "standalone"} must be lit before switch',
        );

        // Flip loading -> false and inspect first fade-out frame.
        loading.value = false;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        final fadeStart = await _captureBoundary(tester, key);
        final fadePx =
            _pixelAt(fadeStart.bytes, fadeStart.width, probe.$1, probe.$2);

        expect(
          (fadePx.$1 - beforePx.$1).abs(),
          lessThanOrEqualTo(6),
          reason:
              '${isGroup ? "group" : "standalone"} bone pixel must not snap to baseColor on fade-out frame 0',
        );
        expect(
          fadePx.$1,
          greaterThan(baseR + 5),
          reason:
              '${isGroup ? "group" : "standalone"} bone must remain highlighted on fade-out frame 0',
        );

        await tester.pumpAndSettle();
        expect(find.text('已加载内容'), findsOneWidget);
        expect(SchedulerBinding.instance.transientCallbackCount, 0);
        expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      }
    });

    testWidgets(
        'preserves intrinsic size, centered circle contour, and stops childless group shimmer when loading becomes false',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tokens = _themes.first.$2;

      // 1. IntrinsicWidth preserves explicit width on animated skeleton.
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: IntrinsicWidth(
              child: ZSkeleton(
                width: 120,
                height: 16,
                animate: true,
              ),
            ),
          ),
          tokens: tokens,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getSize(find.byType(ZSkeleton)).width, 120.0);
      expect(tester.getSize(find.byType(ZSkeleton)).height, 16.0);

      // 2. Non-square circle bone renders a centered shortestSide circle, not an oval.
      final circleKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey<String>('circle_contour'),
          themeAnimationDuration: Duration.zero,
          theme: tokens.toMaterialTheme(),
          home: Scaffold(
            backgroundColor: tokens.surface,
            body: Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: circleKey,
                child: const ZSkeleton(
                  width: 80,
                  height: 40,
                  shape: ZSkeletonShape.circle,
                  animate: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(Duration.zero);
      final circleImg = await _captureBoundary(tester, circleKey);
      final outsidePx = _pixelAt(circleImg.bytes, circleImg.width, 5, 20);
      final centerPx = _pixelAt(circleImg.bytes, circleImg.width, 40, 20);
      final base = tokens.skeletonTokens.baseColor;
      expect(outsidePx.$4, 0);
      expect(
        (centerPx.$1, centerPx.$2, centerPx.$3, centerPx.$4),
        (
          (base.r * 255).round(),
          (base.g * 255).round(),
          (base.b * 255).round(),
          255,
        ),
      );

      // 3. Childless ZSkeletonGroup drops shared animation when loading flips false.
      final loading = ValueNotifier<bool>(true);
      addTearDown(loading.dispose);
      await tester.pumpWidget(
        _wrap(
          ValueListenableBuilder<bool>(
            valueListenable: loading,
            builder: (context, isLoading, _) => ZSkeletonGroup(
              loading: isLoading,
              preset: ZSkeletonPreset.listItem,
              count: 1,
              animate: true,
            ),
          ),
          tokens: tokens,
        ),
      );
      await tester.pump(const Duration(milliseconds: 630));
      loading.value = false;
      await tester.pump();
      await tester.pump();

      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(ZSkeleton),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(boxes, isNotEmpty);
      for (final box in boxes) {
        final dec = box.decoration as BoxDecoration;
        expect(dec.color, tokens.skeletonTokens.baseColor);
        expect(dec.gradient, isNull);
      }
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    });
  });
}

Future<({Uint8List bytes, int width, int height})> _captureBoundary(
  WidgetTester tester,
  GlobalKey key,
) async {
  return (await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return (
        bytes: Uint8List.fromList(data!.buffer.asUint8List()),
        width: image.width,
        height: image.height,
      );
    } finally {
      image.dispose();
    }
  }))!;
}

int _maxRgbDelta(Uint8List a, Uint8List b) {
  assert(a.length == b.length);
  var maxDiff = 0;
  for (var i = 0; i < a.length; i += 4) {
    final dr = (a[i] - b[i]).abs();
    final dg = (a[i + 1] - b[i + 1]).abs();
    final db = (a[i + 2] - b[i + 2]).abs();
    final m = math.max(dr, math.max(dg, db));
    if (m > maxDiff) maxDiff = m;
  }
  return maxDiff;
}

(int r, int g, int b, int a) _pixelAt(
  Uint8List bytes,
  int width,
  int x,
  int y,
) {
  final idx = (y * width + x) * 4;
  return (bytes[idx], bytes[idx + 1], bytes[idx + 2], bytes[idx + 3]);
}
