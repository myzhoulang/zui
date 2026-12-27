import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  const items = [
    ZTabBarItem(label: '首页', icon: Icons.home_outlined, activeIcon: Icons.home),
    ZTabBarItem(label: '行程', icon: Icons.route_outlined, dot: true),
    ZTabBarItem(label: '审批', icon: Icons.fact_check_outlined, badgeCount: 12),
    ZTabBarItem(
      label: '消息',
      icon: Icons.chat_bubble_outline,
      badgeContent: '新',
    ),
    ZTabBarItem(label: '我的', icon: Icons.person_outline),
  ];

  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(bottomNavigationBar: child),
      ),
    );
  }

  testWidgets('switches tab index and exposes selected semantics',
      (tester) async {
    var index = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZTabBar(
            items: items,
            currentIndex: index,
            onTap: (i) => setState(() => index = i),
          ),
        ),
      ),
    );

    expect(find.text('12'), findsOneWidget);
    expect(find.text('新'), findsOneWidget);

    await tester.tap(find.byKey(ZTabBar.itemKey(2)));
    await tester.pump();
    expect(index, 2);

    final handle = tester.ensureSemantics();
    final sem = tester.getSemantics(find.byKey(ZTabBar.itemKey(2)));
    expect(sem.flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
  });

  testWidgets('5 tabs zero overflow at 360px 1.3x textScaler across 6 themes',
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
            ZTabBar(
              items: items,
              currentIndex: 1,
              onTap: (_) {},
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byKey(ZTabBar.itemKey(0))).height,
          greaterThanOrEqualTo(44),
        );
      }
    }
  });

  testWidgets('plays icon bounce on tab activation and settles at scale 1.0',
      (tester) async {
    var currentIndex = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZTabBar(
            items: items,
            currentIndex: currentIndex,
            onTap: (i) => setState(() => currentIndex = i),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // No ScaleTransition mounted before first tab switch.
    expect(
      find.descendant(
        of: find.byKey(ZTabBar.itemKey(2)),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(ZTabBar.itemKey(2)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final midScale = tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byKey(ZTabBar.itemKey(2)),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
    expect(midScale, isNot(closeTo(1.0, 0.005)));

    await tester.pumpAndSettle();
    final endScale = tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byKey(ZTabBar.itemKey(2)),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
    expect(endScale, closeTo(1.0, 0.001));
  });
}
