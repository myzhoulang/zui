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
  final minDate = DateTime(2026, 12, 1);
  final maxDate = DateTime(2026, 12, 31);

  group('ZCalendarSheet', () {
    testWidgets(
        'showSingle picks date, respects disabled predicate, returns value',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      DateTime? picked;
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: '选日期',
              onPressed: () async {
                picked = await ZCalendarSheet.showSingle(
                  context: context,
                  minDate: minDate,
                  maxDate: maxDate,
                  selectableDayPredicate: (d) => d.day != 5,
                  dayLabels: {DateTime(2026, 12, 10): '低价'},
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('选日期'));
      await tester.pumpAndSettle();

      expect(find.text('低价'), findsOneWidget);
      // Day 5 is disabled and should not enable confirm.
      await tester
          .tap(find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 12, 5))));
      await tester.pump();
      await tester.tap(find.byKey(ZCalendarSheet.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(picked, isNull);
      expect(find.byType(ZCalendarSheet), findsOneWidget);

      await tester
          .tap(find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 12, 10))));
      await tester.pump();
      await tester.tap(find.byKey(ZCalendarSheet.confirmButtonKey));
      await tester.pumpAndSettle();
      expect(picked, DateTime(2026, 12, 10));
    });

    testWidgets(
        'showRange selects range, resets on earlier tap, honors maxRangeDays',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      ZCalendarRange? picked;
      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          homeBuilder: (context) => Center(
            child: ZBaseButton(
              label: 'Pick Range',
              onPressed: () async {
                picked = await ZCalendarSheet.showRange(
                  context: context,
                  minDate: minDate,
                  maxDate: maxDate,
                  maxRangeDays: 5,
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pick Range'));
      await tester.pumpAndSettle();

      expect(find.text('Sun'), findsOneWidget);
      await tester
          .tap(find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 12, 10))));
      await tester.pump();
      // Tapping earlier date resets start.
      await tester
          .tap(find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 12, 8))));
      await tester.pump();
      // Day 20 exceeds maxRangeDays=5 from Dec 8 -> ignored.
      await tester
          .tap(find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 12, 20))));
      await tester.pump();
      await tester
          .tap(find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 12, 11))));
      await tester.pump();
      await tester.tap(find.byKey(ZCalendarSheet.confirmButtonKey));
      await tester.pumpAndSettle();

      expect(
        picked,
        ZCalendarRange(
          start: DateTime(2026, 12, 8),
          end: DateTime(2026, 12, 11),
        ),
      );
      expect(picked!.nights, 3);
    });

    testWidgets('cross-week range applies rounded outer caps on row edges',
        (tester) async {
      final radius = Radius.circular(_themes.first.$2.calendarSheet.radius);
      await tester.pumpWidget(
        _wrapApp(
          homeBuilder: (_) => ZCalendarSheet(
            mode: ZCalendarSelectionMode.range,
            minDate: minDate,
            maxDate: maxDate,
            initialRange: ZCalendarRange(
              start: DateTime(2026, 12, 26),
              end: DateTime(2026, 12, 29),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      BoxDecoration decorationFor(DateTime day) {
        final boxes = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byKey(ZCalendarSheet.dayKey(day)),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((widget) => widget.decoration)
            .whereType<BoxDecoration>();
        return boxes.first;
      }

      // 2026-12-26 is Saturday (row end & range start): rounded on all corners.
      expect(
        decorationFor(DateTime(2026, 12, 26)).borderRadius,
        BorderRadius.all(radius),
      );
      // 2026-12-27 is Sunday (row start & in-range): rounded on left only.
      expect(
        decorationFor(DateTime(2026, 12, 27)).borderRadius,
        BorderRadius.horizontal(left: radius),
      );
      // 2026-12-28 is Monday (middle in-range): square corners.
      expect(
        decorationFor(DateTime(2026, 12, 28)).borderRadius,
        BorderRadius.zero,
      );
      // 2026-12-29 is Tuesday (range end): rounded on right only.
      expect(
        decorationFor(DateTime(2026, 12, 29)).borderRadius,
        BorderRadius.horizontal(right: radius),
      );
    });

    testWidgets('uses contrastOn foreground across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrapApp(
            tokens: tokens,
            homeBuilder: (_) => ZCalendarSheet(
              minDate: minDate,
              maxDate: maxDate,
              initialDate: DateTime(2026, 12, 15),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final selectedText = tester.widget<Text>(find.text('15'));
        expect(
          selectedText.style?.color,
          ZTokens.contrastOn(tokens.primary),
          reason: 'Theme $name selected day contrast mismatch',
        );
      }
    });

    testWidgets(
        'day cells >= 44x44 and zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        tester.view.physicalSize = Size(width, 812);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          _wrapApp(
            width: width,
            textScale: 1.3,
            homeBuilder: (_) => ZCalendarSheet(
              mode: ZCalendarSelectionMode.range,
              minDate: minDate,
              maxDate: maxDate,
              initialRange: ZCalendarRange(
                start: DateTime(2026, 12, 8),
                end: DateTime(2026, 12, 12),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final cellSize = tester.getSize(
          find.byKey(ZCalendarSheet.dayKey(DateTime(2026, 12, 8))),
        );
        expect(
          cellSize.width,
          greaterThanOrEqualTo(44),
          reason: 'Cell width too small at width=$width',
        );
        expect(
          cellSize.height,
          greaterThanOrEqualTo(44),
          reason: 'Cell height too small at width=$width',
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow at width=$width',
        );
      }
      tester.view.reset();
    });
  });
}
