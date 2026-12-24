# ZUI — Flutter 组件库 Monorepo

支持 **iOS / Android / 鸿蒙（HarmonyOS NEXT） / Web** 的 Flutter 组件库（单包分目录结构，清晰轻量）。

## 目录结构

```text
zui/
├── pubspec.yaml                  # Pub Workspaces + Melos 7 根配置
├── analysis_options.yaml         # 全仓共享严格 Lint 规则
├── mason.yaml                    # Mason 组件生成器注册
├── scripts/
│   └── init_platforms.sh         # 补齐 example_app (含 ohos) 与 widgetbook 原生壳
├── packages/
│   └── zui/                      # 统一组件库包（按 core / shared / features 划分）
│       ├── l10n.yaml             # 多语言生成配置
│       ├── lib/
│       │   ├── zui.dart          # 唯一对外导出入口
│       │   ├── l10n/             # 中英文 ARB 与 generated/ 生成代码
│       │   └── src/
│       │       ├── core/
│       │       │   ├── l10n/     # ZLocaleController 与 BuildContext.zL10n
│       │       │   └── theme/    # 动态主色派生主题与 ZThemeController
│       │       ├── internal/       # 仅库内复用的底层零件（ZPressable）
│       │       ├── components/     # 按功能分类的 16 个通用组件
│       │       │   ├── basic/      # ZBaseButton、ZTag
│       │       │   ├── form/       # ZCalendarSheet、ZFilterChip、ZFormRow、ZSearchBar
│       │       │   ├── navigation/ # ZAppBar、ZBottomBar、ZTabs
│       │       │   ├── display/    # ZListTile、ZStepTimeline
│       │       │   └── feedback/   # ZBottomSheet、ZEmptyState、ZNoticeBanner、ZSkeleton、ZToast
│       │       └── features/
│       │           └── ride/     # 业务特性组件（DriverStatusCard、CenterPickupPin、RideOrderStage）
│       └── test/                 # 与 lib/src/ 镜像对应的单元测试与 Widget 测试
├── apps/
│   ├── example_app/              # 真实场景示例 App（支持 ohos/android/ios/web）
│   └── widgetbook/               # 组件隔离调试台与设计走查站
└── bricks/
    └── zui_component/            # Mason 模板：一键生成组件源码与单测
```

## 快速开始

> 要求：Dart ≥ 3.6 / Flutter ≥ 3.27（鸿蒙请使用 `oh-3.27.x` 或更新分支的 `flutter_flutter` SDK）。

1. **补齐原生平台目录并初始化工作区**：
   ```bash
   chmod +x scripts/init_platforms.sh
   ./scripts/init_platforms.sh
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
4. **重新生成多语言文件**：
   ```bash
   cd packages/zui && flutter gen-l10n
   ```
5. **全仓检查与测试**：
   ```bash
   dart analyze --fatal-infos packages/zui apps/example_app apps/widgetbook
   cd packages/zui && flutter test
   ```
6. **一键生成新组件（Mason）**：
   ```bash
   mason get
   mason make zui_component --name badge -o packages/zui
   ```
