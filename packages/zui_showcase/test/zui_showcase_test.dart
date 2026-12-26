import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

Widget _wrapApp({
  required Widget child,
  Locale locale = ZLocaleController.zhCN,
  bool scrollable = true,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
    home: Scaffold(
      body: scrollable
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(ZSpacing.s4),
              child: child,
            )
          : child,
    ),
  );
}

void main() {
  group('ZShowcaseCatalog', () {
    test('replaces internal jargon and assigns travelBookingFlow once', () {
      final allEntries = ZShowcaseCatalog.componentGroups
          .expand((group) => group.entries)
          .toList();

      expect(
        allEntries.any((e) => e.labelEn.contains('1A + 2B')),
        isFalse,
      );
      expect(
        allEntries.any((e) => e.labelEn == 'Travel Page Skeleton'),
        isTrue,
      );
      expect(
        allEntries
            .where((e) => e.route == ZShowcaseCatalog.travelBookingFlow)
            .length,
        1,
      );
    });
  });

  group('ZButtonShowcase', () {
    testWidgets('provides visible tap feedback and timed async loading',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          child: const ZButtonShowcase(
            asyncDuration: Duration(milliseconds: 200),
            showToastOnTap: false,
          ),
        ),
      );
      await tester.pump();

      expect(
        find.text('点击任意按钮以查看交互反馈'),
        findsOneWidget,
      );

      for (final label in <String>[
        '朴素主色',
        '浅底主色',
        '主题渐变',
        '方形按钮',
        '下一步',
        '大号按钮（通栏）',
        '默认幽灵',
        '上一页',
      ]) {
        await tester.scrollUntilVisible(
          find.text(label),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(label));
        await tester.pump();
        expect(find.textContaining(label), findsWidgets);
      }

      // Trigger delayed loading button and verify it completes cleanly.
      await tester.scrollUntilVisible(
        find.text('点击延迟加载'),
        -120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('点击延迟加载'));
      await tester.pump();
      expect(find.text('提交中...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('点击延迟加载'), findsOneWidget);
    });

    testWidgets('renders localized English labels', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          child: const ZButtonShowcase(showToastOnTap: false),
        ),
      );
      await tester.pump();

      expect(
        find.text('Tap any button to see interactive feedback'),
        findsOneWidget,
      );
      expect(find.text('Types'), findsOneWidget);
      expect(find.text('Outlined Primary'), findsOneWidget);

      await tester.tap(find.text('Outlined Primary'));
      await tester.pump();
      expect(find.text('Last tapped: Outlined Primary (1)'), findsOneWidget);
    });
  });

  group('ZLoadMoreShowcase', () {
    testWidgets('hides raw enum names and completes timed loading transitions',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          child: const ZLoadMoreShowcase(
            loadDuration: Duration(milliseconds: 200),
          ),
        ),
      );
      await tester.pump();

      // Raw Dart enum names must never appear in the UI.
      for (final rawName in <String>['idle', 'loading', 'noMore', 'error']) {
        expect(find.text(rawName), findsNothing);
      }
      expect(find.text('待加载'), findsOneWidget);
      expect(find.text('加载中'), findsOneWidget);
      expect(find.text('没有更多'), findsOneWidget);
      expect(find.text('加载失败'), findsOneWidget);

      // Tap interactive ZLoadMore in idle state -> loading -> noMore.
      await tester.tap(find.byKey(ZLoadMoreShowcase.interactiveLoadMoreKey));
      await tester.pump();
      expect(
        tester
            .widget<ZLoadMore>(
              find.byKey(ZLoadMoreShowcase.interactiveLoadMoreKey),
            )
            .status,
        ZLoadMoreStatus.loading,
      );

      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester
            .widget<ZLoadMore>(
              find.byKey(ZLoadMoreShowcase.interactiveLoadMoreKey),
            )
            .status,
        ZLoadMoreStatus.noMore,
      );

      // Switch to error via localized chip and retry -> loading -> idle.
      await tester.tap(find.text('加载失败'));
      await tester.pump();
      await tester.tap(find.byKey(ZLoadMoreShowcase.interactiveLoadMoreKey));
      await tester.pump();
      expect(
        tester
            .widget<ZLoadMore>(
              find.byKey(ZLoadMoreShowcase.interactiveLoadMoreKey),
            )
            .status,
        ZLoadMoreStatus.loading,
      );

      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester
            .widget<ZLoadMore>(
              find.byKey(ZLoadMoreShowcase.interactiveLoadMoreKey),
            )
            .status,
        ZLoadMoreStatus.idle,
      );
    });

    testWidgets('renders localized English labels without raw enum names',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          child: const ZLoadMoreShowcase(
            loadDuration: Duration(milliseconds: 100),
          ),
        ),
      );
      await tester.pump();

      for (final rawName in <String>['idle', 'loading', 'noMore', 'error']) {
        expect(find.text(rawName), findsNothing);
      }
      expect(find.text('Ready to Load'), findsOneWidget);
      expect(find.text('Loading'), findsOneWidget);
      expect(find.text('All Loaded'), findsOneWidget);
      expect(find.text('Load Failed'), findsOneWidget);
      expect(find.text('Interactive Preview'), findsOneWidget);
    });
  });

  group('Form control showcases', () {
    testWidgets('ZSwitchShowcase toggles state in Chinese and English',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          child: const ZSwitchShowcase(
            asyncDuration: Duration(milliseconds: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('当前状态：A=开 / B=关'), findsOneWidget);
      await tester.tap(find.text('全部取反'));
      await tester.pumpAndSettle();
      expect(find.text('当前状态：A=关 / B=开'), findsOneWidget);

      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          child: const ZSwitchShowcase(
            asyncDuration: Duration(milliseconds: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('State: A=Off / B=On'), findsOneWidget);
      expect(find.text('Toggle All'), findsOneWidget);
    });

    testWidgets('ZCheckboxShowcase toggles check-all and localizes labels',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(child: const ZCheckboxShowcase()),
      );
      await tester.pumpAndSettle();

      expect(find.text('2/4'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('全选常用出差城市'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('全选常用出差城市'));
      await tester.pumpAndSettle();
      expect(find.text('4/4'), findsOneWidget);

      await tester.tap(find.text('全选常用出差城市'));
      await tester.pumpAndSettle();
      expect(find.text('0/4'), findsOneWidget);

      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          child: const ZCheckboxShowcase(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Select All Travel Cities'), findsOneWidget);
      expect(find.text('Hangzhou'), findsOneWidget);
    });

    testWidgets('ZRadioShowcase updates selection and localizes labels',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(child: const ZRadioShowcase()),
      );
      await tester.pumpAndSettle();

      expect(find.text('当前已选席别：二等座'), findsOneWidget);
      await tester.tap(find.text('一等座'));
      await tester.pumpAndSettle();
      expect(find.text('当前已选席别：一等座'), findsOneWidget);

      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          child: const ZRadioShowcase(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Selected seat: First Class'), findsOneWidget);
      expect(find.text('Second Class'), findsOneWidget);
    });
  });

  group('ZRideFlowShowcase', () {
    testWidgets(
        'hides DriverStatusCard during pre-assignment stages and shows it once assigned',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          scrollable: false,
          child: const ZRideFlowShowcase(),
        ),
      );
      await tester.pumpAndSettle();

      // Default stage is pickingOrigin: DriverStatusCard must be hidden.
      expect(find.byType(DriverStatusCard), findsNothing);
      expect(find.byKey(ZRideFlowShowcase.stageSummaryKey), findsOneWidget);

      // Still hidden for searchingAddress, selectingVehicle, dispatching.
      for (final preAssignedLabel in <String>['搜索地址', '选车型估价', '派单中']) {
        await tester.tap(find.text(preAssignedLabel));
        await tester.pumpAndSettle();
        expect(find.byType(DriverStatusCard), findsNothing);
      }

      // Shown for driver-assigned stages.
      for (final assignedLabel in <String>[
        '司机接驾',
        '已到达上车点',
        '行程中',
        '待支付评价',
      ]) {
        await tester.tap(find.text(assignedLabel));
        await tester.pumpAndSettle();
        expect(find.byType(DriverStatusCard), findsOneWidget);
      }
    });

    testWidgets('renders localized English labels and advances stages',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          locale: ZLocaleController.enUS,
          scrollable: false,
          child: const ZRideFlowShowcase(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('West Lake Square South Gate'), findsOneWidget);
      expect(find.text('Pick Origin'), findsWidgets);
      expect(find.byType(DriverStatusCard), findsNothing);

      await tester.tap(find.text('Driver En Route'));
      await tester.pumpAndSettle();
      expect(find.byType(DriverStatusCard), findsOneWidget);
      expect(find.textContaining('Driver Chen'), findsOneWidget);
      expect(find.text('Driver is 1.1 km away · ETA 3 min'), findsOneWidget);
    });
  });

  group('Wave 6 display showcases', () {
    testWidgets('renders all 7 display showcases in Chinese and English',
        (tester) async {
      final showcases = <(Widget, String, String)>[
        (const ZDividerShowcase(), '基础实线与虚线', 'Solid & Dashed'),
        (const ZCardShowcase(), '三种表面形态', 'Surface Variants'),
        (const ZAvatarShowcase(), '五档预设尺寸', 'Preset Sizes'),
        (const ZImageShowcase(), '裁切形态', 'Shapes'),
        (const ZProgressShowcase(), '线性进度与语义状态', 'Linear & Status'),
        (const ZCountDownShowcase(), '基础格式与色块样式', 'Formats & Block Variant'),
        (
          const ZTextEllipsisShowcase(),
          '默认 2 行折叠与展开',
          '2-Line Collapse & Expand',
        ),
      ];

      for (final (widget, zhText, enText) in showcases) {
        await tester.pumpWidget(_wrapApp(child: widget));
        await tester.pumpAndSettle();
        expect(find.text(zhText), findsOneWidget);

        await tester.pumpWidget(
          _wrapApp(locale: ZLocaleController.enUS, child: widget),
        );
        await tester.pumpAndSettle();
        expect(find.text(enText), findsOneWidget);
      }
    });

    testWidgets('ZCardShowcase and ZProgressShowcase respond to taps',
        (tester) async {
      await tester.pumpWidget(_wrapApp(child: const ZCardShowcase()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('已点击 0 次'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('已点击 0 次'));
      await tester.pumpAndSettle();
      expect(find.text('已点击 1 次'), findsOneWidget);

      await tester.pumpWidget(_wrapApp(child: const ZProgressShowcase()));
      await tester.pumpAndSettle();
      expect(find.text('60%'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('+15%'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('+15%'));
      await tester.pumpAndSettle();
      expect(find.text('75%'), findsOneWidget);
    });
  });

  group('Wave 7 showcases', () {
    testWidgets('renders all 6 Wave 7 showcases in Chinese and English',
        (tester) async {
      final showcases = <(Widget, String, String)>[
        (const ZGridShowcase(), '基础四列宫格', '4-Column Grid'),
        (const ZSwiperShowcase(), '基础轮播与控制器', 'Basic Swiper & Controls'),
        (const ZResultShowcase(), '切换状态', 'Switch Status'),
        (const ZWatermarkShowcase(), '多行防截屏水印', 'Multi-line Watermark'),
        (
          const ZIndexBarShowcase(),
          '吸顶分组与字母索引',
          'Sticky Headers & Index Bar',
        ),
        (
          const ZInputShowcase(),
          '独立输入框（三种形态）',
          'Standalone Input Variants',
        ),
      ];

      for (final (widget, zhText, enText) in showcases) {
        await tester.pumpWidget(_wrapApp(child: widget));
        await tester.pumpAndSettle();
        expect(find.text(zhText), findsOneWidget);

        await tester.pumpWidget(
          _wrapApp(locale: ZLocaleController.enUS, child: widget),
        );
        await tester.pumpAndSettle();
        expect(find.text(enText), findsOneWidget);
      }
    });
  });

  group('Wave 8 showcases', () {
    testWidgets('renders all 7 Wave 8 showcases in Chinese and English',
        (tester) async {
      final showcases = <(Widget, String, String)>[
        (const ZPopoverShowcase(), '浅色与深色气泡菜单', 'Light & Dark Popover'),
        (const ZTooltipShowcase(), '点击与长按提示', 'Tap & Long-Press Tooltips'),
        (const ZImagePreviewShowcase(), '全屏缩放与多图画廊', 'Fullscreen Gallery'),
        (
          const ZFloatingPanelShowcase(),
          '多锚点拖拽面板',
          'Draggable Multi-Anchor Panel',
        ),
        (
          const ZShareSheetShowcase(),
          '单行与多行分享面板',
          'Single & Multi-Row Share Sheet',
        ),
        (
          const ZBackTopShowcase(),
          '滚动阈值浮现与回到顶部',
          'Scroll Threshold & Back Top',
        ),
        (
          const ZSideBarShowcase(),
          '垂直分类导航与徽标',
          'Vertical Categories & Badges',
        ),
      ];

      for (final (widget, zhText, enText) in showcases) {
        await tester.pumpWidget(_wrapApp(child: widget));
        await tester.pumpAndSettle();
        expect(find.text(zhText), findsOneWidget);

        await tester.pumpWidget(
          _wrapApp(locale: ZLocaleController.enUS, child: widget),
        );
        await tester.pumpAndSettle();
        expect(find.text(enText), findsOneWidget);
      }
    });

    testWidgets(
        'ZInputShowcase binds errorText to phone field, ZWatermarkShowcase counts pass-through taps, and ZResultShowcase handles action tap',
        (tester) async {
      await tester.pumpWidget(_wrapApp(child: const ZInputShowcase()));
      await tester.pumpAndSettle();
      final phoneField = find.descendant(
        of: find.byKey(ZInputShowcase.phoneInputKey),
        matching: find.byType(TextField),
      );
      await tester.enterText(phoneField, '12');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(ZInputShowcase.phoneInputKey),
          matching: find.text('至少输入 4 位字符'),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(_wrapApp(child: const ZWatermarkShowcase()));
      await tester.pumpAndSettle();
      expect(find.text('已穿透点击 0 次'), findsOneWidget);
      await tester.tap(find.byKey(ZWatermarkShowcase.actionButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('已穿透点击 1 次'), findsOneWidget);

      await tester.pumpWidget(_wrapApp(child: const ZResultShowcase()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(ZResultShowcase.detailsButtonKey),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(ZResultShowcase.detailsButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('最近操作：查看详情'), findsOneWidget);
    });
  });
}
