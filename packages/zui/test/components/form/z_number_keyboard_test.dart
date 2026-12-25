import 'dart:async';
import 'dart:math' as math;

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
    home: Scaffold(body: child),
  );
}

void main() {
  group('ZNumberKeyboard', () {
    testWidgets(
      'renders standard and actionSidebar layouts cleanly across 6 themes at width 360 and 1.3x textScaler',
      (tester) async {
        for (final (name, tokens) in _themes) {
          for (final layout in ZNumberKeyboardLayout.values) {
            await tester.pumpWidget(
              _wrap(
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ZNumberKeyboard(
                    layout: layout,
                    title: '安全数字键盘',
                    leading: const Icon(Icons.shield_outlined),
                    extraKey: '.',
                    confirmText: '确认支付',
                  ),
                ),
                tokens: tokens,
                width: 360,
                textScale: 1.3,
              ),
            );
            await tester.pump(const Duration(milliseconds: 350));

            expect(
              tester.takeException(),
              isNull,
              reason: 'Failed on $name ($layout)',
            );

            for (var d = 0; d <= 9; d++) {
              final size =
                  tester.getSize(find.byKey(ZNumberKeyboard.digitKey('$d')));
              expect(size.width, greaterThanOrEqualTo(44));
              expect(size.height, greaterThanOrEqualTo(44));
            }
            final delSize =
                tester.getSize(find.byKey(ZNumberKeyboard.deleteKey));
            expect(delSize.width, greaterThanOrEqualTo(44));
            expect(delSize.height, greaterThanOrEqualTo(44));
            if (layout == ZNumberKeyboardLayout.actionSidebar) {
              final confirmSize =
                  tester.getSize(find.byKey(ZNumberKeyboard.confirmKey));
              expect(confirmSize.width, greaterThanOrEqualTo(44));
              expect(confirmSize.height, greaterThanOrEqualTo(44));
            }
          }
        }
      },
    );

    testWidgets(
      'supports digit, extraKey, delete, close, and confirm callbacks (including disabled & loading)',
      (tester) async {
        final inputs = <String>[];
        var deletes = 0;
        var confirms = 0;
        var closes = 0;

        await tester.pumpWidget(
          _wrap(
            ZNumberKeyboard(
              layout: ZNumberKeyboardLayout.actionSidebar,
              extraKey: 'X',
              title: '身份证键盘',
              onInput: inputs.add,
              onDelete: () => deletes++,
              onConfirm: () => confirms++,
              onClose: () => closes++,
            ),
          ),
        );

        await tester.tap(find.byKey(ZNumberKeyboard.digitKey('1')));
        await tester.tap(find.byKey(ZNumberKeyboard.digitKey('9')));
        await tester.tap(find.byKey(ZNumberKeyboard.extraKeyWidgetKey));
        await tester.tap(find.byKey(ZNumberKeyboard.deleteKey));
        await tester.tap(find.byKey(ZNumberKeyboard.confirmKey));
        await tester.tap(find.byKey(ZNumberKeyboard.closeKey));
        await tester.pump();

        expect(inputs, ['1', '9', 'X']);
        expect(deletes, 1);
        expect(confirms, 1);
        expect(closes, 1);

        // confirmDisabled 阻止点击
        await tester.pumpWidget(
          _wrap(
            ZNumberKeyboard(
              layout: ZNumberKeyboardLayout.actionSidebar,
              confirmDisabled: true,
              onConfirm: () => confirms++,
            ),
          ),
        );
        await tester.tap(find.byKey(ZNumberKeyboard.confirmKey));
        await tester.pump();
        expect(confirms, 1);

        // confirmLoading 显示进度圈并阻止点击
        await tester.pumpWidget(
          _wrap(
            ZNumberKeyboard(
              layout: ZNumberKeyboardLayout.actionSidebar,
              confirmLoading: true,
              onConfirm: () => confirms++,
            ),
          ),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(find.byKey(ZNumberKeyboard.confirmKey));
        await tester.pump();
        expect(confirms, 1);
      },
    );

    testWidgets(
      'randomOrder shuffles 0..9 using injected Random seed while keeping all digits',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZNumberKeyboard(
              randomOrder: true,
              random: math.Random(42),
            ),
          ),
        );

        final orderedPositions = <String, Offset>{};
        for (var d = 0; d <= 9; d++) {
          final key = ZNumberKeyboard.digitKey('$d');
          expect(find.byKey(key), findsOneWidget);
          orderedPositions['$d'] = tester.getTopLeft(find.byKey(key));
        }

        // 与标准顺序 1,2,3,4,5,6,7,8,9,0 比较，至少首格不会保持全部一致
        final pos1 = orderedPositions['1']!;
        final pos2 = orderedPositions['2']!;
        final pos3 = orderedPositions['3']!;
        final isStillDefaultTopRow = pos1.dy == pos2.dy &&
            pos2.dy == pos3.dy &&
            pos1.dx < pos2.dx &&
            pos2.dx < pos3.dx;
        expect(isStillDefaultTopRow, isFalse);
      },
    );

    testWidgets('controller binding enforces maxLength and handles delete',
        (tester) async {
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _wrap(
          ZNumberKeyboard(
            controller: ctrl,
            maxLength: 3,
            extraKey: '.',
          ),
        ),
      );

      await tester.tap(find.byKey(ZNumberKeyboard.digitKey('5')));
      await tester.tap(find.byKey(ZNumberKeyboard.extraKeyWidgetKey));
      await tester.tap(find.byKey(ZNumberKeyboard.digitKey('8')));
      await tester.tap(find.byKey(ZNumberKeyboard.digitKey('9')));
      await tester.pump();
      expect(ctrl.text, '5.8');

      await tester.tap(find.byKey(ZNumberKeyboard.deleteKey));
      await tester.pump();
      expect(ctrl.text, '5.');
    });

    testWidgets('ZNumberKeyboard.show opens modal keyboard and closes cleanly',
        (tester) async {
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Center(
              child: ZBaseButton(
                label: '打开安全键盘',
                onPressed: () {
                  unawaited(
                    ZNumberKeyboard.show(
                      context: context,
                      controller: ctrl,
                      maxLength: 6,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ZBaseButton));
      await tester.pumpAndSettle();
      expect(find.text('安全数字键盘'), findsOneWidget);

      await tester.tap(find.byKey(ZNumberKeyboard.digitKey('7')));
      await tester.tap(find.byKey(ZNumberKeyboard.digitKey('3')));
      await tester.pump();
      expect(ctrl.text, '73');

      await tester.tap(find.byKey(ZNumberKeyboard.closeKey));
      await tester.pumpAndSettle();
      expect(find.text('安全数字键盘'), findsNothing);
    });
  });
}
