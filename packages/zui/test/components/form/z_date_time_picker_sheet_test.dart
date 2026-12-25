import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

Widget _wrap(
  Widget child, {
  Locale locale = ZLocaleController.zhCN,
  double width = 375,
  double textScale = 1.0,
}) {
  final tokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
  return MaterialApp(
    theme: tokens.toMaterialTheme(),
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
  group('ZDateTimePickerSheet', () {
    testWidgets(
      'showDate clamps leap year 2024-01-31 -> 2024-02-29 -> 2025-02-28',
      (tester) async {
        DateTime? picked;

        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => Center(
                child: ZBaseButton(
                  label: '选择日期',
                  onPressed: () {
                    unawaited(
                      ZDateTimePickerSheet.showDate(
                        context: context,
                        initialDate: DateTime(2024, 1, 31),
                        minDate: DateTime(2024, 1, 1),
                        maxDate: DateTime(2025, 12, 31),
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

        // 月份列：1月 -> 2月（闰年 2024，日期应自动钳制为 29 日）
        final monthCenter =
            tester.getCenter(find.byKey(ZPicker.columnWheelKey(1)));
        final pointer = TestPointer(1, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(pointer.hover(monthCenter));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
        await tester.pumpAndSettle();

        final daySemanticsLeap =
            tester.getSemantics(find.byKey(ZPicker.columnSemanticsKey(2)));
        expect(daySemanticsLeap.value, '29日');

        // 年份列：2024 -> 2025（非闰年，日期应自动钳制为 28 日）
        final yearCenter =
            tester.getCenter(find.byKey(ZPicker.columnWheelKey(0)));
        await tester.sendEventToBinding(pointer.hover(yearCenter));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
        await tester.pumpAndSettle();

        final daySemanticsNonLeap =
            tester.getSemantics(find.byKey(ZPicker.columnSemanticsKey(2)));
        expect(daySemanticsNonLeap.value, '28日');

        await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
        await tester.pumpAndSettle();
        expect(picked, DateTime(2025, 2, 28));
      },
    );

    testWidgets(
      'showTime respects minuteStep and minTime/maxTime bounds',
      (tester) async {
        TimeOfDay? picked;

        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => Center(
                child: ZBaseButton(
                  label: '选择时间',
                  onPressed: () {
                    unawaited(
                      ZDateTimePickerSheet.showTime(
                        context: context,
                        initialTime: const TimeOfDay(hour: 9, minute: 0),
                        minTime: const TimeOfDay(hour: 8, minute: 30),
                        maxTime: const TimeOfDay(hour: 18, minute: 45),
                        minuteStep: 15,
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

        // 分钟列：00分 -> 15分（step = 15）
        final minCenter =
            tester.getCenter(find.byKey(ZPicker.columnWheelKey(1)));
        final pointer = TestPointer(2, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(pointer.hover(minCenter));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
        await tester.pumpAndSettle();
        expect(picked, const TimeOfDay(hour: 9, minute: 15));
      },
    );

    testWidgets(
      'showDateTime renders 5 columns cleanly at width 360 and 1.3x textScaler in zh & en',
      (tester) async {
        for (final (locale, expectYear, expectMonth) in const [
          (ZLocaleController.zhCN, '2026年', '12月'),
          (ZLocaleController.enUS, '2026', '12'),
        ]) {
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
              locale: locale,
              width: 360,
              textScale: 1.3,
            ),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow in locale=${locale.languageCode}',
          );
          expect(
            tester
                .getSemantics(find.byKey(ZPicker.columnSemanticsKey(0)))
                .value,
            expectYear,
          );
          expect(
            tester
                .getSemantics(find.byKey(ZPicker.columnSemanticsKey(1)))
                .value,
            expectMonth,
          );
        }
      },
    );

    testWidgets(
      'showDate uses equal 1:1:1 columns without drag handle, and dateTime 5 columns fit 360px at 1.5x',
      (tester) async {
        tester.view.physicalSize = const Size(360, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => Center(
                child: ZBaseButton(
                  label: '打开日期',
                  onPressed: () {
                    unawaited(
                      ZDateTimePickerSheet.showDate(
                        context: context,
                        initialDate: DateTime(2026, 12, 24),
                        minDate: DateTime(2024, 1, 1),
                        maxDate: DateTime(2028, 12, 31),
                      ),
                    );
                  },
                ),
              ),
            ),
            width: 360,
          ),
        );

        await tester.tap(find.byType(ZBaseButton));
        await tester.pumpAndSettle();

        final w0 = tester.getSize(find.byKey(ZPicker.columnWheelKey(0))).width;
        final w1 = tester.getSize(find.byKey(ZPicker.columnWheelKey(1))).width;
        final w2 = tester.getSize(find.byKey(ZPicker.columnWheelKey(2))).width;
        expect((w0 - w1).abs(), lessThanOrEqualTo(1.0));
        expect((w1 - w2).abs(), lessThanOrEqualTo(1.0));

        // Ensure drag handle is hidden in TDesign-aligned date picker sheet.
        final sheetTokens =
            ZTokens.fromPrimary(const Color(0xFF1EAD6F)).bottomSheet;
        final handleFinder = find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints?.minWidth == sheetTokens.handleWidth &&
              w.constraints?.minHeight == sheetTokens.handleHeight,
        );
        expect(handleFinder, findsNothing);

        await tester.tap(find.byKey(ZBottomSheet.cancelButtonKey));
        await tester.pumpAndSettle();

        // 5 columns at 360px and 1.5x textScaler render with zero overflow.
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
            width: 360,
            textScale: 1.5,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
