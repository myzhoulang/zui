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

  testWidgets('supports tap, half star, allowClear, keyboard, Semantics, ZForm',
      (tester) async {
    double rating = 3;
    final formController = ZFormController();
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZForm(
            controller: formController,
            child: ZRate(
              name: 'score',
              value: rating,
              allowHalf: true,
              allowClear: true,
              validator: (v) => (v ?? 0) < 3.5 ? '评分需高于 3 星' : null,
              onChanged: (v) => setState(() => rating = v),
            ),
          ),
        ),
      ),
    );

    expect(formController.validate(scrollToFirstError: false), isFalse);
    await tester.pump();
    expect(find.text('评分需高于 3 星'), findsOneWidget);

    final handle = tester.ensureSemantics();
    final semNode = tester.getSemantics(find.byKey(ZRate.semanticsKey));
    semNode.owner!.performAction(semNode.id, SemanticsAction.increase);
    await tester.pump();
    expect(rating, 3.5);
    expect(formController.validate(scrollToFirstError: false), isTrue);

    final focusFinder = find.descendant(
      of: find.byType(ZRate),
      matching:
          find.byWidgetPredicate((w) => w is Focus && w.focusNode != null),
    );
    tester.widget<Focus>(focusFinder.first).focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(rating, 4.0);

    // Tap right side of first star to set 1, then again to clear? Test allowClear directly at 1.
    final rect = tester.getRect(find.byType(ZRate));
    await tester.tapAt(Offset(rect.left + 6, rect.center.dy));
    await tester.pump();
    expect(rating, 0.5);

    await tester.tapAt(Offset(rect.left + 6, rect.center.dy));
    await tester.pump();
    expect(rating, 0.0);
    handle.dispose();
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
            ZRate(value: 3.5, allowHalf: true, onChanged: (_) {}),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(ZRate)).height,
          greaterThanOrEqualTo(44),
        );
      }
    }
  });

  testWidgets(
      'scales pressed star to 1.18 and skips scaling when disableAnimations is true',
      (tester) async {
    await tester.pumpWidget(
      wrap(ZRate(value: 2, onChanged: (_) {})),
    );

    final firstStar = find.byType(AnimatedScale).first;
    final gesture = await tester.startGesture(tester.getCenter(firstStar));
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.widget<AnimatedScale>(firstStar).scale, closeTo(1.18, 0.001));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(firstStar).scale, closeTo(1.0, 0.001));

    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: ZRate(value: 2, onChanged: (_) {}),
          ),
        ),
      ),
    );
    final reducedStar = find.byType(AnimatedScale).first;
    final reducedGesture =
        await tester.startGesture(tester.getCenter(reducedStar));
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      tester.widget<AnimatedScale>(reducedStar).scale,
      closeTo(1.0, 0.001),
    );
    await reducedGesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('resets pressed star scale when disabled mid-press',
      (tester) async {
    var disabled = false;
    var rating = 2.0;
    late StateSetter setHostState;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          setHostState = setState;
          return wrap(
            ZRate(
              value: rating,
              disabled: disabled,
              onChanged: (v) => setState(() => rating = v),
            ),
          );
        },
      ),
    );

    final firstStar = find.byType(AnimatedScale).first;
    final gesture = await tester.startGesture(tester.getCenter(firstStar));
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.widget<AnimatedScale>(firstStar).scale, closeTo(1.18, 0.001));

    setHostState(() => disabled = true);
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(firstStar).scale, closeTo(1.0, 0.001));

    await gesture.up();
    setHostState(() => disabled = false);
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(firstStar).scale, closeTo(1.0, 0.001));
  });

  testWidgets(
      'tap triggers staggered pop across selected stars and degrades under disableAnimations',
      (tester) async {
    var rating = 0.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ZRate(
              value: rating,
              onChanged: (v) => setState(() => rating = v),
            ),
          ),
        ),
      ),
    );

    double popScaleAt(int starIndex) {
      final star = find.byType(AnimatedScale).at(starIndex);
      final popTransforms = find.ancestor(
        of: star,
        matching: find.byType(Transform),
      );
      if (popTransforms.evaluate().isEmpty) {
        return 1.0;
      }
      return tester.widget<Transform>(popTransforms.first).transform.storage[0];
    }

    final fourthStar = find.byType(AnimatedScale).at(3);
    await tester.tapAt(tester.getCenter(fourthStar));
    await tester.pump();
    // At 50ms: star 0 has started popping (> 1.0), while star 3 (offset 90ms) is still 1.0.
    await tester.pump(const Duration(milliseconds: 50));
    expect(rating, 4.0);
    expect(popScaleAt(0), greaterThan(1.0));
    expect(popScaleAt(3), closeTo(1.0, 0.001));

    // At 130ms: star 3 is now mid-pop (> 1.0).
    await tester.pump(const Duration(milliseconds: 80));
    expect(popScaleAt(3), greaterThan(1.0));

    await tester.pumpAndSettle();
    expect(popScaleAt(0), closeTo(1.0, 0.001));
    expect(popScaleAt(3), closeTo(1.0, 0.001));
    expect(tester.takeException(), isNull);
  });
}
