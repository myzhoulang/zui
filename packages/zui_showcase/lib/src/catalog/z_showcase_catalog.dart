/// Canonical catalog metadata shared by `example_app` and `widgetbook`.
///
/// Keeps component titles, group names, and route paths in one place with
/// user-facing labels free of internal specification jargon.
abstract final class ZShowcaseCatalog {
  static const String home = '/';
  static const String button = '/components/button';
  static const String tag = '/components/tag';
  static const String badge = '/components/badge';
  static const String filterChip = '/components/filter-chip';
  static const String form = '/components/form';
  static const String formRow = '/components/form-row';
  static const String input = '/components/input';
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
  static const String indexBar = '/components/index-bar';
  static const String sideBar = '/components/side-bar';
  static const String backTop = '/components/back-top';
  static const String dropdownMenu = '/components/dropdown-menu';
  static const String appBar = '/components/app-bar';
  static const String bottomBar = '/components/bottom-bar';
  static const String listTile = '/components/list-tile';
  static const String collapse = '/components/collapse';
  static const String stepTimeline = '/components/step-timeline';
  static const String divider = '/components/divider';
  static const String card = '/components/card';
  static const String avatar = '/components/avatar';
  static const String image = '/components/image';
  static const String progress = '/components/progress';
  static const String countDown = '/components/count-down';
  static const String textEllipsis = '/components/text-ellipsis';
  static const String grid = '/components/grid';
  static const String swiper = '/components/swiper';
  static const String watermark = '/components/watermark';
  static const String result = '/components/result';
  static const String noticeBanner = '/components/notice-banner';
  static const String emptyState = '/components/empty-state';
  static const String skeleton = '/components/skeleton';
  static const String loadMore = '/components/load-more';
  static const String dialog = '/components/dialog';
  static const String toast = '/components/toast';
  static const String bottomSheet = '/components/bottom-sheet';
  static const String popover = '/components/popover';
  static const String tooltip = '/components/tooltip';
  static const String imagePreview = '/components/image-preview';
  static const String floatingPanel = '/components/floating-panel';
  static const String shareSheet = '/components/share-sheet';
  static const String swipeCell = '/components/swipe-cell';
  static const String pullRefresh = '/components/pull-refresh';
  static const String pageSkeleton = '/components/page-skeleton';
  static const String travelBookingFlow = '/flows/travel-booking';
  static const String travelComponents = '/features/travel-components';

  /// Canonical English title for the travel page skeleton showcase.
  static const String travelPageSkeletonTitleEn = 'Travel Page Skeleton';

  /// Canonical English title for the ride-hailing flow showcase.
  static const String rideHailingFlowTitleEn = 'Ride-Hailing Flow';

  static const List<ZShowcaseGroup> componentGroups = <ZShowcaseGroup>[
    ZShowcaseGroup(
      titleZh: '基础组件',
      titleEn: 'Basic Components',
      entries: <ZShowcaseEntry>[
        ZShowcaseEntry(
          route: button,
          labelZh: 'Button 按钮',
          labelEn: 'Button',
        ),
        ZShowcaseEntry(
          route: tag,
          labelZh: 'Tag 标签',
          labelEn: 'Tag',
        ),
        ZShowcaseEntry(
          route: badge,
          labelZh: 'Badge 徽标',
          labelEn: 'Badge',
        ),
      ],
    ),
    ZShowcaseGroup(
      titleZh: '表单与筛选',
      titleEn: 'Form & Filter',
      entries: <ZShowcaseEntry>[
        ZShowcaseEntry(
          route: filterChip,
          labelZh: 'FilterChip 筛选标签',
          labelEn: 'FilterChip',
        ),
        ZShowcaseEntry(
          route: form,
          labelZh: 'Form 表单',
          labelEn: 'Form',
        ),
        ZShowcaseEntry(
          route: formRow,
          labelZh: 'FormRow 表单行',
          labelEn: 'FormRow',
        ),
        ZShowcaseEntry(
          route: input,
          labelZh: 'Input & TextArea 输入框',
          labelEn: 'Input & TextArea',
        ),
        ZShowcaseEntry(
          route: searchBar,
          labelZh: 'SearchBar 搜索栏',
          labelEn: 'SearchBar',
        ),
        ZShowcaseEntry(
          route: calendarSheet,
          labelZh: 'CalendarSheet 日历选择器',
          labelEn: 'CalendarSheet',
        ),
        ZShowcaseEntry(
          route: picker,
          labelZh: 'Picker 选择器',
          labelEn: 'Picker',
        ),
        ZShowcaseEntry(
          route: stepper,
          labelZh: 'Stepper 步进器',
          labelEn: 'Stepper',
        ),
        ZShowcaseEntry(
          route: uploader,
          labelZh: 'Uploader 上传',
          labelEn: 'Uploader',
        ),
        ZShowcaseEntry(
          route: cascader,
          labelZh: 'Cascader 级联选择',
          labelEn: 'Cascader',
        ),
        ZShowcaseEntry(
          route: slider,
          labelZh: 'Slider 滑块',
          labelEn: 'Slider',
        ),
        ZShowcaseEntry(
          route: rate,
          labelZh: 'Rate 评分',
          labelEn: 'Rate',
        ),
        ZShowcaseEntry(
          route: passcodeKeyboard,
          labelZh: 'Passcode & Keyboard 密码与安全键盘',
          labelEn: 'Passcode & Keyboard',
        ),
        ZShowcaseEntry(
          route: switchControl,
          labelZh: 'Switch 开关',
          labelEn: 'Switch',
        ),
        ZShowcaseEntry(
          route: checkbox,
          labelZh: 'Checkbox 复选框',
          labelEn: 'Checkbox',
        ),
        ZShowcaseEntry(
          route: radio,
          labelZh: 'Radio 单选框',
          labelEn: 'Radio',
        ),
      ],
    ),
    ZShowcaseGroup(
      titleZh: '导航组件',
      titleEn: 'Navigation Components',
      entries: <ZShowcaseEntry>[
        ZShowcaseEntry(
          route: tabs,
          labelZh: 'Tabs 标签页',
          labelEn: 'Tabs',
        ),
        ZShowcaseEntry(
          route: tabBar,
          labelZh: 'TabBar 底部导航',
          labelEn: 'TabBar',
        ),
        ZShowcaseEntry(
          route: indexBar,
          labelZh: 'IndexBar & Sticky 索引栏与吸顶',
          labelEn: 'IndexBar & Sticky',
        ),
        ZShowcaseEntry(
          route: sideBar,
          labelZh: 'SideBar 侧边导航',
          labelEn: 'SideBar',
        ),
        ZShowcaseEntry(
          route: backTop,
          labelZh: 'BackTop 回到顶部',
          labelEn: 'BackTop',
        ),
        ZShowcaseEntry(
          route: dropdownMenu,
          labelZh: 'DropdownMenu 下拉菜单',
          labelEn: 'DropdownMenu',
        ),
        ZShowcaseEntry(
          route: appBar,
          labelZh: 'AppBar 顶部导航栏',
          labelEn: 'AppBar',
        ),
        ZShowcaseEntry(
          route: bottomBar,
          labelZh: 'BottomBar 底部操作栏',
          labelEn: 'BottomBar',
        ),
      ],
    ),
    ZShowcaseGroup(
      titleZh: '展示组件',
      titleEn: 'Display Components',
      entries: <ZShowcaseEntry>[
        ZShowcaseEntry(
          route: listTile,
          labelZh: 'ListTile 列表项',
          labelEn: 'ListTile',
        ),
        ZShowcaseEntry(
          route: collapse,
          labelZh: 'Collapse 折叠面板',
          labelEn: 'Collapse',
        ),
        ZShowcaseEntry(
          route: stepTimeline,
          labelZh: 'StepTimeline 步骤时间轴',
          labelEn: 'StepTimeline',
        ),
        ZShowcaseEntry(
          route: divider,
          labelZh: 'Divider 分割线',
          labelEn: 'Divider',
        ),
        ZShowcaseEntry(
          route: card,
          labelZh: 'Card 卡片',
          labelEn: 'Card',
        ),
        ZShowcaseEntry(
          route: avatar,
          labelZh: 'Avatar 头像',
          labelEn: 'Avatar',
        ),
        ZShowcaseEntry(
          route: image,
          labelZh: 'Image 图片',
          labelEn: 'Image',
        ),
        ZShowcaseEntry(
          route: progress,
          labelZh: 'Progress 进度条',
          labelEn: 'Progress',
        ),
        ZShowcaseEntry(
          route: countDown,
          labelZh: 'CountDown 倒计时',
          labelEn: 'CountDown',
        ),
        ZShowcaseEntry(
          route: textEllipsis,
          labelZh: 'TextEllipsis 文本折叠',
          labelEn: 'TextEllipsis',
        ),
        ZShowcaseEntry(
          route: grid,
          labelZh: 'Grid 宫格',
          labelEn: 'Grid',
        ),
        ZShowcaseEntry(
          route: swiper,
          labelZh: 'Swiper 轮播',
          labelEn: 'Swiper',
        ),
        ZShowcaseEntry(
          route: watermark,
          labelZh: 'Watermark 水印',
          labelEn: 'Watermark',
        ),
      ],
    ),
    ZShowcaseGroup(
      titleZh: '状态与反馈',
      titleEn: 'Status & Feedback',
      entries: <ZShowcaseEntry>[
        ZShowcaseEntry(
          route: noticeBanner,
          labelZh: 'NoticeBanner 通知横幅',
          labelEn: 'NoticeBanner',
        ),
        ZShowcaseEntry(
          route: emptyState,
          labelZh: 'EmptyState 空状态',
          labelEn: 'EmptyState',
        ),
        ZShowcaseEntry(
          route: result,
          labelZh: 'Result 结果页',
          labelEn: 'Result',
        ),
        ZShowcaseEntry(
          route: skeleton,
          labelZh: 'Skeleton 骨架屏',
          labelEn: 'Skeleton',
        ),
        ZShowcaseEntry(
          route: loadMore,
          labelZh: 'LoadMore 加载更多',
          labelEn: 'LoadMore',
        ),
        ZShowcaseEntry(
          route: dialog,
          labelZh: 'Dialog 对话框',
          labelEn: 'Dialog',
        ),
        ZShowcaseEntry(
          route: toast,
          labelZh: 'Toast 轻提示',
          labelEn: 'Toast',
        ),
        ZShowcaseEntry(
          route: bottomSheet,
          labelZh: 'BottomSheet 底部弹窗',
          labelEn: 'BottomSheet',
        ),
        ZShowcaseEntry(
          route: popover,
          labelZh: 'Popover 气泡弹出框',
          labelEn: 'Popover',
        ),
        ZShowcaseEntry(
          route: tooltip,
          labelZh: 'Tooltip 文字提示',
          labelEn: 'Tooltip',
        ),
        ZShowcaseEntry(
          route: imagePreview,
          labelZh: 'ImagePreview 图片预览',
          labelEn: 'ImagePreview',
        ),
        ZShowcaseEntry(
          route: floatingPanel,
          labelZh: 'FloatingPanel 浮动面板',
          labelEn: 'FloatingPanel',
        ),
        ZShowcaseEntry(
          route: shareSheet,
          labelZh: 'ShareSheet 分享面板',
          labelEn: 'ShareSheet',
        ),
        ZShowcaseEntry(
          route: swipeCell,
          labelZh: 'SwipeCell 滑动操作',
          labelEn: 'SwipeCell',
        ),
        ZShowcaseEntry(
          route: pullRefresh,
          labelZh: 'PullRefresh 下拉刷新',
          labelEn: 'PullRefresh',
        ),
      ],
    ),
    ZShowcaseGroup(
      titleZh: '组合示例',
      titleEn: 'Composite Showcase',
      entries: <ZShowcaseEntry>[
        ZShowcaseEntry(
          route: pageSkeleton,
          labelZh: 'PageSkeleton 商旅页面骨架',
          labelEn: travelPageSkeletonTitleEn,
        ),
        ZShowcaseEntry(
          route: travelBookingFlow,
          labelZh: '商旅预订审批全链路',
          labelEn: 'Travel Booking Flow',
        ),
        ZShowcaseEntry(
          route: travelComponents,
          labelZh: '商旅业务组件集',
          labelEn: 'Travel Feature Components',
        ),
      ],
    ),
  ];

  /// Looks up a canonical entry by its [route] path.
  static ZShowcaseEntry entryForRoute(String route) {
    for (final group in componentGroups) {
      for (final entry in group.entries) {
        if (entry.route == route) {
          return entry;
        }
      }
    }
    throw ArgumentError.value(route, 'route', 'Unknown showcase route');
  }
}

class ZShowcaseGroup {
  const ZShowcaseGroup({
    required this.titleZh,
    required this.titleEn,
    required this.entries,
  });

  final String titleZh;
  final String titleEn;
  final List<ZShowcaseEntry> entries;

  String localizedTitle(bool isZh) => isZh ? titleZh : titleEn;
}

class ZShowcaseEntry {
  const ZShowcaseEntry({
    required this.route,
    required this.labelZh,
    required this.labelEn,
  });

  final String route;
  final String labelZh;
  final String labelEn;

  String localizedLabel(bool isZh) => isZh ? labelZh : labelEn;
}
