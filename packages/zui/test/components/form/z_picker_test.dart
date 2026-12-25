import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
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
  group('ZPicker', () {
    testWidgets(
      'renders cleanly across 6 themes at width 360 and 1.5x textScaler with dynamic itemExtent',
      (tester) async {
        for (final (name, tokens) in _themes) {
          await tester.pumpWidget(
            _wrap(
              const Center(
                child: ZPicker<String>(
                  columns: [
                    ZPickerColumn<String>(
                      options: [
                        ZPickerOption(value: 'eco', label: '二等座标准票'),
                        ZPickerOption(value: 'first', label: '一等座舒适票'),
                        ZPickerOption(value: 'biz', label: '商务座尊享票'),
                      ],
                    ),
                  ],
                ),
              ),
              tokens: tokens,
              width: 360,
              textScale: 1.5,
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));

          expect(tester.takeException(), isNull, reason: 'Failed on $name');
          final wheel = tester.widget<ListWheelScrollView>(
            find.byKey(ZPicker.columnWheelKey(0)),
          );
          expect(wheel.itemExtent, greaterThanOrEqualTo(66.0));
        }
      },
    );

    testWidgets(
      'supports keyboard arrows/Home/End skipping disabled items, semantics increase/decrease, and mouse wheel',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        var lastIndices = <int>[0];

        await tester.pumpWidget(
          _wrap(
            Center(
              child: ZPicker<String>(
                focusNodes: [focusNode],
                onChanged: (next) => lastIndices = next,
                columns: const [
                  ZPickerColumn<String>(
                    options: [
                      ZPickerOption(value: 'a', label: '选项 A'),
                      ZPickerOption(
                        value: 'b',
                        label: '选项 B（禁用）',
                        disabled: true,
                      ),
                      ZPickerOption(value: 'c', label: '选项 C'),
                      ZPickerOption(value: 'd', label: '选项 D'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // 键盘方向键：跳过禁用的索引 1 -> 直接到索引 2
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(lastIndices, [2]);

        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        expect(lastIndices, [3]);

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pumpAndSettle();
        expect(lastIndices, [0]);

        // 无障碍 Semantics increase / decrease（自动跳过禁用项）
        final semanticsHandle = tester.ensureSemantics();
        try {
          final node =
              tester.getSemantics(find.byKey(ZPicker.columnSemanticsKey(0)));
          expect(node.value, '选项 A');
          expect(node.increasedValue, '选项 C');

          node.owner!.performAction(node.id, SemanticsAction.increase);
          await tester.pumpAndSettle();
          expect(lastIndices, [2]);

          final updated =
              tester.getSemantics(find.byKey(ZPicker.columnSemanticsKey(0)));
          expect(updated.value, '选项 C');
          expect(updated.decreasedValue, '选项 A');

          updated.owner!.performAction(updated.id, SemanticsAction.decrease);
          await tester.pumpAndSettle();
          expect(lastIndices, [0]);
        } finally {
          semanticsHandle.dispose();
        }

        // Web / 桌面鼠标滚轮单步切换（无双重跳格）
        final center = tester.getCenter(find.byKey(ZPicker.columnWheelKey(0)));
        final pointer = TestPointer(1, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(pointer.hover(center));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
        await tester.pumpAndSettle();
        expect(lastIndices, [2]);
      },
    );

    testWidgets(
      'uses full-width hairline divider indicator with focus ring and multi-stop fade masks',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        final tokens = _themes.first.$2;

        await tester.pumpWidget(
          _wrap(
            Center(
              child: ZPicker<String>(
                focusNodes: [focusNode],
                columns: const [
                  ZPickerColumn<String>(
                    options: [
                      ZPickerOption(value: 'a', label: '二等座'),
                      ZPickerOption(value: 'b', label: '一等座'),
                      ZPickerOption(value: 'c', label: '商务座'),
                    ],
                  ),
                ],
              ),
            ),
            tokens: tokens,
          ),
        );
        await tester.pump();

        final indicatorUnfocused = tester.widget<AnimatedContainer>(
          find.byKey(ZPicker.indicatorKey),
        );
        final decUnfocused = indicatorUnfocused.decoration! as BoxDecoration;
        expect(decUnfocused.color, Colors.transparent);
        expect(
          decUnfocused.border,
          Border.symmetric(
            horizontal: BorderSide(
              color: tokens.picker.indicatorBorderColor,
              width: 0.5,
            ),
          ),
        );
        expect(decUnfocused.borderRadius, isNull);
        expect(decUnfocused.boxShadow, isNull);

        focusNode.requestFocus();
        await tester.pumpAndSettle();
        final indicatorFocused = tester.widget<AnimatedContainer>(
          find.byKey(ZPicker.indicatorKey),
        );
        final decFocused = indicatorFocused.decoration! as BoxDecoration;
        expect(decFocused.boxShadow, isNotNull);
        expect(decFocused.boxShadow!.first.color, tokens.picker.focusRingColor);

        for (final key in [ZPicker.topFadeMaskKey, ZPicker.bottomFadeMaskKey]) {
          final box = tester.widget<DecoratedBox>(find.byKey(key));
          final dec = box.decoration as BoxDecoration;
          final gradient = dec.gradient! as LinearGradient;
          expect(gradient.stops, isNotNull);
          expect(gradient.stops!.length, greaterThanOrEqualTo(4));
          expect(gradient.colors.first.a, greaterThanOrEqualTo(0.99));
          expect(gradient.colors.last.a, closeTo(0.0, 0.001));
        }
      },
    );

    testWidgets(
      '5-column ZDateTimePickerSheet renders cleanly across 6 themes at 360px and 1.5x textScaler',
      (tester) async {
        tester.view.physicalSize = const Size(360, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        for (final (name, tokens) in _themes) {
          await tester.pumpWidget(
            _wrap(
              Center(
                child: ZDateTimePickerSheet(
                  mode: ZDateTimePickerMode.dateTime,
                  initialDateTime: DateTime(2026, 12, 24, 14, 30),
                  minDate: DateTime(2025, 1, 1),
                  maxDate: DateTime(2028, 12, 31, 23, 59),
                  minuteStep: 15,
                ),
              ),
              tokens: tokens,
              width: 360,
              textScale: 1.5,
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));

          expect(tester.takeException(), isNull, reason: 'Failed on $name');
          final wheel = tester.widget<ListWheelScrollView>(
            find.byKey(ZPicker.columnWheelKey(0)),
          );
          expect(wheel.itemExtent, greaterThanOrEqualTo(66.0));
        }
      },
    );
  });

  group('ZPickerSheet', () {
    testWidgets(
        'showSingle returns selected value on confirm and null on cancel',
        (tester) async {
      String? picked;
      final focusNodes = [FocusNode()];
      addTearDown(focusNodes.first.dispose);

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Center(
              child: ZBaseButton(
                label: '打开单列',
                onPressed: () {
                  unawaited(
                    ZPickerSheet.showSingle<String>(
                      context: context,
                      title: '选择席别',
                      initialValue: 'first',
                      options: const [
                        ZPickerOption(value: 'eco', label: '二等座'),
                        ZPickerOption(value: 'first', label: '一等座'),
                        ZPickerOption(
                          value: 'vip',
                          label: '特等座（暂不可选）',
                          disabled: true,
                        ),
                        ZPickerOption(value: 'biz', label: '商务座'),
                      ],
                    ).then((v) => picked = v),
                  );
                },
              ),
            ),
          ),
        ),
      );

      // 确认返回 initialValue
      await tester.tap(find.byType(ZBaseButton));
      await tester.pumpAndSettle();
      expect(find.text('选择席别'), findsOneWidget);
      await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(picked, 'first');

      // 取消返回 null
      picked = 'sentinel';
      await tester.tap(find.byType(ZBaseButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZBottomSheet.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(picked, isNull);
    });

    testWidgets('showMulti returns values from all columns', (tester) async {
      List<String>? picked;

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Center(
              child: ZBaseButton(
                label: '打开多列',
                onPressed: () {
                  unawaited(
                    ZPickerSheet.showMulti<String>(
                      context: context,
                      title: '选择日期与时段',
                      initialIndices: const [1, 0],
                      columns: const [
                        ZPickerColumn<String>(
                          options: [
                            ZPickerOption(value: 'mon', label: '周一'),
                            ZPickerOption(value: 'tue', label: '周二'),
                          ],
                        ),
                        ZPickerColumn<String>(
                          options: [
                            ZPickerOption(value: 'am', label: '上午'),
                            ZPickerOption(value: 'pm', label: '下午'),
                          ],
                        ),
                      ],
                    ).then((v) => picked = v),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ZBaseButton));
      await tester.pumpAndSettle();

      // 将第二列从「上午」滚到「下午」
      final col1Center =
          tester.getCenter(find.byKey(ZPicker.columnWheelKey(1)));
      final pointer = TestPointer(2, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(col1Center));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(picked, ['tue', 'pm']);
    });

    testWidgets('showCascade resets downstream columns when parent changes',
        (tester) async {
      List<String>? picked;

      const options = <ZPickerOption<String>>[
        ZPickerOption<String>(
          value: 'rd',
          label: '研发中心',
          children: [
            ZPickerOption<String>(value: 'arch', label: '架构组'),
            ZPickerOption<String>(value: 'mobile', label: '客户端组'),
          ],
        ),
        ZPickerOption<String>(
          value: 'sales',
          label: '销售中心',
          children: [
            ZPickerOption<String>(value: 'east', label: '华东大区'),
            ZPickerOption<String>(value: 'south', label: '华南大区'),
          ],
        ),
      ];

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Center(
              child: ZBaseButton(
                label: '打开级联',
                onPressed: () {
                  unawaited(
                    ZPickerSheet.showCascade<String>(
                      context: context,
                      title: '选择部门',
                      options: options,
                      initialValues: const ['rd', 'mobile'],
                    ).then((v) => picked = v),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ZBaseButton));
      await tester.pumpAndSettle();

      // 切换第一列：研发中心 -> 销售中心，第二列应自动重置为「华东大区」
      final col0Center =
          tester.getCenter(find.byKey(ZPicker.columnWheelKey(0)));
      final pointer = TestPointer(3, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(col0Center));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(picked, ['sales', 'east']);
    });
  });
}
