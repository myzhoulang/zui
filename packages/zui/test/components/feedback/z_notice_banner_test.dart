import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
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
  bool disableAnimations = false,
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
        disableAnimations: disableAnimations,
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('ZNoticeBanner', () {
    testWidgets('renders all tones and modes cleanly', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Column(
              children: [
                for (final tone in ZNoticeBannerTone.values)
                  ZNoticeBanner(
                    text: '提示文案-${tone.name}',
                    tone: tone,
                    rounded: true,
                  ),
                const ZNoticeBanner(
                  text: '单行截断超长提示文本用于检查省略号表现与边距',
                  mode: ZNoticeBannerMode.singleLine,
                  isLink: true,
                ),
                const ZNoticeBanner(
                  text: '这是一条用于跑马灯模式的超长滚动提示消息公告文本内容',
                  mode: ZNoticeBannerMode.marquee,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('提示文案-warning'), findsOneWidget);
      expect(find.text('提示文案-danger'), findsOneWidget);
    });

    testWidgets('handles action, close, and tap with >= 44x44 touch targets',
        (tester) async {
      var bannerTaps = 0;
      var actionTaps = 0;
      var closeTaps = 0;

      await tester.pumpWidget(
        _wrap(
          ZNoticeBanner(
            text: '受天气影响，部分班次可能延误',
            actionText: '查看详情',
            closable: true,
            onTap: () => bannerTaps++,
            onActionTap: () => actionTaps++,
            onClose: () => closeTaps++,
          ),
        ),
      );

      final actionSize =
          tester.getSize(find.byKey(ZNoticeBanner.actionButtonKey));
      final closeSize =
          tester.getSize(find.byKey(ZNoticeBanner.closeButtonKey));
      expect(actionSize.width, greaterThanOrEqualTo(44));
      expect(actionSize.height, greaterThanOrEqualTo(44));
      expect(closeSize.width, greaterThanOrEqualTo(44));
      expect(closeSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byKey(ZNoticeBanner.actionButtonKey));
      await tester.tap(find.byKey(ZNoticeBanner.closeButtonKey));
      await tester.tap(find.text('受天气影响，部分班次可能延误'));
      expect(actionTaps, 1);
      expect(closeTaps, 1);
      expect(bannerTaps, 1);
    });

    testWidgets('maintains readable contrast across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const ZNoticeBanner(
              text: '主色通知',
              tone: ZNoticeBannerTone.info,
            ),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();

        final text = tester.widget<Text>(find.text('主色通知'));
        expect(
          text.style?.color,
          tokens.noticeBanner.infoFg,
          reason: 'Theme $name info banner contrast mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            ZNoticeBanner(
              text: '超长商旅预警横幅提示文案测试窄屏与字体放大自动换行零溢出表现',
              actionText: '详情',
              closable: true,
              rounded: true,
              onActionTap: () {},
              onClose: () {},
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow at width=$width',
        );
      }
    });

    testWidgets('marquee stays idle when short text fits in viewport',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 390,
            child: ZNoticeBanner(
              text: '短提示',
              mode: ZNoticeBannerMode.marquee,
            ),
          ),
          width: 390,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      final scrollView = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(ZNoticeBanner),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(scrollView.controller?.position.maxScrollExtent, 0);
      expect(scrollView.controller?.offset, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets(
        'marquee scrolls overflowing text inside a dedicated RepaintBoundary',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 220,
            child: ZNoticeBanner(
              text: '这是一条用于跑马灯模式的超长滚动提示消息公告文本内容用于验证溢出滚动与重绘隔离',
              mode: ZNoticeBannerMode.marquee,
              actionText: '详情',
              closable: true,
            ),
          ),
          width: 390,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);

      await tester.pump(const Duration(milliseconds: 500));

      final marqueeScrollFinder = find.descendant(
        of: find.byType(ZNoticeBanner),
        matching: find.byType(SingleChildScrollView),
      );
      final scrollView =
          tester.widget<SingleChildScrollView>(marqueeScrollFinder);
      expect(
        scrollView.controller?.position.maxScrollExtent,
        greaterThan(0),
      );
      expect(scrollView.controller?.offset, greaterThan(0));

      final repaintBoundaryFinder = find.descendant(
        of: find.byType(ZNoticeBanner),
        matching: find.ancestor(
          of: marqueeScrollFinder,
          matching: find.byType(RepaintBoundary),
        ),
      );
      expect(repaintBoundaryFinder, findsOneWidget);
    });

    testWidgets(
        'marquee starts and stops on short-to-long and long-to-short text updates',
        (tester) async {
      const shortText = '短提示';
      const longText = '这是一条用于跑马灯模式的超长滚动提示消息公告文本内容用于验证动态文案切换';
      final textNotifier = ValueNotifier<String>(shortText);
      addTearDown(textNotifier.dispose);

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 240,
            child: ValueListenableBuilder<String>(
              valueListenable: textNotifier,
              builder: (context, text, _) => ZNoticeBanner(
                text: text,
                mode: ZNoticeBannerMode.marquee,
              ),
            ),
          ),
          width: 390,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);

      textNotifier.value = longText;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 500));

      final scrollView = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(ZNoticeBanner),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);
      expect(scrollView.controller?.offset, greaterThan(0));

      textNotifier.value = shortText;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(scrollView.controller?.position.maxScrollExtent, 0);
      expect(scrollView.controller?.offset, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets('marquee starts and stops on viewport resize', (tester) async {
      const text = '这是一条用于测试视口宽度变化时跑马灯自动启停的提示文案';
      final widthNotifier = ValueNotifier<double>(600);
      addTearDown(widthNotifier.dispose);

      await tester.pumpWidget(
        _wrap(
          ValueListenableBuilder<double>(
            valueListenable: widthNotifier,
            builder: (context, bannerWidth, _) => SizedBox(
              width: bannerWidth,
              child: const ZNoticeBanner(
                text: text,
                mode: ZNoticeBannerMode.marquee,
              ),
            ),
          ),
          width: 600,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);

      widthNotifier.value = 180;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 500));

      final scrollView = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(ZNoticeBanner),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);
      expect(scrollView.controller?.offset, greaterThan(0));

      widthNotifier.value = 600;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(scrollView.controller?.position.maxScrollExtent, 0);
      expect(scrollView.controller?.offset, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets('switching away from marquee mode stops ticker cleanly',
        (tester) async {
      final modeNotifier =
          ValueNotifier<ZNoticeBannerMode>(ZNoticeBannerMode.marquee);
      addTearDown(modeNotifier.dispose);

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 180,
            child: ValueListenableBuilder<ZNoticeBannerMode>(
              valueListenable: modeNotifier,
              builder: (context, mode, _) => ZNoticeBanner(
                text: '这是一条用于跑马灯模式的超长滚动提示消息公告文本内容',
                mode: mode,
              ),
            ),
          ),
          width: 390,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);

      modeNotifier.value = ZNoticeBannerMode.singleLine;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets(
        'marquee stays stationary with zero tickers when disableAnimations is true',
        (tester) async {
      final disableAnimationsNotifier = ValueNotifier<bool>(true);
      addTearDown(disableAnimationsNotifier.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: disableAnimationsNotifier,
          builder: (context, disableAnimations, _) => _wrap(
            const SizedBox(
              width: 220,
              child: ZNoticeBanner(
                text: '这是一条用于验证减少动态效果时跑马灯保持静止的超长通知公告文案内容',
                mode: ZNoticeBannerMode.marquee,
              ),
            ),
            width: 390,
            disableAnimations: disableAnimations,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 500));

      final scrollFinder = find.descendant(
        of: find.byType(ZNoticeBanner),
        matching: find.byType(SingleChildScrollView),
      );
      final scrollView = tester.widget<SingleChildScrollView>(scrollFinder);
      expect(
        scrollView.controller?.position.maxScrollExtent,
        greaterThan(0),
      );
      expect(scrollView.controller?.offset, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);

      // Disabling reduced motion resumes marquee scrolling.
      disableAnimationsNotifier.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 600));
      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);
      expect(scrollView.controller?.offset, greaterThan(0));

      // Re-enabling reduced motion stops tickers and resets offset to 0.
      disableAnimationsNotifier.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      expect(scrollView.controller?.offset, 0);
    });

    testWidgets(
        'marquee ping-pong loop dwells at ends and reverses smoothly without snapping to zero',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 220,
            child: ZNoticeBanner(
              text: '这是一条用于验证跑马灯往返平滑滚动与两端停顿且无回弹跳变的超长公告文案内容',
              mode: ZNoticeBannerMode.marquee,
            ),
          ),
          width: 390,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      final scrollView = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(ZNoticeBanner),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      final controller = scrollView.controller!;
      final maxExtent = controller.position.maxScrollExtent;
      expect(maxExtent, greaterThan(0));

      // Dwell near start during initial 200ms.
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.offset, 0);

      // Sample across a full 20s forward + reverse cycle in 250ms steps.
      var prevOffset = controller.offset;
      var maxSingleStepDelta = 0.0;
      double? offsetAtEndTurnaround;
      double? offsetMidReverse;
      double? offsetAtCycleEnd;

      for (var step = 1; step <= 80; step++) {
        await tester.pump(const Duration(milliseconds: 250));
        final elapsedMs = 200 + step * 250;
        final current = controller.offset;
        final delta = (current - prevOffset).abs();
        if (delta > maxSingleStepDelta) {
          maxSingleStepDelta = delta;
        }
        prevOffset = current;

        if (elapsedMs == 10200) {
          offsetAtEndTurnaround = current;
        } else if (elapsedMs == 15200) {
          offsetMidReverse = current;
        } else if (elapsedMs == 19950) {
          offsetAtCycleEnd = current;
        }
      }

      // At 10.2s (just past the 10s turnaround), offset must dwell at maxExtent (no snap to 0).
      expect(offsetAtEndTurnaround, isNotNull);
      expect(offsetAtEndTurnaround!, closeTo(maxExtent, 0.5));

      // Midway through reverse pass, offset is smoothly decreasing between 0 and maxExtent.
      expect(offsetMidReverse, isNotNull);
      expect(offsetMidReverse!, greaterThan(maxExtent * 0.25));
      expect(offsetMidReverse, lessThan(maxExtent * 0.75));

      // At end of reverse pass, offset dwells back at 0.
      expect(offsetAtCycleEnd, isNotNull);
      expect(offsetAtCycleEnd!, closeTo(0, 0.5));

      // No abrupt snap-back jump at any point during the cycle.
      expect(maxSingleStepDelta, lessThan(maxExtent * 0.15));
    });
  });
}
