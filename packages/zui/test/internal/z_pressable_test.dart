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
  group('ZPressable implicit animation gating', () {
    testWidgets(
      'benchmark: ZAppBar action buttons and disabled ZCalendarSheet cells mount 0 unnecessary implicit animation widgets',
      (tester) async {
        // 1. ZAppBar with enabled and disabled action buttons.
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
              body: const SizedBox.shrink(),
            ),
          ),
        );

        final appBarFinder = find.byType(ZAppBar);
        final appBarAnimatedContainers = find
            .descendant(
              of: appBarFinder,
              matching: find.byType(AnimatedContainer),
            )
            .evaluate()
            .length;
        final enabledAction = find.ancestor(
          of: find.text('Edit'),
          matching: find.byType(ZPressable),
        );
        final disabledAction = find.ancestor(
          of: find.text('Disabled'),
          matching: find.byType(ZPressable),
        );
        final enabledActionAnimatedOpacities = find
            .descendant(
              of: enabledAction,
              matching: find.byType(AnimatedOpacity),
            )
            .evaluate()
            .length;
        final disabledActionAnimatedOpacities = find
            .descendant(
              of: disabledAction,
              matching: find.byType(AnimatedOpacity),
            )
            .evaluate()
            .length;

        // 2. ZCalendarSheet with disabled and enabled cells.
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

        final disabledDayCell =
            find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 1, 5)));
        final enabledDayCell =
            find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 1, 18)));
        final selectedDayCell =
            find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 1, 20)));

        final disabledCellContainers = find
            .descendant(
              of: disabledDayCell,
              matching: find.byType(AnimatedContainer),
            )
            .evaluate()
            .length;
        final disabledCellOpacities = find
            .descendant(
              of: disabledDayCell,
              matching: find.byType(AnimatedOpacity),
            )
            .evaluate()
            .length;
        final enabledCellContainers = find
            .descendant(
              of: enabledDayCell,
              matching: find.byType(AnimatedContainer),
            )
            .evaluate()
            .length;
        final selectedCellContainers = find
            .descendant(
              of: selectedDayCell,
              matching: find.byType(AnimatedContainer),
            )
            .evaluate()
            .length;
        final selectedCellOpacities = find
            .descendant(
              of: selectedDayCell,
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

        // ignore: avoid_print
        print(
          'ZPressable benchmark: '
          'appBarAnimatedContainers=$appBarAnimatedContainers, '
          'enabledActionOpacities=$enabledActionAnimatedOpacities, '
          'disabledActionOpacities=$disabledActionAnimatedOpacities, '
          'disabledCellContainers=$disabledCellContainers, '
          'disabledCellOpacities=$disabledCellOpacities, '
          'enabledCellContainers=$enabledCellContainers, '
          'selectedCellContainers=$selectedCellContainers, '
          'selectedCellOpacities=$selectedCellOpacities, '
          'totalCalendarContainers=$totalCalendarContainers',
        );

        expect(appBarAnimatedContainers, 0);
        expect(enabledActionAnimatedOpacities, 1);
        expect(disabledActionAnimatedOpacities, 0);

        expect(disabledCellContainers, 0);
        expect(disabledCellOpacities, 0);
        expect(
          find.descendant(
            of: disabledDayCell,
            matching: find.byType(DecoratedBox),
          ),
          findsWidgets,
        );
        expect(enabledCellContainers, 1);
        expect(selectedCellContainers, 0);
        expect(selectedCellOpacities, 1);
      },
    );

    testWidgets(
      'ZBottomBar mounts both implicit animations when enabled and 0 when disabled',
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
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: enabledTile,
            matching: find.byType(AnimatedOpacity),
          ),
          findsOneWidget,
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
      },
    );

    testWidgets(
      'toggling disabled on ZPressable preserves child state and does not throw during transitions',
      (tester) async {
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
                  normalColor: Colors.white,
                  pressedColor: Colors.grey,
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

        expect(initCount, 1);
        expect(disposeCount, 0);
        expect(find.byType(AnimatedContainer), findsOneWidget);
        expect(find.byType(AnimatedOpacity), findsOneWidget);

        // Mutate child state directly so we can verify it survives reparenting.
        final probeState =
            tester.state<_StatefulProbeState>(find.byType(_StatefulProbe));
        // ignore: invalid_use_of_protected_member
        probeState.setState(() => probeState.count = 42);
        await tester.pump();
        expect(find.text('probe:42'), findsOneWidget);

        // Start a press gesture so implicit animations are actively running.
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(ZPressable)),
        );
        await tester.pump(ZMotion.fast ~/ 2);

        // Toggle disabled -> true mid-transition.
        setHostState(() => disabled = true);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(initCount, 1);
        expect(disposeCount, 0);
        expect(find.text('probe:42'), findsOneWidget);
        expect(find.byType(AnimatedContainer), findsNothing);
        expect(find.byType(AnimatedOpacity), findsNothing);

        await gesture.up();
        await tester.pumpAndSettle();

        // Toggle disabled -> false again.
        setHostState(() => disabled = false);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(initCount, 1);
        expect(disposeCount, 0);
        expect(find.text('probe:42'), findsOneWidget);
        expect(find.byType(AnimatedContainer), findsOneWidget);
        expect(find.byType(AnimatedOpacity), findsOneWidget);
      },
    );

    testWidgets(
      'enabled ZPressable with pressedColor and pressedOpacity animates smoothly over ZMotion.fast',
      (tester) async {
        const normalColor = Color(0xFFFFFFFF);
        const pressedColor = Color(0xFF000000);

        await tester.pumpWidget(
          _wrap(
            ZPressable(
              onTap: () {},
              normalColor: normalColor,
              pressedColor: pressedColor,
              pressedOpacity: 0.5,
              borderRadius: BorderRadius.circular(8),
              child: const SizedBox(width: 120, height: 48),
            ),
          ),
        );

        final animContainer = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final animOpacity = tester.widget<AnimatedOpacity>(
          find.byType(AnimatedOpacity),
        );
        expect(animContainer.duration, ZMotion.fast);
        expect(animContainer.curve, Curves.easeOutCubic);
        expect(animOpacity.duration, ZMotion.fast);
        expect(animOpacity.curve, Curves.easeOutCubic);

        Color currentColor() {
          final boxes = tester.widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(AnimatedContainer),
              matching: find.byType(DecoratedBox),
            ),
          );
          return (boxes.first.decoration as BoxDecoration).color!;
        }

        double currentOpacity() {
          final fade = tester.widget<FadeTransition>(
            find.descendant(
              of: find.byType(AnimatedOpacity),
              matching: find.byType(FadeTransition),
            ),
          );
          return fade.opacity.value;
        }

        expect(currentColor(), normalColor);
        expect(currentOpacity(), 1.0);

        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(ZPressable)),
        );
        await tester.pump();
        await tester.pump(ZMotion.fast ~/ 2);

        // Mid-animation: both color and opacity are strictly between start and end.
        final midColor = currentColor();
        final midOpacity = currentOpacity();
        expect(midColor, isNot(normalColor));
        expect(midColor, isNot(pressedColor));
        expect(midOpacity, greaterThan(0.5));
        expect(midOpacity, lessThan(1.0));

        // Finish press animation.
        await tester.pump(ZMotion.fast);
        expect(currentColor(), pressedColor);
        expect(currentOpacity(), closeTo(0.5, 0.001));

        // Release and verify smooth return.
        await gesture.up();
        await tester.pumpAndSettle();
        expect(currentColor(), normalColor);
        expect(currentOpacity(), closeTo(1.0, 0.001));
      },
    );

    testWidgets(
      'ZPressable with pressedColor == normalColor renders static DecoratedBox without AnimatedContainer',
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

        expect(find.byType(AnimatedContainer), findsNothing);
        expect(find.byType(AnimatedOpacity), findsNothing);

        final boxDecorations = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(ZPressable),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((w) => w.decoration)
            .whereType<BoxDecoration>()
            .toList();

        expect(boxDecorations, hasLength(1));
        expect(boxDecorations.single.color, sameColor);
        expect(boxDecorations.single.borderRadius, BorderRadius.circular(8));
      },
    );
  });
}
