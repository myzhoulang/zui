import 'package:flutter/widgets.dart';
import 'package:zui/zui.dart';

import '../demos/z_app_bar_showcase.dart';
import '../demos/z_avatar_showcase.dart';
import '../demos/z_back_top_showcase.dart';
import '../demos/z_badge_showcase.dart';
import '../demos/z_bottom_bar_showcase.dart';
import '../demos/z_bottom_sheet_showcase.dart';
import '../demos/z_button_showcase.dart';
import '../demos/z_calendar_sheet_showcase.dart';
import '../demos/z_card_showcase.dart';
import '../demos/z_cascader_showcase.dart';
import '../demos/z_checkbox_showcase.dart';
import '../demos/z_collapse_showcase.dart';
import '../demos/z_count_down_showcase.dart';
import '../demos/z_dialog_showcase.dart';
import '../demos/z_divider_showcase.dart';
import '../demos/z_dropdown_menu_showcase.dart';
import '../demos/z_empty_state_showcase.dart';
import '../demos/z_filter_chip_showcase.dart';
import '../demos/z_floating_panel_showcase.dart';
import '../demos/z_form_row_showcase.dart';
import '../demos/z_form_showcase.dart';
import '../demos/z_grid_showcase.dart';
import '../demos/z_image_preview_showcase.dart';
import '../demos/z_image_showcase.dart';
import '../demos/z_index_bar_showcase.dart';
import '../demos/z_input_showcase.dart';
import '../demos/z_list_tile_showcase.dart';
import '../demos/z_load_more_showcase.dart';
import '../demos/z_notice_banner_showcase.dart';
import '../demos/z_page_skeleton_showcase.dart';
import '../demos/z_passcode_keyboard_showcase.dart';
import '../demos/z_picker_showcase.dart';
import '../demos/z_popover_showcase.dart';
import '../demos/z_progress_showcase.dart';
import '../demos/z_pull_refresh_showcase.dart';
import '../demos/z_radio_showcase.dart';
import '../demos/z_rate_showcase.dart';
import '../demos/z_result_showcase.dart';
import '../demos/z_ride_flow_showcase.dart';
import '../demos/z_search_bar_showcase.dart';
import '../demos/z_share_sheet_showcase.dart';
import '../demos/z_side_bar_showcase.dart';
import '../demos/z_skeleton_showcase.dart';
import '../demos/z_slider_showcase.dart';
import '../demos/z_step_timeline_showcase.dart';
import '../demos/z_stepper_showcase.dart';
import '../demos/z_swipe_cell_showcase.dart';
import '../demos/z_swiper_showcase.dart';
import '../demos/z_switch_showcase.dart';
import '../demos/z_tab_bar_showcase.dart';
import '../demos/z_tabs_showcase.dart';
import '../demos/z_tag_showcase.dart';
import '../demos/z_text_ellipsis_showcase.dart';
import '../demos/z_toast_showcase.dart';
import '../demos/z_tooltip_showcase.dart';
import '../demos/z_travel_components_showcase.dart';
import '../demos/z_uploader_showcase.dart';
import '../demos/z_watermark_showcase.dart';

/// Canonical catalog metadata and showcase registry shared by `example_app`
/// and `widgetbook`.
///
/// Keeps component titles, group names, route paths, primary showcase builders,
/// and Widgetbook story descriptors in one place without depending on the
/// `widgetbook` package.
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

  /// Canonical Widgetbook folder names.
  static const String componentsFolder = 'Components';
  static const String travelFeaturesFolder = 'Features / Travel';
  static const String businessFolder = 'Business';

  static const EdgeInsets _fullBleedBottomPadding =
      EdgeInsets.only(bottom: ZSpacing.s6 * 2);

  static const List<ZShowcaseGroup> componentGroups = <ZShowcaseGroup>[
    ZShowcaseGroup(
      titleZh: '基础组件',
      titleEn: 'Basic Components',
      entries: <ZShowcaseEntry>[
        ZShowcaseEntry(
          route: button,
          labelZh: 'Button 按钮',
          labelEn: 'Button',
          builder: _buildButtonShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZBaseButton',
              useCaseName: 'Variants & Group',
              builder: _buildButtonShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: tag,
          labelZh: 'Tag 标签',
          labelEn: 'Tag',
          builder: _buildTagShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZTag',
              useCaseName: 'Colors & Variants',
              builder: _buildTagShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: badge,
          labelZh: 'Badge 徽标',
          labelEn: 'Badge',
          builder: _buildBadgeShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZBadge',
              useCaseName: 'Counts, Dots & Anchors',
              builder: _buildBadgeShowcase,
            ),
          ],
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
          builder: _buildFilterChipShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZFilterChip',
              useCaseName: 'Interactive & Groups',
              builder: _buildFilterChipShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: form,
          labelZh: 'Form 表单',
          labelEn: 'Form',
          builder: _buildFormShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZForm',
              useCaseName: 'Validation & Submission',
              builder: _buildFormShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: formRow,
          labelZh: 'FormRow 表单行',
          labelEn: 'FormRow',
          builder: _buildFormRowShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZFormRow',
              useCaseName: 'Layouts & States',
              builder: _buildFormRowShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: input,
          labelZh: 'Input & TextArea 输入框',
          labelEn: 'Input & TextArea',
          builder: _buildInputShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZInput',
              useCaseName: 'Inputs & TextArea',
              builder: _buildInputShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: searchBar,
          labelZh: 'SearchBar 搜索栏',
          labelEn: 'SearchBar',
          builder: _buildSearchBarShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZSearchBar',
              useCaseName: 'Shapes & Actions',
              builder: _buildSearchBarShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: calendarSheet,
          labelZh: 'CalendarSheet 日历选择器',
          labelEn: 'CalendarSheet',
          builder: _buildCalendarSheetShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZCalendarSheet',
              useCaseName: 'Single & Range Modes',
              builder: _buildCalendarSheetShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: picker,
          labelZh: 'Picker 选择器',
          labelEn: 'Picker',
          builder: _buildPickerShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZPicker',
              useCaseName: 'Wheel & Cascade',
              builder: _buildPickerWheelShowcase,
            ),
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZDateTimePickerSheet',
              useCaseName: 'Date & Time Sheet',
              builder: _buildDateTimePickerShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: stepper,
          labelZh: 'Stepper 步进器',
          labelEn: 'Stepper',
          builder: _buildStepperShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZStepper',
              useCaseName: 'Steps & Themes',
              builder: _buildStepperShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: uploader,
          labelZh: 'Uploader 上传',
          labelEn: 'Uploader',
          builder: _buildUploaderShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZUploader',
              useCaseName: 'Media Grid & States',
              builder: _buildUploaderShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: cascader,
          labelZh: 'Cascader 级联选择',
          labelEn: 'Cascader',
          builder: _buildCascaderShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZCascader',
              useCaseName: 'Multi-Level & Lazy',
              builder: _buildCascaderShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: slider,
          labelZh: 'Slider 滑块',
          labelEn: 'Slider',
          builder: _buildSliderShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZSlider',
              useCaseName: 'Single, Range & Vertical',
              builder: _buildSliderShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: rate,
          labelZh: 'Rate 评分',
          labelEn: 'Rate',
          builder: _buildRateShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZRate',
              useCaseName: 'Half-Star & Custom Icons',
              builder: _buildRateShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: passcodeKeyboard,
          labelZh: 'Passcode & Keyboard 密码与安全键盘',
          labelEn: 'Passcode & Keyboard',
          builder: _buildPasscodeKeyboardShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZPasscodeInput',
              useCaseName: 'Passcode & Verification',
              builder: _buildPasscodeOnlyShowcase,
            ),
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZNumberKeyboard',
              useCaseName: 'Security & Decimal Keyboards',
              builder: _buildKeyboardOnlyShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: switchControl,
          labelZh: 'Switch 开关',
          labelEn: 'Switch',
          builder: _buildSwitchShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZSwitch',
              useCaseName: 'Sizes, Loading & Labels',
              builder: _buildSwitchShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: checkbox,
          labelZh: 'Checkbox 复选框',
          labelEn: 'Checkbox',
          builder: _buildCheckboxShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZCheckbox',
              useCaseName: 'Single, Tristate & Group',
              builder: _buildCheckboxShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: radio,
          labelZh: 'Radio 单选框',
          labelEn: 'Radio',
          builder: _buildRadioShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZRadio',
              useCaseName: 'Variants & Groups',
              builder: _buildRadioShowcase,
            ),
          ],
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
          padding: _fullBleedBottomPadding,
          builder: _buildTabsShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZTabs',
              useCaseName: 'Line, Card & Vertical',
              builder: _buildTabsShowcase,
              padding: _fullBleedBottomPadding,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: tabBar,
          labelZh: 'TabBar 底部导航',
          labelEn: 'TabBar',
          builder: _buildTabBarShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZTabBar',
              useCaseName: 'Badges & Interactive Shell',
              builder: _buildTabBarShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: indexBar,
          labelZh: 'IndexBar & Sticky 索引栏与吸顶',
          labelEn: 'IndexBar & Sticky',
          builder: _buildIndexBarShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZIndexBar',
              useCaseName: 'Sticky Sections & Sidebar',
              builder: _buildIndexBarShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: sideBar,
          labelZh: 'SideBar 侧边导航',
          labelEn: 'SideBar',
          builder: _buildSideBarShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZSideBar',
              useCaseName: 'Categories & Badges',
              builder: _buildSideBarShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: backTop,
          labelZh: 'BackTop 回到顶部',
          labelEn: 'BackTop',
          builder: _buildBackTopShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZBackTop',
              useCaseName: 'Scroll Threshold',
              builder: _buildBackTopShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: dropdownMenu,
          labelZh: 'DropdownMenu 下拉菜单',
          labelEn: 'DropdownMenu',
          padding: _fullBleedBottomPadding,
          builder: _buildDropdownMenuShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZDropdownMenu',
              useCaseName: 'Anchored & Custom Panels',
              builder: _buildDropdownMenuShowcase,
              padding: _fullBleedBottomPadding,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: appBar,
          labelZh: 'AppBar 顶部导航栏',
          labelEn: 'AppBar',
          builder: _buildAppBarShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZAppBar',
              useCaseName: 'Variants & Bottom Slots',
              builder: _buildAppBarShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: bottomBar,
          labelZh: 'BottomBar 底部操作栏',
          labelEn: 'BottomBar',
          builder: _buildBottomBarShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZBottomBar',
              useCaseName: 'Booking & Dual CTA',
              builder: _buildBottomBarShowcase,
            ),
          ],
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
          builder: _buildListTileShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZListTile',
              useCaseName: 'Sizes, Badges & Selection',
              builder: _buildListTileShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: collapse,
          labelZh: 'Collapse 折叠面板',
          labelEn: 'Collapse',
          builder: _buildCollapseShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZCollapse',
              useCaseName: 'Accordion & Nested Form',
              builder: _buildCollapseShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: stepTimeline,
          labelZh: 'StepTimeline 步骤时间轴',
          labelEn: 'StepTimeline',
          builder: _buildStepTimelineShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZStepTimeline',
              useCaseName: 'Vertical & Horizontal',
              builder: _buildStepTimelineShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: divider,
          labelZh: 'Divider 分割线',
          labelEn: 'Divider',
          builder: _buildDividerShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZDivider',
              useCaseName: 'Dashed, Labels & Vertical',
              builder: _buildDividerShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: card,
          labelZh: 'Card 卡片',
          labelEn: 'Card',
          builder: _buildCardShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZCard',
              useCaseName: 'Variants & Slots',
              builder: _buildCardShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: avatar,
          labelZh: 'Avatar 头像',
          labelEn: 'Avatar',
          builder: _buildAvatarShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZAvatar',
              useCaseName: 'Sizes, Shapes & Group',
              builder: _buildAvatarShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: image,
          labelZh: 'Image 图片',
          labelEn: 'Image',
          builder: _buildImageShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZImage',
              useCaseName: 'Shapes, States & Fit',
              builder: _buildImageShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: progress,
          labelZh: 'Progress 进度条',
          labelEn: 'Progress',
          builder: _buildProgressShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZProgress',
              useCaseName: 'Linear & Circle',
              builder: _buildProgressShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: countDown,
          labelZh: 'CountDown 倒计时',
          labelEn: 'CountDown',
          builder: _buildCountDownShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZCountDown',
              useCaseName: 'Formats & Controller',
              builder: _buildCountDownShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: textEllipsis,
          labelZh: 'TextEllipsis 文本折叠',
          labelEn: 'TextEllipsis',
          builder: _buildTextEllipsisShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZTextEllipsis',
              useCaseName: 'Expand & Collapse',
              builder: _buildTextEllipsisShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: grid,
          labelZh: 'Grid 宫格',
          labelEn: 'Grid',
          builder: _buildGridShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZGrid',
              useCaseName: 'Columns, Badges & Gutters',
              builder: _buildGridShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: swiper,
          labelZh: 'Swiper 轮播',
          labelEn: 'Swiper',
          builder: _buildSwiperShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZSwiper',
              useCaseName: 'Indicators & Carousel',
              builder: _buildSwiperShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: watermark,
          labelZh: 'Watermark 水印',
          labelEn: 'Watermark',
          builder: _buildWatermarkShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZWatermark',
              useCaseName: 'Multi-Line & Interactive',
              builder: _buildWatermarkShowcase,
            ),
          ],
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
          builder: _buildNoticeBannerShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZNoticeBanner',
              useCaseName: 'Tones, Marquee & Actions',
              builder: _buildNoticeBannerShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: emptyState,
          labelZh: 'EmptyState 空状态',
          labelEn: 'EmptyState',
          builder: _buildEmptyStateShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZEmptyState',
              useCaseName: 'Presets & Retry',
              builder: _buildEmptyStateShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: result,
          labelZh: 'Result 结果页',
          labelEn: 'Result',
          builder: _buildResultShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZResult',
              useCaseName: 'Statuses & Actions',
              builder: _buildResultShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: skeleton,
          labelZh: 'Skeleton 骨架屏',
          labelEn: 'Skeleton',
          builder: _buildSkeletonShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZSkeleton',
              useCaseName: 'Shapes & Presets',
              builder: _buildSkeletonShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: loadMore,
          labelZh: 'LoadMore 加载更多',
          labelEn: 'LoadMore',
          builder: _buildLoadMoreShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZLoadMore',
              useCaseName: 'States & Auto Trigger',
              builder: _buildLoadMoreShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: dialog,
          labelZh: 'Dialog 对话框',
          labelEn: 'Dialog',
          builder: _buildDialogShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZDialog',
              useCaseName: 'Alert, Confirm & Async',
              builder: _buildDialogShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: toast,
          labelZh: 'Toast 轻提示',
          labelEn: 'Toast',
          builder: _buildToastShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZToast',
              useCaseName: 'Styles & Positions',
              builder: _buildToastShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: bottomSheet,
          labelZh: 'BottomSheet 底部弹窗',
          labelEn: 'BottomSheet',
          builder: _buildBottomSheetShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZBottomSheet',
              useCaseName: 'Sheets & Action Menus',
              builder: _buildBottomSheetShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: popover,
          labelZh: 'Popover 气泡弹出框',
          labelEn: 'Popover',
          builder: _buildPopoverShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZPopover',
              useCaseName: 'Placements & Menus',
              builder: _buildPopoverShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: tooltip,
          labelZh: 'Tooltip 文字提示',
          labelEn: 'Tooltip',
          builder: _buildTooltipShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZTooltip',
              useCaseName: 'Themes & Placements',
              builder: _buildTooltipShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: imagePreview,
          labelZh: 'ImagePreview 图片预览',
          labelEn: 'ImagePreview',
          builder: _buildImagePreviewShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZImagePreview',
              useCaseName: 'Gallery & Zoom',
              builder: _buildImagePreviewShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: floatingPanel,
          labelZh: 'FloatingPanel 浮动面板',
          labelEn: 'FloatingPanel',
          builder: _buildFloatingPanelShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZFloatingPanel',
              useCaseName: 'Draggable Multi-Anchor',
              builder: _buildFloatingPanelShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: shareSheet,
          labelZh: 'ShareSheet 分享面板',
          labelEn: 'ShareSheet',
          builder: _buildShareSheetShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZShareSheet',
              useCaseName: 'Single & Multi-Row',
              builder: _buildShareSheetShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: swipeCell,
          labelZh: 'SwipeCell 滑动操作',
          labelEn: 'SwipeCell',
          builder: _buildSwipeCellShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZSwipeCell',
              useCaseName: 'Bidirectional & Group Close',
              builder: _buildSwipeCellShowcase,
            ),
          ],
        ),
        ZShowcaseEntry(
          route: pullRefresh,
          labelZh: 'PullRefresh 下拉刷新',
          labelEn: 'PullRefresh',
          scrollable: false,
          builder: _buildPullRefreshShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: 'ZPullRefresh',
              useCaseName: 'Pull Down & Statuses',
              builder: _buildPullRefreshShowcase,
              scrollable: false,
            ),
          ],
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
          usesOwnScaffold: true,
          scrollable: false,
          builder: _buildPageSkeletonShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: componentsFolder,
              componentName: travelPageSkeletonTitleEn,
              useCaseName: 'Travel Booking Skeleton',
              builder: _buildPageSkeletonShowcase,
              scrollable: false,
            ),
          ],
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
          builder: _buildTravelComponentsShowcase,
          stories: <ZShowcaseStory>[
            ZShowcaseStory(
              folder: travelFeaturesFolder,
              componentName: 'ZCityPickerSheet',
              useCaseName: 'City Picker',
              builder: _buildTravelCityPickerShowcase,
            ),
            ZShowcaseStory(
              folder: travelFeaturesFolder,
              componentName: 'ZTravelSearchCard',
              useCaseName: 'Flight & Train Search',
              builder: _buildTravelSearchCardShowcase,
            ),
            ZShowcaseStory(
              folder: travelFeaturesFolder,
              componentName: 'ZJourneyCard',
              useCaseName: 'Itinerary Item',
              builder: _buildTravelJourneyCardShowcase,
            ),
            ZShowcaseStory(
              folder: travelFeaturesFolder,
              componentName: 'ZApprovalCard',
              useCaseName: 'Over-Policy Pending',
              builder: _buildTravelApprovalCardShowcase,
            ),
            ZShowcaseStory(
              folder: travelFeaturesFolder,
              componentName: 'ZPriceBreakdownSheet',
              useCaseName: 'Price Breakdown',
              builder: _buildTravelPriceBreakdownShowcase,
            ),
            ZShowcaseStory(
              folder: travelFeaturesFolder,
              componentName: 'ZPrivacyConsentDialog',
              useCaseName: 'Privacy Consent',
              builder: _buildTravelPrivacyConsentShowcase,
            ),
          ],
        ),
      ],
    ),
  ];

  /// Additional Widgetbook stories not directly tied to a catalog route.
  static const List<ZShowcaseStory> extraStories = <ZShowcaseStory>[
    ZShowcaseStory(
      folder: businessFolder,
      componentName: rideHailingFlowTitleEn,
      useCaseName: 'Stage-Aware Flow',
      builder: _buildRideFlowShowcase,
      scrollable: false,
    ),
    ZShowcaseStory(
      folder: businessFolder,
      componentName: rideHailingFlowTitleEn,
      useCaseName: 'Driver En Route',
      builder: _buildRideFlowDriverEnRouteShowcase,
      scrollable: false,
    ),
  ];

  /// All catalog entries flattened in group order.
  static Iterable<ZShowcaseEntry> get allEntries sync* {
    for (final group in componentGroups) {
      yield* group.entries;
    }
  }

  /// All declarative Widgetbook stories across [componentGroups] and
  /// [extraStories].
  static List<ZShowcaseStory> get allStories => <ZShowcaseStory>[
        for (final entry in allEntries) ...entry.stories,
        ...extraStories,
      ];

  /// Looks up a canonical entry by its [route] path, returning `null` if none
  /// matches.
  static ZShowcaseEntry? maybeEntryForRoute(String? route) {
    if (route == null) return null;
    for (final group in componentGroups) {
      for (final entry in group.entries) {
        if (entry.route == route) {
          return entry;
        }
      }
    }
    return null;
  }

  /// Looks up a canonical entry by its [route] path.
  static ZShowcaseEntry entryForRoute(String route) {
    final entry = maybeEntryForRoute(route);
    if (entry != null) {
      return entry;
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
    this.builder,
    this.scrollable = true,
    this.padding,
    this.usesOwnScaffold = false,
    this.stories = const <ZShowcaseStory>[],
  });

  final String route;
  final String labelZh;
  final String labelEn;
  final WidgetBuilder? builder;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;
  final bool usesOwnScaffold;
  final List<ZShowcaseStory> stories;

  String localizedLabel(bool isZh) => isZh ? labelZh : labelEn;
}

/// Declarative Widgetbook story descriptor owned by `zui_showcase`.
class ZShowcaseStory {
  const ZShowcaseStory({
    required this.folder,
    required this.componentName,
    required this.useCaseName,
    required this.builder,
    this.scrollable = true,
    this.padding,
  });

  final String folder;
  final String componentName;
  final String useCaseName;
  final WidgetBuilder builder;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;
}

Widget _buildButtonShowcase(BuildContext context) => const ZButtonShowcase();
Widget _buildTagShowcase(BuildContext context) => const ZTagShowcase();
Widget _buildBadgeShowcase(BuildContext context) => const ZBadgeShowcase();
Widget _buildFilterChipShowcase(BuildContext context) =>
    const ZFilterChipShowcase();
Widget _buildFormShowcase(BuildContext context) => const ZFormShowcase();
Widget _buildFormRowShowcase(BuildContext context) => const ZFormRowShowcase();
Widget _buildInputShowcase(BuildContext context) => const ZInputShowcase();
Widget _buildSearchBarShowcase(BuildContext context) =>
    const ZSearchBarShowcase();
Widget _buildCalendarSheetShowcase(BuildContext context) =>
    const ZCalendarSheetShowcase();
Widget _buildPickerShowcase(BuildContext context) => const ZPickerShowcase();
Widget _buildPickerWheelShowcase(BuildContext context) =>
    const ZPickerShowcase(showDateTimePicker: false);
Widget _buildDateTimePickerShowcase(BuildContext context) =>
    const ZPickerShowcase(showWheelPicker: false);
Widget _buildStepperShowcase(BuildContext context) => const ZStepperShowcase();
Widget _buildUploaderShowcase(BuildContext context) =>
    const ZUploaderShowcase();
Widget _buildCascaderShowcase(BuildContext context) =>
    const ZCascaderShowcase();
Widget _buildSliderShowcase(BuildContext context) => const ZSliderShowcase();
Widget _buildRateShowcase(BuildContext context) => const ZRateShowcase();
Widget _buildPasscodeKeyboardShowcase(BuildContext context) =>
    const ZPasscodeKeyboardShowcase();
Widget _buildPasscodeOnlyShowcase(BuildContext context) =>
    const ZPasscodeKeyboardShowcase(showKeyboard: false);
Widget _buildKeyboardOnlyShowcase(BuildContext context) =>
    const ZPasscodeKeyboardShowcase(showPasscode: false);
Widget _buildSwitchShowcase(BuildContext context) => const ZSwitchShowcase();
Widget _buildCheckboxShowcase(BuildContext context) =>
    const ZCheckboxShowcase();
Widget _buildRadioShowcase(BuildContext context) => const ZRadioShowcase();
Widget _buildTabsShowcase(BuildContext context) => const ZTabsShowcase();
Widget _buildTabBarShowcase(BuildContext context) => const ZTabBarShowcase();
Widget _buildIndexBarShowcase(BuildContext context) =>
    const ZIndexBarShowcase();
Widget _buildSideBarShowcase(BuildContext context) => const ZSideBarShowcase();
Widget _buildBackTopShowcase(BuildContext context) => const ZBackTopShowcase();
Widget _buildDropdownMenuShowcase(BuildContext context) =>
    const ZDropdownMenuShowcase();
Widget _buildAppBarShowcase(BuildContext context) => const ZAppBarShowcase();
Widget _buildBottomBarShowcase(BuildContext context) =>
    const ZBottomBarShowcase();
Widget _buildListTileShowcase(BuildContext context) =>
    const ZListTileShowcase();
Widget _buildCollapseShowcase(BuildContext context) =>
    const ZCollapseShowcase();
Widget _buildStepTimelineShowcase(BuildContext context) =>
    const ZStepTimelineShowcase();
Widget _buildDividerShowcase(BuildContext context) => const ZDividerShowcase();
Widget _buildCardShowcase(BuildContext context) => const ZCardShowcase();
Widget _buildAvatarShowcase(BuildContext context) => const ZAvatarShowcase();
Widget _buildImageShowcase(BuildContext context) => const ZImageShowcase();
Widget _buildProgressShowcase(BuildContext context) =>
    const ZProgressShowcase();
Widget _buildCountDownShowcase(BuildContext context) =>
    const ZCountDownShowcase();
Widget _buildTextEllipsisShowcase(BuildContext context) =>
    const ZTextEllipsisShowcase();
Widget _buildGridShowcase(BuildContext context) => const ZGridShowcase();
Widget _buildSwiperShowcase(BuildContext context) => const ZSwiperShowcase();
Widget _buildWatermarkShowcase(BuildContext context) =>
    const ZWatermarkShowcase();
Widget _buildNoticeBannerShowcase(BuildContext context) =>
    const ZNoticeBannerShowcase();
Widget _buildEmptyStateShowcase(BuildContext context) =>
    const ZEmptyStateShowcase();
Widget _buildResultShowcase(BuildContext context) => const ZResultShowcase();
Widget _buildSkeletonShowcase(BuildContext context) =>
    const ZSkeletonShowcase();
Widget _buildLoadMoreShowcase(BuildContext context) =>
    const ZLoadMoreShowcase();
Widget _buildDialogShowcase(BuildContext context) => const ZDialogShowcase();
Widget _buildToastShowcase(BuildContext context) => const ZToastShowcase();
Widget _buildBottomSheetShowcase(BuildContext context) =>
    const ZBottomSheetShowcase();
Widget _buildPopoverShowcase(BuildContext context) => const ZPopoverShowcase();
Widget _buildTooltipShowcase(BuildContext context) => const ZTooltipShowcase();
Widget _buildImagePreviewShowcase(BuildContext context) =>
    const ZImagePreviewShowcase();
Widget _buildFloatingPanelShowcase(BuildContext context) =>
    const ZFloatingPanelShowcase();
Widget _buildShareSheetShowcase(BuildContext context) =>
    const ZShareSheetShowcase();
Widget _buildSwipeCellShowcase(BuildContext context) =>
    const ZSwipeCellShowcase();
Widget _buildPullRefreshShowcase(BuildContext context) =>
    const ZPullRefreshShowcase();
Widget _buildPageSkeletonShowcase(BuildContext context) =>
    const ZPageSkeletonShowcase();
Widget _buildTravelComponentsShowcase(BuildContext context) =>
    const ZTravelComponentsShowcase();
Widget _buildTravelCityPickerShowcase(BuildContext context) =>
    const ZTravelComponentsShowcase(
      onlySection: ZTravelShowcaseSection.cityPicker,
    );
Widget _buildTravelSearchCardShowcase(BuildContext context) =>
    const ZTravelComponentsShowcase(
      onlySection: ZTravelShowcaseSection.searchCard,
    );
Widget _buildTravelJourneyCardShowcase(BuildContext context) =>
    const ZTravelComponentsShowcase(
      onlySection: ZTravelShowcaseSection.journeyCard,
    );
Widget _buildTravelApprovalCardShowcase(BuildContext context) =>
    const ZTravelComponentsShowcase(
      onlySection: ZTravelShowcaseSection.approvalCard,
    );
Widget _buildTravelPriceBreakdownShowcase(BuildContext context) =>
    const ZTravelComponentsShowcase(
      onlySection: ZTravelShowcaseSection.priceBreakdown,
    );
Widget _buildTravelPrivacyConsentShowcase(BuildContext context) =>
    const ZTravelComponentsShowcase(
      onlySection: ZTravelShowcaseSection.privacyConsent,
    );
Widget _buildRideFlowShowcase(BuildContext context) =>
    const ZRideFlowShowcase();
Widget _buildRideFlowDriverEnRouteShowcase(BuildContext context) =>
    const ZRideFlowShowcase(initialStage: RideOrderStage.driverEnRoute);
