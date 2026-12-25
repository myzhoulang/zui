import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// PullRefresh 下拉刷新演示页（支持物理引擎切换、失败错误态模拟、自定义 header 与禁用态）。
class PullRefreshDemoPage extends StatefulWidget {
  const PullRefreshDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<PullRefreshDemoPage> createState() => _PullRefreshDemoPageState();
}

class _PullRefreshDemoPageState extends State<PullRefreshDemoPage> {
  int _refreshCount = 0;
  String _lastUpdated = '尚未刷新';
  String _physicsMode = 'clamping';
  String _resultMode = 'success';
  bool _customHeader = false;
  bool _disabled = false;

  ScrollPhysics get _activePhysics => _physicsMode == 'bouncing'
      ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
      : const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  Future<void> _handleRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_resultMode == 'error') {
      throw Exception('mock refresh failure');
    }
    if (!mounted) return;
    final now = DateTime.now();
    setState(() {
      _refreshCount++;
      _lastUpdated =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'PullRefresh 下拉刷新' : 'PullRefresh',
      themeController: widget.themeController,
      scrollable: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s3,
              ZSpacing.s4,
              ZSpacing.s2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isZh
                      ? '兼容 iOS / Android / 鸿蒙物理特性'
                      : 'Cross-platform Refresh Physics',
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.section.copyWith(color: t.textPrimary),
                ),
                const SizedBox(height: ZSpacing.s2),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(ZRadius.lg),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(ZSpacing.s3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ZFilterChipGroup<String>(
                          multiSelect: false,
                          allowDeselect: false,
                          values: {_physicsMode},
                          options: const [
                            ZFilterChipOption(
                              value: 'clamping',
                              label: 'Android/鸿蒙 Clamping',
                            ),
                            ZFilterChipOption(
                              value: 'bouncing',
                              label: 'iOS 弹性 Bouncing',
                            ),
                          ],
                          onChanged: (next) {
                            if (next.isNotEmpty) {
                              setState(() => _physicsMode = next.first);
                            }
                          },
                        ),
                        const SizedBox(height: ZSpacing.s2),
                        ZFilterChipGroup<String>(
                          multiSelect: false,
                          allowDeselect: false,
                          values: {_resultMode},
                          options: const [
                            ZFilterChipOption(value: 'success', label: '刷新成功'),
                            ZFilterChipOption(value: 'error', label: '模拟失败态'),
                          ],
                          onChanged: (next) {
                            if (next.isNotEmpty) {
                              setState(() => _resultMode = next.first);
                            }
                          },
                        ),
                        const SizedBox(height: ZSpacing.s2),
                        ZFormRow(
                          label: isZh ? '自定义 headerBuilder' : 'Custom header',
                          trailing: ZSwitch(
                            value: _customHeader,
                            onChanged: (v) => setState(() => _customHeader = v),
                          ),
                        ),
                        ZFormRow(
                          label: isZh ? '禁用下拉刷新' : 'Disabled',
                          showDivider: false,
                          trailing: ZSwitch(
                            value: _disabled,
                            onChanged: (v) => setState(() => _disabled = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ZPullRefresh(
              disabled: _disabled,
              onRefresh: _handleRefresh,
              headerBuilder: !_customHeader
                  ? null
                  : (ctx, state, progress) => Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              state == ZPullRefreshState.error
                                  ? Icons.cloud_off_rounded
                                  : Icons.sync_rounded,
                              size: 16,
                              color: state == ZPullRefreshState.error
                                  ? t.danger
                                  : t.primary,
                            ),
                            const SizedBox(width: ZSpacing.s2),
                            Text(
                              '${state.name} · ${(progress * 100).round()}%',
                              style: ZTextStyles.caption.copyWith(
                                color: t.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              child: ListView(
                physics: _activePhysics,
                padding: const EdgeInsets.fromLTRB(
                  ZSpacing.s4,
                  0,
                  ZSpacing.s4,
                  ZSpacing.s4,
                ),
                children: [
                  ZFormGroup(
                    title: isZh
                        ? '已刷新 $_refreshCount 次 · 最近更新：$_lastUpdated'
                        : 'Refreshed $_refreshCount · Last: $_lastUpdated',
                    children: [
                      for (var i = 1; i <= 8; i++)
                        ZListTile(
                          title: isZh ? '差旅订单 #$i' : 'Travel Order #$i',
                          subtitle: isZh
                              ? '下拉顶部区域触发刷新（当前：$_physicsMode）'
                              : 'Pull down to refresh ($_physicsMode)',
                          trailing: ZTag(
                            label: i.isEven ? '已出票' : '待审批',
                            color: i.isEven
                                ? ZTagColor.success
                                : ZTagColor.warning,
                            variant: ZTagVariant.soft,
                            size: ZTagSize.sm,
                          ),
                          showDivider: i < 8,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
