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
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  testWidgets('renders all 4 statuses and slots cleanly', (tester) async {
    for (final (status, icon) in const [
      (ZResultStatus.success, Icons.check_rounded),
      (ZResultStatus.error, Icons.close_rounded),
      (ZResultStatus.warning, Icons.priority_high_rounded),
      (ZResultStatus.info, Icons.info_outline_rounded),
    ]) {
      await tester.pumpWidget(
        wrap(
          ZResult(
            status: status,
            title: '状态标题',
            description: '结果说明文案',
            extra: const Text('附加信息'),
            primaryAction: ZBaseButton(
              label: '主操作',
              type: ZBaseButtonType.primary,
              onPressed: () {},
            ),
            secondaryAction: ZBaseButton(
              label: '返回首页',
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(find.byIcon(icon), findsOneWidget);
      expect(find.text('附加信息'), findsOneWidget);
      expect(find.text('主操作'), findsOneWidget);
      expect(find.text('返回首页'), findsOneWidget);
    }
  });

  testWidgets('passes 4 brands x light/dark at 360px 1.5x textScaler',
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
            const ZResult(
              status: ZResultStatus.success,
              title: '差旅申请已提交等待主管审批',
              description: '审批结果将通过站内消息实时通知您，请留意后续行程出票动态。',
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
