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
        'ZSkeletonGroup crossfades from preset bones to child via AnimatedSwitcher',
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
              animate: true,
              child: const Text('加载完成列表'),
            ),
          ),
        ),
      );

      expect(find.byType(AnimatedSwitcher), findsOneWidget);
      expect(find.text('加载完成列表'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('z_skeleton_group_placeholder')),
        findsOneWidget,
      );

      loadingNotifier.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Mid-crossfade: both outgoing placeholder and incoming child are mounted.
      expect(
        find.byKey(const ValueKey<String>('z_skeleton_group_placeholder')),
        findsOneWidget,
      );
      expect(find.text('加载完成列表'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('z_skeleton_group_placeholder')),
        findsNothing,
      );
      expect(find.text('加载完成列表'), findsOneWidget);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets(
        'ZSkeletonGroup shares a single AnimationController across all preset bones',
        (tester) async {
      for (final preset in ZSkeletonPreset.values) {
        await tester.pumpWidget(
          _wrap(
            ZSkeletonGroup(
              preset: preset,
              count: 3,
              animate: true,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        final animatedBuilders = tester
            .widgetList<AnimatedBuilder>(
              find.descendant(
                of: find.byType(ZSkeletonGroup),
                matching: find.byType(AnimatedBuilder),
              ),
            )
            .toList();

        expect(
          animatedBuilders.length,
          greaterThanOrEqualTo(6),
          reason: 'Expected multiple bones for $preset',
        );
        final sharedListenable = animatedBuilders.first.listenable;
        expect(sharedListenable, isA<AnimationController>());
        for (final builder in animatedBuilders) {
          expect(
            identical(builder.listenable, sharedListenable),
            isTrue,
            reason: 'All bones in $preset must share one AnimationController',
          );
        }
        expect(
          find.descendant(
            of: find.byType(ZSkeletonGroup),
            matching: find.byType(ZSkeleton),
          ),
          findsNothing,
        );
      }
    });

    testWidgets(
        'reduced motion disables repeating tickers and uses Duration.zero crossfade',
        (tester) async {
      final loadingNotifier = ValueNotifier<bool>(true);
      final disableAnimationsNotifier = ValueNotifier<bool>(true);
      addTearDown(loadingNotifier.dispose);
      addTearDown(disableAnimationsNotifier.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: disableAnimationsNotifier,
          builder: (context, disableAnimations, _) => _wrap(
            ValueListenableBuilder<bool>(
              valueListenable: loadingNotifier,
              builder: (context, loading, _) => Column(
                children: [
                  ZSkeleton(
                    loading: loading,
                    animate: true,
                    width: 120,
                    height: 20,
                    child: const Text('单个真实内容'),
                  ),
                  ZSkeletonGroup(
                    loading: loading,
                    preset: ZSkeletonPreset.card,
                    count: 2,
                    animate: true,
                    child: const Text('分组真实内容'),
                  ),
                ],
              ),
            ),
            disableAnimations: disableAnimations,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      expect(
        find.descendant(
          of: find.byType(ZSkeleton),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(ZSkeletonGroup),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
      );

      final switchers =
          tester.widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
      for (final switcher in switchers) {
        expect(switcher.duration, Duration.zero);
      }

      // Immediate switch to child when reduced motion is enabled.
      loadingNotifier.value = false;
      await tester.pump();
      expect(find.text('单个真实内容'), findsOneWidget);
      expect(find.text('分组真实内容'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('z_skeleton_group_placeholder')),
        findsNothing,
      );
      await tester.pump();
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);

      // Re-enable loading and turn off reduced motion -> tickers start.
      loadingNotifier.value = true;
      disableAnimationsNotifier.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);

      // Turn reduced motion back on -> repeating tickers stop immediately.
      disableAnimationsNotifier.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });
  });
}
