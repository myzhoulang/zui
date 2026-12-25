import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_pressable.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {double textScale = 1.0, ZTokens? tokens}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  testWidgets('renders grid columns, fills empty cells, handles tap & static',
      (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      wrap(
        ZGrid(
          columnCount: 3,
          items: [
            ZGridItem(
              label: '机票',
              icon: Icons.flight_rounded,
              onTap: () => tapped++,
            ),
            const ZGridItem(
              label: '火车',
              icon: Icons.train_rounded,
              badge: ZBadge(count: 3),
            ),
            const ZGridItem(
              label: '酒店',
              icon: Icons.hotel_rounded,
              disabled: true,
            ),
            const ZGridItem(label: '用车', icon: Icons.directions_car_rounded),
          ],
        ),
      ),
    );

    expect(find.byType(ZPressable), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('机票'));
    expect(tapped, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports card gutter, square mode, dark theme, and 1.5x scale',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZGrid(
          columnCount: 2,
          gutter: 8,
          square: true,
          items: [
            ZGridItem(label: '企业审批管理', icon: Icons.fact_check_outlined),
            ZGridItem(label: '报销发票归集', icon: Icons.receipt_long_outlined),
          ],
        ),
        tokens: ZTokens.fromPrimary(
          const Color(0xFF5373DB),
          brightness: Brightness.dark,
        ),
        textScale: 1.5,
      ),
    );
    expect(find.text('企业审批管理'), findsOneWidget);
    expect(find.text('报销发票归集'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
