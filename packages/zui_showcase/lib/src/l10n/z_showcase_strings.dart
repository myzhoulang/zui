import 'package:flutter/widgets.dart';
import 'package:zui/zui.dart';

/// Locale-aware copy for all shared showcase demos.
///
/// Resolves strings from `Localizations.localeOf(context)` so both
/// `ZLocaleController` in `example_app` and `LocalizationAddon` in `widgetbook`
/// drive identical localized labels.
class ZShowcaseStrings {
  const ZShowcaseStrings({required this.isZh});

  factory ZShowcaseStrings.of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return ZShowcaseStrings(isZh: locale?.languageCode == 'zh');
  }

  final bool isZh;

  String pick(String zh, String en) => isZh ? zh : en;

  // --- Shared feedback ---
  String lastTappedBanner(String label, int count) =>
      isZh ? '最近触发：$label（共 $count 次）' : 'Last tapped: $label ($count)';

  String get tapAnyButtonHint =>
      pick('点击任意按钮以查看交互反馈', 'Tap any button to see interactive feedback');

  String tappedToast(String label) => isZh ? '点击了$label' : 'Tapped $label';

  // --- LoadMore status labels (never expose raw Dart enum names) ---
  String loadMoreStatusLabel(ZLoadMoreStatus status) => switch (status) {
        ZLoadMoreStatus.idle => pick('待加载', 'Ready to Load'),
        ZLoadMoreStatus.loading => pick('加载中', 'Loading'),
        ZLoadMoreStatus.noMore => pick('没有更多', 'All Loaded'),
        ZLoadMoreStatus.error => pick('加载失败', 'Load Failed'),
      };

  // --- RideOrderStage localized labels ---
  String rideStageLabel(RideOrderStage stage) => switch (stage) {
        RideOrderStage.pickingOrigin => pick('选上车点', 'Pick Origin'),
        RideOrderStage.searchingAddress => pick('搜索地址', 'Search Address'),
        RideOrderStage.selectingVehicle => pick('选车型估价', 'Select Vehicle'),
        RideOrderStage.dispatching => pick('派单中', 'Dispatching'),
        RideOrderStage.driverEnRoute => pick('司机接驾', 'Driver En Route'),
        RideOrderStage.driverArrived => pick('已到达上车点', 'Driver Arrived'),
        RideOrderStage.inTrip => pick('行程中', 'In Trip'),
        RideOrderStage.arrivedAndPay => pick('待支付评价', 'Arrived & Pay'),
      };

  String rideStageHeadline(RideOrderStage stage) => switch (stage) {
        RideOrderStage.pickingOrigin => pick(
            '拖动地图确认上车点，暂未指派司机',
            'Drag the map to confirm pickup point — no driver assigned yet',
          ),
        RideOrderStage.searchingAddress => pick(
            '正在输入起终点地址',
            'Enter origin and destination addresses',
          ),
        RideOrderStage.selectingVehicle => pick(
            '已为您估算车型与参考价，确认后发起叫车',
            'Review vehicle options and fare estimate before requesting',
          ),
        RideOrderStage.dispatching => pick(
            '正在为您呼叫附近司机，请稍候...',
            'Matching you with a nearby driver...',
          ),
        RideOrderStage.driverEnRoute => pick(
            '司机距您 1.1km · 预计 3 分钟到达',
            'Driver is 1.1 km away · ETA 3 min',
          ),
        RideOrderStage.driverArrived => pick(
            '司机已到达上车点 · 免费等候 02:45',
            'Driver has arrived · Free wait 02:45',
          ),
        RideOrderStage.inTrip => pick(
            '正在前往终点 · 预计 14:25 到达',
            'Heading to destination · ETA 14:25',
          ),
        RideOrderStage.arrivedAndPay => pick(
            '已到达终点 · 本次行程待支付评价',
            'Arrived at destination · Ready for payment and rating',
          ),
      };
}
