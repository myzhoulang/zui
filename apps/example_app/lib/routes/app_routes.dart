import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../pages/travel_booking_flow_page.dart';
import '../widgets/demo_scaffold.dart';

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

/// 示例 App 路由常量（元数据与页面构建器统一来自 `ZShowcaseCatalog`）。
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
      travelBookingFlow => (_) =>
          TravelBookingFlowPage(themeController: themeController),
      final routeName => _resolveRegistryBuilder(
          routeName,
          themeController: themeController,
          fallback: homeBuilder,
        ),
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: builder,
    );
  }

  static WidgetBuilder _resolveRegistryBuilder(
    String? routeName, {
    required ZThemeController themeController,
    required WidgetBuilder fallback,
  }) {
    final entry = ZShowcaseCatalog.maybeEntryForRoute(routeName);
    final showcaseBuilder = entry?.builder;
    if (entry == null || showcaseBuilder == null) {
      return fallback;
    }

    if (entry.usesOwnScaffold) {
      return (context) => ZShowcaseHost(
            onToggleBrightness: () =>
                unawaited(themeController.toggleBrightness()),
            child: showcaseBuilder(context),
          );
    }

    return (context) {
      final isZh = Localizations.localeOf(context).languageCode == 'zh';
      return DemoPageScaffold(
        title: entry.localizedLabel(isZh),
        themeController: themeController,
        scrollable: entry.scrollable,
        padding: entry.padding,
        body: showcaseBuilder(context),
      );
    };
  }
}
