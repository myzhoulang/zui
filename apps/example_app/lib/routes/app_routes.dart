import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../pages/app_bar_demo_page.dart';
import '../pages/avatar_demo_page.dart';
import '../pages/back_top_demo_page.dart';
import '../pages/badge_demo_page.dart';
import '../pages/bottom_bar_demo_page.dart';
import '../pages/bottom_sheet_demo_page.dart';
import '../pages/button_demo_page.dart';
import '../pages/calendar_sheet_demo_page.dart';
import '../pages/card_demo_page.dart';
import '../pages/cascader_demo_page.dart';
import '../pages/checkbox_demo_page.dart';
import '../pages/collapse_demo_page.dart';
import '../pages/count_down_demo_page.dart';
import '../pages/dialog_demo_page.dart';
import '../pages/divider_demo_page.dart';
import '../pages/dropdown_menu_demo_page.dart';
import '../pages/empty_state_demo_page.dart';
import '../pages/filter_chip_demo_page.dart';
import '../pages/floating_panel_demo_page.dart';
import '../pages/form_demo_page.dart';
import '../pages/form_row_demo_page.dart';
import '../pages/grid_demo_page.dart';
import '../pages/image_demo_page.dart';
import '../pages/image_preview_demo_page.dart';
import '../pages/index_bar_demo_page.dart';
import '../pages/input_demo_page.dart';
import '../pages/list_tile_demo_page.dart';
import '../pages/load_more_demo_page.dart';
import '../pages/notice_banner_demo_page.dart';
import '../pages/page_skeleton_demo_page.dart';
import '../pages/passcode_keyboard_demo_page.dart';
import '../pages/picker_demo_page.dart';
import '../pages/popover_demo_page.dart';
import '../pages/progress_demo_page.dart';
import '../pages/pull_refresh_demo_page.dart';
import '../pages/radio_demo_page.dart';
import '../pages/rate_demo_page.dart';
import '../pages/result_demo_page.dart';
import '../pages/search_bar_demo_page.dart';
import '../pages/share_sheet_demo_page.dart';
import '../pages/side_bar_demo_page.dart';
import '../pages/skeleton_demo_page.dart';
import '../pages/slider_demo_page.dart';
import '../pages/step_timeline_demo_page.dart';
import '../pages/stepper_demo_page.dart';
import '../pages/swipe_cell_demo_page.dart';
import '../pages/swiper_demo_page.dart';
import '../pages/switch_demo_page.dart';
import '../pages/tab_bar_demo_page.dart';
import '../pages/tabs_demo_page.dart';
import '../pages/tag_demo_page.dart';
import '../pages/text_ellipsis_demo_page.dart';
import '../pages/toast_demo_page.dart';
import '../pages/tooltip_demo_page.dart';
import '../pages/travel_booking_flow_page.dart';
import '../pages/travel_components_demo_page.dart';
import '../pages/uploader_demo_page.dart';
import '../pages/watermark_demo_page.dart';

/// 外部宿主 App 自定义的主题色预设（组件库内部不绑定具体品牌）。
const kExampleThemes = <(String, Color)>[
  ('翡翠绿', Color(0xFF1EAD6F)),
  ('科技蓝', Color(0xFF5373DB)),
  ('魅影紫', Color(0xFF722ED1)),
  ('活力橙', Color(0xFFFA8C16)),
  ('明媚黄', Color(0xFFFADB14)),
];

typedef DemoGroup = ZShowcaseGroup;
typedef DemoEntry = ZShowcaseEntry;

/// 示例 App 路由常量（元数据统一来自 `ZShowcaseCatalog`）。
abstract final class AppRoutes {
  static const String home = ZShowcaseCatalog.home;
  static const String button = ZShowcaseCatalog.button;
  static const String tag = ZShowcaseCatalog.tag;
  static const String badge = ZShowcaseCatalog.badge;
  static const String filterChip = ZShowcaseCatalog.filterChip;
  static const String form = ZShowcaseCatalog.form;
  static const String formRow = ZShowcaseCatalog.formRow;
  static const String input = ZShowcaseCatalog.input;
  static const String searchBar = ZShowcaseCatalog.searchBar;
  static const String calendarSheet = ZShowcaseCatalog.calendarSheet;
  static const String passcodeKeyboard = ZShowcaseCatalog.passcodeKeyboard;
  static const String picker = ZShowcaseCatalog.picker;
  static const String stepper = ZShowcaseCatalog.stepper;
  static const String uploader = ZShowcaseCatalog.uploader;
  static const String cascader = ZShowcaseCatalog.cascader;
  static const String slider = ZShowcaseCatalog.slider;
  static const String rate = ZShowcaseCatalog.rate;
  static const String switchControl = ZShowcaseCatalog.switchControl;
  static const String checkbox = ZShowcaseCatalog.checkbox;
  static const String radio = ZShowcaseCatalog.radio;
  static const String tabs = ZShowcaseCatalog.tabs;
  static const String tabBar = ZShowcaseCatalog.tabBar;
  static const String indexBar = ZShowcaseCatalog.indexBar;
  static const String sideBar = ZShowcaseCatalog.sideBar;
  static const String backTop = ZShowcaseCatalog.backTop;
  static const String dropdownMenu = ZShowcaseCatalog.dropdownMenu;
  static const String appBar = ZShowcaseCatalog.appBar;
  static const String bottomBar = ZShowcaseCatalog.bottomBar;
  static const String listTile = ZShowcaseCatalog.listTile;
  static const String collapse = ZShowcaseCatalog.collapse;
  static const String stepTimeline = ZShowcaseCatalog.stepTimeline;
  static const String divider = ZShowcaseCatalog.divider;
  static const String card = ZShowcaseCatalog.card;
  static const String avatar = ZShowcaseCatalog.avatar;
  static const String image = ZShowcaseCatalog.image;
  static const String progress = ZShowcaseCatalog.progress;
  static const String countDown = ZShowcaseCatalog.countDown;
  static const String textEllipsis = ZShowcaseCatalog.textEllipsis;
  static const String grid = ZShowcaseCatalog.grid;
  static const String swiper = ZShowcaseCatalog.swiper;
  static const String watermark = ZShowcaseCatalog.watermark;
  static const String result = ZShowcaseCatalog.result;
  static const String noticeBanner = ZShowcaseCatalog.noticeBanner;
  static const String emptyState = ZShowcaseCatalog.emptyState;
  static const String skeleton = ZShowcaseCatalog.skeleton;
  static const String loadMore = ZShowcaseCatalog.loadMore;
  static const String dialog = ZShowcaseCatalog.dialog;
  static const String toast = ZShowcaseCatalog.toast;
  static const String bottomSheet = ZShowcaseCatalog.bottomSheet;
  static const String popover = ZShowcaseCatalog.popover;
  static const String tooltip = ZShowcaseCatalog.tooltip;
  static const String imagePreview = ZShowcaseCatalog.imagePreview;
  static const String floatingPanel = ZShowcaseCatalog.floatingPanel;
  static const String shareSheet = ZShowcaseCatalog.shareSheet;
  static const String swipeCell = ZShowcaseCatalog.swipeCell;
  static const String pullRefresh = ZShowcaseCatalog.pullRefresh;
  static const String pageSkeleton = ZShowcaseCatalog.pageSkeleton;
  static const String travelBookingFlow = ZShowcaseCatalog.travelBookingFlow;
  static const String travelComponents = ZShowcaseCatalog.travelComponents;

  static const List<DemoGroup> componentGroups =
      ZShowcaseCatalog.componentGroups;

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
      input => (_) => InputDemoPage(themeController: themeController),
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
      indexBar => (_) => IndexBarDemoPage(themeController: themeController),
      sideBar => (_) => SideBarDemoPage(themeController: themeController),
      backTop => (_) => BackTopDemoPage(themeController: themeController),
      dropdownMenu => (_) =>
          DropdownMenuDemoPage(themeController: themeController),
      appBar => (_) => AppBarDemoPage(themeController: themeController),
      bottomBar => (_) => BottomBarDemoPage(themeController: themeController),
      listTile => (_) => ListTileDemoPage(themeController: themeController),
      collapse => (_) => CollapseDemoPage(themeController: themeController),
      stepTimeline => (_) =>
          StepTimelineDemoPage(themeController: themeController),
      divider => (_) => DividerDemoPage(themeController: themeController),
      card => (_) => CardDemoPage(themeController: themeController),
      avatar => (_) => AvatarDemoPage(themeController: themeController),
      image => (_) => ImageDemoPage(themeController: themeController),
      progress => (_) => ProgressDemoPage(themeController: themeController),
      countDown => (_) => CountDownDemoPage(themeController: themeController),
      textEllipsis => (_) =>
          TextEllipsisDemoPage(themeController: themeController),
      grid => (_) => GridDemoPage(themeController: themeController),
      swiper => (_) => SwiperDemoPage(themeController: themeController),
      watermark => (_) => WatermarkDemoPage(themeController: themeController),
      result => (_) => ResultDemoPage(themeController: themeController),
      noticeBanner => (_) =>
          NoticeBannerDemoPage(themeController: themeController),
      emptyState => (_) => EmptyStateDemoPage(themeController: themeController),
      skeleton => (_) => SkeletonDemoPage(themeController: themeController),
      loadMore => (_) => LoadMoreDemoPage(themeController: themeController),
      dialog => (_) => DialogDemoPage(themeController: themeController),
      toast => (_) => ToastDemoPage(themeController: themeController),
      bottomSheet => (_) =>
          BottomSheetDemoPage(themeController: themeController),
      popover => (_) => PopoverDemoPage(themeController: themeController),
      tooltip => (_) => TooltipDemoPage(themeController: themeController),
      imagePreview => (_) =>
          ImagePreviewDemoPage(themeController: themeController),
      floatingPanel => (_) =>
          FloatingPanelDemoPage(themeController: themeController),
      shareSheet => (_) => ShareSheetDemoPage(themeController: themeController),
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
