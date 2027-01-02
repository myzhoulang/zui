import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';
import 'package:zui_example_app/main.dart';
import 'package:zui_showcase/zui_showcase.dart';

void main() {
  testWidgets('Catalog navigates to each component demo route and back',
      (tester) async {
    await tester.pumpWidget(const ZuiExampleApp());
    await tester.pumpAndSettle();

    expect(find.text('ZUI'), findsOneWidget);
    expect(find.text('Button 按钮'), findsOneWidget);
    expect(find.text('Tag 标签'), findsOneWidget);
    expect(find.text('FilterChip 筛选标签'), findsOneWidget);

    const routeExpectations = <(String, String)>[
      ('Button 按钮', '按钮类型'),
      ('Tag 标签', '语义色与浅底（Soft）'),
      ('Badge 徽标', '数字、红点与上限封顶'),
      ('FilterChip 筛选标签', '多选组（已选 2 项）'),
      ('Form 表单', '统一校验与分组表单'),
      ('FormRow 表单行', '基础展示与选择行'),
      ('Input & TextArea 输入框', '独立输入框（三种形态）'),
      ('SearchBar 搜索栏', '实时输入与聚焦取消'),
      ('CalendarSheet 日历选择器', '单日选择（带低价角标）'),
      ('Picker 选择器', '单列与多列滚轮选择'),
      ('Stepper 步进器', '基础与小数步进'),
      ('Uploader 上传', '纯 UI 状态机与回调槽位'),
      ('Cascader 级联选择', '底部弹窗级联（数据外部注入）'),
      ('Slider 滑块', '单滑块与刻度'),
      ('Rate 评分', '全星与半星评分'),
      ('Passcode & Keyboard 密码与安全键盘', '支付密码（自绘安全键盘）'),
      ('Switch 开关', '搭配表单行使用'),
      ('Checkbox 复选框', '基础与半选/禁用态'),
      ('Radio 单选框', '横向单选组'),
      ('Tabs 标签页', '两端对齐、徽标与红点'),
      ('TabBar 底部导航', '底部标签栏与徽标联动'),
      ('IndexBar & Sticky 索引栏与吸顶', '吸顶分组与字母索引'),
      ('SideBar 侧边导航', '垂直分类导航与徽标'),
      ('BackTop 回到顶部', '滚动阈值浮现与回到顶部'),
      ('DropdownMenu 下拉菜单', '锚点弹出与筛选面板'),
      ('AppBar 顶部导航栏', '浅底标准样式（Surface）'),
      ('BottomBar 底部操作栏', '图标组 + 价格明细 + 主按钮'),
      ('ListTile 列表项', '标准列表与徽章/标签'),
      ('Collapse 折叠面板', '手风琴卡片模式'),
      ('StepTimeline 步骤时间轴', '竖向时间轴（审批流）'),
      ('Divider 分割线', '基础实线与虚线'),
      ('Card 卡片', '三种表面形态'),
      ('Avatar 头像', '五档预设尺寸'),
      ('Image 图片', '裁切形态'),
      ('Progress 进度条', '线性进度与语义状态'),
      ('CountDown 倒计时', '基础格式与色块样式'),
      ('TextEllipsis 文本折叠', '默认 2 行折叠与展开'),
      ('Grid 宫格', '基础四列宫格'),
      ('Swiper 轮播', '基础轮播与控制器'),
      ('Watermark 水印', '多行防截屏水印'),
      ('NoticeBanner 通知横幅', '语义色调（5 Tones）'),
      ('EmptyState 空状态', '切换预设场景'),
      ('Result 结果页', '切换状态'),
      ('Skeleton 骨架屏', '列表预设（listItem）'),
      ('LoadMore 加载更多', '当前交互态'),
      ('Dialog 对话框', '提示框（ZDialog.alert）'),
      ('Toast 轻提示', '文字提示（showZToast）'),
      ('BottomSheet 底部弹窗', '基础弹窗（showZBottomSheet）'),
      ('Popover 气泡弹出框', '浅色与深色气泡菜单'),
      ('Tooltip 文字提示', '点击与长按提示'),
      ('ImagePreview 图片预览', '全屏缩放与多图画廊'),
      ('FloatingPanel 浮动面板', '多锚点拖拽面板'),
      ('ShareSheet 分享面板', '单行与多行分享面板'),
      ('SwipeCell 滑动操作', '左滑操作与组级互斥收起'),
      ('PullRefresh 下拉刷新', '兼容 iOS / Android / 鸿蒙物理特性'),
      ('商旅业务组件集', '检索卡片（ZTravelSearchCard）'),
    ];

    for (final (entryLabel, sectionText) in routeExpectations) {
      await tester.scrollUntilVisible(
        find.text(entryLabel),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(entryLabel));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(sectionText), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    await tester.scrollUntilVisible(
      find.text('PageSkeleton 商旅页面骨架'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('PageSkeleton 商旅页面骨架'));
    await tester.pumpAndSettle();
    expect(find.text('商旅车次预订'), findsOneWidget);
    await tester.tap(find.byKey(ZAppBar.backButtonKey));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('ZUI'),
      -120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ZUI'), findsOneWidget);

    await tester.tap(find.text('业务组件'));
    await tester.pumpAndSettle();
    expect(find.text('CenterPickupPin'), findsOneWidget);
    // DriverStatusCard is hidden during pickingOrigin and appears once assigned.
    expect(find.byType(DriverStatusCard), findsNothing);
    expect(find.text('浙A·D88296'), findsNothing);
    expect(find.text('商旅预订与审批全链路'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('司机接驾'),
      120,
      scrollable: find.descendant(
        of: find.byType(ZRideFlowShowcase),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('司机接驾'));
    await tester.pumpAndSettle();
    expect(find.byType(DriverStatusCard), findsOneWidget);
    expect(find.text('浙A·D88296'), findsOneWidget);

    await tester.tap(find.text('基础组件'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Components'), findsOneWidget);
    expect(find.text('Business'), findsOneWidget);

    await tester.tap(find.text('Button'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Button'),
      ),
      findsOneWidget,
    );
    expect(find.text('Types'), findsOneWidget);
  });

  testWidgets('End-to-end travel booking and approval flow works seamlessly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ZuiExampleApp());
    await tester.pumpAndSettle();

    // Open via the single composite showcase entry on the catalog.
    await tester.scrollUntilVisible(
      find.text('商旅预订审批全链路'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('商旅预订审批全链路'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('商旅预订审批全链路'));
    await tester.pumpAndSettle();
    expect(find.text('商旅车次预订'), findsOneWidget);

    // Search miss triggers ZEmptyState and reset restores train list.
    await tester.enterText(find.byType(TextField).first, 'ZZZ');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('重置筛选'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('重置筛选'));
    await tester.pumpAndSettle();

    // Check consent ZCheckbox and submit via ZDialog.confirm.
    await tester.scrollUntilVisible(
      find.text('同意企业差旅政策与自动报销授权'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('同意企业差旅政策与自动报销授权'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ZBottomBar.primaryButtonKey));
    await tester.pumpAndSettle();
    expect(find.text('确认提交差旅申请'), findsOneWidget);

    await tester.tap(find.byKey(ZDialog.confirmButtonKey));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // Arrives at approval detail page with ZStepTimeline.
    expect(find.text('审批进度详情'), findsOneWidget);
    expect(find.text('等待直属主管审批'), findsOneWidget);

    // Cancel order via danger ZDialog.confirm.
    await tester.tap(find.byKey(ZBottomBar.primaryButtonKey));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(ZDialog.confirmButtonKey));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('申请人已取消订单'), findsOneWidget);
  });

  testWidgets('Locale switch reuses identical MaterialApp ThemeData',
      (tester) async {
    await tester.pumpWidget(const ZuiExampleApp());
    await tester.pumpAndSettle();

    final beforeTheme =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).theme;
    expect(beforeTheme, isNotNull);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    final afterTheme =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).theme;
    expect(identical(afterTheme, beforeTheme), isTrue);
  });
}
