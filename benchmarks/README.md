# ZUI 性能分析与前后对比套件（`zui_benchmarks`）

面向 ZUI 组件库与 `apps/example_app` 演示页的量化性能分析工具，严守 `packages/zui` 纯 Flutter 零额外运行时依赖的架构红线。

## 分层设计

1. **Layer 1：零噪声结构与重建指标（`flutter test`，CI 每次 PR 必跑）**
   - 组件级压力用例（[structural_components_bench_test.dart](test/structural_components_bench_test.dart)）：覆盖 `ZBaseButton`、`ZTag`、`ZFilterChip`、`ZListTile`、`ZBottomBar`（`MediaQuery` 隔离）、`ZFormRow`/`ZSwitch`/`ZCheckbox`/`ZRadio`、`ZTabs`/`ZTabBar`、`ZSwipeCell`、`ZNoticeBanner`、`ZSkeletonGroup`、以及商旅 `ZJourneyCard`/`ZApprovalCard`。
   - Demo 页面全量自动巡检（[structural_demo_pages_bench_test.dart](test/structural_demo_pages_bench_test.dart)）：自动遍历 `HomeCatalogPage`、`BusinessGalleryPage` 及 `ZShowcaseCatalog.componentGroups` 中的全部路由。
   - 采集指标（100% 确定性，零波动）：`elements`、`renderObjects`、`statefulElements`、`animatedWidgets`、`repaintBoundaries`、`activeTickers`、`hasScheduledFrame`，以及主题切换 / 暗黑切换 / `MediaQuery.viewInsets` 变化 / 单项交互 / 列表滚动的精确 rebuild 次数。
2. **Layer 2：CPU 计算微基准（[micro_tokens_bench_test.dart](test/micro_tokens_bench_test.dart)）**
   - 预热后多轮采样的中位数（P50）/ P95 / IQR（µs/op），覆盖 `ZTokens.fromPrimary`（亮/暗）、`toMaterialTheme`、`ZComponentTokens` 冷派生与缓存命中、`ZTokens.contrastOn`、`ZTokens.lerp`。
   - 对比时使用可配置噪声阈值（默认 ±5%）并结合样本 IQR 自动过滤系统抖动。
3. **Layer 3（二期规划）：Profile 模式帧渲染与内存分析**
   - 基于 `integration_test` + `FrameTiming`（UI/Raster P50/P90/P99、掉帧率）与 VM Service 内存峰值，复用同一套 JSON Schema 与 `perf_diff` 报告引擎。

## 常用命令

```bash
# 1. 与上一提交（HEAD~1）做同机 A/B 前后对比（使用临时 git worktree，不污染当前工作区）
melos run perf:compare

# 2. 对比任意两个版本（例如回测历史优化 PR #13/#14 的收益）
dart run benchmarks/bin/perf_compare.dart --base f499034 --target HEAD

# 3. 仅对比某个组件或 Demo 页（几秒出结果），并导出 Markdown 报告
dart run benchmarks/bin/perf_compare.dart \
  --base origin/main \
  --filter z_base_button,demo/components/button \
  --markdown /tmp/zui_perf_report.md

# 4. 仅运行第一层并与提交基线 benchmarks/baseline.json 对比
melos run perf:diff

# 5. 确认优化收益或新增 Demo 页面后，更新基线快照
melos run perf:baseline
```

## CI 集成

`.github/workflows/ci.yml` 在每次 Push / PR 时自动运行 Layer 1 结构与 Demo 页面巡检，并与 [baseline.json](baseline.json) 对比，将 Markdown 报告写入 GitHub Actions Job Summary（当前为非阻断报告展示模式）。
