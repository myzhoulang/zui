import 'dart:async';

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

Widget _wrapApp({
  required WidgetBuilder homeBuilder,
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
    builder: (context, child) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: child!,
    ),
    home: Scaffold(body: Builder(builder: homeBuilder)),
  );
}

void main() {
  group('ZDialog', () {
    testWidgets('alert displays message and closes on confirm', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '提示',
              autoInsertSpace: false,
              onPressed: () => ZDialog.alert(
                context: context,
                title: '出票提示',
                message: '已为您自动锁定席位',
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('提示'));
      await tester.pumpAndSettle();

      expect(find.text('出票提示'), findsOneWidget);
      expect(find.byKey(ZDialog.cancelButtonKey), findsNothing);
      final confirmSize = tester.getSize(find.byKey(ZDialog.confirmButtonKey));
      expect(confirmSize.height, greaterThanOrEqualTo(48));

      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('出票提示'), findsNothing);
    });

    testWidgets('confirm returns true/false and supports stacked danger layout',
        (tester) async {
      bool? result;
      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Open',
              onPressed: () async {
                result = await ZDialog.confirm(
                  context: context,
                  title: 'Cancel order',
                  message: 'This action cannot be undone.',
                  danger: true,
                  buttonLayout: ZDialogButtonLayout.stacked,
                  icon: const Icon(Icons.warning_amber_rounded),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.byKey(ZDialog.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('onBeforeConfirm shows loading and blocks premature close',
        (tester) async {
      final completer = Completer<bool>();
      bool? result;
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '提交',
              autoInsertSpace: false,
              onPressed: () async {
                result = await ZDialog.confirm(
                  context: context,
                  title: '确认提交',
                  onBeforeConfirm: () => completer.future,
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZDialog.confirmButtonKey));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(true);
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('确认提交'), findsNothing);
    });

    testWidgets('tracks 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrapApp(
            tokens: tokens,
            homeBuilder: (_) => const ZDialog(
              title: '主题测试',
              message: '正文',
              confirmText: '确认',
            ),
          ),
        );
        await tester.pumpAndSettle();
        final confirm = tester.widget<Text>(find.text('确认'));
        expect(
          confirm.style?.color,
          tokens.dialog.confirmTextColor,
          reason: 'Theme $name confirm text mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrapApp(
            width: width,
            textScale: 1.3,
            homeBuilder: (_) => const ZDialog(
              title: '超长确认弹窗标题用于验证窄屏和字体放大场景',
              message: '当前行程超出企业差标标准，提交后将自动进入二级主管审批流程，请确认是否继续。',
              icon: Icon(Icons.info_outline),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}
