/// 参考滴滴/高德打车全链路的 7 阶段状态机
enum RideOrderStage {
  /// 1. 选上车点（拖动底图 + 中心大头针吸附）
  pickingOrigin,

  /// 2. 起终点与 POI 搜索
  searchingAddress,

  /// 3. 选车型 / 聚合运力估价
  selectingVehicle,

  /// 4. 派单 / 排队中
  dispatching,

  /// 5a. 司机已接单赶往起点
  driverEnRoute,

  /// 5b. 司机已到达上车点（等候倒计时）
  driverArrived,

  /// 6. 行程中
  inTrip,

  /// 7. 到达终点 / 待支付 / 评价
  arrivedAndPay,
}

extension RideOrderStageLabel on RideOrderStage {
  String get label => switch (this) {
        RideOrderStage.pickingOrigin => '选上车点',
        RideOrderStage.searchingAddress => '搜索地址',
        RideOrderStage.selectingVehicle => '选车型估价',
        RideOrderStage.dispatching => '派单中',
        RideOrderStage.driverEnRoute => '司机接驾',
        RideOrderStage.driverArrived => '已到达上车点',
        RideOrderStage.inTrip => '行程中',
        RideOrderStage.arrivedAndPay => '待支付评价',
      };

  bool get showsCenterPickupPin => this == RideOrderStage.pickingOrigin;
}
