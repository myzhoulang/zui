import 'package:flutter/material.dart';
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
  });
}
