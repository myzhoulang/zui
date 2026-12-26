# ZUI — Flutter 组件库 Monorepo

支持 **iOS / Android / 鸿蒙（HarmonyOS NEXT） / Web** 的纯 Flutter 组件库（单包分目录结构，零强制原生插件依赖）。

- 设计体系：`ZTokens.fromPrimary(...)` 动态主色派生整套语义 Token 与组件级 `*Tokens`，兼容多品牌亮/暗主题。
- 原生能力边界：选图/上传、定位/地图、支付、IM、系统权限等宿主接口统一留纯 UI 回调槽位，详见 [TODOS.md](./TODOS.md)。

## 目录结构

```text
zui/
├── pubspec.yaml                  # Pub Workspaces + Melos 7 根配置
├── analysis_options.yaml         # 全仓共享严格 Lint 规则
├── TODOS.md                      # 原生平台与宿主 SDK 接口对接清单（NATIVE-001 ~ NATIVE-014）
├── scripts/
│   ├── check_zui_guards.sh       # 白牌脱敏与 Token 守卫脚本
│   └── init_platforms.sh         # 补齐 example_app (含 ohos) 与 widgetbook 原生壳
├── packages/
│   └── zui/                      # 唯一组件库包（纯 Flutter：flutter + flutter_localizations + intl）
│       ├── l10n.yaml             # 多语言生成配置
│       ├── lib/
│       │   ├── zui.dart          # 唯一对外导出入口
│       │   ├── l10n/             # 中英文 ARB 与 generated/ 生成代码
│       │   └── src/
│       │       ├── core/         # ZTokens、ZComponentTokens、ZThemeController、ZLocaleController
│       │       ├── internal/     # 库内底层零件（ZPressable、ZFocusSurface、ZFocusTraversal）
│       │       ├── components/   # 通用基础/表单/导航/展示/反馈组件
│       │       └── features/     # 业务特性组件（ride/、travel/）
│       └── test/                 # 与 lib/src/ 镜像对应的单测与 Widget 测试
├── apps/
│   ├── example_app/              # 真实场景示例 App（支持 ohos/android/ios/web）
│   └── widgetbook/               # 组件隔离调试台与设计走查站
└── bricks/
    └── zui_component/            # Mason 模板：一键生成组件源码与单测
```

## 组件与业务特性清单

### 通用组件（`packages/zui/lib/src/components/`）
- **基础（`basic/`）**：`ZBadge`、`ZBaseButton`、`ZTag`
- **表单（`form/`）**：`ZCalendarSheet`、`ZCascaderSheet`、`ZCheckbox` / `ZCheckboxGroup(max)`、`ZDateTimePickerSheet`、`ZFilterChip` / `ZFilterChipGroup`、`ZForm` / `ZFormGroup` / `ZFormField`、`ZFormRow`、`ZInput` / `ZTextArea`、`ZNumberKeyboard`、`ZPasscodeInput`、`ZPicker` / `ZPickerSheet`、`ZRadio` / `ZRadioGroup`、`ZRate`、`ZSearchBar`、`ZSlider` / `ZRangeSlider`、`ZStepper`、`ZSwitch`、`ZUploader`
- **导航（`navigation/`）**：`ZAppBar`、`ZBackTop`、`ZBottomBar`、`ZDropdownMenu`、`ZIndexBar`、`ZSideBar`、`ZTabBar`、`ZTabs`
- **展示（`display/`）**：`ZAvatar` / `ZAvatarGroup`、`ZCard`、`ZCollapse`、`ZCountDown`、`ZDivider`、`ZGrid`、`ZImage`、`ZListTile`、`ZProgress`、`ZStepTimeline`、`ZStickyHeader`、`ZSwiper`、`ZTextEllipsis`、`ZWatermark`
- **反馈（`feedback/`）**：`ZBottomSheet`、`ZDialog`、`ZEmptyState`、`ZFloatingPanel`、`ZImagePreview`、`ZLoadMore`、`ZNoticeBanner`、`ZPopover`、`ZPullRefresh`、`ZResult`、`ZShareSheet`、`ZSkeleton`、`ZSwipeCell`、`ZToast`、`ZTooltip`

### 业务特性组件（`packages/zui/lib/src/features/`）
- **打车出行（`ride/`）**：`CenterPickupPin`、`DriverStatusCard`、`RideOrderStage`
- **商旅通用（`travel/`，完全白牌脱敏）**：`ZCityPickerSheet`、`ZTravelSearchCard`、`ZJourneyCard`、`ZApprovalCard`、`ZPriceBreakdownSheet`、`ZPrivacyConsentDialog`

## 快速开始与门禁检查

> 要求：Dart ≥ 3.6 / Flutter ≥ 3.27（CI 与鸿蒙使用 `3.41.9` / `ohos` 分支）。

1. **生成多语言文件**：
   ```bash
   cd packages/zui && flutter gen-l10n
   ```
2. **启动 Widgetbook 组件预览台（Chrome）**：
   ```bash
   cd apps/widgetbook && flutter run -d chrome
   ```
3. **启动示例 App**：
   ```bash
   cd apps/example_app && flutter run        # 默认设备
   cd apps/example_app && flutter run -d ohos # 鸿蒙真机
   ```
4. **全仓门禁检查（注意串行执行 `flutter test` 避免启动锁冲突）**：
   ```bash
   dart analyze --fatal-infos packages/zui apps/example_app apps/widgetbook
   cd packages/zui && flutter test && cd ../../apps/example_app && flutter test
   ./scripts/check_zui_guards.sh
   ```
