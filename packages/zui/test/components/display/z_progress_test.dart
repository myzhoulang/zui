import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(
    Widget child, {
    ZTokens? tokens,
    bool disableAnimations = false,
  }) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
        ),
        child: inner!,
      ),
      home: Scaffold(
        body: Center(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }

  testWidgets('renders linear and circle progress and clamps value bounds',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZProgress(value: 0.65, animate: false),
            SizedBox(height: 16),
            ZProgress(
              value: 1.5,
              status: ZProgressStatus.success,
              animate: false,
            ),
            SizedBox(height: 16),
            ZProgress(
              value: -0.2,
              status: ZProgressStatus.danger,
              animate: false,
            ),
            SizedBox(height: 16),
            ZProgress(
              value: 0.4,
              type: ZProgressType.circle,
              status: ZProgressStatus.warning,
              animate: false,
            ),
          ],
        ),
      ),
    );

    expect(find.text('65%'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
  });

  testWidgets('supports custom center widget and disableAnimations mode',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZProgress(
          value: 0.8,
          type: ZProgressType.circle,
          center: Text('已完成'),
        ),
        disableAnimations: true,
        tokens: ZTokens.fromPrimary(
          const Color(0xFF5373DB),
          brightness: Brightness.dark,
        ),
      ),
    );

    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    expect(find.text('已完成'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
