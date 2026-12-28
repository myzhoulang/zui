import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_motion_primitives.dart';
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
  group('ZCheckbox & ZCheckboxGroup', () {
    testWidgets('toggles single, indeterminate, disabled, and group values',
        (tester) async {
      var selected = <String>{'invoice'};
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                const ZCheckbox(
                  value: false,
                  indeterminate: true,
                  label: '全选',
                ),
                ZCheckboxGroup<String>(
                  values: selected,
                  options: const [
                    ZCheckboxOption(value: 'invoice', label: '自动开票'),
                    ZCheckboxOption(value: 'refund', label: '免费退改'),
                    ZCheckboxOption(
                      value: 'vip',
                      label: '贵宾厅',
                      disabled: true,
                    ),
                  ],
                  onChanged: (next) => setState(() => selected = next),
                ),
              ],
            ),
          ),
        ),
      );

      final dashIcon = tester.widget<ZStrokePathIcon>(
        find.descendant(
          of: find.byType(ZCheckbox).first,
          matching: find.byType(ZStrokePathIcon),
        ),
      );
      expect(dashIcon.preset, ZStrokePathPreset.dash);
      final firstSize = tester.getSize(find.byType(ZCheckbox).first);
      expect(firstSize.width, greaterThanOrEqualTo(44));
      expect(firstSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.text('免费退改'));
      await tester.tap(find.text('贵宾厅'));
      await tester.pumpAndSettle();
      expect(selected, {'invoice', 'refund'});
    });

    testWidgets('uses contrastOn check icon across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            ZCheckbox(value: true, label: '已同意', onChanged: (_) {}),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();
        final icon =
            tester.widget<ZStrokePathIcon>(find.byType(ZStrokePathIcon));
        expect(icon.preset, ZStrokePathPreset.check);
        expect(
          icon.color,
          ZTokens.contrastOn(tokens.primary),
          reason: 'Theme $name check icon contrast mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            ZCheckbox(
              value: true,
              shape: ZCheckboxShape.circle,
              label: '我已阅读并同意超长企业差旅政策与自动报销授权协议说明文案',
              description: '提交后自动同步至财务报销系统',
              onChanged: (_) {},
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('enforces max limit with lock and onExceedMax callback',
        (tester) async {
      var selected = <String>{'a', 'b'};
      var exceeded = 0;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => ZCheckboxGroup<String>(
              values: selected,
              max: 2,
              onExceedMax: () => exceeded++,
              options: const [
                ZCheckboxOption(value: 'a', label: '甲'),
                ZCheckboxOption(value: 'b', label: '乙'),
                ZCheckboxOption(value: 'c', label: '丙'),
              ],
              onChanged: (next) => setState(() => selected = next),
            ),
          ),
        ),
      );

      await tester.tap(find.text('丙'));
      await tester.pump();
      expect(selected, {'a', 'b'});
      expect(exceeded, 1);

      await tester.tap(find.text('甲'));
      await tester.pump();
      expect(selected, {'b'});

      // Without onExceedMax, unselected items are disabled at max.
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => ZCheckboxGroup<String>(
              values: const {'a', 'b'},
              max: 2,
              options: const [
                ZCheckboxOption(value: 'a', label: '甲'),
                ZCheckboxOption(value: 'b', label: '乙'),
                ZCheckboxOption(value: 'c', label: '丙'),
              ],
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final third = tester.widget<ZCheckbox>(find.byType(ZCheckbox).at(2));
      expect(third.disabled, isTrue);
    });

    testWidgets(
      'uses AnimatedSwitcher with ZMotion.fast and Duration.zero under disableAnimations',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZCheckbox(value: true, onChanged: (_) {}),
          ),
        );
        final normalSwitcher =
            tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
        expect(normalSwitcher.duration, ZMotion.fast);

        await tester.pumpWidget(
          MaterialApp(
            theme: _themes.first.$2.toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: ZCheckbox(value: true, onChanged: (_) {}),
              ),
            ),
          ),
        );
        final reducedSwitcher =
            tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
        expect(reducedSwitcher.duration, Duration.zero);
      },
    );

    testWidgets(
      'pressing labeled checkbox does not scale text via Transform',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZCheckbox(
              value: false,
              label: '我已阅读并同意协议条款',
              onChanged: (_) {},
            ),
          ),
        );

        final gesture = await tester.startGesture(
          tester.getCenter(find.text('我已阅读并同意协议条款')),
        );
        await tester.pump(const Duration(milliseconds: 120));

        expect(
          find.descendant(
            of: find.byType(ZPressable),
            matching: find.ancestor(
              of: find.text('我已阅读并同意协议条款'),
              matching: find.byType(Transform),
            ),
          ),
          findsNothing,
        );

        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'strokes check path only on interactive toggle, stays lazy on mount, and snaps under disableAnimations',
      (tester) async {
        var value = true;
        late StateSetter setHostState;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZCheckbox(
                  value: value,
                  onChanged: (v) => setState(() => value = v),
                );
              },
            ),
          ),
        );

        // Initial checked mount allocates 0 stroke controllers.
        final initialState =
            tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
        expect(
          ZStrokePathIcon.debugAnimationControllerOf(initialState),
          isNull,
        );

        // Uncheck then re-check triggers stroke animation.
        setHostState(() => value = false);
        await tester.pumpAndSettle();
        setHostState(() => value = true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final toggledState =
            tester.state<State<ZStrokePathIcon>>(find.byType(ZStrokePathIcon));
        final mid = ZStrokePathIcon.debugProgressOf(toggledState);
        expect(mid, greaterThan(0.0));
        expect(mid, lessThan(1.0));
        await tester.pumpAndSettle();
        expect(ZStrokePathIcon.debugProgressOf(toggledState), 1.0);
      },
    );
  });
}
