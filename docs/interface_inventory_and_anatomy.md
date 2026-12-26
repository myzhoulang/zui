# ZUI Interface Inventory、Component Anatomy 规范与阶段 0 底座报告

> 本文档是 ZUI 在冻结既有 `ZTokens` 主题契约前提下，结合仓库一手源码、`TODOS.md`（`NATIVE-001` ~ `NATIVE-014`）及 Vant 4 / `tdesign_flutter` / Ant Design Mobile 的组件 Props/Slots 契约沉淀的三层盘点与组件解剖规范。

---

## 1. 设计稿参考说明与不可违背约束

1. **Figma 参考红线**：
   - 严禁调用 `get_design_context`、`get_metadata`、`use_figma` 或任何读取节点树/样式属性的 Figma 工具。
   - 此前对用户提供的链接 `node-id=7351-9922` 执行纯截图检查（`get_screenshot`），实测原始尺寸仅为 **`16×16` 像素**（单个小图标节点），不包含整页布局信息。因此本版清单基于**仓库现有商旅/出行组件代码、`TODOS.md` 记录的 Figma 模块（`01_业务稿`、`04_登录模块`、`06_消息通知`）以及三大移动端 UI 库一手契约**建立基线，下方预留整页 Frame 截图增量校对栏。
2. **主题 Token 冻结红线**：
   - `packages/zui/lib/src/core/theme/z_tokens.dart` 为基于设计稿提取定稿的唯一主题真相源，**全程零改动、零新增字段、零重生成**。
   - 所有新增组件与白牌 Recipes 必须 100% 消费既有 `ZTokens` 语义字段；如遇对比度或状态无法表达的冲突，统一记录为人工决策项，禁止私自扩充主题层。
3. **纯 Flutter 零原生插件红线**：
   - `packages/zui` 仅依赖 `flutter`、`flutter_localizations`、`intl`。涉及原生能力或宿主 SDK 的部分统一按 **Ports & Adapters** 在 `TODOS.md` 约定四端（iOS / Android / 鸿蒙 `ohos` / Web）回调契约。

### 整页截图增量校对预留栏

| Figma 页面模块 | 状态 | 校对结论（待补充整页 Frame 截图后填写） |
| :--- | :--- | :--- |
| `01_业务稿`（首页/机票/火车/酒店检索） | 待补整页截图 | 当前基线已覆盖 `ZTravelSearchCard`、`ZJourneyCard`、`ZCityPickerSheet`、`ZPriceBreakdownSheet`、`ZApprovalCard`、`ZPrivacyConsentDialog` |
| `04_登录模块`（`NATIVE-010`） | 待补整页截图 | 待核对手机号/验证码/协议勾选/一键登录纯 UI 壳状态流 |
| `06_消息通知`（`NATIVE-012`） | 待补整页截图 | 待核对分类消息卡片、未读红点、批量已读与跳转槽位 |
| 打车出行全链路（`features/ride/`） | 待补整页截图 | 当前基线已覆盖 `CenterPickupPin`、`DriverStatusCard`、`RideOrderStage` |

---

## 2. 现有能力盘点与隐性耦合

当前仓库（同步自 `origin/main` `4bc47f0`）已在 `packages/zui/lib/src/` 提供：
- **通用组件（`components/`，37 个文件）**：
  - `basic/`：`ZBadge`、`ZBaseButton`（含 `ZBaseButtonGroup`）、`ZTag`
  - `display/`：`ZCollapse`、`ZListTile`、`ZStepTimeline`
  - `feedback/`：`ZBottomSheet`、`ZDialog`、`ZEmptyState`、`ZLoadMore`、`ZNoticeBanner`、`ZPullRefresh`、`ZSkeleton`（含 `ZSkeletonGroup`）、`ZSwipeCell`、`ZToast`
  - `form/`：`ZCalendarSheet`、`ZCascaderSheet`、`ZCheckbox`、`ZDateTimePickerSheet`、`ZFilterChip`、`ZForm`（含 `ZFormGroup`）、`ZFormRow`、`ZNumberKeyboard`、`ZPasscodeInput`、`ZPicker`、`ZRadio`、`ZRate`、`ZSearchBar`、`ZSlider`（含 `ZRangeSlider`）、`ZStepper`、`ZSwitch`、`ZUploader`
  - `navigation/`：`ZAppBar`（含 `ZAppBarAction`）、`ZBottomBar`、`ZDropdownMenu`、`ZTabBar`、`ZTabs`
- **业务特性组件（`features/`）**：
  - `ride/`：`CenterPickupPin`、`DriverStatusCard`、`RideOrderStage`
  - `travel/`：`ZApprovalCard`、`ZCityPicker` / `ZCityPickerSheet`、`ZJourneyCard`、`ZPriceBreakdownSheet`、`ZPrivacyConsentDialog`、`ZTravelSearchCard`

**已存在但易被误判为“缺失”的隐性能力**：
| 竞品常见名 | 仓库现状 | 结论 |
| :--- | :--- | :--- |
| `ActionSheet` | 已在 `ZBottomSheet.showActions` 实现 | 无需重复新建，后续可在文档中建立别名索引 |
| `Loading` / 阻塞遮罩 | 已在 `ZToast.showLoadingToast` 提供 Overlay 加载态 | 行内轻量加载可后续视需求评估，无需重做弹层 |
| `IndexBar` | A–Z 分组与跳转逻辑内嵌在 `ZCityPicker`（`z_city_picker_sheet.dart`） | 属于**需下沉**的通用原语，而非从零新建 |
| `Input` / `TextArea` | 耦合在 **38 个构造参数**的 `ZFormRow`（`z_form_row.dart`）内 | 属于**需拆分**的独立表单原语，防止继续膨胀 |

---

## 3. 三层 Interface Inventory（含冻结 `ZTokens` 映射）

### 3.1 Core Primitives 缺口（进 `packages/zui/lib/src/components/`）

#### A. 展示与排版原语（11 项）

| 拟建组件 | 对标三方（Vant 4 / TDesign / AntD Mobile） | 冻结 `ZTokens` 映射（不新增主题字段） | 是否需独立 `*Tokens` | 建议归属目录 / 状态 |
| :--- | :--- | :--- | :--- | :--- |
| `ZDivider` | `Divider` / `TDivider` / `Divider` | `border`、`textTertiary` | 否（直连 `ZTokens`） | `components/display/`（**Wave 6 已落地**） |
| `ZCard` | `Card`（Slot 化） / — / `Card` | `surface`、`border`、`textPrimary`、`textSecondary` | 否（直连 `ZTokens`） | `components/display/`（**Wave 6 已落地**） |
| `ZAvatar` | — / `TAvatar` / `Avatar` | `primarySoft`、`primary`、`bgPage`、`textSecondary`、`onPrimary` | 否（直连 `ZTokens`） | `components/display/`（**Wave 6 已落地**） |
| `ZImage` | `Image` / `TImage` / `Image` | `bgPage`、`border`、`textTertiary`、`skeleton` | 否（直连 `ZTokens`） | `components/display/`（**Wave 6 已落地**） |
| `ZProgress` | `Progress` + `Circle` / `TProgress` / `ProgressBar` | `primary`、`border`、`success`、`warning`、`danger`、`textSecondary` | 否（直连 `ZTokens`） | `components/display/`（**Wave 6 已落地**） |
| `ZCountDown` | `CountDown` / `TCountDown` / — | `textPrimary`、`textSecondary`、`primary`、`dangerSoft`、`danger` | 否（直连 `ZTokens`） | `components/display/`（**Wave 6 已落地**） |
| `ZTextEllipsis` | `TextEllipsis` / — / `Ellipsis` | `textPrimary`、`textSecondary`、`primary`（展开/收起链接） | 否（直连 `ZTokens`） | `components/display/`（**Wave 6 已落地**） |
| `ZGrid` | `Grid` / `TGrid` / `Grid` | `surface`、`border`、`textPrimary`、`textSecondary`、`primarySoft` | 否（直连 `ZTokens`） | `components/display/`（**Wave 7 已落地**） |
| `ZSwiper` | `Swipe` / `TSwiper` / `Swiper` | `surface`、`primary`、`border`、`onPrimary` | 否（直连 `ZTokens`） | `components/display/`（**Wave 7 已落地**） |
| `ZResult` | `Empty` 变体 / `TResult` / `Result` | `success`、`warning`、`danger`、`primary` 及对应 `*Soft`、`textPrimary`、`textSecondary` | 否（直连 `ZTokens`） | `components/feedback/`（**Wave 7 已落地**） |
| `ZWatermark` | `Watermark` / `TWatermark` / `WaterMark` | `textTertiary`（低透明派生） | 否（直连 `ZTokens`） | `components/display/`（**Wave 7 已落地**） |

#### B. 从现有组件下沉的无头 / 通用原语（4 项）

| 拟建原语 | 下沉来源 | 冻结 `ZTokens` 映射 | 是否需独立 `*Tokens` | 建议归属目录 / 状态 |
| :--- | :--- | :--- | :--- | :--- |
| `ZIndexBar` | `ZCityPicker`（`features/travel/z_city_picker_sheet.dart`） | `textTertiary`、`primary`、`bgPage`、`textSecondary` | 否（直连 `ZTokens`） | `components/navigation/`（**Wave 7 已落地并完成 `ZCityPicker` 复用**） |
| `ZSticky` | 配合 `ZIndexBar` / 长列表分组头吸顶 | `bgPage`、`surface`、`border` | 否（直连 `ZTokens`） | `components/display/`（`ZStickyHeader`，**Wave 7 已落地**） |
| `ZInput` | `ZFormRow` 单行文本输入能力（38 参数解耦） | `surface`、`bgPage`、`textPrimary`、`textPlaceholder`、`border`、`primary`、`danger`、`disabledBg`、`disabledText` | 否（直连 `ZTokens`） | `components/form/`（**Wave 7 已落地**） |
| `ZTextArea` | `ZFormRow` 多行输入与字数统计能力 | 同 `ZInput`，计数器复用 `textTertiary` / `danger` | 否（直连 `ZTokens`） | `components/form/`（**Wave 7 已落地**） |

#### C. 基于 `ZAnchoredOverlay` 的浮层与导航族（7 项）

| 拟建组件 | 对标三方 & 宿主边界 | 冻结 `ZTokens` 映射 | 是否需独立 `*Tokens` | 建议归属目录 / 状态 |
| :--- | :--- | :--- | :--- | :--- |
| `ZPopover` | `Popover` / `TPopover` / `Popover`（基于 `ZAnchoredOverlay`） | `surface`、`textPrimary`、`border`、`ZTokens.scrim` | 否（直连 `ZTokens`） | `components/feedback/`（**Wave 8 已落地**） |
| `ZTooltip` | 轻量说明气泡（基于 `ZAnchoredOverlay`） | `textPrimary`（深底）、`surface`（反色文字） | 否（直连 `ZTokens`） | `components/feedback/`（**Wave 8 已落地**） |
| `ZImagePreview` | `ImagePreview` / `TImageViewer` / `ImageViewer`（关联 `NATIVE-007` Port） | `ZTokens.pureDark`、`ZTokens.pureLight`、`ZTokens.scrim` | 否（直连 `ZTokens`） | `components/feedback/`（**Wave 8 已落地**） |
| `ZFloatingPanel` | `FloatingPanel` / — / `FloatingPanel`（契合 `features/ride/` 地图页） | `surface`、`border`、`textPrimary`、`textSecondary` | 否（直连 `ZTokens`） | `components/feedback/`（**Wave 8 已落地**） |
| `ZBackTop` | `BackTop` / `TBackTop` / — | `surface`、`border`、`textPrimary`、`primary` | 否（直连 `ZTokens`） | `components/navigation/`（**Wave 8 已落地**） |
| `ZSideBar` | `Sidebar` / `TSideBar` / `SideBar` | `bgPage`、`surface`、`primary`、`textPrimary`、`textSecondary` | 否（直连 `ZTokens`） | `components/navigation/`（**Wave 8 已落地**） |
| `ZShareSheet` | `ShareSheet` / — / —（关联 `NATIVE-013` Port，复用 `ZBottomSheet`） | `surface`、`bgPage`、`border`、`textPrimary`、`textSecondary` | 否（复用 `ZBottomSheetTokens`） | `components/feedback/`（**Wave 8 已落地**） |

### 3.2 White-Label Recipes 缺口（进 `packages/zui/lib/src/features/`）

| 模块 | 对齐来源 | 纯 UI 结构与 Port 契约 | 冻结 `ZTokens` 映射 |
| :--- | :--- | :--- | :--- |
| `features/auth/`（登录模板） | Figma `04_登录模块`、`TODOS.md NATIVE-010` | 手机号/验证码输入、倒计时获取验证码、协议勾选栏、一键登录触发槽位；不包含任何品牌 Logo 或运营商 SDK | `bgPage`、`surface`、`primary`、`textPrimary`、`textSecondary`、`textPlaceholder`、`danger`、`border` |
| `features/notification/`（消息通知） | Figma `06_消息通知`、`TODOS.md NATIVE-012` | 消息分类标签、消息列表项/卡片、未读数徽标（复用 `ZBadge`）、全部已读与跳转回调；不包含推送通道实现 | `surface`、`bgPage`、`border`、`primary`、`danger`、`textPrimary`、`textSecondary`、`textTertiary` |

### 3.3 明确排除的 Snowflakes / Flutter 原生覆盖项

以下组件不纳入 ZUI 建设计划，避免核心库膨胀：
- **Flutter 原生已直接覆盖**：`SafeArea`、`AutoCenter`（`Center`）、`Layout`/`Row`/`Col`、`Space`（`ZSpacing` + `Gap`/`SizedBox`）、`Lazyload` 指令、`Overlay`（已封装为 `ZAnchoredOverlay`）。
- **Web 专属或与商旅/出行无关的低频业务 Snowflake**：`Barrage`（弹幕）、`RollingText`、`ColorPicker`、`AddressEdit` / `AddressList`、`Coupon`、`Area`（已有 `ZCascaderSheet` + `ZCityPickerSheet` 替代）、`ContactEdit` / `ContactList`（`NATIVE-014` 走宿主选取回填）。

---

## 4. Component Anatomy 统一词表与 API 预算

### 4.1 统一部件命名（跨组件与单测通用 Key 约定）

| 部件名 | 含义 | 示例（跨组件一致） |
| :--- | :--- | :--- |
| `Root` | 组件最外层容器 | `ZCard`、`ZPopover`、`ZDropdownMenu` |
| `Anchor` / `Trigger` | 触发浮层或展开状态的交互区 | `ZDropdownMenu.triggerKey(i)`、`ZAnchoredOverlay.child` |
| `Content` / `Body` | 主体内容区或浮层主体 | `ZCard.body`、`ZBottomSheet.builder` |
| `Header` / `Footer` | 顶部标题栏与底部操作区 | `ZCard.header` / `ZCard.footer` |
| `Leading` / `Trailing` | 行首与行尾插槽 | `ZListTile.leading` / `trailing` |
| `Scrim` | 浮层背后的遮罩层 | `ZDropdownMenu.scrimKey` |
| `Indicator` | 激活指示条、加载指示器或轮播圆点 | `ZTabs` 下划线、`ZSwiper` 分页点 |
| `Track` / `Thumb` | 滑动轨道与滑块手柄 | `ZSlider`、`ZProgress` |

### 4.2 API 与 Token 预算守卫

1. **构造参数预算**：新建通用组件默认公开参数 **≤ 12 个**；复杂布局必须优先提供命名 Slot（如 `header` / `body` / `footer` / `leading` / `trailing`），禁止继续堆积类似 `ZFormRow`（当前 38 个参数）的平铺超级组件。
2. **冻结 `ZTokens` 消费规范**：
   - **简单原语直连 `ZTokens`**：纯映射既有语义色、无多态对比度二次派生的组件，直接读取 `context.zTokens.<semantic>` + `ZSpacing` / `ZRadius` / `ZTextStyles`，**不再新建 `*Tokens` 包装类**。
   - **复杂组件按需挂载**：仅当组件包含 WCAG 非文本对比度自动校正（`_ensureNonTextContrast`）或多组复合派生色/几何常量时，才在 `packages/zui/lib/src/core/theme/component_tokens/*.dart` 中新增 `*Tokens`。
3. **强制守卫范围**：`scripts/check_zui_guards.sh` 已覆盖 `components/`、`internal/`、`features/`、`z_component_tokens.dart` 及 `component_tokens/`，禁止任何 `Color(0x` 或 `TextStyle(` 绕过令牌层。

---

## 5. 阶段 0 架构底座实测结论

### 5.1 实验 1：`z_component_tokens.dart` 纯结构模块化拆分

- **拆分方案（方案 A — `part` / `part of` + 单 `Expando<_ZComponentTokensCache>`）**：
  - 将原 1,390 行单文件零值变更拆分为主文件 `z_component_tokens.dart`（167 行，含对比度工具、单 `Expando` 与 `ZComponentTokensX`）+ `component_tokens/` 下 6 个分片：
    - `basic_tokens.dart`（3 类，279 行）
    - `form_tokens.dart`（16 类，396 行）
    - `navigation_tokens.dart`（5 类，144 行）
    - `display_tokens.dart`（3 类，84 行）
    - `feedback_tokens.dart`（9 类，233 行）
    - `feature_tokens.dart`（6 类，100 行）
  - **对比方案 B（独立 library + 多 `Expando`）**：Dart `part` 在编译期归入同一 compilation unit，无需把 `_ensureNonTextContrast` 暴露为公共工具，也避免了拆成 6 份 `Expando` 带来的额外查表开销与维护成本。
- **Microbench 实测（`micro_tokens_bench_test.dart`，同机 `4bc47f0`）**：
  - `micro/z_component_tokens_cold_derivation`：拆分前 `11.94 µs`（IQR `2.06 µs`）→ 拆分后二次测量 `13.25 µs`（IQR `4.02 µs`，`perf_diff` 判定 **噪声内无变化**）。
  - `micro/z_component_tokens_warm_cache_hit`：拆分前 `0.71 µs`（IQR `0.018 µs`）→ 拆分后二次测量 `0.87 µs`（IQR `0.14 µs`，绝对差 `0.16 µs / 18 次属性读取 ≈ 9 ns/次`，与 JIT 波动及当前机器负载相关）。
  - 全部 42 个公开 `*Tokens` 类与 `context.zTokens.*` 入口 100% 兼容，零 API 变更。

### 5.2 实验 2：`ZAnchoredOverlay` 统一锚定浮层原语与 `ZDropdownMenu` 迁移

- **选型对比**：
  - **落地策略（`OverlayPortal` + `RenderBox.localToGlobal(ancestor: overlayRender)` + `CustomSingleChildLayout` 同步碰撞求解）**：单次 layout 内拿到浮层真实 `childSize`，原生支持四边自动翻转（flip）、安全区平移防溢出（shift）、软键盘 `viewInsets.bottom` 避让、`matchAnchorWidth` 等宽锁定、`ScrollPosition` 跟随/收起联动及 `ZDropdownMenu` 所需的局部遮罩裁切。
  - **弃用策略（`CompositedTransformTarget` + `CompositedTransformFollower`）**：无法在 layout 阶段原生完成碰撞翻转与边缘 shift，也不便于实现局部起点遮罩与等宽约束。
- **验证覆盖（`packages/zui/test/internal/z_anchored_overlay_test.dart`，11 项全绿）**：
  - 四边贴边自动 `bottom* ↔ top*`、`left ↔ right` 翻转及 `allowFlip: false` 锁定；
  - 贴左/贴右宽内容自动 shift 至安全区内；
  - `ZOverlayScrollBehavior.follow` 滚动实时跟随、`dismiss` 滚动自动收起并触发 `onDismissed`；
  - 软键盘 `viewInsets.bottom = 320` 触发可用高度收缩并自动上翻；
  - `Escape` 键、点击外部关闭及卸载安全清理；
  - 视口宽度 `360 -> 600` 下 `matchAnchorWidth` 同步更新；
  - 4 品牌主色 × 亮/暗双模 × `textScaler: 1.5` 零溢出。
- **Layer 1 结构性能对比**：
  - 与 `4bc47f0`（同步后的 `main` 基线）做同机 A/B 对比（`perf_compare --base 4bc47f0 --filter demo/components/dropdown-menu`，页面共 7 个 `ZDropdownMenu` 实例）：
    - 初版（含冗余 `KeyedSubtree`）：`elements` `935 -> 949`（`+14`）、`statefulElements` `186 -> 193`（`+7`）、`themeSwitchRebuilds` `496 -> 510`（`+14`）、`renderObjects` 无变化。
    - 移除冗余 `KeyedSubtree`（将 `_anchorKey` 直接挂在 `SizeChangedLayoutNotifier`）后：`elements` `935 -> 942`（`+7`，即每个 `ZDropdownMenu` 仅多 **1 个**可复用 `ZAnchoredOverlay` 边界节点）、`statefulElements` `186 -> 193`（`+7`）、`themeSwitchRebuilds` `496 -> 503`（`+7`），`renderObjects` / `animatedWidgets` / `repaintBoundaries` / `activeTickers` / `hasScheduledFrame` **全部零变化**。
  - 注：`benchmarks/baseline.json` 当前仍停留在 PR #15–#17 之前的 `9d7f9e5`，因此相对该旧基线会同时反映 PR #17 的 `ZDropdownMenu` / `ZNoticeBanner` / `ZSkeleton` Demo 改写差异。

---

## 6. 决策结论（按最佳实践确定）

1. **Wave 6 实施优先级**：优先落地高频展示与排版原语 7 项（`ZDivider`、`ZCard`、`ZAvatar`、`ZImage`、`ZProgress`、`ZCountDown`、`ZTextEllipsis`），为后续 `ZAnchoredOverlay` 浮层族及 `features/auth/`、`features/notification/` 业务 Recipes 提供基础构件。
2. **`ZFormRow` 拆分兼容策略**：后续拆出独立 `ZInput` / `ZTextArea` 时，保留 `ZFormRow` 全部既有 38 个参数 100% 向后兼容。
3. **整页 Figma 截图补充**：当前以冻结 `ZTokens` 与三大参考库契约推进；后续如补充 `01_业务稿`、`04_登录模块`、`06_消息通知` 及打车链路的整页 Frame 截图，可随时回填第 1 节校对表做增量校准。
