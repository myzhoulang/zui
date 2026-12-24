import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  testWidgets('Zui{{name.pascalCase()}} renders child', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fallback.toMaterialTheme(),
        home: const Scaffold(
          body: Zui{{name.pascalCase()}}(
            child: Text('hello'),
          ),
        ),
      ),
    );
    expect(find.text('hello'), findsOneWidget);
  });
}
