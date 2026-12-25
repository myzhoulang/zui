import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('counts down automatically and fires onFinish cleanly',
      (tester) async {
    var finished = 0;
    final changes = <int>[];

    await tester.pumpWidget(
      wrap(
        ZCountDown(
          duration: const Duration(seconds: 3),
          format: ZCountDownFormat.seconds,
          onChange: (t) => changes.add(t.total.inSeconds),
          onFinish: () => finished++,
        ),
      ),
    );

    expect(find.text('03s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('02s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00s'), findsOneWidget);
    expect(finished, 1);
    expect(changes, [2, 1, 0]);
  });

  testWidgets('supports controller pause, start, reset, and safe dispose',
      (tester) async {
    final controller = ZCountDownController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      wrap(
        ZCountDown(
          duration: const Duration(minutes: 2, seconds: 5),
          format: ZCountDownFormat.ms,
          autoStart: false,
          controller: controller,
        ),
      ),
    );

    expect(find.text('02:05'), findsOneWidget);
    expect(controller.isRunning, isFalse);

    controller.start();
    await tester.pump(const Duration(seconds: 2));
    expect(controller.isRunning, isTrue);
    expect(find.text('02:03'), findsOneWidget);

    controller.pause();
    await tester.pump(const Duration(seconds: 3));
    expect(controller.isRunning, isFalse);
    expect(find.text('02:03'), findsOneWidget);

    controller.reset(const Duration(seconds: 10));
    await tester.pump();
    expect(find.text('00:10'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders block variant, dhms format, and custom builder',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ZCountDown(
              duration: Duration(days: 1, hours: 2, minutes: 3, seconds: 4),
              format: ZCountDownFormat.dhms,
              variant: ZCountDownVariant.block,
              tone: ZCountDownTone.danger,
              autoStart: false,
            ),
            const ZCountDown(
              duration: Duration(hours: 1, minutes: 2, seconds: 3),
              format: ZCountDownFormat.hms,
              variant: ZCountDownVariant.plain,
              tone: ZCountDownTone.neutral,
              autoStart: false,
            ),
            ZCountDown(
              duration: const Duration(seconds: 30),
              autoStart: false,
              builder: (context, time) => Text('自定义 ${time.seconds}'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('01'), findsOneWidget);
    expect(find.text('02'), findsOneWidget);
    expect(find.text('03'), findsOneWidget);
    expect(find.text('04'), findsOneWidget);
    expect(find.text('01:02:03'), findsOneWidget);
    expect(find.text('自定义 30'), findsOneWidget);
  });
}
