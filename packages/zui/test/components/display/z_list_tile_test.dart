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
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('ZListTile', () {
    testWidgets('supports md/lg sizes, slots, tap, loading, and disabled',
        (tester) async {
      var taps = 0;

      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZListTile(
                title: '杭州东 → 北京南',
                subtitle: 'G20 · 二等座',
                value: '¥538',
                leading: const Icon(Icons.train_outlined),
                tag: const ZTag(label: '差规内', color: ZTagColor.success),
                badge: '2',
                isLink: true,
                onTap: () => taps++,
              ),
              ZListTile(
                title: '加载中项',
                size: ZListTileSize.lg,
                loading: true,
                onTap: () => taps++,
              ),
              ZListTile(
                title: '禁用项',
                disabled: true,
                dot: true,
                selected: true,
                showDivider: false,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(ZListTile).first).height,
        greaterThanOrEqualTo(52),
      );
      final chevronFinder = find.byIcon(Icons.chevron_right_rounded);
      expect(chevronFinder, findsOneWidget);
      expect(tester.widget<Icon>(chevronFinder).size, 20.0);
      expect(
        tester.getSize(find.byType(ZListTile).at(1)).height,
        greaterThanOrEqualTo(64),
      );

      await tester.tap(find.text('杭州东 → 北京南'));
      await tester.tap(find.text('加载中项'));
      await tester.tap(find.text('禁用项'));
      expect(taps, 1);
    });

    testWidgets(
        'tracks 3 primaries x light/dark badge and selected title contrast',
        (tester) async {
      double contrastRatio(Color a, Color b) {
        final l1 = a.computeLuminance();
        final l2 = b.computeLuminance();
        final lighter = l1 > l2 ? l1 : l2;
        final darker = l1 > l2 ? l2 : l1;
        return (lighter + 0.05) / (darker + 0.05);
      }

      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                ZListTile(
                  title: '审批消息',
                  badge: '5',
                  selected: true,
                ),
                ZListTile(
                  title: '禁用选中',
                  selected: true,
                  disabled: true,
                  showDivider: false,
                ),
              ],
            ),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();

        final badge = tester.widget<Text>(find.text('5'));
        expect(
          badge.style?.color,
          ZTokens.contrastOn(tokens.danger),
          reason: 'Theme $name badge contrast mismatch',
        );

        final selectedTitle = tester.widget<Text>(find.text('审批消息'));
        final selectedColor = selectedTitle.style!.color!;
        expect(
          selectedColor,
          tokens.listTile.selectedTitleColor,
          reason: 'Theme $name selected title token mismatch',
        );
        expect(
          contrastRatio(selectedColor, tokens.listTile.selectedBg),
          greaterThanOrEqualTo(4.5),
          reason: 'Theme $name selected title contrast too low',
        );

        final disabledTitle = tester.widget<Text>(find.text('禁用选中'));
        expect(
          disabledTitle.style?.color,
          tokens.disabledText,
          reason: 'Theme $name disabled color must override selected',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            ZListTile(
              title: '超长订单列表项主标题名称用于测试窄屏与字体放大',
              subtitle: '副标题说明杭州东站至北京南站高铁出行申请记录',
              value: '¥12,880.00',
              leading: const Icon(Icons.receipt_long_outlined),
              tag: const ZTag(label: '待审批', color: ZTagColor.warning),
              badge: '9+',
              isLink: true,
              onTap: () {},
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
        'uses clean surface background for selected and disabled tiles with 0.5px hairline divider',
        (tester) async {
      final tokens = _themes.first.$2;
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              ZListTile(title: '已选中项', selected: true),
              ZListTile(title: '禁用项', disabled: true, showDivider: false),
            ],
          ),
          tokens: tokens,
        ),
      );
      await tester.pumpAndSettle();

      final selectedTitle = tester.widget<Text>(find.text('已选中项'));
      expect(selectedTitle.style?.color, tokens.listTile.selectedTitleColor);
      expect(selectedTitle.style?.fontWeight, FontWeight.w600);

      final disabledTitle = tester.widget<Text>(find.text('禁用项'));
      expect(disabledTitle.style?.color, tokens.disabledText);

      final tileColors = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .map((b) => b.color)
          .toList();
      expect(tileColors, isNot(contains(tokens.primarySoft)));
      expect(tileColors, isNot(contains(tokens.disabledBg)));
      expect(tokens.listTile.dividerHeight, 0.5);
    });
  });
}
