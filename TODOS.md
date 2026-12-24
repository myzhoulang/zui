# 原生平台与宿主能力对接清单（TODOS）

`packages/zui` 保持**纯 Flutter 零原生插件强依赖**架构红线（仅依赖 `flutter`、`flutter_localizations` 与 `intl`）。所有涉及原生 App 接口、系统权限或第三方宿主 SDK 的能力，在组件库内仅提供纯 UI 渲染、状态机与回调/适配器槽位，由宿主 App 按下表契约在各自平台桥接实现。

## 平台对接清单

| ID | 能力名称 | 关联组件 | 纯 UI 回调契约 | iOS / Android / 鸿蒙 ohos / Web 四端对接说明 | 优先级 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `NATIVE-001` | 地图渲染与定位选点 | `CenterPickupPin` / `DriverStatusCard` | 宿主包裹地图视图并监听拖拽完成坐标回调；反向地理编码返回地点名称注入气泡文案 | **iOS**: CoreLocation + 高德/腾讯地图 SDK；**Android**: FusedLocation + 地图 SDK；**ohos**: `@kit.LocationKit` + 华为 Map Kit / 三方地图 HAR；**Web**: `navigator.geolocation` + JS 地图 SDK（需 HTTPS） | P0 |
| `NATIVE-002` | IM 客服与加密电话外呼 | `DriverStatusCard` | `onMessage` / `onCall` 点击回调，返回订单 ID 与虚拟号标识 | **iOS**: `tel://` 或隐私号 SDK + 企业 IM SDK；**Android**: `ACTION_DIAL` + IM SDK；**ohos**: `@kit.TelephonyKit` (`call.makeCall`) + IM HAR；**Web**: 打开 H5 在线客服或展示号码复制弹窗 | P1 |
| `NATIVE-003` | 原生支付通道（支付宝 / 微信 / 银联 / 华为支付） | `ZPasscodeInput` / `ZNumberKeyboard` / `ZBottomBar` | 密码输入完成后通过 `onCompleted(code)` 交由宿主加密提交；`ZBottomBar` 主按钮回调唤起收银台 | **iOS**: AlipaySDK / WechatOpenSDK / Apple Pay；**Android**: 支付 SDK（需配置 Query/Scheme）；**ohos**: Payment Kit / 支付宝与微信鸿蒙版 SDK；**Web**: 跳转 H5 收银台或 JSAPI 拉起支付 | P0 |
| `NATIVE-004` | 深链与路由唤醒 | `apps/example_app` 宿主路由 | 宿主解析 URL 参数后映射到 `Navigator` 路由与初始参数，不侵入 `packages/zui` | **iOS**: Universal Links + Associated Domains；**Android**: App Links + Intent Filter；**ohos**: App Linking (`skills` 配置)；**Web**: Path/Hash 路由直达 | P1 |
| `NATIVE-005` | 相册选图 / 相机拍照 / 文件选择 | `ZUploader` | `onPick()` 回调由宿主调起系统选择器，结果转换为 `ZUploadFile` 注入 `files` 列表 | **iOS**: PHPicker / UIImagePickerController / UIDocumentPicker；**Android**: Photo Picker / CameraX / SAF；**ohos**: `@kit.MediaLibraryKit` / `@kit.CameraKit` / `@kit.CoreFileKit`；**Web**: `<input type="file">` / MediaDevices API | P0 |
| `NATIVE-006` | 分片上传 / 断点续传 / 图片压缩 | `ZUploader` | 宿主管理上传队列并实时更新 `ZUploadFile.status`（`uploading`/`done`/`failed`）与 `progress`（`0.0..1.0`），失败点击触发 `onRetry(file, index)` | **iOS**: URLSession background upload + ImageIO 压缩；**Android**: OkHttp/WorkManager + Bitmap 压缩；**ohos**: `@kit.BasicServicesKit` (`request.agent`) + `@kit.ImageKit`；**Web**: Fetch/XHR multipart + Canvas 压缩 | P0 |
| `NATIVE-007` | 全屏图片缩放预览与 PDF 预览器 | `ZUploader` | `onPreview(file, index)` 回调传入当前附件对象与索引，由宿主打开全屏画廊或文档查看器 | **iOS**: QLPreviewController / 原生画廊；**Android**: 原生缩放画廊 / PdfRenderer；**ohos**: `@kit.PreviewKit`；**Web**: Modal Lightbox / PDF.js / 新标签打开 | P1 |
