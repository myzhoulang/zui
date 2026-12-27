import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: ZLocaleController.zhCN,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(body: child),
    );
  }

  testWidgets('triggers refresh under BOTH Bouncing and Clamping physics',
      (tester) async {
    for (final physics in const [
      BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
    ]) {
      var refreshes = 0;
      await tester.pumpWidget(
        wrap(
          ZPullRefresh(
            successDuration: const Duration(milliseconds: 100),
            onRefresh: () async {
              refreshes++;
            },
            child: ListView(
              physics: physics,
              children: const [
                SizedBox(height: 1000, child: Center(child: Text('列表内容'))),
              ],
            ),
          ),
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, 180));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        refreshes,
        1,
        reason: 'Refresh failed for ${physics.runtimeType}',
      );
      await tester.pumpAndSettle();
    }
  });

  testWidgets('shows error state when onRefresh throws and resets cleanly',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        ZPullRefresh(
          successDuration: const Duration(milliseconds: 300),
          onRefresh: () async {
            throw Exception('network');
          },
          child: ListView(
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: const [
              SizedBox(height: 1000, child: Center(child: Text('内容'))),
            ],
          ),
        ),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, 140));
    await tester.pump();
    expect(find.text('刷新失败'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('刷新失败'), findsNothing);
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
        await tester.pumpWidget(
          wrap(
            ZPullRefresh(
              onRefresh: () async {},
              child: ListView(
                children: const [
                  ZListTile(title: '出差审批单 #1024'),
                ],
              ),
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
      'rubber-bands overscroll past triggerDistance and rotates arrow to 0.5 turns when armed',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        ZPullRefresh(
          triggerDistance: 60,
          maxPullDistance: 100,
          onRefresh: () async {},
          child: ListView(
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: const [
              SizedBox(height: 1000, child: Center(child: Text('内容'))),
            ],
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(const Offset(200, 120));
    await gesture.moveBy(const Offset(0, 120));
    await tester.pump();

    final headerHeight =
        tester.getSize(find.byKey(ZPullRefresh.headerKey)).height;
    // Header height is capped by maxPullDistance/headerHeight and damped above triggerDistance.
    expect(headerHeight, greaterThanOrEqualTo(56));
    expect(find.text('释放即可刷新…'), findsOneWidget);

    final rotation = tester.widget<AnimatedRotation>(
      find.descendant(
        of: find.byKey(ZPullRefresh.headerKey),
        matching: find.byType(AnimatedRotation),
      ),
    );
    expect(rotation.turns, 0.5);

    await gesture.up();
    await tester.pumpAndSettle();
  });
}
