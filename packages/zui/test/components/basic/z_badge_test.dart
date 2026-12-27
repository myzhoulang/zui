import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('formats count, max+, dot, showZero, and content',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const Wrap(
          spacing: 24,
          children: [
            ZBadge(count: 0),
            ZBadge(count: 0, showZero: true),
            ZBadge(count: 120, max: 99),
            ZBadge(content: 'NEW', tone: ZBadgeTone.primary),
            ZBadge.dot(child: Icon(Icons.notifications_outlined)),
          ],
        ),
      ),
    );

    expect(find.text('0'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
  });

  testWidgets('passes 6-theme 360px 1.3x textScaler without overflow',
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
        final tokens = ZTokens.fromPrimary(primary, brightness: brightness);
        await tester.pumpWidget(
          wrap(
            const Wrap(
              spacing: 16,
              children: [
                ZBadge(
                  count: 8,
                  tone: ZBadgeTone.danger,
                  child: Icon(Icons.mail_outline),
                ),
                ZBadge(
                  count: 3,
                  tone: ZBadgeTone.primary,
                  child: Icon(Icons.inbox_outlined),
                ),
                ZBadge(
                  content: 'VIP',
                  tone: ZBadgeTone.warning,
                ),
                ZBadge(
                  content: 'OK',
                  tone: ZBadgeTone.success,
                ),
              ],
            ),
            tokens: tokens,
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          tokens.badge.primaryText,
          ZTokens.contrastOn(tokens.primary),
        );
      }
    }
  });

  testWidgets(
      'animates visibility toggle, pulses on count change, and snaps when disableAnimations enables mid-flight',
      (tester) async {
    final disableNotifier = ValueNotifier<bool>(false);
    addTearDown(disableNotifier.dispose);
    var visible = false;
    var count = 1;
    late StateSetter setHostState;

    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: disableNotifier,
        builder: (context, disable, _) => MaterialApp(
          theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: disable),
            child: Scaffold(
              body: Center(
                child: StatefulBuilder(
                  builder: (context, setState) {
                    setHostState = setState;
                    return ZBadge(
                      visible: visible,
                      count: count,
                      child: const Icon(Icons.notifications_outlined),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('1'), findsNothing);

    setHostState(() => visible = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('1'), findsOneWidget);
    await tester.pumpAndSettle();

    // Update count -> triggers pulse; toggle disableAnimations mid-flight -> settles cleanly.
    setHostState(() => count = 5);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    disableNotifier.value = true;
    await tester.pump();
    expect(find.text('5'), findsOneWidget);

    // Hide under reduced motion -> immediately unmounts.
    setHostState(() => visible = false);
    await tester.pump();
    expect(find.text('5'), findsNothing);
  });
}
