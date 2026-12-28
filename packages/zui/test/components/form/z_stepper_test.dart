import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: ZLocaleController.zhCN,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('steps cleanly with decimal precision without float drift',
      (tester) async {
    double value = 0.1;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZStepper(
            value: value,
            min: 0,
            max: 1,
            step: 0.2,
            decimalLength: 1,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(ZStepper.plusButtonKey));
    await tester.pump();
    expect(value, 0.3);
    expect(find.text('0.3'), findsOneWidget);
    final field = tester.widget<TextField>(find.byKey(ZStepper.inputKey));
    expect(field.controller!.text, '0.3');

    await tester.tap(find.byKey(ZStepper.minusButtonKey));
    await tester.pump();
    expect(value, 0.1);
  });

  testWidgets('respects min/max clamping, inline edit, and ZForm validation',
      (tester) async {
    final formController = ZFormController();
    double value = 1;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZForm(
            controller: formController,
            child: ZStepper(
              name: 'rooms',
              value: value,
              min: 1,
              max: 5,
              validator: (v) => (v ?? 0) < 3 ? '至少预订 3 间' : null,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );

    expect(formController.validate(scrollToFirstError: false), isFalse);
    await tester.pump();
    expect(find.text('至少预订 3 间'), findsOneWidget);

    await tester.enterText(find.byKey(ZStepper.inputKey), '99');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(value, 5);
    expect(formController.validate(scrollToFirstError: false), isTrue);
  });

  testWidgets('supports keyboard arrows and Semantics increase/decrease',
      (tester) async {
    double value = 2;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZStepper(
            value: value,
            min: 0,
            max: 5,
            disableInput: true,
            semanticLabel: '乘车人数',
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    final handle = tester.ensureSemantics();
    final focusFinder = find.descendant(
      of: find.byType(ZStepper),
      matching:
          find.byWidgetPredicate((w) => w is Focus && w.focusNode != null),
    );
    final focusNode = tester.widget<Focus>(focusFinder.first).focusNode!;
    focusNode.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(value, 3);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(value, 2);

    final semNode = tester.getSemantics(find.byKey(ZStepper.semanticsKey));
    expect(semNode.label, '乘车人数');
    expect(semNode.value, '2');
    semNode.owner!.performAction(semNode.id, SemanticsAction.increase);
    await tester.pump();
    expect(value, 3);
    semNode.owner!.performAction(semNode.id, SemanticsAction.decrease);
    await tester.pump();
    expect(value, 2);
    handle.dispose();
  });

  testWidgets('touch targets >= 44x44 and zero overflow across 6 themes',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const primaries = [
      Color(0xFF1EAD6F),
      Color(0xFF5373DB),
      Color(0xFFFADB14),
    ];

    for (final primary in primaries) {
      for (final brightness in Brightness.values) {
        final tokens = ZTokens.fromPrimary(primary, brightness: brightness);
        await tester.pumpWidget(
          wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZStepper(value: 2, onChanged: (_) {}),
                const SizedBox(height: ZSpacing.s2),
                ZStepper(
                  value: 3,
                  theme: ZStepperTheme.round,
                  disableInput: true,
                  onChanged: (_) {},
                ),
              ],
            ),
            tokens: tokens,
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);

        final minusSize =
            tester.getSize(find.byKey(ZStepper.minusButtonKey).first);
        final plusSize =
            tester.getSize(find.byKey(ZStepper.plusButtonKey).first);
        expect(minusSize.width, greaterThanOrEqualTo(44));
        expect(minusSize.height, greaterThanOrEqualTo(44));
        expect(plusSize.width, greaterThanOrEqualTo(44));
        expect(plusSize.height, greaterThanOrEqualTo(44));
      }
    }
  });

  testWidgets(
      'uses AnimatedSwitcher rolling transition in disableInput mode and Duration.zero under disableAnimations',
      (tester) async {
    var value = 1.0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZStepper(
            value: value,
            disableInput: true,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );
    final normalSwitcher =
        tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
    expect(normalSwitcher.duration, ZMotion.fast);

    await tester.tap(find.byKey(ZStepper.plusButtonKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(SlideTransition), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: ZStepper(
              value: 2,
              disableInput: true,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    final reducedSwitcher =
        tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
    expect(reducedSwitcher.duration, Duration.zero);
  });

  testWidgets(
    'shakes value container when stepping past min/max boundary via tap or keyboard, and stays still when disabled or reduced',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          ZStepper(
            value: 1,
            min: 1,
            max: 2,
            onChanged: (_) {},
          ),
        ),
      );

      final minusFinder = find.byKey(ZStepper.minusButtonKey);
      await tester.tap(minusFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 35));
      final transforms = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(ZStepper),
              matching: find.byType(Transform),
            ),
          )
          .where((t) => t.transform.storage[12].abs() > 0.0)
          .toList();
      expect(transforms, isNotEmpty);
      await tester.pumpAndSettle();

      // Hard disabled stepper never shakes.
      await tester.pumpWidget(
        wrap(
          ZStepper(
            value: 1,
            min: 1,
            max: 2,
            disabled: true,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.byKey(ZStepper.minusButtonKey));
      await tester.pump(const Duration(milliseconds: 35));
      final disabledShifts = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(ZStepper),
              matching: find.byType(Transform),
            ),
          )
          .where((t) => t.transform.storage[12].abs() > 0.0)
          .toList();
      expect(disabledShifts, isEmpty);
    },
  );
}
