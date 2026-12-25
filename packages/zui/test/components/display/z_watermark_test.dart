import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('watermark ignores pointer events so child button works',
      (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      wrap(
        ZWatermark.text(
          '内部机密 仅供演示',
          child: Center(
            child: ZBaseButton(
              label: '点击按钮',
              onPressed: () => tapped++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('点击按钮'));
    expect(tapped, 1);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports multi-line watermark in dark theme', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          width: 300,
          height: 200,
          child: ZWatermark(
            lines: ['张三 10086', '2026-12-25'],
          ),
        ),
        tokens: ZTokens.fromPrimary(
          const Color(0xFF5373DB),
          brightness: Brightness.dark,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
