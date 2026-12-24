import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../pages/app_bar_demo_page.dart';
import '../pages/badge_demo_page.dart';
import '../pages/bottom_bar_demo_page.dart';
import '../pages/bottom_sheet_demo_page.dart';
import '../pages/button_demo_page.dart';
import '../pages/calendar_sheet_demo_page.dart';
import '../pages/cascader_demo_page.dart';
import '../pages/checkbox_demo_page.dart';
import '../pages/collapse_demo_page.dart';
import '../pages/dialog_demo_page.dart';
import '../pages/dropdown_menu_demo_page.dart';
import '../pages/empty_state_demo_page.dart';
import '../pages/filter_chip_demo_page.dart';
import '../pages/form_demo_page.dart';
import '../pages/form_row_demo_page.dart';
import '../pages/list_tile_demo_page.dart';
import '../pages/load_more_demo_page.dart';
import '../pages/notice_banner_demo_page.dart';
import '../pages/page_skeleton_demo_page.dart';
import '../pages/passcode_keyboard_demo_page.dart';
import '../pages/picker_demo_page.dart';
import '../pages/pull_refresh_demo_page.dart';
import '../pages/radio_demo_page.dart';
import '../pages/rate_demo_page.dart';
import '../pages/search_bar_demo_page.dart';
import '../pages/skeleton_demo_page.dart';
import '../pages/slider_demo_page.dart';
import '../pages/step_timeline_demo_page.dart';
import '../pages/stepper_demo_page.dart';
import '../pages/swipe_cell_demo_page.dart';
import '../pages/switch_demo_page.dart';
import '../pages/tab_bar_demo_page.dart';
import '../pages/tabs_demo_page.dart';
import '../pages/tag_demo_page.dart';
import '../pages/toast_demo_page.dart';
import '../pages/travel_booking_flow_page.dart';
import '../pages/travel_components_demo_page.dart';
import '../pages/uploader_demo_page.dart';

/// 外部宿主 App 自定义的主题色预设（组件库内部不绑定具体品牌）。
const kExampleThemes = <(String, Color)>[
  ('翡翠绿', Color(0xFF1EAD6F)),
  ('科技蓝', Color(0xFF5373DB)),
  ('魅影紫', Color(0xFF722ED1)),
  ('活力橙', Color(0xFFFA8C16)),
  ('明媚黄', Color(0xFFFADB14)),
];

/// 示例 App 路由常量。
abstract final class AppRoutes {
  static const String home = '/';
  static const String button = '/components/button';
  static const String tag = '/components/tag';
  static const String badge = '/components/badge';
  static const String filterChip = '/components/filter-chip';
  static const String form = '/components/form';
  static const String formRow = '/components/form-row';
  static const String searchBar = '/components/search-bar';
  static const String calendarSheet = '/components/calendar-sheet';
  static const String passcodeKeyboard = '/components/passcode-keyboard';
  static const String picker = '/components/picker';
  static const String stepper = '/components/stepper';
  static const String uploader = '/components/uploader';
  static const String cascader = '/components/cascader';
  static const String slider = '/components/slider';
  static const String rate = '/components/rate';
  static const String switchControl = '/components/switch';
  static const String checkbox = '/components/checkbox';
  static const String radio = '/components/radio';
  static const String tabs = '/components/tabs';
  static const String tabBar = '/components/tab-bar';
  static const String dropdownMenu = '/components/dropdown-menu';
  static const String appBar = '/components/app-bar';
  static const String bottomBar = '/components/bottom-bar';
  static const String listTile = '/components/list-tile';
  static const String collapse = '/components/collapse';
  static const String stepTimeline = '/components/step-timeline';
  static const String noticeBanner = '/components/notice-banner';
  static const String emptyState = '/components/empty-state';
  static const String skeleton = '/components/skeleton';
  static const String loadMore = '/components/load-more';
  static const String dialog = '/components/dialog';
  static const String toast = '/components/toast';
  static const String bottomSheet = '/components/bottom-sheet';
  static const String swipeCell = '/components/swipe-cell';
  static const String pullRefresh = '/components/pull-refresh';
  static const String pageSkeleton = '/components/page-skeleton';
  static const String travelBookingFlow = '/flows/travel-booking';
  static const String travelComponents = '/features/travel-components';

  static const List<DemoGroup> componentGroups = <DemoGroup>[
    DemoGroup(
      titleZh: '基础组件',
      titleEn: 'Basic Components',
      entries: <DemoEntry>[
        DemoEntry(
          route: button,
          labelZh: 'Button 按钮',
          labelEn: 'Button',
        ),
        DemoEntry(
          route: tag,
          labelZh: 'Tag 标签',
          labelEn: 'Tag',
        ),
        DemoEntry(
          route: badge,
          labelZh: 'Badge 徽标',
          labelEn: 'Badge',
        ),
      ],
    ),
    DemoGroup(
      titleZh: '表单与筛选',
      titleEn: 'Form & Filter',
      entries: <DemoEntry>[
        DemoEntry(
          route: filterChip,
          labelZh: 'FilterChip 筛选标签',
          labelEn: 'FilterChip',
        ),
        DemoEntry(
          route: form,
          labelZh: 'Form 表单',
          labelEn: 'Form',
        ),
        DemoEntry(
          route: formRow,
          labelZh: 'FormRow 表单行',
          labelEn: 'FormRow',
        ),
        DemoEntry(
          route: searchBar,
          labelZh: 'SearchBar 搜索栏',
          labelEn: 'SearchBar',
        ),
        DemoEntry(
          route: calendarSheet,
          labelZh: 'CalendarSheet 日历选择器',
          labelEn: 'CalendarSheet',
        ),
        DemoEntry(
          route: picker,
          labelZh: 'Picker 选择器',
          labelEn: 'Picker',
        ),
        DemoEntry(
          route: stepper,
          labelZh: 'Stepper 步进器',
          labelEn: 'Stepper',
        ),
        DemoEntry(
          route: uploader,
          labelZh: 'Uploader 上传',
          labelEn: 'Uploader',
        ),
        DemoEntry(
          route: cascader,
          labelZh: 'Cascader 级联选择',
          labelEn: 'Cascader',
        ),
        DemoEntry(
          route: slider,
          labelZh: 'Slider 滑块',
          labelEn: 'Slider',
        ),
        DemoEntry(
          route: rate,
          labelZh: 'Rate 评分',
          labelEn: 'Rate',
        ),
        DemoEntry(
          route: passcodeKeyboard,
          labelZh: 'Passcode & Keyboard 密码与安全键盘',
          labelEn: 'Passcode & Keyboard',
        ),
        DemoEntry(
          route: switchControl,
          labelZh: 'Switch 开关',
          labelEn: 'Switch',
        ),
        DemoEntry(
          route: checkbox,
          labelZh: 'Checkbox 复选框',
          labelEn: 'Checkbox',
        ),
        DemoEntry(
          route: radio,
          labelZh: 'Radio 单选框',
          labelEn: 'Radio',
        ),
      ],
    ),
    DemoGroup(
      titleZh: '导航组件',
      titleEn: 'Navigation Components',
      entries: <DemoEntry>[
        DemoEntry(
          route: tabs,
          labelZh: 'Tabs 标签页',
          labelEn: 'Tabs',
        ),
        DemoEntry(
          route: tabBar,
          labelZh: 'TabBar 底部导航',
          labelEn: 'TabBar',
        ),
        DemoEntry(
          route: dropdownMenu,
          labelZh: 'DropdownMenu 下拉菜单',
          labelEn: 'DropdownMenu',
        ),
        DemoEntry(
          route: appBar,
          labelZh: 'AppBar 顶部导航栏',
          labelEn: 'AppBar',
        ),
        DemoEntry(
          route: bottomBar,
          labelZh: 'BottomBar 底部操作栏',
          labelEn: 'BottomBar',
        ),
      ],
    ),
    DemoGroup(
      titleZh: '展示组件',
      titleEn: 'Display Components',
      entries: <DemoEntry>[
        DemoEntry(
          route: listTile,
          labelZh: 'ListTile 列表项',
          labelEn: 'ListTile',
        ),
        DemoEntry(
          route: collapse,
          labelZh: 'Collapse 折叠面板',
          labelEn: 'Collapse',
        ),
        DemoEntry(
          route: stepTimeline,
          labelZh: 'StepTimeline 步骤时间轴',
          labelEn: 'StepTimeline',
        ),
      ],
    ),
    DemoGroup(
      titleZh: '状态与反馈',
      titleEn: 'Status & Feedback',
      entries: <DemoEntry>[
        DemoEntry(
          route: noticeBanner,
          labelZh: 'NoticeBanner 通知横幅',
          labelEn: 'NoticeBanner',
        ),
        DemoEntry(
          route: emptyState,
          labelZh: 'EmptyState 空状态',
          labelEn: 'EmptyState',
        ),
        DemoEntry(
          route: skeleton,
          labelZh: 'Skeleton 骨架屏',
          labelEn: 'Skeleton',
        ),
        DemoEntry(
          route: loadMore,
          labelZh: 'LoadMore 加载更多',
          labelEn: 'LoadMore',
        ),
        DemoEntry(
          route: dialog,
          labelZh: 'Dialog 对话框',
          labelEn: 'Dialog',
        ),
        DemoEntry(
          route: toast,
          labelZh: 'Toast 轻提示',
          labelEn: 'Toast',
        ),
        DemoEntry(
          route: bottomSheet,
          labelZh: 'BottomSheet 底部弹窗',
          labelEn: 'BottomSheet',
        ),
        DemoEntry(
          route: swipeCell,
          labelZh: 'SwipeCell 滑动操作',
          labelEn: 'SwipeCell',
        ),
        DemoEntry(
          route: pullRefresh,
          labelZh: 'PullRefresh 下拉刷新',
          labelEn: 'PullRefresh',
        ),
      ],
    ),
    DemoGroup(
      titleZh: '组合示例',
      titleEn: 'Composite Showcase',
      entries: <DemoEntry>[
        DemoEntry(
          route: pageSkeleton,
          labelZh: 'PageSkeleton 商旅页面骨架',
          labelEn: 'Page Skeleton (1A + 2B)',
        ),
        DemoEntry(
          route: travelBookingFlow,
          labelZh: '商旅预订审批全链路',
          labelEn: 'Travel Booking Flow',
        ),
        DemoEntry(
          route: travelComponents,
          labelZh: '商旅业务组件集',
          labelEn: 'Travel Feature Components',
        ),
      ],
    ),
  ];

  static Route<dynamic>? onGenerateRoute(
    RouteSettings settings, {
    required ZThemeController themeController,
    required WidgetBuilder homeBuilder,
  }) {
    final WidgetBuilder builder = switch (settings.name) {
      home => homeBuilder,
      button => (_) => ButtonDemoPage(themeController: themeController),
      tag => (_) => TagDemoPage(themeController: themeController),
      badge => (_) => BadgeDemoPage(themeController: themeController),
      filterChip => (_) => FilterChipDemoPage(themeController: themeController),
      form => (_) => FormDemoPage(themeController: themeController),
      formRow => (_) => FormRowDemoPage(themeController: themeController),
      searchBar => (_) => SearchBarDemoPage(themeController: themeController),
      calendarSheet => (_) =>
          CalendarSheetDemoPage(themeController: themeController),
      picker => (_) => PickerDemoPage(themeController: themeController),
      stepper => (_) => StepperDemoPage(themeController: themeController),
      uploader => (_) => UploaderDemoPage(themeController: themeController),
      cascader => (_) => CascaderDemoPage(themeController: themeController),
      slider => (_) => SliderDemoPage(themeController: themeController),
      rate => (_) => RateDemoPage(themeController: themeController),
      passcodeKeyboard => (_) =>
          PasscodeKeyboardDemoPage(themeController: themeController),
      switchControl => (_) => SwitchDemoPage(themeController: themeController),
      checkbox => (_) => CheckboxDemoPage(themeController: themeController),
      radio => (_) => RadioDemoPage(themeController: themeController),
      tabs => (_) => TabsDemoPage(themeController: themeController),
      tabBar => (_) => TabBarDemoPage(themeController: themeController),
      dropdownMenu => (_) =>
          DropdownMenuDemoPage(themeController: themeController),
      appBar => (_) => AppBarDemoPage(themeController: themeController),
      bottomBar => (_) => BottomBarDemoPage(themeController: themeController),
      listTile => (_) => ListTileDemoPage(themeController: themeController),
      collapse => (_) => CollapseDemoPage(themeController: themeController),
      stepTimeline => (_) =>
          StepTimelineDemoPage(themeController: themeController),
      noticeBanner => (_) =>
          NoticeBannerDemoPage(themeController: themeController),
      emptyState => (_) => EmptyStateDemoPage(themeController: themeController),
      skeleton => (_) => SkeletonDemoPage(themeController: themeController),
      loadMore => (_) => LoadMoreDemoPage(themeController: themeController),
      dialog => (_) => DialogDemoPage(themeController: themeController),
      toast => (_) => ToastDemoPage(themeController: themeController),
      bottomSheet => (_) =>
          BottomSheetDemoPage(themeController: themeController),
      swipeCell => (_) => SwipeCellDemoPage(themeController: themeController),
      pullRefresh => (_) =>
          PullRefreshDemoPage(themeController: themeController),
      pageSkeleton => (_) =>
          PageSkeletonDemoPage(themeController: themeController),
      travelBookingFlow => (_) =>
          TravelBookingFlowPage(themeController: themeController),
      travelComponents => (_) =>
          TravelComponentsDemoPage(themeController: themeController),
      _ => homeBuilder,
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: builder,
    );
  }
}

class DemoGroup {
  const DemoGroup({
    required this.titleZh,
    required this.titleEn,
    required this.entries,
  });

  final String titleZh;
  final String titleEn;
  final List<DemoEntry> entries;

  String localizedTitle(bool isZh) => isZh ? titleZh : titleEn;
}

class DemoEntry {
  const DemoEntry({
    required this.route,
    required this.labelZh,
    required this.labelEn,
  });

  final String route;
  final String labelZh;
  final String labelEn;

  String localizedLabel(bool isZh) => isZh ? labelZh : labelEn;
}
