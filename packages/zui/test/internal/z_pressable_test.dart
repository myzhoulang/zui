import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_pressable.dart';
import 'package:zui/zui.dart';

final _tokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: _tokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    home: Scaffold(body: Center(child: child)),
  );
}

int _countAllocatedControllers(WidgetTester tester, Finder scope) {
  final pressables = find.descendant(
    of: scope,
    matching: find.byType(ZPressable),
  );
  var count = 0;
  for (final element in pressables.evaluate()) {
    final state = (element as StatefulElement).state as State<ZPressable>;
    if (ZPressable.debugAnimationControllerOf(state) != null) {
      count++;
    }
  }
  return count;
}

Color? _findBoxDecorationColor(WidgetTester tester, Finder scope) {
  final decorations = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: scope,
          matching: find.byType(DecoratedBox),
        ),
      )
      .map((w) => w.decoration)
      .whereType<BoxDecoration>()
      .toList();
  return decorations.isEmpty ? null : decorations.first.color;
}

double _findOpacity(WidgetTester tester, Finder scope) {
  final opacities = tester
      .widgetList<Opacity>(
        find.descendant(
          of: scope,
          matching: find.byType(Opacity),
        ),
      )
      .toList();
  return opacities.isEmpty ? 1.0 : opacities.first.opacity;
}

class _StatefulProbe extends StatefulWidget {
  const _StatefulProbe({
    required this.onInit,
    required this.onDispose,
  });

  final VoidCallback onInit;
  final VoidCallback onDispose;

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  int count = 0;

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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      child: Text('probe:$count'),
    );
  }
}

void main() {
  group('ZPressable lazy AnimationController', () {
    testWidgets(
      'benchmark: 12-month ZCalendarSheet mounts 0 AnimatedContainer and 0 ZPressable controllers before tap',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final minDate = DateTime(2026, 1, 1);
        final maxDate = DateTime(2026, 12, 31);
        final disabledCutoff = DateTime(2026, 1, 15);

        await tester.pumpWidget(
          MaterialApp(
            theme: _tokens.toMaterialTheme(),
            locale: ZLocaleController.zhCN,
            supportedLocales: ZLocaleController.supported,
            localizationsDelegates: ZLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ZBaseButton(
                    label: 'OpenCalendar',
                    onPressed: () {
                      ZCalendarSheet.showSingle(
                        context: context,
                        minDate: minDate,
                        maxDate: maxDate,
                        initialDate: DateTime(2026, 1, 20),
                        selectableDayPredicate: (d) =>
                            !d.isBefore(disabledCutoff),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OpenCalendar'));
        await tester.pumpAndSettle();

        final calendarFinder = find.byType(ZCalendarSheet);
        expect(calendarFinder, findsOneWidget);

        final calendarPressablesFinder = find.descendant(
          of: calendarFinder,
          matching: find.byType(ZPressable),
        );
        final totalCalendarPressables =
            calendarPressablesFinder.evaluate().length;
        final pressableAnimatedContainers = find
            .descendant(
              of: calendarPressablesFinder,
              matching: find.byType(AnimatedContainer),
            )
            .evaluate()
            .length;
        final pressableAnimatedOpacities = find
            .descendant(
              of: calendarPressablesFinder,
              matching: find.byType(AnimatedOpacity),
            )
            .evaluate()
            .length;
        final totalCalendarContainers = find
            .descendant(
              of: calendarFinder,
              matching: find.byType(AnimatedContainer),
            )
            .evaluate()
            .length;
        final mountedCalendarControllers =
            _countAllocatedControllers(tester, calendarFinder);

        // ignore: avoid_print
        print(
          'ZPressable benchmark (12-month ZCalendarSheet): '
          'pressables=$totalCalendarPressables, '
          'pressableAnimatedContainers=$pressableAnimatedContainers, '
          'pressableAnimatedOpacities=$pressableAnimatedOpacities, '
          'totalCalendarContainers=$totalCalendarContainers, '
          'mountedControllers=$mountedCalendarControllers',
        );

        expect(totalCalendarPressables, greaterThan(0));
        expect(pressableAnimatedContainers, 0);
        expect(pressableAnimatedOpacities, 0);
        expect(mountedCalendarControllers, 0);

        final disabledDayCell =
            find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 1, 5)));
        expect(
          find.descendant(
            of: disabledDayCell,
            matching: find.byType(DecoratedBox),
          ),
          findsWidgets,
        );

        // Pressing a single enabled day inside the scrollable calendar allocates
        // at most 1 controller total (pump past kPressTimeout for scrollable InkWell).
        final enabledDayCell =
            find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 1, 18)));
        final gesture = await tester.startGesture(
          tester.getCenter(enabledDayCell),
        );
        await tester.pump(const Duration(milliseconds: 150));
        expect(_countAllocatedControllers(tester, calendarFinder), 1);

        await gesture.cancel();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'disabled ZPressable instances and ZAppBar buttons without color transitions allocate 0 controllers on mount',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: _tokens.toMaterialTheme(),
            locale: ZLocaleController.zhCN,
            supportedLocales: ZLocaleController.supported,
            localizationsDelegates: ZLocalizations.localizationsDelegates,
            home: Scaffold(
              appBar: ZAppBar(
                title: 'Title',
                actions: [
                  ZAppBarAction(
                    label: 'Edit',
                    onTap: () {},
                  ),
                  ZAppBarAction(
                    label: 'Disabled',
                    disabled: true,
                    onTap: () {},
                  ),
                ],
              ),
              body: Center(
                child: ZPressable(
                  disabled: true,
                  onTap: () {},
                  normalColor: Colors.white,
                  pressedColor: Colors.grey,
                  pressedOpacity: 0.72,
                  borderRadius: BorderRadius.circular(8),
                  child: const SizedBox(
                    width: 100,
                    height: 44,
                    child: Center(child: Text('DisabledBody')),
                  ),
                ),
              ),
            ),
          ),
        );

        final appBarFinder = find.byType(ZAppBar);
        expect(
          find.descendant(
            of: appBarFinder,
            matching: find.byType(AnimatedContainer),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: appBarFinder,
            matching: find.byType(AnimatedOpacity),
          ),
          findsNothing,
        );
        expect(_countAllocatedControllers(tester, appBarFinder), 0);

        final disabledBodyPressable = find.ancestor(
          of: find.text('DisabledBody'),
          matching: find.byType(ZPressable),
        );
        expect(
          ZPressable.debugAnimationControllerOf(
            tester.state<State<ZPressable>>(disabledBodyPressable),
          ),
          isNull,
        );

        // Tapping disabled ZPressable never allocates a controller.
        await tester.tap(disabledBodyPressable);
        await tester.pumpAndSettle();
        expect(
          ZPressable.debugAnimationControllerOf(
            tester.state<State<ZPressable>>(disabledBodyPressable),
          ),
          isNull,
        );

        // Pressing enabled ZAppBar action lazily allocates 1 controller for opacity.
        final enabledAction = find.ancestor(
          of: find.text('Edit'),
          matching: find.byType(ZPressable),
        );
        final gesture = await tester.startGesture(
          tester.getCenter(enabledAction),
        );
        await tester.pump(ZMotion.fast ~/ 2);
        expect(
          ZPressable.debugAnimationControllerOf(
            tester.state<State<ZPressable>>(enabledAction),
          ),
          isNotNull,
        );
        expect(_countAllocatedControllers(tester, appBarFinder), 1);

        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ZBottomBar mounts 0 controllers on mount and allocates 1 on first press',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: _tokens.toMaterialTheme(),
            locale: ZLocaleController.zhCN,
            supportedLocales: ZLocaleController.supported,
            localizationsDelegates: ZLocalizations.localizationsDelegates,
            home: Scaffold(
              bottomNavigationBar: ZBottomBar(
                iconActions: [
                  ZBottomBarIconAction(
                    icon: const Icon(Icons.headset_mic_outlined),
                    label: 'Support',
                    onTap: () {},
                  ),
                  ZBottomBarIconAction(
                    icon: const Icon(Icons.share_outlined),
                    label: 'Share',
                    disabled: true,
                    onTap: () {},
                  ),
                ],
                primaryLabel: 'Submit',
                onPrimaryPressed: () {},
              ),
              body: const SizedBox.shrink(),
            ),
          ),
        );

        final bottomBarFinder = find.byType(ZBottomBar);
        final enabledTile = find.ancestor(
          of: find.text('Support'),
          matching: find.byType(ZPressable),
        );
        final disabledTile = find.ancestor(
          of: find.text('Share'),
          matching: find.byType(ZPressable),
        );

        expect(
          find.descendant(
            of: enabledTile,
            matching: find.byType(AnimatedContainer),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: enabledTile,
            matching: find.byType(AnimatedOpacity),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: disabledTile,
            matching: find.byType(AnimatedContainer),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: disabledTile,
            matching: find.byType(AnimatedOpacity),
          ),
          findsNothing,
        );
        expect(_countAllocatedControllers(tester, bottomBarFinder), 0);

        final gesture = await tester.startGesture(
          tester.getCenter(enabledTile),
        );
        await tester.pump(ZMotion.fast ~/ 2);
        expect(_countAllocatedControllers(tester, bottomBarFinder), 1);
        expect(
          ZPressable.debugAnimationControllerOf(
            tester.state<State<ZPressable>>(enabledTile),
          ),
          isNotNull,
        );
        expect(
          ZPressable.debugAnimationControllerOf(
            tester.state<State<ZPressable>>(disabledTile),
          ),
          isNull,
        );

        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'toggling disabled from false to true mid-press reverses pressed visual state without throwing and preserves child state',
      (tester) async {
        const normalColor = Color(0xFFFFFFFF);
        const pressedColor = Color(0xFF000000);
        var initCount = 0;
        var disposeCount = 0;
        var disabled = false;
        late StateSetter setHostState;

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZPressable(
                  disabled: disabled,
                  onTap: () {},
                  normalColor: normalColor,
                  pressedColor: pressedColor,
                  pressedOpacity: 0.72,
                  borderRadius: BorderRadius.circular(8),
                  child: _StatefulProbe(
                    onInit: () => initCount++,
                    onDispose: () => disposeCount++,
                  ),
                );
              },
            ),
          ),
        );

        final pressableFinder = find.byType(ZPressable);
        expect(initCount, 1);
        expect(disposeCount, 0);
        expect(find.byType(AnimatedContainer), findsNothing);
        expect(find.byType(AnimatedOpacity), findsNothing);
        expect(
          ZPressable.debugAnimationControllerOf(
            tester.state<State<ZPressable>>(pressableFinder),
          ),
          isNull,
        );

        // Mutate child state directly so we can verify it survives reparenting on first press.
        final probeState =
            tester.state<_StatefulProbeState>(find.byType(_StatefulProbe));
        // ignore: invalid_use_of_protected_member
        probeState.setState(() => probeState.count = 42);
        await tester.pump();
        expect(find.text('probe:42'), findsOneWidget);

        // Start a press gesture so the lazy controller is allocated and running.
        final gesture = await tester.startGesture(
          tester.getCenter(pressableFinder),
        );
        await tester.pump();
        await tester.pump(ZMotion.fast ~/ 2);

        final controller = ZPressable.debugAnimationControllerOf(
          tester.state<State<ZPressable>>(pressableFinder),
        );
        expect(controller, isNotNull);
        expect(controller!.value, greaterThan(0.0));
        expect(initCount, 1);
        expect(disposeCount, 0);
        expect(find.text('probe:42'), findsOneWidget);

        // Toggle disabled -> true mid-press.
        setHostState(() => disabled = true);
        await tester.pump();
        expect(controller.status, AnimationStatus.reverse);

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(initCount, 1);
        expect(disposeCount, 0);
        expect(find.text('probe:42'), findsOneWidget);
        expect(controller.value, 0.0);
        expect(_findBoxDecorationColor(tester, pressableFinder), normalColor);
        expect(_findOpacity(tester, pressableFinder), closeTo(1.0, 0.001));

        await gesture.up();
        await tester.pumpAndSettle();

        // Toggle disabled -> false again and verify pressing still works.
        setHostState(() => disabled = false);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(initCount, 1);
        expect(disposeCount, 0);
        expect(find.text('probe:42'), findsOneWidget);
      },
    );

    testWidgets(
      'pressing ZPressable with both pressedColor and pressedOpacity: 0.72 animates both with a single controller over ZMotion.fast',
      (tester) async {
        const normalColor = Color(0xFFFFFFFF);
        const pressedColor = Color(0xFF000000);

        await tester.pumpWidget(
          _wrap(
            ZPressable(
              onTap: () {},
              normalColor: normalColor,
              pressedColor: pressedColor,
              pressedOpacity: 0.72,
              borderRadius: BorderRadius.circular(8),
              child: const SizedBox(width: 120, height: 48),
            ),
          ),
        );

        final pressableFinder = find.byType(ZPressable);
        final state = tester.state<State<ZPressable>>(pressableFinder);

        expect(find.byType(AnimatedContainer), findsNothing);
        expect(find.byType(AnimatedOpacity), findsNothing);
        expect(ZPressable.debugAnimationControllerOf(state), isNull);
        expect(_findBoxDecorationColor(tester, pressableFinder), normalColor);
        expect(_findOpacity(tester, pressableFinder), 1.0);

        final gesture = await tester.startGesture(
          tester.getCenter(pressableFinder),
        );
        await tester.pump();

        final controller = ZPressable.debugAnimationControllerOf(state);
        expect(controller, isNotNull);
        expect(controller!.duration, ZMotion.fast);
        expect(find.byType(AnimatedContainer), findsNothing);
        expect(find.byType(AnimatedOpacity), findsNothing);

        await tester.pump(ZMotion.fast ~/ 2);

        // Mid-animation: both color and opacity are strictly between start and end.
        final midColor = _findBoxDecorationColor(tester, pressableFinder)!;
        final midOpacity = _findOpacity(tester, pressableFinder);
        expect(midColor, isNot(normalColor));
        expect(midColor, isNot(pressedColor));
        expect(midOpacity, greaterThan(0.72));
        expect(midOpacity, lessThan(1.0));

        // Finish press animation after ZMotion.fast.
        await tester.pump(ZMotion.fast);
        expect(controller.value, 1.0);
        expect(_findBoxDecorationColor(tester, pressableFinder), pressedColor);
        expect(_findOpacity(tester, pressableFinder), closeTo(0.72, 0.001));

        // Release and verify smooth return with the same single controller.
        await gesture.up();
        await tester.pumpAndSettle();
        expect(ZPressable.debugAnimationControllerOf(state), same(controller));
        expect(controller.value, 0.0);
        expect(_findBoxDecorationColor(tester, pressableFinder), normalColor);
        expect(_findOpacity(tester, pressableFinder), closeTo(1.0, 0.001));
      },
    );

    testWidgets(
      'ZPressable with pressedColor == normalColor renders static DecoratedBox and allocates 0 controllers even on press',
      (tester) async {
        const sameColor = Color(0xFF1EAD6F);

        await tester.pumpWidget(
          _wrap(
            ZPressable(
              onTap: () {},
              normalColor: sameColor,
              pressedColor: sameColor,
              borderRadius: BorderRadius.circular(8),
              child: const SizedBox(width: 80, height: 44),
            ),
          ),
        );

        final pressableFinder = find.byType(ZPressable);
        expect(find.byType(AnimatedContainer), findsNothing);
        expect(find.byType(AnimatedOpacity), findsNothing);

        final boxDecorations = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: pressableFinder,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((w) => w.decoration)
            .whereType<BoxDecoration>()
            .toList();

        expect(boxDecorations, hasLength(1));
        expect(boxDecorations.single.color, sameColor);
        expect(boxDecorations.single.borderRadius, BorderRadius.circular(8));

        final gesture = await tester.startGesture(
          tester.getCenter(pressableFinder),
        );
        await tester.pump(ZMotion.fast ~/ 2);
        expect(
          ZPressable.debugAnimationControllerOf(
            tester.state<State<ZPressable>>(pressableFinder),
          ),
          isNull,
        );
        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'pressedScale shrinks on press, restores on release, and skips spatial scale when disableAnimations is true',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZPressable(
              onTap: () {},
              pressedScale: 0.96,
              child: const SizedBox(width: 100, height: 48),
            ),
          ),
        );

        final pressableFinder = find.byType(ZPressable);
        final state = tester.state<State<ZPressable>>(pressableFinder);
        expect(ZPressable.debugAnimationControllerOf(state), isNull);

        final gesture = await tester.startGesture(
          tester.getCenter(pressableFinder),
        );
        await tester.pump();
        final controller = ZPressable.debugAnimationControllerOf(state);
        expect(controller, isNotNull);
        expect(controller!.duration, ZMotion.fast);

        await tester.pump(ZMotion.fast);
        final transform = tester.widget<Transform>(
          find.descendant(
            of: pressableFinder,
            matching: find.byType(Transform),
          ),
        );
        expect(transform.transform.storage[0], closeTo(0.96, 0.001));

        await gesture.up();
        await tester.pumpAndSettle();
        final restored = tester.widget<Transform>(
          find.descendant(
            of: pressableFinder,
            matching: find.byType(Transform),
          ),
        );
        expect(restored.transform.storage[0], closeTo(1.0, 0.001));

        // Under disableAnimations: duration becomes zero and no Transform.scale is wrapped.
        await tester.pumpWidget(
          MaterialApp(
            theme: _tokens.toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: Center(
                  child: ZPressable(
                    onTap: () {},
                    pressedScale: 0.96,
                    child: const SizedBox(width: 100, height: 48),
                  ),
                ),
              ),
            ),
          ),
        );
        final reducedFinder = find.byType(ZPressable);
        final reducedState = tester.state<State<ZPressable>>(reducedFinder);
        final reducedGesture = await tester.startGesture(
          tester.getCenter(reducedFinder),
        );
        await tester.pump();
        final reducedController =
            ZPressable.debugAnimationControllerOf(reducedState);
        expect(reducedController!.duration, Duration.zero);
        expect(
          find.descendant(
            of: reducedFinder,
            matching: find.byType(Transform),
          ),
          findsNothing,
        );
        await reducedGesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets('reads custom ZMotionScheme durations and effects curve',
        (tester) async {
      final customScheme = ZMotionScheme.standard.copyWith(
        fast: const Duration(milliseconds: 240),
        exitFast: const Duration(milliseconds: 160),
        effects: Curves.linear,
      );
      final customTokens = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        motion: customScheme,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: customTokens.toMaterialTheme(),
          home: Scaffold(
            body: Center(
              child: ZPressable(
                onTap: () {},
                pressedOpacity: 0.5,
                child: const SizedBox(width: 100, height: 48),
              ),
            ),
          ),
        ),
      );

      final pressableFinder = find.byType(ZPressable);
      final state = tester.state<State<ZPressable>>(pressableFinder);
      final gesture = await tester.startGesture(
        tester.getCenter(pressableFinder),
      );
      await tester.pump();
      final controller = ZPressable.debugAnimationControllerOf(state);
      expect(controller!.duration, const Duration(milliseconds: 240));
      expect(controller.reverseDuration, const Duration(milliseconds: 160));
      await tester.pump(const Duration(milliseconds: 120));
      expect(_findOpacity(tester, pressableFinder), closeTo(0.75, 0.02));
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
