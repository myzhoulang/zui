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
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('ZLoadMore', () {
    testWidgets('renders all 4 statuses with localized defaults and callbacks',
        (tester) async {
      var loadTaps = 0;
      var retryTaps = 0;

      await tester.pumpWidget(
        _wrap(
          ZLoadMore(
            status: ZLoadMoreStatus.idle,
            onLoadMore: () => loadTaps++,
          ),
        ),
      );
      expect(find.text('上拉加载更多'), findsOneWidget);
      expect(
        tester.getSize(find.byType(ZLoadMore)).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.byType(ZLoadMore));
      expect(loadTaps, 1);

      await tester.pumpWidget(
        _wrap(
          ZLoadMore(
            status: ZLoadMoreStatus.error,
            onRetry: () => retryTaps++,
          ),
          locale: ZLocaleController.enUS,
        ),
      );
      expect(find.text('Failed to load, tap to retry'), findsOneWidget);
      await tester.tap(find.byType(ZLoadMore));
      expect(retryTaps, 1);

      await tester.pumpWidget(
        _wrap(const ZLoadMore(status: ZLoadMoreStatus.loading)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpWidget(
        _wrap(const ZLoadMore(status: ZLoadMoreStatus.noMore)),
      );
      expect(find.text('没有更多了'), findsOneWidget);
    });

    testWidgets('tracks 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            ZLoadMore(
              status: ZLoadMoreStatus.idle,
              onLoadMore: () {},
            ),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();
        final text = tester.widget<Text>(find.text('上拉加载更多'));
        expect(
          text.style?.color,
          tokens.primary,
          reason: 'Theme $name loadMore action color mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            const ZLoadMore(
              status: ZLoadMoreStatus.noMore,
              noMoreText: '已为您展示全部符合条件的企业协议差旅车次记录',
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}
