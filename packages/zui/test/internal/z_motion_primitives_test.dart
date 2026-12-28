import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_motion_primitives.dart';
import 'package:zui/zui.dart';

Widget _wrap(
  Widget child, {
  ZMotionScheme motion = ZMotionScheme.standard,
  bool disableAnimations = false,
  bool tickerEnabled = true,
}) {
  final tokens = ZTokens.fromPrimary(
    const Color(0xFF1EAD6F),
    motion: motion,
  );
  return MaterialApp(
    theme: tokens.toMaterialTheme(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: TickerMode(
        enabled: tickerEnabled,
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

class _BuildCounter extends StatelessWidget {
  const _BuildCounter({
    required this.onBuild,
    required this.child,
  });

  final VoidCallback onBuild;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return child;
  }
}

class _StatefulChild extends StatefulWidget {
  const _StatefulChild({
    required this.onInit,
    required this.onDispose,
    required this.onBuild,
  });

  final VoidCallback onInit;
  final VoidCallback onDispose;
  final VoidCallback onBuild;

  @override
  State<_StatefulChild> createState() => _StatefulChildState();
}

class _StatefulChildState extends State<_StatefulChild> {
  int value = 7;

  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.onBuild();
    return Text('state:$value');
  }
}

double _transformDxOf(WidgetTester tester, Finder scope) {
  final transforms = tester
      .widgetList<Transform>(
        find.descendant(
          of: scope,
          matching: find.byType(Transform),
        ),
      )
      .toList();
  if (transforms.isEmpty) {
    return 0.0;
  }
  return transforms.first.transform.storage[12];
}

void main() {
  group('ZStrokePathIcon', () {
    test('debugExtractSubPaths draws multi-segment paths in arc-length order',
        () {
      final crossPaths = <Path>[
        Path()
          ..moveTo(0, 0)
          ..lineTo(10, 10),
        Path()
          ..moveTo(10, 0)
          ..lineTo(0, 10),
      ];

      expect(ZStrokePathIcon.debugExtractSubPaths(crossPaths, 0.0), isEmpty);

      final q1 = ZStrokePathIcon.debugExtractSubPaths(crossPaths, 0.25);
      expect(q1, hasLength(1));
      final q1Len = q1.first.computeMetrics().single.length;

      final half = ZStrokePathIcon.debugExtractSubPaths(crossPaths, 0.5);
      expect(half, hasLength(1));
      final halfLen = half.first.computeMetrics().single.length;
      expect(halfLen, closeTo(q1Len * 2, 0.01));

      final q3 = ZStrokePathIcon.debugExtractSubPaths(crossPaths, 0.75);
      expect(q3, hasLength(2));
      expect(
        q3[0].computeMetrics().single.length,
        closeTo(halfLen, 0.01),
      );
      expect(
        q3[1].computeMetrics().single.length,
        closeTo(q1Len, 0.01),
      );

      final full = ZStrokePathIcon.debugExtractSubPaths(crossPaths, 1.0);
      expect(full, same(crossPaths));

      // Unequal lengths: segment 1 = 30px, segment 2 = 10px (total = 40px).
      final unequal = <Path>[
        Path()
          ..moveTo(0, 0)
          ..lineTo(30, 0),
        Path()
          ..moveTo(0, 10)
          ..lineTo(10, 10),
      ];
      final at50 = ZStrokePathIcon.debugExtractSubPaths(unequal, 0.5);
      expect(at50, hasLength(1));
      expect(at50.single.computeMetrics().single.length, closeTo(20.0, 0.01));

      final at875 = ZStrokePathIcon.debugExtractSubPaths(unequal, 0.875);
      expect(at875, hasLength(2));
      expect(at875[0].computeMetrics().single.length, closeTo(30.0, 0.01));
      expect(at875[1].computeMetrics().single.length, closeTo(5.0, 0.01));
    });

    testWidgets(
        'animates mid-frame progress, supports replay interruption, and causes 0 rebuilds during ticks',
        (tester) async {
      var buildCount = 0;
      var replayKey = 0;
      late StateSetter setHostState;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return _BuildCounter(
                onBuild: () => buildCount++,
                child: ZStrokePathIcon.cross(
                  color: Colors.green,
                  size: 28,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.linear,
                  replayKey: replayKey,
                ),
              );
            },
          ),
        ),
      );

      final iconFinder = find.byType(ZStrokePathIcon);
      final state = tester.state<State<ZStrokePathIcon>>(iconFinder);
      expect(ZStrokePathIcon.debugAnimationControllerOf(state), isNotNull);
      expect(ZStrokePathIcon.debugProgressOf(state), 0.0);

      final buildsAfterMount = buildCount;

      await tester.pump(const Duration(milliseconds: 60));
      final midProgress = ZStrokePathIcon.debugProgressOf(state);
      expect(midProgress, greaterThan(0.0));
      expect(midProgress, lessThan(1.0));
      expect(buildCount, buildsAfterMount);

      await tester.pump(const Duration(milliseconds: 60));
      final laterProgress = ZStrokePathIcon.debugProgressOf(state);
      expect(laterProgress, greaterThan(midProgress));
      expect(laterProgress, lessThan(1.0));
      expect(buildCount, buildsAfterMount);

      // Interrupt and replay mid-stroke.
      setHostState(() => replayKey++);
      await tester.pump();
      expect(ZStrokePathIcon.debugProgressOf(state), closeTo(0.0, 0.001));

      await tester.pump(const Duration(milliseconds: 100));
      expect(ZStrokePathIcon.debugProgressOf(state), closeTo(0.5, 0.05));

      await tester.pump(const Duration(milliseconds: 120));
      expect(ZStrokePathIcon.debugProgressOf(state), 1.0);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'lazy controller is null for animate=false, external progress, and disableAnimations',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            animate: false,
          ),
        ),
      );
      final staticState =
          tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
      expect(ZStrokePathIcon.debugAnimationControllerOf(staticState), isNull);
      expect(ZStrokePathIcon.debugProgressOf(staticState), 1.0);

      final externalController = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(externalController.dispose);

      await tester.pumpWidget(
        _wrap(
          ZStrokePathIcon.dash(
            color: Colors.green,
            size: 24,
            progress: externalController,
          ),
        ),
      );
      final extState =
          tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
      expect(ZStrokePathIcon.debugAnimationControllerOf(extState), isNull);
      externalController.value = 0.4;
      await tester.pump();
      expect(ZStrokePathIcon.debugProgressOf(extState), closeTo(0.4, 0.001));

      // Reduced motion skips delay & animation with 0 controller allocated.
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            delay: Duration(milliseconds: 80),
          ),
          disableAnimations: true,
        ),
      );
      final reducedState =
          tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
      expect(ZStrokePathIcon.debugAnimationControllerOf(reducedState), isNull);
      expect(ZStrokePathIcon.debugProgressOf(reducedState), 1.0);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    });

    testWidgets(
        'delay waits before allocating controller and handles dynamic reduced motion, TickerMode, and dispose cleanly',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            delay: Duration(milliseconds: 80),
            duration: Duration(milliseconds: 200),
          ),
        ),
      );
      final state =
          tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
      expect(ZStrokePathIcon.debugAnimationControllerOf(state), isNull);
      expect(ZStrokePathIcon.debugProgressOf(state), 0.0);

      // Mid-delay: still waiting, no controller yet.
      await tester.pump(const Duration(milliseconds: 40));
      expect(ZStrokePathIcon.debugAnimationControllerOf(state), isNull);
      expect(ZStrokePathIcon.debugProgressOf(state), 0.0);

      // Past delay: controller created and advancing.
      await tester.pump(const Duration(milliseconds: 60));
      expect(ZStrokePathIcon.debugAnimationControllerOf(state), isNotNull);

      await tester.pump(const Duration(milliseconds: 60));
      final mid = ZStrokePathIcon.debugProgressOf(state);
      expect(mid, greaterThan(0.0));
      expect(mid, lessThan(1.0));

      // Toggle TickerMode off -> muted ticker leaves 0 active transient callbacks.
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            delay: Duration(milliseconds: 80),
            duration: Duration(milliseconds: 200),
          ),
          tickerEnabled: false,
        ),
      );
      await tester.pump();
      expect(SchedulerBinding.instance.transientCallbackCount, 0);

      // Dynamic disableAnimations -> completes immediately to 1.0.
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            delay: Duration(milliseconds: 80),
            duration: Duration(milliseconds: 200),
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      expect(ZStrokePathIcon.debugProgressOf(state), 1.0);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);

      // Dispose during pending delay timer leaves no timer/exception.
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.cross(
            key: ValueKey<String>('delayed-dispose'),
            color: Colors.red,
            size: 24,
            delay: Duration(milliseconds: 120),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpWidget(_wrap(const SizedBox.shrink()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('ZMicroShake', () {
    test(
        'evaluateOffset normalizes peak amplitude, returns 0 at end, and eliminates jump on re-trigger',
        () {
      const amplitude = 3.5;
      var peak = 0.0;
      for (var i = 0; i <= 200; i++) {
        final offset = ZMicroShake.evaluateOffset(
          progress: i / 200,
          amplitude: amplitude,
        );
        if (offset.abs() > peak) {
          peak = offset.abs();
        }
      }
      expect(peak, closeTo(amplitude, 0.05));
      expect(
        ZMicroShake.evaluateOffset(progress: 1.0, amplitude: amplitude),
        0.0,
      );

      // Prototype comparison: mid-shake offset where |dx| > 2px.
      final midOffset = ZMicroShake.evaluateOffset(
        progress: 0.14,
        amplitude: amplitude,
      );
      expect(midOffset.abs(), greaterThan(2.0));

      // Hard reset (carryOffset = 0) produces > 2px single-frame discontinuity.
      final hardResetOffset = ZMicroShake.evaluateOffset(
        progress: 0.0,
        amplitude: amplitude,
        carryOffset: 0.0,
      );
      final hardJump = (hardResetOffset - midOffset).abs();
      expect(hardJump, greaterThan(2.0));

      // Smooth carry decay yields 0px discontinuity at re-trigger instant.
      final smoothOffset = ZMicroShake.evaluateOffset(
        progress: 0.0,
        amplitude: amplitude,
        carryOffset: midOffset,
      );
      final smoothJump = (smoothOffset - midOffset).abs();
      expect(smoothJump, closeTo(0.0, 0.0001));
      expect(
        ZMicroShake.evaluateOffset(
          progress: 1.0,
          amplitude: amplitude,
          carryOffset: midOffset,
        ),
        0.0,
      );
    });

    testWidgets(
        'is lazy, preserves child State, and triggers 0 sibling/child rebuilds in ListView',
        (tester) async {
      final shakeController = ZMicroShakeController();
      addTearDown(shakeController.dispose);

      var targetInit = 0;
      var targetDispose = 0;
      var targetBuilds = 0;
      var siblingBuilds = 0;

      await tester.pumpWidget(
        _wrap(
          ListView.builder(
            itemCount: 6,
            itemBuilder: (context, index) {
              if (index == 0) {
                return ZMicroShake(
                  controller: shakeController,
                  duration: const Duration(milliseconds: 240),
                  amplitude: 4.0,
                  child: _StatefulChild(
                    onInit: () => targetInit++,
                    onDispose: () => targetDispose++,
                    onBuild: () => targetBuilds++,
                  ),
                );
              }
              return _BuildCounter(
                onBuild: () => siblingBuilds++,
                child: Text('row:$index'),
              );
            },
          ),
        ),
      );
      await tester.pump();

      final shakeFinder = find.byType(ZMicroShake);
      final shakeState = tester.state<State<ZMicroShake>>(shakeFinder);
      expect(ZMicroShake.debugAnimationControllerOf(shakeState), isNull);
      expect(targetInit, 1);
      expect(targetDispose, 0);
      expect(find.text('state:7'), findsOneWidget);

      // Mutate child state directly to verify State preservation on reparent.
      final childState =
          tester.state<_StatefulChildState>(find.byType(_StatefulChild));
      // ignore: invalid_use_of_protected_member
      childState.setState(() => childState.value = 99);
      await tester.pump();
      expect(find.text('state:99'), findsOneWidget);

      final targetBuildsBefore = targetBuilds;
      final siblingBuildsBefore = siblingBuilds;

      shakeController.shake();
      await tester.pump();
      expect(ZMicroShake.debugAnimationControllerOf(shakeState), isNotNull);
      expect(targetInit, 1);
      expect(targetDispose, 0);
      expect(find.text('state:99'), findsOneWidget);
      // 首次懒挂载 AnimatedBuilder 触发一次 reparent build，后续所有动画 tick 为 0 次。
      final targetBuildsAfterLazyMount = targetBuilds;
      expect(
        targetBuildsAfterLazyMount - targetBuildsBefore,
        lessThanOrEqualTo(1),
      );
      expect(siblingBuilds, siblingBuildsBefore);

      await tester.pump(const Duration(milliseconds: 30));
      final dx1 = _transformDxOf(tester, shakeFinder);
      expect(dx1.abs(), greaterThan(0.0));
      expect(dx1.abs(), lessThanOrEqualTo(4.0));

      // Re-trigger mid-shake and verify continuous transition (no hard jump).
      final beforeRetrigger = ZMicroShake.debugCurrentOffsetOf(shakeState);
      shakeController.shake();
      await tester.pump();
      final afterRetrigger = ZMicroShake.debugCurrentOffsetOf(shakeState);
      expect(afterRetrigger, closeTo(beforeRetrigger, 0.001));

      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 150));
      expect(_transformDxOf(tester, shakeFinder), closeTo(0.0, 0.001));
      expect(targetBuilds, targetBuildsAfterLazyMount);
      expect(siblingBuilds, siblingBuildsBefore);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    });

    testWidgets(
        'respects disableAnimations, TickerMode off, and cleans up delayed shake on dispose',
        (tester) async {
      final controller = ZMicroShakeController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          ZMicroShake(
            controller: controller,
            amplitude: 3.5,
            duration: const Duration(milliseconds: 200),
            child: const Text('reduced'),
          ),
          disableAnimations: true,
        ),
      );
      final reducedState =
          tester.state<State<ZMicroShake>>(find.byType(ZMicroShake));
      controller.shake();
      await tester.pump();
      expect(ZMicroShake.debugAnimationControllerOf(reducedState), isNull);
      expect(_transformDxOf(tester, find.byType(ZMicroShake)), 0.0);

      // Dynamic TickerMode off during shake leaves 0 active transient callbacks.
      await tester.pumpWidget(
        _wrap(
          ZMicroShake(
            controller: controller,
            amplitude: 3.5,
            duration: const Duration(milliseconds: 200),
            child: const Text('running'),
          ),
        ),
      );
      controller.shake();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(
        ZMicroShake.debugCurrentOffsetOf(
          tester.state<State<ZMicroShake>>(find.byType(ZMicroShake)),
        ).abs(),
        greaterThan(0.0),
      );

      await tester.pumpWidget(
        _wrap(
          ZMicroShake(
            controller: controller,
            amplitude: 3.5,
            duration: const Duration(milliseconds: 200),
            child: const Text('running'),
          ),
          tickerEnabled: false,
        ),
      );
      await tester.pump();
      expect(SchedulerBinding.instance.transientCallbackCount, 0);

      // Dynamic disableAnimations settles to dx == 0.
      await tester.pumpWidget(
        _wrap(
          ZMicroShake(
            controller: controller,
            amplitude: 3.5,
            duration: const Duration(milliseconds: 200),
            child: const Text('running'),
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      expect(_transformDxOf(tester, find.byType(ZMicroShake)), 0.0);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);

      // Dispose during pending delay timer.
      await tester.pumpWidget(
        _wrap(
          const ZMicroShake(
            key: ValueKey<String>('delayed-shake'),
            playOnMount: true,
            delay: Duration(milliseconds: 100),
            child: Text('delayed'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpWidget(_wrap(const SizedBox.shrink()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'dynamic Duration.zero settles running stroke and shake, cancel stops delayed shake, and static mode ignores external progress',
        (tester) async {
      // Static mode ignores external progress (animate=false and disableAnimations=true).
      const ext = AlwaysStoppedAnimation<double>(0.25);
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            progress: ext,
            animate: false,
          ),
        ),
      );
      expect(
        ZStrokePathIcon.debugProgressOf(
          tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon)),
        ),
        1.0,
      );

      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            progress: ext,
          ),
          disableAnimations: true,
        ),
      );
      expect(
        ZStrokePathIcon.debugProgressOf(
          tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon)),
        ),
        1.0,
      );

      // Dynamic duration -> Duration.zero settles running stroke immediately.
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            duration: Duration(milliseconds: 200),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpWidget(
        _wrap(
          const ZStrokePathIcon.check(
            color: Colors.green,
            size: 24,
            duration: Duration.zero,
          ),
        ),
      );
      await tester.pump();
      expect(
        ZStrokePathIcon.debugProgressOf(
          tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon)),
        ),
        1.0,
      );
      expect(SchedulerBinding.instance.transientCallbackCount, 0);

      // Dynamic duration -> Duration.zero settles running shake immediately.
      final shakeCtrl = ZMicroShakeController();
      addTearDown(shakeCtrl.dispose);
      await tester.pumpWidget(
        _wrap(
          ZMicroShake(
            controller: shakeCtrl,
            duration: const Duration(milliseconds: 200),
            child: const Text('shake-zero'),
          ),
        ),
      );
      shakeCtrl.shake();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(
        ZMicroShake.debugCurrentOffsetOf(
          tester.state<State<ZMicroShake>>(find.byType(ZMicroShake)),
        ).abs(),
        greaterThan(0.0),
      );
      await tester.pumpWidget(
        _wrap(
          ZMicroShake(
            controller: shakeCtrl,
            duration: Duration.zero,
            child: const Text('shake-zero'),
          ),
        ),
      );
      await tester.pump();
      expect(_transformDxOf(tester, find.byType(ZMicroShake)), 0.0);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);

      // cancel() cancels pending delayed shake.
      await tester.pumpWidget(
        _wrap(
          ZMicroShake(
            controller: shakeCtrl,
            delay: const Duration(milliseconds: 120),
            duration: const Duration(milliseconds: 200),
            child: const Text('cancel-me'),
          ),
        ),
      );
      shakeCtrl.shake();
      await tester.pump(const Duration(milliseconds: 40));
      shakeCtrl.cancel();
      await tester.pump(const Duration(milliseconds: 150));
      expect(_transformDxOf(tester, find.byType(ZMicroShake)), 0.0);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    });
  });

  group('ZHaptics', () {
    final recordedCalls = <String>[];

    setUp(() {
      recordedCalls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          recordedCalls.add(call.arguments as String);
        }
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('dispatches selectionClick and lightImpact on mobile platforms',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        late BuildContext capturedContext;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        ZHaptics.selectionClick(capturedContext);
        ZHaptics.lightImpact(capturedContext);
        await tester.pump();
        expect(recordedCalls, <String>[
          'HapticFeedbackType.selectionClick',
          'HapticFeedbackType.lightImpact',
        ]);

        recordedCalls.clear();
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        ZHaptics.selectionClick(capturedContext);
        await tester.pump();
        expect(recordedCalls, <String>['HapticFeedbackType.selectionClick']);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets(
        'stays silent when hapticsEnabled is false or on desktop platforms',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        late BuildContext disabledContext;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) {
                disabledContext = context;
                return const SizedBox.shrink();
              },
            ),
            motion: ZMotionScheme.standard.copyWith(hapticsEnabled: false),
          ),
        );

        ZHaptics.selectionClick(disabledContext);
        ZHaptics.lightImpact(disabledContext);
        await tester.pump();
        expect(recordedCalls, isEmpty);

        late BuildContext enabledContext;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) {
                enabledContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        for (final platform in <TargetPlatform>[
          TargetPlatform.macOS,
          TargetPlatform.windows,
          TargetPlatform.linux,
        ]) {
          debugDefaultTargetPlatformOverride = platform;
          ZHaptics.selectionClick(enabledContext);
          ZHaptics.lightImpact(enabledContext);
        }
        await tester.pump();
        expect(recordedCalls, isEmpty);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('swallows PlatformException and MissingPluginException safely',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        late BuildContext capturedContext;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          throw PlatformException(code: 'UNSUPPORTED');
        });
        ZHaptics.selectionClick(capturedContext);
        await tester.pump();
        expect(tester.takeException(), isNull);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          throw MissingPluginException('No implementation');
        });
        ZHaptics.lightImpact(capturedContext);
        await tester.pump();
        expect(tester.takeException(), isNull);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
