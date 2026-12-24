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

Widget _wrap(
  Widget child, {
  ZTokens? tokens,
  double width = 375,
  double textScale = 1.0,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('ZNoticeBanner', () {
    testWidgets('renders all tones and modes cleanly', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Column(
              children: [
                for (final tone in ZNoticeBannerTone.values)
                  ZNoticeBanner(
                    text: '提示文案-${tone.name}',
                    tone: tone,
                    rounded: true,
                  ),
                const ZNoticeBanner(
                  text: '单行截断超长提示文本用于检查省略号表现与边距',
                  mode: ZNoticeBannerMode.singleLine,
                  isLink: true,
                ),
                const ZNoticeBanner(
                  text: '这是一条用于跑马灯模式的超长滚动提示消息公告文本内容',
                  mode: ZNoticeBannerMode.marquee,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('提示文案-warning'), findsOneWidget);
      expect(find.text('提示文案-danger'), findsOneWidget);
    });

    testWidgets('handles action, close, and tap with >= 44x44 touch targets',
        (tester) async {
      var bannerTaps = 0;
      var actionTaps = 0;
      var closeTaps = 0;

      await tester.pumpWidget(
        _wrap(
          ZNoticeBanner(
            text: '受天气影响，部分班次可能延误',
            actionText: '查看详情',
            closable: true,
            onTap: () => bannerTaps++,
            onActionTap: () => actionTaps++,
            onClose: () => closeTaps++,
          ),
        ),
      );

      final actionSize =
          tester.getSize(find.byKey(ZNoticeBanner.actionButtonKey));
      final closeSize =
          tester.getSize(find.byKey(ZNoticeBanner.closeButtonKey));
      expect(actionSize.width, greaterThanOrEqualTo(44));
      expect(actionSize.height, greaterThanOrEqualTo(44));
      expect(closeSize.width, greaterThanOrEqualTo(44));
      expect(closeSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byKey(ZNoticeBanner.actionButtonKey));
      await tester.tap(find.byKey(ZNoticeBanner.closeButtonKey));
      await tester.tap(find.text('受天气影响，部分班次可能延误'));
      expect(actionTaps, 1);
      expect(closeTaps, 1);
      expect(bannerTaps, 1);
    });

    testWidgets('maintains readable contrast across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const ZNoticeBanner(
              text: '主色通知',
              tone: ZNoticeBannerTone.info,
            ),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();

        final text = tester.widget<Text>(find.text('主色通知'));
        expect(
          text.style?.color,
          tokens.noticeBanner.infoFg,
          reason: 'Theme $name info banner contrast mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            ZNoticeBanner(
              text: '超长商旅预警横幅提示文案测试窄屏与字体放大自动换行零溢出表现',
              actionText: '详情',
              closable: true,
              rounded: true,
              onActionTap: () {},
              onClose: () {},
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow at width=$width',
        );
      }
    });
  });
}
