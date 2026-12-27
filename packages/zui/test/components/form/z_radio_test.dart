import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_pressable.dart';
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
  group('ZRadio & ZRadioGroup', () {
    testWidgets('selects single value and blocks disabled option',
        (tester) async {
      String? selected = 'second';
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => ZRadioGroup<String>(
              value: selected,
              direction: Axis.horizontal,
              options: const [
                ZRadioOption(value: 'second', label: '二等座'),
                ZRadioOption(value: 'first', label: '一等座'),
                ZRadioOption(value: 'business', label: '商务座', disabled: true),
              ],
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      );

      final firstSize = tester.getSize(find.byType(ZRadio<String>).first);
      expect(firstSize.width, greaterThanOrEqualTo(44));
      expect(firstSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.text('一等座'));
      await tester.tap(find.text('商务座'));
      await tester.pumpAndSettle();
      expect(selected, 'first');
    });

    testWidgets('tracks 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            ZRadio<String>(
              value: 'a',
              groupValue: 'a',
              label: '已选',
              onChanged: (_) {},
            ),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();
        final dot = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(AnimatedScale),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect(
          (dot.decoration as BoxDecoration).color,
          tokens.primary,
          reason: 'Theme $name radio dot mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            ZRadioGroup<String>(
              value: 'a',
              options: const [
                ZRadioOption(
                  value: 'a',
                  label: '企业公对公月结账户结算（自动开具电子增值税发票）',
                  description: '符合差标免垫付',
                ),
                ZRadioOption(value: 'b', label: '个人垫付后发起报销审批流程'),
              ],
              onChanged: (_) {},
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
      'pressing labeled radio does not scale text via Transform',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZRadio<String>(
              value: 'a',
              groupValue: 'b',
              label: '企业公对公月结账户结算',
              onChanged: (_) {},
            ),
          ),
        );

        final gesture = await tester.startGesture(
          tester.getCenter(find.text('企业公对公月结账户结算')),
        );
        await tester.pump(const Duration(milliseconds: 120));

        expect(
          find.descendant(
            of: find.byType(ZPressable),
            matching: find.ancestor(
              of: find.text('企业公对公月结账户结算'),
              matching: find.byType(Transform),
            ),
          ),
          findsNothing,
        );

        await gesture.up();
        await tester.pumpAndSettle();
      },
    );
  });
}
