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
  group('ZSearchBar', () {
    testWidgets('supports live input, clearable, submit, and action button',
        (tester) async {
      final ctrl = TextEditingController(text: '杭州东');
      addTearDown(ctrl.dispose);
      String? lastChanged;
      String? lastSubmitted;
      var cleared = false;
      var actionTapped = false;

      await tester.pumpWidget(
        _wrap(
          ZSearchBar(
            controller: ctrl,
            actionText: '搜索',
            onChanged: (v) => lastChanged = v,
            onSubmitted: (v) => lastSubmitted = v,
            onClear: () => cleared = true,
            onActionTap: () => actionTapped = true,
          ),
        ),
      );

      final clearSize = tester.getSize(find.byKey(ZSearchBar.clearButtonKey));
      expect(clearSize.width, greaterThanOrEqualTo(44));
      expect(clearSize.height, greaterThanOrEqualTo(44));

      final actionSize = tester.getSize(find.byKey(ZSearchBar.actionButtonKey));
      expect(actionSize.width, greaterThanOrEqualTo(44));
      expect(actionSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byKey(ZSearchBar.actionButtonKey));
      expect(actionTapped, isTrue);

      await tester.tap(find.byKey(ZSearchBar.clearButtonKey));
      await tester.pump();
      expect(ctrl.text, isEmpty);
      expect(lastChanged, '');
      expect(cleared, isTrue);

      await tester.enterText(find.byType(TextField), '北京南');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(lastSubmitted, '北京南');
    });

    testWidgets('supports readOnly trigger mode and >= 44x44 touch target',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          ZSearchBar(
            readOnly: true,
            placeholder: '搜索目的地',
            onTap: () => tapped = true,
          ),
        ),
      );

      final triggerSize = tester.getSize(find.byKey(ZSearchBar.triggerKey));
      expect(triggerSize.height, greaterThanOrEqualTo(44));
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.byKey(ZSearchBar.triggerKey));
      expect(tapped, isTrue);
    });

    testWidgets('supports showCancelOnFocus, l10n, loading, and disabled',
        (tester) async {
      var cancelled = false;
      await tester.pumpWidget(
        _wrap(
          ZSearchBar(
            showCancelOnFocus: true,
            onCancel: () => cancelled = true,
          ),
          locale: ZLocaleController.enUS,
        ),
      );

      expect(find.text('Search...'), findsOneWidget);
      expect(find.byKey(ZSearchBar.cancelButtonKey), findsNothing);

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.text('Cancel'), findsOneWidget);
      final cancelSize = tester.getSize(find.byKey(ZSearchBar.cancelButtonKey));
      expect(cancelSize.width, greaterThanOrEqualTo(44));
      expect(cancelSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byKey(ZSearchBar.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(cancelled, isTrue);

      await tester.pumpWidget(
        _wrap(
          const ZSearchBar(
            loading: true,
            disabled: true,
            shape: ZSearchBarShape.rounded,
            surface: ZSearchBarSurface.elevated,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('tracks 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const ZSearchBar(
              actionText: '搜索',
              loading: true,
            ),
            tokens: tokens,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));

        final actionText = tester.widget<Text>(find.text('搜索'));
        expect(
          actionText.style?.color,
          tokens.primary,
          reason: 'Theme $name action text mismatch',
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
            ZSearchBar(
              leading: const Icon(Icons.location_on_outlined),
              initialValue: '杭州西湖文化广场南门出发至萧山国际机场T4航站楼',
              clearable: true,
              actionText: '搜索',
              showCancel: true,
              onChanged: (_) {},
              onCancel: () {},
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
        'clearable search bar keeps constant height when typing and clearing',
        (tester) async {
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _wrap(
          ZSearchBar(
            controller: ctrl,
            placeholder: '搜索车站',
            clearable: true,
          ),
        ),
      );

      final emptyHeight = tester.getSize(find.byType(ZSearchBar)).height;

      await tester.enterText(find.byType(TextField), '杭州东');
      await tester.pump();
      final filledHeight = tester.getSize(find.byType(ZSearchBar)).height;
      final clearSize = tester.getSize(find.byKey(ZSearchBar.clearButtonKey));
      expect(clearSize.width, greaterThanOrEqualTo(44));
      expect(clearSize.height, greaterThanOrEqualTo(44));
      expect(filledHeight, equals(emptyHeight));

      await tester.tap(find.byKey(ZSearchBar.clearButtonKey));
      await tester.pump();
      final clearedHeight = tester.getSize(find.byType(ZSearchBar)).height;
      expect(clearedHeight, equals(emptyHeight));
    });
  });
}
