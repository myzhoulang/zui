import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final _greenTokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
final _blueTokens = ZTokens.fromPrimary(const Color(0xFF5373DB));

void main() {
  group('showZToast & ZToast.show', () {
    testWidgets('renders floating SnackBar with ZTokens.toast styling', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _blueTokens.toMaterialTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showZToast(context, '操作成功'),
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();

      final t = _blueTokens.toast;
      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, t.bg);
      expect(snackBar.behavior, SnackBarBehavior.floating);
      final shape = snackBar.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(t.radius));
      expect(tester.widget<Text>(find.text('操作成功')).style?.color, t.text);
    });

    testWidgets('ZToast.show replaces currently visible SnackBar', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _greenTokens.toMaterialTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () => ZToast.show(context, '第一条'),
                    child: const Text('First'),
                  ),
                  ElevatedButton(
                    onPressed: () => ZToast.show(context, '第二条'),
                    child: const Text('Second'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('First'));
      await tester.pump();
      expect(find.text('第一条'), findsOneWidget);

      await tester.tap(find.text('Second'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('第一条'), findsNothing);
      expect(find.text('第二条'), findsOneWidget);
    });
  });
}
