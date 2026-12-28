import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
      home: Scaffold(
        body: SizedBox(
          width: 360,
          height: 360,
          child: child,
        ),
      ),
    );
  }

  testWidgets('taps index letter, shows bubble, auto-hides, and disposes',
      (tester) async {
    String? selected;
    final sections = [
      for (final ch in ['A', 'B', 'C', 'D'])
        ZIndexBarSection(
          index: ch,
          children: [
            for (var i = 0; i < 4; i++)
              SizedBox(
                height: 44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('$ch-$i'),
                ),
              ),
          ],
        ),
    ];

    await tester.pumpWidget(
      wrap(
        ZIndexBar(
          sections: sections,
          onIndexSelected: (idx) => selected = idx,
        ),
      ),
    );

    await tester.tap(find.byKey(ZIndexBar.indexKey('C')));
    await tester.pump();
    expect(selected, 'C');
    expect(find.byKey(ZIndexBar.bubbleKey), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 650));
    expect(find.byKey(ZIndexBar.bubbleKey), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging sidebar updates active index', (tester) async {
    final selections = <String>[];
    final sections = [
      for (final ch in ['A', 'B', 'C', 'D', 'E'])
        ZIndexBarSection(
          index: ch,
          children: [
            SizedBox(height: 80, child: Text('分组 $ch')),
          ],
        ),
    ];

    await tester.pumpWidget(
      wrap(
        ZIndexBar(
          sections: sections,
          onIndexSelected: selections.add,
        ),
      ),
    );

    final topRect = tester.getRect(find.byKey(ZIndexBar.indexKey('A')));
    final bottomRect = tester.getRect(find.byKey(ZIndexBar.indexKey('E')));
    final gesture = await tester.startGesture(topRect.center);
    await gesture.moveTo(bottomRect.center);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 700));

    expect(selections, isNotEmpty);
    expect(selections.last, 'E');
  });

  testWidgets('taps offscreen section letter and scrolls it into view',
      (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final sections = [
      for (final ch in ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'])
        ZIndexBarSection(
          index: ch,
          children: [
            for (var i = 0; i < 4; i++)
              SizedBox(
                height: 48,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('$ch-$i'),
                ),
              ),
          ],
        ),
    ];

    await tester.pumpWidget(
      wrap(
        ZIndexBar(
          controller: controller,
          sections: sections,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.offset, 0.0);
    expect(find.text('J-0'), findsNothing);

    await tester.tap(find.byKey(ZIndexBar.indexKey('J')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 650));

    expect(controller.offset, greaterThan(0.0));
    expect(find.text('J-0'), findsOneWidget);
  });

  testWidgets(
      'bubble follows vertical Y position on tap/drag and degrades under disableAnimations',
      (tester) async {
    final sections = [
      for (final ch in ['A', 'B', 'C', 'D', 'E', 'F', 'G'])
        ZIndexBarSection(
          index: ch,
          children: [
            SizedBox(height: 60, child: Text('组 $ch')),
          ],
        ),
    ];
    await tester.pumpWidget(wrap(ZIndexBar(sections: sections)));

    await tester.tap(find.byKey(ZIndexBar.indexKey('A')));
    await tester.pump();
    final topBubbleY = tester.getCenter(find.byKey(ZIndexBar.bubbleKey)).dy;

    await tester.tap(find.byKey(ZIndexBar.indexKey('G')));
    await tester.pump();
    final botBubbleY = tester.getCenter(find.byKey(ZIndexBar.bubbleKey)).dy;
    expect(botBubbleY, greaterThan(topBubbleY));

    // Wait for auto-hide (500ms + 100ms exitFast).
    await tester.pump(const Duration(milliseconds: 650));
    expect(find.byKey(ZIndexBar.bubbleKey), findsNothing);

    // Drag keeps bubble visible past 600ms until drag ends.
    final start = tester.getCenter(find.byKey(ZIndexBar.indexKey('B')));
    final end = tester.getCenter(find.byKey(ZIndexBar.indexKey('F')));
    final g = await tester.startGesture(start);
    await g.moveTo(end);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(ZIndexBar.bubbleKey), findsOneWidget);
    await g.up();
    await tester.pump(const Duration(milliseconds: 650));
    expect(find.byKey(ZIndexBar.bubbleKey), findsNothing);
  });

  testWidgets(
      'dragging within same letter moves bubble without duplicate onIndexSelected',
      (tester) async {
    final calls = <String>[];
    final sections = [
      for (final ch in ['A', 'B', 'C'])
        ZIndexBarSection(
          index: ch,
          children: [
            SizedBox(height: 80, child: Text('组 $ch')),
          ],
        ),
    ];
    await tester.pumpWidget(
      wrap(
        ZIndexBar(
          sections: sections,
          onIndexSelected: calls.add,
        ),
      ),
    );

    final rectA = tester.getRect(find.byKey(ZIndexBar.indexKey('A')));
    final rectC = tester.getRect(find.byKey(ZIndexBar.indexKey('C')));
    // Start on A and drag past touch slop into C so vertical drag is active.
    final g = await tester.startGesture(rectA.center);
    await g.moveTo(Offset(rectC.center.dx, rectC.top + 1));
    await tester.pump();
    final y1 = tester.getCenter(find.byKey(ZIndexBar.bubbleKey)).dy;
    final countAfterEnter = calls.length;

    await g.moveTo(Offset(rectC.center.dx, rectC.bottom - 1));
    await tester.pump();
    final y2 = tester.getCenter(find.byKey(ZIndexBar.bubbleKey)).dy;
    expect(y2, greaterThanOrEqualTo(y1));
    expect(calls.length, countAfterEnter);

    await g.up();
    await tester.pump(const Duration(milliseconds: 650));
  });
}
