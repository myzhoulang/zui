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
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  testWidgets(
      'ZSlider supports step snapping, keyboard arrows, Semantics, ZForm',
      (tester) async {
    double val = 20;
    final formController = ZFormController();
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZForm(
            controller: formController,
            child: ZSlider(
              name: 'budget',
              value: val,
              min: 0,
              max: 100,
              step: 10,
              showValueLabel: true,
              validator: (v) => (v ?? 0) < 30 ? '预算至少 30' : null,
              onChanged: (v) => setState(() => val = v),
            ),
          ),
        ),
      ),
    );

    expect(formController.validate(scrollToFirstError: false), isFalse);
    await tester.pump();
    expect(find.text('预算至少 30'), findsOneWidget);

    final handle = tester.ensureSemantics();
    final semNode = tester.getSemantics(find.byKey(ZSlider.semanticsKey));
    semNode.owner!.performAction(semNode.id, SemanticsAction.increase);
    await tester.pump();
    expect(val, 30);

    final focusFinder = find.descendant(
      of: find.byType(ZSlider),
      matching:
          find.byWidgetPredicate((w) => w is Focus && w.focusNode != null),
    );
    tester.widget<Focus>(focusFinder.first).focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(val, 40);
    expect(formController.validate(scrollToFirstError: false), isTrue);
    handle.dispose();
  });

  testWidgets(
      'ZRangeSlider resolves overlapping thumbs by first drag direction',
      (tester) async {
    var range = const RangeValues(50, 50);
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          SizedBox(
            width: 240,
            child: ZRangeSlider(
              values: range,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => range = v),
            ),
          ),
        ),
      ),
    );

    final rect = tester.getRect(find.byType(ZRangeSlider));
    final g1 = await tester.startGesture(rect.center);
    await g1.moveBy(const Offset(30, 0));
    await g1.moveBy(const Offset(30, 0));
    await g1.up();
    await tester.pump();
    expect(range.start, 50);
    expect(range.end, greaterThan(50));

    // Re-overlap and drag left -> moves start thumb.
    range = const RangeValues(50, 50);
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          SizedBox(
            key: const ValueKey('r2'),
            width: 240,
            child: ZRangeSlider(
              values: range,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => range = v),
            ),
          ),
        ),
      ),
    );
    final g2 = await tester.startGesture(rect.center);
    await g2.moveBy(const Offset(-30, 0));
    await g2.moveBy(const Offset(-30, 0));
    await g2.up();
    await tester.pump();
    expect(range.end, 50);
    expect(range.start, lessThan(50));
  });

  testWidgets('passes 6-theme 360px 1.3x textScaler and >=44px touch target',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final primary in [
      const Color(0xFF1EAD6F),
      const Color(0xFF5373DB),
      const Color(0xFFFADB14),
    ]) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZSlider(
                  value: 40,
                  showValueLabel: true,
                  marks: {0: '¥0', 50: '¥500', 100: '¥1k'},
                  onChanged: (_) {},
                ),
                const SizedBox(height: ZSpacing.s4),
                ZRangeSlider(
                  values: const RangeValues(20, 80),
                  showValueLabel: true,
                  onChanged: (_) {},
                ),
              ],
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(ZSlider)).height,
          greaterThanOrEqualTo(44),
        );
        expect(
          tester.getSize(find.byType(ZRangeSlider)).height,
          greaterThanOrEqualTo(44),
        );
      }
    }
  });

  testWidgets(
      'scales ZSlider thumb to 1.16 during drag and restores on release',
      (tester) async {
    var val = 30.0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          SizedBox(
            width: 300,
            child: ZSlider(
              value: val,
              showValueLabel: true,
              onChanged: (v) => setState(() => val = v),
            ),
          ),
        ),
      ),
    );

    final scales = find.descendant(
      of: find.byType(ZSlider),
      matching: find.byType(AnimatedScale),
    );
    // Two AnimatedScale widgets: value label (0) and thumb (1).
    expect(tester.widgetList<AnimatedScale>(scales), hasLength(2));

    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(ZSlider)));
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      tester.widget<AnimatedScale>(scales.at(1)).scale,
      closeTo(1.16, 0.001),
    );

    // Move beyond horizontal drag slop to enter drag, then drag further to update value.
    final initialVal = val;
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(val, greaterThan(initialVal));
    expect(
      tester.widget<AnimatedScale>(scales.at(1)).scale,
      closeTo(1.16, 0.001),
    );

    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(scales.at(1)).scale,
      closeTo(1.0, 0.001),
    );
  });

  testWidgets(
      'resets ZSlider and ZRangeSlider thumb scale when disabled mid-drag',
      (tester) async {
    var disabled = false;
    var val = 30.0;
    var range = const RangeValues(20, 70);
    late StateSetter setHostState;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          setHostState = setState;
          return wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 300,
                  child: ZSlider(
                    value: val,
                    disabled: disabled,
                    showValueLabel: true,
                    onChanged: (v) => setState(() => val = v),
                  ),
                ),
                const SizedBox(height: ZSpacing.s4),
                SizedBox(
                  width: 300,
                  child: ZRangeSlider(
                    values: range,
                    disabled: disabled,
                    onChanged: (v) => setState(() => range = v),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final sliderScales = find.descendant(
      of: find.byType(ZSlider),
      matching: find.byType(AnimatedScale),
    );
    final singleGesture =
        await tester.startGesture(tester.getCenter(find.byType(ZSlider)));
    await tester.pump(const Duration(milliseconds: 120));
    await singleGesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(
      tester.widget<AnimatedScale>(sliderScales.at(0)).scale,
      closeTo(1.06, 0.001),
    );
    expect(
      tester.widget<AnimatedScale>(sliderScales.at(1)).scale,
      closeTo(1.16, 0.001),
    );

    setHostState(() => disabled = true);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(sliderScales.at(0)).scale,
      closeTo(1.0, 0.001),
    );
    expect(
      tester.widget<AnimatedScale>(sliderScales.at(1)).scale,
      closeTo(1.0, 0.001),
    );
    await singleGesture.up();

    // Re-enable and verify no stale drag scale remains; then test ZRangeSlider.
    setHostState(() => disabled = false);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(sliderScales.at(1)).scale,
      closeTo(1.0, 0.001),
    );

    final rangeScales = find.descendant(
      of: find.byType(ZRangeSlider),
      matching: find.byType(AnimatedScale),
    );
    final rangeStartPos =
        tester.getTopLeft(find.byType(ZRangeSlider)) + const Offset(60, 22);
    final rangeGesture = await tester.startGesture(rangeStartPos);
    await rangeGesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(
      tester.widget<AnimatedScale>(rangeScales.at(0)).scale,
      closeTo(1.16, 0.001),
    );

    setHostState(() => disabled = true);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(rangeScales.at(0)).scale,
      closeTo(1.0, 0.001),
    );
    await rangeGesture.up();
    setHostState(() => disabled = false);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(rangeScales.at(0)).scale,
      closeTo(1.0, 0.001),
    );
  });
}
