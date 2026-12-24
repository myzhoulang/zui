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
  Locale locale = ZLocaleController.zhCN,
  double width = 375,
  double textScale = 1.0,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: locale,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  group('ZEmptyState', () {
    testWidgets('renders presets with localized defaults (zh & en)',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          ZEmptyState(
            preset: ZEmptyStatePreset.network,
            onActionPressed: () {},
          ),
        ),
      );
      expect(find.text('网络连接异常'), findsOneWidget);
      expect(find.text('重新加载'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          ZEmptyState(
            preset: ZEmptyStatePreset.search,
            onActionPressed: () {},
            actionLabel: 'Clear filters',
          ),
          locale: ZLocaleController.enUS,
        ),
      );
      expect(find.text('No results found'), findsOneWidget);
      expect(find.text('Clear filters'), findsOneWidget);
    });

    testWidgets('triggers primary/secondary CTAs with >= 44px height',
        (tester) async {
      var primary = 0;
      var secondary = 0;
      await tester.pumpWidget(
        _wrap(
          ZEmptyState(
            title: '暂无订单',
            description: '切换筛选条件后再试',
            actionLabel: '去预订',
            onActionPressed: () => primary++,
            secondaryActionLabel: '重置',
            onSecondaryActionPressed: () => secondary++,
          ),
        ),
      );

      final pBtn = find.byKey(ZEmptyState.primaryActionKey);
      final sBtn = find.byKey(ZEmptyState.secondaryActionKey);
      expect(tester.getSize(pBtn).height, greaterThanOrEqualTo(44));
      expect(tester.getSize(sBtn).height, greaterThanOrEqualTo(44));

      await tester.tap(pBtn);
      await tester.tap(sBtn);
      expect(primary, 1);
      expect(secondary, 1);
    });

    testWidgets('renders cleanly across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const ZEmptyState(
              preset: ZEmptyStatePreset.search,
              description: '请调整关键词',
            ),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();

        final iconTheme = tester.widget<IconTheme>(
          find
              .ancestor(
                of: find.byIcon(Icons.search_off_rounded),
                matching: find.byType(IconTheme),
              )
              .first,
        );
        expect(
          iconTheme.data.color,
          tokens.primary,
          reason: 'Theme $name search preset color mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            ZEmptyState(
              preset: ZEmptyStatePreset.error,
              title: '超长空状态标题文案测试窄屏换行与截断保护',
              description: '当前网络波动导致数据加载失败，请稍后重试或切换其他网络环境',
              actionLabel: '重新加载',
              secondaryActionLabel: '返回首页',
              compact: width == 360,
              onActionPressed: () {},
              onSecondaryActionPressed: () {},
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
