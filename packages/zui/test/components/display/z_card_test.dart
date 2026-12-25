import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_pressable.dart';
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
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }

  testWidgets('static card mounts no ZPressable and renders all slots',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZCard(
          title: '出差申请单',
          subtitle: '2026-12-25 创建',
          extra: Text('待审批'),
          showHeaderDivider: true,
          body: Text('杭州 → 北京'),
          showFooterDivider: true,
          footer: Text('费用合计 ¥1,280'),
        ),
      ),
    );

    expect(find.byType(ZPressable), findsNothing);
    expect(find.byType(ZDivider), findsNWidgets(2));
    expect(find.text('出差申请单'), findsOneWidget);
    expect(find.text('杭州 → 北京'), findsOneWidget);
    expect(find.text('费用合计 ¥1,280'), findsOneWidget);
  });

  testWidgets('interactive card triggers onTap and supports all 3 variants',
      (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZCard(
              variant: ZCardVariant.elevated,
              body: const Text('Elevated'),
              onTap: () => tapped++,
            ),
            const ZCard(
              variant: ZCardVariant.outlined,
              body: Text('Outlined'),
            ),
            const ZCard(
              variant: ZCardVariant.filled,
              body: Text('Filled'),
            ),
          ],
        ),
      ),
    );

    expect(find.byType(ZPressable), findsOneWidget);
    await tester.tap(find.text('Elevated'));
    await tester.pump();
    expect(tapped, 1);
  });

  testWidgets('renders cleanly across 4 brands x light/dark x 1.5x textScale',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final primary in const [
      Color(0xFF1EAD6F),
      Color(0xFF5373DB),
      Color(0xFFFADB14),
      Color(0xFF722ED1),
    ]) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          wrap(
            const ZCard(
              title: '超长商旅审批单标题用于验证大字号自动换行不溢出',
              subtitle: '费用归属：技术中心差旅预算',
              extra: ZTag(label: '因公'),
              body: Text('往返行程信息与酒店预订明细摘要'),
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.5,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });
}
