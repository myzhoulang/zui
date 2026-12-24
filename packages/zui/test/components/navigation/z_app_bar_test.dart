import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final _themes = <(String, ZTokens)>[
  ('green-light', ZTokens.fromPrimary(const Color(0xFF1EAD6F))),
  (
    'green-dark',
    ZTokens.fromPrimary(const Color(0xFF1EAD6F), brightness: Brightness.dark),
  ),
  ('blue-light', ZTokens.fromPrimary(const Color(0xFF5373DB))),
  (
    'blue-dark',
    ZTokens.fromPrimary(const Color(0xFF5373DB), brightness: Brightness.dark),
  ),
  ('yellow-light', ZTokens.fromPrimary(const Color(0xFFFADB14))),
  (
    'yellow-dark',
    ZTokens.fromPrimary(const Color(0xFFFADB14), brightness: Brightness.dark),
  ),
];

Widget _wrap({
  required PreferredSizeWidget appBar,
  ZTokens? tokens,
  double width = 375,
  double textScale = 1.0,
  EdgeInsets padding = EdgeInsets.zero,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
        padding: padding,
        viewPadding: padding,
      ),
      child: child!,
    ),
    home: Scaffold(
      appBar: appBar,
      body: const SizedBox.expand(),
    ),
  );
}

void main() {
  group('ZAppBar', () {
    testWidgets('supports variants, subtitle, start alignment, and bottom slot',
        (tester) async {
      for (final variant in ZAppBarVariant.values) {
        await tester.pumpWidget(
          _wrap(
            appBar: ZAppBar(
              title: '行程详情',
              subtitle: '订单号 20261223',
              variant: variant,
              titleAlignment: variant == ZAppBarVariant.surface
                  ? ZAppBarTitleAlignment.center
                  : ZAppBarTitleAlignment.start,
              onBack: () {},
              actions: [
                ZAppBarAction(
                  icon: const Icon(Icons.notifications_outlined),
                  badge: '3',
                  onTap: () {},
                ),
              ],
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(32),
                child: SizedBox(height: 32, child: Text('底部槽位')),
              ),
            ),
          ),
        );
        expect(find.text('行程详情'), findsOneWidget);
        expect(find.text('订单号 20261223'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('底部槽位'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('auto-pops pushed route and meets 44x44 touch targets',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var actionTapped = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: _themes.first.$2.toMaterialTheme(),
          locale: ZLocaleController.zhCN,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ZBaseButton(
                  label: '进入',
                  autoInsertSpace: false,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          appBar: ZAppBar(
                            title: '详情页',
                            actions: [
                              ZAppBarAction(
                                icon: const Icon(Icons.share_outlined),
                                semanticLabel: '分享',
                                dot: true,
                                onTap: () => actionTapped++,
                              ),
                              ZAppBarAction(
                                icon: const Icon(Icons.delete_outline),
                                disabled: true,
                                onTap: () => actionTapped++,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('进入'));
      await tester.pumpAndSettle();

      expect(find.text('详情页'), findsOneWidget);
      final backSize = tester.getSize(find.byKey(ZAppBar.backButtonKey));
      expect(backSize.width, greaterThanOrEqualTo(44));
      expect(backSize.height, greaterThanOrEqualTo(44));

      final actionSize = tester.getSize(find.byType(ZAppBarAction).first);
      expect(actionSize.width, greaterThanOrEqualTo(44));
      expect(actionSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byType(ZAppBarAction).first);
      await tester.tap(find.byType(ZAppBarAction).last);
      expect(actionTapped, 1);

      await tester.tap(find.byKey(ZAppBar.backButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('详情页'), findsNothing);
    });

    testWidgets('uses contrastOn foreground across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            tokens: tokens,
            appBar: ZAppBar(
              title: '主色导航',
              variant: ZAppBarVariant.primary,
              onBack: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final titleText = tester.widget<Text>(find.text('主色导航'));
        expect(
          titleText.style?.color,
          ZTokens.contrastOn(tokens.primary),
          reason: 'Theme $name primary app bar contrast mismatch',
        );
      }
    });

    testWidgets(
        'zero overflow at 360/375/430 widths and 1.3x textScaler with long copy',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        tester.view.physicalSize = Size(width, 812);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          _wrap(
            width: width,
            textScale: 1.3,
            padding: const EdgeInsets.only(top: 44),
            appBar: ZAppBar(
              title: '超长页面导航栏标题用于测试窄屏与字体放大自动截断',
              subtitle: '副标题超长说明文案杭州东站至北京南站',
              onBack: () {},
              actions: [
                ZAppBarAction(
                  icon: const Icon(Icons.search),
                  onTap: () {},
                ),
                ZAppBarAction(
                  icon: const Icon(Icons.more_horiz),
                  badge: '9+',
                  onTap: () {},
                ),
              ],
            ),
          ),
        );

        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow detected at width=$width, textScale=1.3',
        );
      }
      tester.view.reset();
    });
  });
}
