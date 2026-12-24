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
  required Widget bottomBar,
  ZTokens? tokens,
  double width = 375,
  double textScale = 1.0,
  EdgeInsets viewPadding = EdgeInsets.zero,
  EdgeInsets viewInsets = EdgeInsets.zero,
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
        padding: viewPadding,
        viewPadding: viewPadding,
        viewInsets: viewInsets,
      ),
      child: child!,
    ),
    home: Scaffold(
      body: const SizedBox.expand(),
      bottomNavigationBar: bottomBar,
    ),
  );
}

void main() {
  group('ZBottomBar', () {
    testWidgets('supports dual CTAs, loading, and disabled blocking',
        (tester) async {
      var primaryTaps = 0;
      var secondaryTaps = 0;

      await tester.pumpWidget(
        _wrap(
          bottomBar: ZBottomBar(
            secondaryLabel: '暂存',
            onSecondaryPressed: () => secondaryTaps++,
            primaryLabel: '提交',
            onPrimaryPressed: () => primaryTaps++,
          ),
        ),
      );

      final barHeight = tester.getSize(find.byType(ZBottomBar)).height;
      expect(barHeight, greaterThanOrEqualTo(56));

      await tester.tap(find.byKey(ZBottomBar.secondaryButtonKey));
      await tester.tap(find.byKey(ZBottomBar.primaryButtonKey));
      expect(secondaryTaps, 1);
      expect(primaryTaps, 1);

      await tester.pumpWidget(
        _wrap(
          bottomBar: ZBottomBar(
            secondaryLabel: '暂存',
            secondaryDisabled: true,
            onSecondaryPressed: () => secondaryTaps++,
            primaryLabel: '提交',
            primaryLoading: true,
            onPrimaryPressed: () => primaryTaps++,
          ),
        ),
      );
      await tester.tap(find.byKey(ZBottomBar.secondaryButtonKey));
      await tester.tap(find.byKey(ZBottomBar.primaryButtonKey));
      expect(secondaryTaps, 1);
      expect(primaryTaps, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
        'supports icon actions, price summary tap, tip strip, and >= 44x44 targets',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var iconTaps = 0;
      var priceTaps = 0;

      await tester.pumpWidget(
        _wrap(
          bottomBar: ZBottomBar(
            tipText: '差规内行程免审批',
            iconActions: [
              ZBottomBarIconAction(
                icon: const Icon(Icons.headset_mic_outlined),
                label: '客服',
                badge: '1',
                onTap: () => iconTaps++,
              ),
              ZBottomBarIconAction(
                icon: const Icon(Icons.star_border),
                label: '收藏',
                dot: true,
                disabled: true,
                onTap: () => iconTaps++,
              ),
            ],
            price: '538',
            priceLabel: '预估',
            priceSuffix: '含税费',
            onPriceTap: () => priceTaps++,
            primaryLabel: '立即预订',
            onPrimaryPressed: () {},
          ),
        ),
      );

      expect(find.text('差规内行程免审批'), findsOneWidget);
      expect(find.text('538'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      final priceSize = tester.getSize(find.byKey(ZBottomBar.priceAreaKey));
      expect(priceSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.text('客服'));
      await tester.tap(find.text('收藏'));
      await tester.tap(find.byKey(ZBottomBar.priceAreaKey));
      expect(iconTaps, 1);
      expect(priceTaps, 1);
    });

    testWidgets('applies safeArea when keyboard closed and omits when open',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          viewPadding: const EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.zero,
          bottomBar: ZBottomBar(
            primaryLabel: '确认',
            onPrimaryPressed: () {},
          ),
        ),
      );
      final closedBottom =
          tester.getBottomRight(find.byKey(ZBottomBar.primaryButtonKey)).dy;
      expect(812 - closedBottom, greaterThanOrEqualTo(34));

      await tester.pumpWidget(
        _wrap(
          viewPadding: const EdgeInsets.only(bottom: 34),
          viewInsets: const EdgeInsets.only(bottom: 300),
          bottomBar: ZBottomBar(
            primaryLabel: '确认',
            onPrimaryPressed: () {},
          ),
        ),
      );
      final openBottom =
          tester.getBottomRight(find.byKey(ZBottomBar.primaryButtonKey)).dy;
      expect(812 - openBottom, lessThan(20));
    });

    testWidgets('respects 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            tokens: tokens,
            bottomBar: ZBottomBar(
              iconActions: const [
                ZBottomBarIconAction(
                  icon: Icon(Icons.support_agent),
                  label: '客服',
                  badge: '2',
                ),
              ],
              primaryLabel: '提交',
              onPrimaryPressed: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final badgeText = tester.widget<Text>(find.text('2'));
        expect(
          badgeText.style?.color,
          ZTokens.contrastOn(tokens.danger),
          reason: 'Theme $name badge contrast mismatch',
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
            viewPadding: const EdgeInsets.only(bottom: 34),
            bottomBar: ZBottomBar(
              tipText: '提示：超长商旅差标合规提示说明文案自动换行',
              iconActions: [
                ZBottomBarIconAction(
                  icon: const Icon(Icons.headset_mic_outlined),
                  label: '客服',
                  onTap: () {},
                ),
              ],
              price: '12,880',
              priceLabel: '合计预估',
              priceSuffix: '含机建燃油税费说明',
              onPriceTap: () {},
              primaryLabel: '提交订单',
              onPrimaryPressed: () {},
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
