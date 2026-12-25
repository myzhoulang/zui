import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  const tree = <ZCascaderOption<String>>[
    ZCascaderOption(
      value: 'zj',
      label: '浙江',
      children: [
        ZCascaderOption(
          value: 'hz',
          label: '杭州',
          children: [
            ZCascaderOption(value: 'xh', label: '西湖区'),
            ZCascaderOption(value: 'bj', label: '滨江区'),
          ],
        ),
        ZCascaderOption(value: 'nb', label: '宁波'),
      ],
    ),
    ZCascaderOption(value: 'sh', label: '上海', disabled: true),
  ];

  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: ZLocaleController.zhCN,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('ZCascaderSheet drills down and returns leaf selection',
      (tester) async {
    ZCascaderResult<String>? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => ZBaseButton(
            label: '打开级联',
            onPressed: () async {
              result = await ZCascaderSheet.show<String>(
                context: context,
                title: '选择城市区域',
                options: tree,
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byType(ZBaseButton));
    await tester.pumpAndSettle();

    // Disabled option cannot be selected.
    await tester.tap(find.text('上海'));
    await tester.pumpAndSettle();
    expect(result, isNull);

    await tester.tap(find.text('浙江'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('杭州'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('西湖区'));
    await tester.pumpAndSettle();

    expect(result?.values, ['zj', 'hz', 'xh']);
    expect(result?.labels, ['浙江', '杭州', '西湖区']);
  });

  testWidgets('ZCascader handles async lazy load error retry', (tester) async {
    var attempts = 0;
    ZCascaderResult<String>? completed;

    await tester.pumpWidget(
      wrap(
        ZCascader<String>(
          options: const [
            ZCascaderOption(value: 'root', label: '总部', isLeaf: false),
          ],
          loadChildren: (_) async {
            attempts++;
            if (attempts == 1) throw Exception('network');
            return const [
              ZCascaderOption(value: 'dept', label: '研发部'),
            ];
          },
          onComplete: (res) => completed = res,
        ),
      ),
    );

    await tester.tap(find.text('总部'));
    await tester.pumpAndSettle();
    expect(find.text('加载失败，点击重试'), findsOneWidget);

    await tester.tap(find.text('加载失败，点击重试'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('研发部'));
    await tester.pumpAndSettle();
    expect(completed?.values, ['root', 'dept']);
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
            const ZCascader<String>(
              options: tree,
              initialValues: ['zj', 'hz'],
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
      'first option sits flush below ZTabs even under iOS top safe-area padding',
      (tester) async {
    final t = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    await tester.pumpWidget(
      MaterialApp(
        theme: t.toMaterialTheme(),
        locale: ZLocaleController.zhCN,
        supportedLocales: ZLocaleController.supported,
        localizationsDelegates: ZLocalizations.localizationsDelegates,
        builder: (context, inner) => MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 59, bottom: 34),
            viewPadding: EdgeInsets.only(top: 59, bottom: 34),
          ),
          child: inner!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => ZBaseButton(
              label: '打开级联安全区',
              onPressed: () {
                ZCascaderSheet.show<String>(
                  context: context,
                  title: '修改所属团队',
                  options: tree,
                  initialValues: const ['zj', 'hz'],
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(ZBaseButton));
    await tester.pumpAndSettle();

    final tabsRect = tester.getRect(find.byType(ZTabs));
    final firstTileRect = tester.getRect(find.byType(ZListTile).first);
    expect(
      (firstTileRect.top - tabsRect.bottom).abs(),
      lessThanOrEqualTo(2.0),
    );
  });
}
