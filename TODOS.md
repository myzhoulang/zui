# 原生平台与宿主能力对接清单（TODOS）

`packages/zui` 保持**纯 Flutter 零原生插件强依赖**架构红线（仅依赖 `flutter`、`flutter_localizations` 与 `intl`）。所有涉及原生 App 接口、系统权限或第三方宿主 SDK 的能力，在组件库内仅提供纯 UI 渲染、状态机与回调/适配器槽位，由宿主 App 按下表契约在各自平台桥接实现。

## 平台对接清单

| ID | 能力名称 | 关联组件 | 纯 UI 回调契约 | iOS / Android / 鸿蒙 ohos / Web 四端对接说明 | 优先级 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `NATIVE-001` | 地图渲染与定位选点 | `CenterPickupPin` / `DriverStatusCard` | 宿主包裹地图视图并监听拖拽完成坐标回调；反向地理编码返回地点名称注入气泡文案 | **iOS**: CoreLocation + 高德/腾讯地图 SDK；**Android**: FusedLocation + 地图 SDK；**ohos**: `@kit.LocationKit` + 华为 Map Kit / 三方地图 HAR；**Web**: `navigator.geolocation` + JS 地图 SDK（需 HTTPS） | P0 |
| `NATIVE-002` | IM 客服与加密电话外呼 | `DriverStatusCard` | `onMessage` / `onCall` 点击回调，返回订单 ID 与虚拟号标识 | **iOS**: `tel://` 或隐私号 SDK + 企业 IM SDK；**Android**: `ACTION_DIAL` + IM SDK；**ohos**: `@kit.TelephonyKit` (`call.makeCall`) + IM HAR；**Web**: 打开 H5 在线客服或展示号码复制弹窗 | P1 |
| `NATIVE-003` | 原生支付通道（支付宝 / 微信 / 银联 / 华为支付） | `ZPasscodeInput` / `ZNumberKeyboard` / `ZBottomBar` | 密码输入完成后通过 `onCompleted(code)` 交由宿主加密提交；`ZBottomBar` 主按钮回调唤起收银台 | **iOS**: AlipaySDK / WechatOpenSDK / Apple Pay；**Android**: 支付 SDK（需配置 Query/Scheme）；**ohos**: Payment Kit / 支付宝与微信鸿蒙版 SDK；**Web**: 跳转 H5 收银台或 JSAPI 拉起支付 | P0 |
| `NATIVE-004` | 深链与路由唤醒 | `apps/example_app` 宿主路由 | 宿主解析 URL 参数后映射到 `Navigator` 路由与初始参数，不侵入 `packages/zui` | **iOS**: Universal Links + Associated Domains；**Android**: App Links + Intent Filter；**ohos**: App Linking (`skills` 配置)；**Web**: Path/Hash 路由直达 | P1 |
