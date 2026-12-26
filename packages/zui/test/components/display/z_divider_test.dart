import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('renders horizontal solid and dashed dividers cleanly',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZDivider(),
            SizedBox(height: 12),
            ZDivider(dashed: true, thickness: 1.0, indent: 16, endIndent: 16),
          ],
        ),
      ),
    );
    expect(find.byType(ZDivider), findsNWidgets(2));
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders vertical divider with explicit height', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          height: 24,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('左'),
              ZDivider(
                direction: Axis.vertical,
                margin: EdgeInsets.symmetric(horizontal: 8),
              ),
              Text('右'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('左'), findsOneWidget);
    expect(find.text('右'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports left/center/right content positions in dark and 1.5x',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZDivider(
              label: '左侧标题',
              contentPosition: ZDividerContentPosition.left,
            ),
            ZDivider(
              label: '居中标题',
              contentPosition: ZDividerContentPosition.center,
            ),
            ZDivider(
              label: '右侧标题',
              contentPosition: ZDividerContentPosition.right,
            ),
          ],
        ),
        tokens: ZTokens.fromPrimary(
          const Color(0xFF5373DB),
          brightness: Brightness.dark,
        ),
        textScale: 1.5,
      ),
    );
    expect(find.text('左侧标题'), findsOneWidget);
    expect(find.text('居中标题'), findsOneWidget);
    expect(find.text('右侧标题'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
