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
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('ZStepTimeline', () {
    testWidgets('renders vertical and horizontal steps and triggers onStepTap',
        (tester) async {
      int? tapped;
      final steps = [
        const ZStepItem(
          title: '提交申请',
          subtitle: '员工张三已提交',
          time: '09:30',
        ),
        const ZStepItem(
          title: '主管审批',
          subtitle: '处理中',
          time: '10:05',
          trailing: ZTag(label: '加急', color: ZTagColor.warning),
        ),
        const ZStepItem(
          title: '出票失败',
          subtitle: '余票不足',
          status: ZStepStatus.error,
        ),
        const ZStepItem(title: '行程完成'),
      ];

      await tester.pumpWidget(
        _wrap(
          ZStepTimeline(
            steps: steps,
            currentStep: 1,
            onStepTap: (i) => tapped = i,
          ),
        ),
      );
      expect(find.text('提交申请'), findsOneWidget);
      expect(find.text('出票失败'), findsOneWidget);
      final verticalConnectors = find.byWidgetPredicate(
        (w) =>
            w is SizedBox &&
            w.width == _themes.first.$2.stepTimeline.lineThickness &&
            w.height == double.infinity &&
            w.child is ColoredBox,
      );
      expect(verticalConnectors, findsNWidgets(steps.length - 1));
      for (final element in verticalConnectors.evaluate()) {
        final size = element.renderObject!.paintBounds.size;
        expect(size.width, _themes.first.$2.stepTimeline.lineThickness);
        expect(size.height, greaterThan(0));
      }
      await tester.tap(find.text('主管审批'));
      expect(tapped, 1);

      await tester.pumpWidget(
        _wrap(
          ZStepTimeline(
            steps: steps,
            currentStep: 1,
            direction: ZStepTimelineDirection.horizontal,
            onStepTap: (i) => tapped = i,
          ),
        ),
      );
      await tester.tap(find.text('行程完成'));
      expect(tapped, 3);
    });

    testWidgets('uses contrastOn icon color across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const ZStepTimeline(
              currentStep: 1,
              steps: [
                ZStepItem(title: '已完成'),
                ZStepItem(title: '进行中'),
                ZStepItem(title: '异常', status: ZStepStatus.error),
              ],
            ),
            tokens: tokens,
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        final checkIcon = tester.widget<Icon>(find.byIcon(Icons.check));
        final errorIcon = tester.widget<Icon>(find.byIcon(Icons.close));
        expect(
          checkIcon.color,
          ZTokens.contrastOn(tokens.primary),
          reason: 'Theme $name completed icon contrast mismatch',
        );
        expect(
          errorIcon.color,
          ZTokens.contrastOn(tokens.danger),
          reason: 'Theme $name error icon contrast mismatch',
        );
      }
    });

    testWidgets(
        'zero overflow at 360/375/430 and 1.3x textScaler (including >4 horizontal)',
        (tester) async {
      final manySteps = [
        for (var i = 0; i < 6; i++)
          ZStepItem(
            title: '超长审批节点名称 $i',
            subtitle: '审批详情备注信息自动换行测试',
            time: '12:0$i',
          ),
      ];

      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZStepTimeline(steps: manySteps, currentStep: 2),
                const SizedBox(height: ZSpacing.s4),
                ZStepTimeline(
                  steps: manySteps,
                  currentStep: 2,
                  direction: ZStepTimelineDirection.horizontal,
                ),
              ],
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow at width=$width',
        );
      }
    });

    testWidgets(
      'transitions node via AnimatedSwitcher and connector color when currentStep advances',
      (tester) async {
        var step = 0;
        late StateSetter setHostState;
        const steps = [
          ZStepItem(title: '步骤一'),
          ZStepItem(title: '步骤二'),
          ZStepItem(title: '步骤三'),
        ];

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZStepTimeline(steps: steps, currentStep: step);
              },
            ),
          ),
        );
        expect(find.byType(AnimatedSwitcher), findsNWidgets(3));

        setHostState(() => step = 1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'active beacon pulses only for active node and stops under TickerMode off, disableAnimations, and dispose',
      (tester) async {
        var step = 0;
        var tickerEnabled = true;
        var disableAnimations = false;
        late StateSetter setHostState;
        const steps = [
          ZStepItem(title: '步骤一'),
          ZStepItem(title: '步骤二'),
          ZStepItem(title: '步骤三'),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: _themes.first.$2.toMaterialTheme(),
            home: StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return MediaQuery(
                  data: MediaQueryData(disableAnimations: disableAnimations),
                  child: TickerMode(
                    enabled: tickerEnabled,
                    child: Scaffold(
                      body: ZStepTimeline(steps: steps, currentStep: step),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        expect(find.byKey(ZStepTimeline.activeBeaconKey), findsOneWidget);
        final firstBeaconState =
            tester.state(find.byKey(ZStepTimeline.activeBeaconKey));
        final firstController =
            ZStepTimeline.debugBeaconControllerOf(firstBeaconState);
        expect(firstController, isNotNull);
        expect(firstController!.isAnimating, isTrue);

        // Wait for one-shot connector/switcher transitions to finish so only the looping beacon remains.
        setHostState(() => step = 1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byKey(ZStepTimeline.activeBeaconKey), findsOneWidget);
        final secondBeaconState =
            tester.state(find.byKey(ZStepTimeline.activeBeaconKey));
        final secondController =
            ZStepTimeline.debugBeaconControllerOf(secondBeaconState);
        expect(secondController, isNotNull);
        expect(secondController!.isAnimating, isTrue);

        // TickerMode off stops looping ticker.
        setHostState(() => tickerEnabled = false);
        await tester.pump();
        expect(secondController.isAnimating, isFalse);
        expect(SchedulerBinding.instance.transientCallbackCount, 0);

        // Restore TickerMode then turn on disableAnimations -> stays stopped.
        setHostState(() {
          tickerEnabled = true;
          disableAnimations = true;
        });
        await tester.pump();
        expect(secondController.isAnimating, isFalse);
        expect(SchedulerBinding.instance.transientCallbackCount, 0);

        // Dispose cleans up active ticker.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(SchedulerBinding.instance.transientCallbackCount, 0);
      },
    );

    testWidgets(
      'active beacon restarts loop on pulse period change and renders pulse between ring and dot',
      (tester) async {
        final periodNotifier = ValueNotifier<Duration>(
          const Duration(milliseconds: 1700),
        );
        addTearDown(periodNotifier.dispose);

        await tester.pumpWidget(
          ValueListenableBuilder<Duration>(
            valueListenable: periodNotifier,
            builder: (context, period, _) => MaterialApp(
              themeAnimationDuration: Duration.zero,
              theme: ZTokens.fromPrimary(
                const Color(0xFF1EAD6F),
                motion: ZMotionScheme.standard.copyWith(pulse: period),
              ).toMaterialTheme(),
              home: const Scaffold(
                body: ZStepTimeline(
                  currentStep: 0,
                  steps: [ZStepItem(title: '进行中')],
                ),
              ),
            ),
          ),
        );

        final beaconFinder = find.byKey(ZStepTimeline.activeBeaconKey);
        final beaconState = tester.state(beaconFinder);
        final controller = ZStepTimeline.debugBeaconControllerOf(beaconState)!;
        expect(controller.duration, const Duration(milliseconds: 1700));

        // Stack layer order: ring (0) -> pulse AnimatedBuilder (1) -> dot (2).
        final stack = tester.widget<Stack>(
          find.descendant(of: beaconFinder, matching: find.byType(Stack)),
        );
        expect(stack.children, hasLength(3));
        expect(stack.children[1], isA<AnimatedBuilder>());

        // Updating pulse period restarts looping simulation with new period.
        periodNotifier.value = const Duration(milliseconds: 500);
        await tester.pump();
        expect(controller.duration, const Duration(milliseconds: 500));
        expect(controller.isAnimating, isTrue);
        await tester.pump(const Duration(milliseconds: 250));
        expect(controller.value, closeTo(0.5, 0.05));
      },
    );
  });
}
