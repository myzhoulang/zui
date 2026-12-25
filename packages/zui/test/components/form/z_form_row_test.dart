import 'package:flutter/material.dart';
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
  double textScale = 1.0,
  double width = 375,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: width,
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('ZFormRow', () {
    testWidgets('supports picker/link row, loading, and disabled states',
        (tester) async {
      var taps = 0;

      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZFormRow(
                label: '出发城市',
                placeholder: '请选择城市',
                isLink: true,
                required: true,
                onTap: () => taps++,
              ),
              ZFormRow(
                label: '同步中',
                value: '杭州',
                loading: true,
                onTap: () => taps++,
              ),
              ZFormRow(
                label: '禁用项',
                value: '不可修改',
                disabled: true,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );

      expect(find.text('*'), findsOneWidget);
      final chevronFinder = find.byIcon(Icons.chevron_right_rounded);
      expect(chevronFinder, findsOneWidget);
      expect(tester.widget<Icon>(chevronFinder).size, 20.0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final firstRowSize = tester.getSize(find.byType(ZFormRow).first);
      expect(firstRowSize.height, greaterThanOrEqualTo(48));

      await tester.tap(find.text('出发城市'));
      expect(taps, 1);

      await tester.tap(find.text('同步中'));
      await tester.tap(find.text('禁用项'));
      expect(taps, 1);
    });

    testWidgets('supports editable input, clearable button, and callbacks',
        (tester) async {
      final controller = TextEditingController(text: '差旅拜访');
      addTearDown(controller.dispose);
      String? lastValue;
      var cleared = false;

      await tester.pumpWidget(
        _wrap(
          ZFormRow(
            label: '出差事由',
            controller: controller,
            placeholder: '请输入事由',
            clearable: true,
            onChanged: (v) => lastValue = v,
            onClear: () => cleared = true,
          ),
        ),
      );

      final clearBtn = find.byKey(ZFormRow.clearButtonKey);
      expect(clearBtn, findsOneWidget);
      final clearSize = tester.getSize(clearBtn);
      expect(clearSize.width, greaterThanOrEqualTo(44));
      expect(clearSize.height, greaterThanOrEqualTo(44));

      await tester.tap(clearBtn);
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(lastValue, '');
      expect(cleared, isTrue);
      expect(find.byKey(ZFormRow.clearButtonKey), findsNothing);

      await tester.enterText(find.byType(TextField), '客户汇报');
      await tester.pump();
      expect(lastValue, '客户汇报');
      expect(find.byKey(ZFormRow.clearButtonKey), findsOneWidget);
    });

    testWidgets('supports vertical layout, custom child, error and helper text',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              ZFormRow(
                label: '超标说明',
                layout: ZFormRowLayout.vertical,
                initialValue: '无直达航班',
                maxLines: 3,
                errorText: '说明不少于 10 个字',
              ),
              ZFormRow(
                label: '标签槽位',
                helperText: '支持任意自定义组件',
                showDivider: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZTag(label: '合规', color: ZTagColor.success),
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.text('说明不少于 10 个字'), findsOneWidget);
      expect(find.text('支持任意自定义组件'), findsOneWidget);
      expect(find.text('合规'), findsOneWidget);
    });

    testWidgets('renders cleanly across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const ZFormRow(
              label: '成本中心',
              value: '研发中心',
              loading: true,
              errorText: '校验失败',
            ),
            tokens: tokens,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));

        final spinner = tester.widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        );
        expect(
          spinner.color,
          tokens.primary,
          reason: 'Theme $name spinner should track primary',
        );
        final errorText = tester.widget<Text>(find.text('校验失败'));
        expect(errorText.style?.color, tokens.danger);
      }
    });

    testWidgets(
        'zero overflow at 360/375/430 widths and 1.3x textScaler with long copy',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZFormRow(
                  label: '超长表单项标题名称测试自动换行与省略表现',
                  value: '杭州东站至北京南站高铁二等座商务出行申请记录',
                  required: true,
                  isLink: true,
                  leading: const Icon(Icons.train_outlined),
                  errorText: '当前选择的班次超出差旅标准上限，请补充审批说明后再提交申请',
                  onTap: () {},
                ),
                const ZFormRow(
                  label: '超长备注说明标题',
                  layout: ZFormRowLayout.vertical,
                  initialValue: '这是一段用于测试竖向布局在窄屏和 1.3 倍字体缩放下的长中文内容',
                  maxLines: 3,
                  clearable: true,
                ),
              ],
            ),
            width: width,
            textScale: 1.3,
          ),
        );

        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow detected at width=$width, textScale=1.3',
        );
      }
    });

    testWidgets(
        'clearable input keeps constant height when typing and clearing',
        (tester) async {
      Future<void> verifyStableHeight({
        required String label,
        required ZFormRowLayout layout,
        String? errorText,
        bool showDivider = true,
        double? expectedHeight,
      }) async {
        final ctrl = TextEditingController();
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZFormRow(
              label: label,
              controller: ctrl,
              placeholder: '请输入',
              clearable: true,
              layout: layout,
              errorText: errorText,
              showDivider: showDivider,
            ),
          ),
        );

        final emptyHeight = tester.getSize(find.byType(ZFormRow)).height;
        if (expectedHeight != null) {
          expect(emptyHeight, equals(expectedHeight));
        }

        await tester.enterText(find.byType(TextField), '出差申请');
        await tester.pump();
        final filledHeight = tester.getSize(find.byType(ZFormRow)).height;
        final clearSize = tester.getSize(find.byKey(ZFormRow.clearButtonKey));
        expect(clearSize.width, greaterThanOrEqualTo(44));
        expect(clearSize.height, greaterThanOrEqualTo(44));
        expect(filledHeight, equals(emptyHeight));

        await tester.tap(find.byKey(ZFormRow.clearButtonKey));
        await tester.pump();
        final clearedHeight = tester.getSize(find.byType(ZFormRow)).height;
        expect(clearedHeight, equals(emptyHeight));
      }

      await verifyStableHeight(
        label: '出差事由',
        layout: ZFormRowLayout.horizontal,
        showDivider: false,
        expectedHeight: 48.0,
      );
      await verifyStableHeight(
        label: '出差事由',
        layout: ZFormRowLayout.horizontal,
        showDivider: true,
        expectedHeight: 49.0,
      );
      await verifyStableHeight(
        label: '报销抬头',
        layout: ZFormRowLayout.horizontal,
        errorText: '报销抬头不能为空',
      );
      await verifyStableHeight(
        label: '备注说明',
        layout: ZFormRowLayout.vertical,
      );
    });

    testWidgets('supports inputFormatters, autofillHints, and showWordLimit',
        (tester) async {
      final amountCtrl = TextEditingController();
      final noteCtrl = TextEditingController();
      addTearDown(amountCtrl.dispose);
      addTearDown(noteCtrl.dispose);

      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZFormRow(
                label: '金额',
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofillHints: const [AutofillHints.transactionAmount],
              ),
              ZFormRow(
                label: '备注',
                layout: ZFormRowLayout.vertical,
                controller: noteCtrl,
                maxLines: 3,
                maxLength: 5,
                showWordLimit: true,
                helperText: '请简述行程',
              ),
            ],
          ),
          width: 360,
          textScale: 1.3,
        ),
      );

      expect(tester.takeException(), isNull);

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '12ab34');
      await tester.pump();
      expect(amountCtrl.text, '1234');

      final amountTf = tester.widget<TextField>(fields.first);
      expect(
        amountTf.autofillHints,
        contains(AutofillHints.transactionAmount),
      );

      final tokens = _themes.first.$2;
      final initialCounter =
          tester.widget<Text>(find.byKey(ZFormRow.wordLimitKey));
      expect(initialCounter.data, '0/5');
      expect(initialCounter.style?.color, tokens.formRow.counterColor);

      await tester.enterText(fields.last, '出差去北京');
      await tester.pump();
      final limitCounter =
          tester.widget<Text>(find.byKey(ZFormRow.wordLimitKey));
      expect(limitCounter.data, '5/5');
      expect(limitCounter.style?.color, tokens.formRow.counterLimitColor);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'aligns label, control, clear button, and arrow on the same center dy axis',
        (tester) async {
      for (final textScale in [1.0, 1.3]) {
        for (final hasSubtext in [false, true]) {
          for (final mode in ['display', 'picker', 'text']) {
            final ctrl = TextEditingController(text: '杭州东站');
            final row = switch (mode) {
              'display' => ZFormRow(
                  label: '出发城市',
                  value: '杭州东站',
                  isLink: true,
                  errorText: hasSubtext ? '校验提示文案' : null,
                ),
              'picker' => ZFormRow(
                  label: '出发城市',
                  value: '杭州东站',
                  clearable: true,
                  isLink: true,
                  onClear: () {},
                  errorText: hasSubtext ? '校验提示文案' : null,
                ),
              _ => ZFormRow(
                  label: '出发城市',
                  controller: ctrl,
                  clearable: true,
                  isLink: true,
                  onChanged: (_) {},
                  errorText: hasSubtext ? '校验提示文案' : null,
                ),
            };

            await tester.pumpWidget(
              _wrap(row, width: 360, textScale: textScale),
            );
            await tester.pump();

            final labelDy = tester.getCenter(find.text('出发城市')).dy;
            final controlFinder =
                mode == 'text' ? find.byType(TextField) : find.text('杭州东站');
            final controlDy = tester.getCenter(controlFinder).dy;
            final arrowFinder = find.byIcon(Icons.chevron_right_rounded);
            final arrowDy = tester.getCenter(arrowFinder).dy;
            final clearFinder = find.byKey(ZFormRow.clearButtonKey);

            expect(
              (controlDy - labelDy).abs(),
              lessThan(1.0),
              reason:
                  'control misaligned: scale=$textScale subtext=$hasSubtext mode=$mode',
            );
            expect(
              (arrowDy - labelDy).abs(),
              lessThan(1.0),
              reason:
                  'arrow misaligned: scale=$textScale subtext=$hasSubtext mode=$mode',
            );
            expect(tester.widget<Icon>(arrowFinder).size, 20.0);
            if (clearFinder.evaluate().isNotEmpty) {
              final clearDy = tester.getCenter(clearFinder).dy;
              expect(
                (clearDy - labelDy).abs(),
                lessThan(1.0),
                reason:
                    'clear misaligned: scale=$textScale subtext=$hasSubtext mode=$mode',
              );
            }

            ctrl.dispose();
          }
        }
      }
    });

    testWidgets(
        'horizontal editable ZFormRow keeps focus when errorText toggles without external FocusNode',
        (tester) async {
      final errorNotifier = ValueNotifier<String?>(null);
      addTearDown(errorNotifier.dispose);
      final ctrl = TextEditingController(text: '杭州东站');
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _wrap(
          ValueListenableBuilder<String?>(
            valueListenable: errorNotifier,
            builder: (context, error, _) => ZFormRow(
              label: '出发城市',
              controller: ctrl,
              errorText: error,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      final focusBefore =
          tester.widget<EditableText>(find.byType(EditableText)).focusNode;
      expect(focusBefore.hasFocus, isTrue);

      errorNotifier.value = '请输入有效城市';
      await tester.pump();
      final focusWithError =
          tester.widget<EditableText>(find.byType(EditableText)).focusNode;
      expect(identical(focusWithError, focusBefore), isTrue);
      expect(focusWithError.hasFocus, isTrue);

      errorNotifier.value = null;
      await tester.pump();
      final focusCleared =
          tester.widget<EditableText>(find.byType(EditableText)).focusNode;
      expect(identical(focusCleared, focusBefore), isTrue);
      expect(focusCleared.hasFocus, isTrue);
    });
  });
}
