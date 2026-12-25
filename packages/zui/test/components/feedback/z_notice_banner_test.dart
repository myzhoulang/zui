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
        'marquee duplicates overflowing text with ExcludeSemantics and wraps seamlessly',
        (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        const text = '这是一条用于验证无缝循环与无障碍语义去重的超长跑马灯提示公告文案';
        await tester.pumpWidget(
          _wrap(
            const SizedBox(
              width: 200,
              child: ZNoticeBanner(
                text: text,
                mode: ZNoticeBannerMode.marquee,
              ),
            ),
            width: 390,
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        final scrollFinder = find.descendant(
          of: find.byType(ZNoticeBanner),
          matching: find.byType(SingleChildScrollView),
        );
        final textFinders = find.descendant(
          of: scrollFinder,
          matching: find.text(text),
        );
        expect(textFinders, findsNWidgets(2));

        final excludedCopy = find.descendant(
          of: find.descendant(
            of: scrollFinder,
            matching: find.byType(ExcludeSemantics),
          ),
          matching: find.text(text),
        );
        expect(excludedCopy, findsOneWidget);

        // Screen readers should only see the announcement once.
        expect(find.bySemanticsLabel(text), findsOneWidget);

        final scrollView = tester.widget<SingleChildScrollView>(scrollFinder);
        final controller = scrollView.controller!;
        final maxExtent = controller.position.maxScrollExtent;
        expect(maxExtent, greaterThan(0));

        await tester.pump(const Duration(milliseconds: 500));
        final offset1 = controller.offset;
        expect(offset1, greaterThan(0));

        await tester.pump(const Duration(milliseconds: 500));
        final offset2 = controller.offset;
        expect(offset2, greaterThan(offset1));

        // Advance well past one loop duration to confirm seamless wrap without error.
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        expect(tester.takeException(), isNull);
        expect(controller.offset, greaterThanOrEqualTo(0));
        expect(controller.offset, lessThanOrEqualTo(maxExtent));
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets(
        'marquee scrolls at a constant pixel-per-second velocity across message lengths',
        (tester) async {
      const mediumText = '这是一条中等长度的溢出错峰出行公告提示信息内容';
      const veryLongText =
          '这是一条非常非常长的商旅出行预警与公告提示信息内容，用来验证不同文案长度下跑马灯保持恒定的每秒像素滚动速度';

      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 180,
            child: ZNoticeBanner(
              text: mediumText,
              mode: ZNoticeBannerMode.marquee,
            ),
          ),
          width: 390,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final mediumOffset = tester
          .widget<SingleChildScrollView>(
            find.descendant(
              of: find.byType(ZNoticeBanner),
              matching: find.byType(SingleChildScrollView),
            ),
          )
          .controller!
          .offset;

      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 180,
            child: ZNoticeBanner(
              key: ValueKey<String>('long_banner'),
              text: veryLongText,
              mode: ZNoticeBannerMode.marquee,
            ),
          ),
          width: 390,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final longOffset = tester
          .widget<SingleChildScrollView>(
            find.descendant(
              of: find.byType(ZNoticeBanner),
              matching: find.byType(SingleChildScrollView),
            ),
          )
          .controller!
          .offset;

      expect(mediumOffset, greaterThan(15));
      expect(longOffset, greaterThan(15));
      expect((mediumOffset - longOffset).abs(), lessThan(2.0));
    });

    testWidgets(
        'marquee stops scrolling and displays readable static text when disableAnimations is true',
        (tester) async {
      const text = '这是一条在减弱动效模式下应当静止完整展示的超长商旅公告提示文案内容';
      final reducedNotifier = ValueNotifier<bool>(true);
      addTearDown(reducedNotifier.dispose);

      Widget buildBanner() {
        return ValueListenableBuilder<bool>(
          valueListenable: reducedNotifier,
          builder: (context, reduced, _) => _wrap(
            const SizedBox(
              width: 200,
              child: ZNoticeBanner(
                text: text,
                mode: ZNoticeBannerMode.marquee,
              ),
            ),
            width: 390,
            disableAnimations: reduced,
          ),
        );
      }

      await tester.pumpWidget(buildBanner());
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      expect(find.text(text), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ZNoticeBanner),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );

      // Turning reduced motion off resumes marquee scrolling.
      reducedNotifier.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(SchedulerBinding.instance.transientCallbackCount, 1);
      expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);

      // Turning reduced motion back on stops and disposes the ticker cleanly.
      reducedNotifier.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets(
        'maintains compact height, >=44x44 touch targets, and scaled link chevron',
        (tester) async {
      // No button single line: 36..40px
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 360,
            child: ZNoticeBanner(
              text: '单行通知文案',
              isLink: true,
            ),
          ),
          width: 360,
        ),
      );
      await tester.pump();
      final noBtnHeight = tester.getSize(find.byType(ZNoticeBanner)).height;
      expect(noBtnHeight, inInclusiveRange(36.0, 40.0));
      final chevronFinder = find.byIcon(Icons.chevron_right_rounded);
      expect(chevronFinder, findsOneWidget);
      expect(tester.widget<Icon>(chevronFinder).size, 18.0);

      // Single line with action + close buttons: <=44.5px with >=44x44 targets
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: ZNoticeBanner(
              text: '单行通知文案',
              actionText: '详情',
              closable: true,
              onActionTap: () {},
              onClose: () {},
            ),
          ),
          width: 360,
        ),
      );
      await tester.pump();
      final btnHeight = tester.getSize(find.byType(ZNoticeBanner)).height;
      expect(btnHeight, lessThanOrEqualTo(44.5));
      final actionSize =
          tester.getSize(find.byKey(ZNoticeBanner.actionButtonKey));
      final closeSize =
          tester.getSize(find.byKey(ZNoticeBanner.closeButtonKey));
      expect(actionSize.width, greaterThanOrEqualTo(44.0));
      expect(actionSize.height, greaterThanOrEqualTo(44.0));
      expect(closeSize.width, greaterThanOrEqualTo(44.0));
      expect(closeSize.height, greaterThanOrEqualTo(44.0));

      // Two-line wrap: grows cleanly beyond 44px without overflow
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: ZNoticeBanner(
              text: '这是一条比较长的通知文案用于测试双行换行时的上下留白与零溢出效果',
              actionText: '详情',
              closable: true,
              onActionTap: () {},
              onClose: () {},
            ),
          ),
          width: 360,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(ZNoticeBanner)).height,
        greaterThan(44.0),
      );

      // 1.3x textScaler: no overflow and touch targets stay >= 44x44
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: ZNoticeBanner(
              text: '单行通知',
              actionText: '详情',
              closable: true,
              onActionTap: () {},
              onClose: () {},
            ),
          ),
          width: 360,
          textScale: 1.3,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final scaledAction =
          tester.getSize(find.byKey(ZNoticeBanner.actionButtonKey));
      final scaledClose =
          tester.getSize(find.byKey(ZNoticeBanner.closeButtonKey));
      expect(scaledAction.width, greaterThanOrEqualTo(44.0));
      expect(scaledAction.height, greaterThanOrEqualTo(44.0));
      expect(scaledClose.width, greaterThanOrEqualTo(44.0));
      expect(scaledClose.height, greaterThanOrEqualTo(44.0));
    });
  });
}
