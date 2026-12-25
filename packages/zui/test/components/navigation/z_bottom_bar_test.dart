import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

class _BuildCounter extends StatelessWidget {
  const _BuildCounter({
    required this.onBuild,
    required this.child,
  });

  final VoidCallback onBuild;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return child;
  }
}

Widget _wrapDynamicMediaQuery({
  required ValueNotifier<MediaQueryData> mediaQueryNotifier,
  required Widget bottomBar,
  ZTokens? tokens,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, child) => ValueListenableBuilder<MediaQueryData>(
      valueListenable: mediaQueryNotifier,
      child: child,
      builder: (context, data, cachedChild) => MediaQuery(
        data: data,
        child: cachedChild!,
      ),
    ),
    home: Scaffold(
      body: const SizedBox.expand(),
      bottomNavigationBar: bottomBar,
    ),
  );
}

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

    testWidgets(
        'does not rebuild ZBottomBar or content on 30-step viewInsets animation '
        'or unrelated MediaQuery changes', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var leadingBuilds = 0;
      var trailingBuilds = 0;
      var tipBuilds = 0;
      var iconBuilds = 0;

      final mqNotifier = ValueNotifier<MediaQueryData>(
        const MediaQueryData(
          size: Size(375, 812),
          padding: EdgeInsets.only(bottom: 34),
          viewPadding: EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.zero,
        ),
      );
      addTearDown(mqNotifier.dispose);

      await tester.pumpWidget(
        _wrapDynamicMediaQuery(
          mediaQueryNotifier: mqNotifier,
          bottomBar: ZBottomBar(
            tip: _BuildCounter(
              onBuild: () => tipBuilds++,
              child: const SizedBox(height: 20),
            ),
            iconActions: [
              ZBottomBarIconAction(
                icon: _BuildCounter(
                  onBuild: () => iconBuilds++,
                  child: const Icon(Icons.headset_mic_outlined),
                ),
                label: '客服',
                onTap: () {},
              ),
            ],
            leading: _BuildCounter(
              onBuild: () => leadingBuilds++,
              child: const SizedBox(width: 60, height: 24),
            ),
            trailing: _BuildCounter(
              onBuild: () => trailingBuilds++,
              child: const SizedBox(width: 80, height: 36),
            ),
          ),
        ),
      );

      expect(leadingBuilds, 1);
      expect(trailingBuilds, 1);
      expect(tipBuilds, 1);
      expect(iconBuilds, 1);

      var zBottomBarRebuilds = 0;
      var iconTileRebuilds = 0;
      final previousCallback = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (Element e, bool builtOnce) {
        if (e.widget is ZBottomBar) zBottomBarRebuilds++;
        if (e.widget.runtimeType.toString() == '_ZBottomBarIconTile') {
          iconTileRebuilds++;
        }
        previousCallback?.call(e, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previousCallback);

      // Verify initial safe-area bottom padding is applied (34px).
      final closedBottom = tester
          .getBottomRight(find.byWidgetPredicate((w) => w is ZBottomBar))
          .dy;
      final closedTrailingBottom =
          tester.getBottomRight(find.byType(_BuildCounter).last).dy;
      expect(closedBottom - closedTrailingBottom, greaterThanOrEqualTo(34));

      // Animate viewInsets.bottom across 30 steps from 0 to 300.
      for (var step = 1; step <= 30; step++) {
        mqNotifier.value = mqNotifier.value.copyWith(
          viewInsets: EdgeInsets.only(bottom: step * 10.0),
        );
        await tester.pump();
      }

      // Verify safe-area bottom padding collapsed when keyboard opened.
      final openTrailingBottom =
          tester.getBottomRight(find.byType(_BuildCounter).last).dy;
      expect(openTrailingBottom, greaterThan(closedTrailingBottom));

      // Mutate unrelated MediaQueryData fields.
      mqNotifier.value = mqNotifier.value.copyWith(
        devicePixelRatio: 2.0,
        alwaysUse24HourFormat: true,
        disableAnimations: true,
        accessibleNavigation: true,
        padding: const EdgeInsets.only(top: 44, bottom: 12),
      );
      await tester.pump();

      expect(zBottomBarRebuilds, 0);
      expect(iconTileRebuilds, 0);
      expect(leadingBuilds, 1);
      expect(trailingBuilds, 1);
      expect(tipBuilds, 1);
      expect(iconBuilds, 1);
    });

    testWidgets(
        'skips MediaQuery lookups when useSafeArea is false and works without '
        'ancestor MediaQuery', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tokens = _themes.first.$2;
      var primaryBuilds = 0;

      // Render without any ancestor MediaQuery.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Theme(
            data: tokens.toMaterialTheme(),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ZBottomBar(
                useSafeArea: false,
                leading: _BuildCounter(
                  onBuild: () => primaryBuilds++,
                  child: const SizedBox(width: 40, height: 24),
                ),
                trailing: const SizedBox(width: 60, height: 32),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(primaryBuilds, 1);

      // Also verify zero rebuilds and zero safe-area padding when MediaQuery updates.
      final mqNotifier = ValueNotifier<MediaQueryData>(
        const MediaQueryData(
          size: Size(375, 812),
          padding: EdgeInsets.only(bottom: 34),
          viewPadding: EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.zero,
        ),
      );
      addTearDown(mqNotifier.dispose);

      await tester.pumpWidget(
        _wrapDynamicMediaQuery(
          mediaQueryNotifier: mqNotifier,
          bottomBar: ZBottomBar(
            useSafeArea: false,
            primaryLabel: '提交',
            onPrimaryPressed: () {},
          ),
        ),
      );

      final initialBottom =
          tester.getBottomRight(find.byKey(ZBottomBar.primaryButtonKey)).dy;
      expect(812 - initialBottom, lessThan(20));

      var zBottomBarRebuilds = 0;
      var zBaseButtonRebuilds = 0;
      final previousCallback = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (Element e, bool builtOnce) {
        if (e.widget is ZBottomBar) zBottomBarRebuilds++;
        if (e.widget is ZBaseButton) zBaseButtonRebuilds++;
        previousCallback?.call(e, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previousCallback);

      for (var step = 1; step <= 10; step++) {
        mqNotifier.value = mqNotifier.value.copyWith(
          viewInsets: EdgeInsets.only(bottom: step * 30.0),
          viewPadding: EdgeInsets.only(bottom: 34.0 + step),
        );
        await tester.pump();
      }

      expect(zBottomBarRebuilds, 0);
      expect(zBaseButtonRebuilds, 0);
    });

    testWidgets(
        'benchmark: 30-frame keyboard transition keeps content rebuilds at zero',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mqNotifier = ValueNotifier<MediaQueryData>(
        const MediaQueryData(
          size: Size(375, 812),
          padding: EdgeInsets.only(bottom: 34),
          viewPadding: EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.zero,
        ),
      );
      addTearDown(mqNotifier.dispose);

      await tester.pumpWidget(
        _wrapDynamicMediaQuery(
          mediaQueryNotifier: mqNotifier,
          bottomBar: ZBottomBar(
            tipText: '差规内行程免审批',
            iconActions: [
              ZBottomBarIconAction(
                icon: const Icon(Icons.headset_mic_outlined),
                label: '客服',
                badge: '1',
                onTap: () {},
              ),
            ],
            price: '538',
            priceLabel: '预估',
            priceSuffix: '含税费',
            onPriceTap: () {},
            secondaryLabel: '暂存',
            onSecondaryPressed: () {},
            primaryLabel: '立即预订',
            onPrimaryPressed: () {},
          ),
        ),
      );

      var zBottomBarRebuilds = 0;
      var zBaseButtonRebuilds = 0;
      var iconTileRebuilds = 0;
      var priceAreaRebuilds = 0;
      final previousCallback = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (Element e, bool builtOnce) {
        if (e.widget is ZBottomBar) zBottomBarRebuilds++;
        if (e.widget is ZBaseButton) zBaseButtonRebuilds++;
        if (e.widget.runtimeType.toString() == '_ZBottomBarIconTile') {
          iconTileRebuilds++;
        }
        if (e.widget.key == ZBottomBar.priceAreaKey) priceAreaRebuilds++;
        previousCallback?.call(e, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previousCallback);

      final sw = Stopwatch()..start();
      for (var step = 1; step <= 30; step++) {
        mqNotifier.value = mqNotifier.value.copyWith(
          viewInsets: EdgeInsets.only(bottom: step * 10.0),
        );
        await tester.pump();
      }
      sw.stop();

      // ignore: avoid_print
      print(
        'ZBottomBar 30-frame keyboard benchmark: '
        'totalPumpTime=${sw.elapsedMilliseconds}ms, '
        'ZBottomBarRebuilds=$zBottomBarRebuilds, '
        'ZBaseButtonRebuilds=$zBaseButtonRebuilds, '
        'iconTileRebuilds=$iconTileRebuilds, '
        'priceAreaRebuilds=$priceAreaRebuilds',
      );

      expect(zBottomBarRebuilds, 0);
      expect(zBaseButtonRebuilds, 0);
      expect(iconTileRebuilds, 0);
      expect(priceAreaRebuilds, 0);
    });
  });
}
