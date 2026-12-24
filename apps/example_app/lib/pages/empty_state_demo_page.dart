import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// EmptyState 空状态独立演示页（覆盖预设切换、双按钮、异步重试、自定义插画、紧凑模式及长文案）。
class EmptyStateDemoPage extends StatefulWidget {
  const EmptyStateDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<EmptyStateDemoPage> createState() => _EmptyStateDemoPageState();
}

class _EmptyStateDemoPageState extends State<EmptyStateDemoPage> {
  ZEmptyStatePreset _preset = ZEmptyStatePreset.empty;
  bool _retrying = false;
  Timer? _retryTimer;

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  Widget _card(BuildContext context, Widget child) {
    final t = context.zTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      ),
      child: child,
    );
  }

  void _triggerRetry() {
    if (_retrying) return;
    _retryTimer?.cancel();
    setState(() => _retrying = true);
    _retryTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() => _retrying = false);
      showZToast(context, '重试完成，仍无新数据');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'EmptyState 空状态' : 'EmptyState',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '切换预设场景' : 'Presets',
            description: isZh
                ? '内置 empty、search、network、error 4 种语义图标与默认标题'
                : 'Switch among all 4 built-in ZEmptyStatePreset scenes',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final preset in ZEmptyStatePreset.values)
                      ZFilterChip(
                        label: preset.name,
                        selected: _preset == preset,
                        onTap: () => setState(() => _preset = preset),
                      ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                _card(
                  context,
                  ZEmptyState(
                    preset: _preset,
                    description: switch (_preset) {
                      ZEmptyStatePreset.empty => '当前还没有相关行程记录',
                      ZEmptyStatePreset.search => '试试更换关键词或清空筛选条件',
                      ZEmptyStatePreset.network => '请检查当前网络连接后重新尝试',
                      ZEmptyStatePreset.error => '服务开小差了，请稍后再试',
                    },
                    actionLabel: _preset == ZEmptyStatePreset.search
                        ? '清空筛选'
                        : (_preset == ZEmptyStatePreset.empty ? '去预订' : null),
                    onActionPressed: () =>
                        showZToast(context, '触发主操作：${_preset.name}'),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '主次双按钮操作' : 'Primary & Secondary Actions',
            description: isZh
                ? '提供明确的主引导与返回/辅助入口，窄屏下自动换行'
                : 'Pair a primary CTA with a secondary fallback button',
            child: _card(
              context,
              ZEmptyState(
                preset: ZEmptyStatePreset.empty,
                title: '暂无可报销行程',
                description: '已完成并开具电子发票的行程会自动出现在这里',
                actionLabel: '去预订差旅',
                secondaryActionLabel: '查看报销规则',
                onActionPressed: () => showZToast(context, '跳转预订页'),
                onSecondaryActionPressed: () => showZToast(context, '打开报销规则'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '异步重试加载态（actionLoading）' : 'Async Retry Loading',
            description: isZh
                ? '点击“重新加载”进入 1.2s 加载中状态，防止重复提交'
                : 'Show spinner inside the retry button during async fetch',
            child: _card(
              context,
              ZEmptyState(
                preset: ZEmptyStatePreset.network,
                description: '请求超时，请检查企业内网或蜂窝网络状态',
                actionLabel: '重新加载',
                actionLoading: _retrying,
                onActionPressed: _triggerRetry,
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义图标与插画插槽' : 'Custom Icon & Illustration',
            description: isZh
                ? '可通过 icon 替换图标或用 illustration 嵌入品牌化插画容器'
                : 'Replace default visuals via icon or illustration slots',
            child: _card(
              context,
              ZEmptyState(
                title: '暂未开通国际差旅权限',
                description: '联系企业管理员在后台完成部门授权后即可使用',
                illustration: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.primary.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(ZRadius.lg),
                    ),
                  ),
                  child: SizedBox(
                    width: 88,
                    height: 64,
                    child: Center(
                      child: Icon(
                        Icons.public_off_rounded,
                        size: 32,
                        color: t.primary,
                      ),
                    ),
                  ),
                ),
                actionLabel: '申请开通',
                onActionPressed: () => showZToast(context, '已发送权限申请'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '紧凑模式（Compact）' : 'Compact Mode',
            description: isZh
                ? '缩小图标与上下留白，适合嵌在卡片、弹窗或折叠面板中'
                : 'Reduced spacing and button size for nested card placeholders',
            child: _card(
              context,
              ZEmptyState(
                preset: ZEmptyStatePreset.search,
                compact: true,
                description: '适用于局部卡片或弹窗内部占位',
                actionLabel: '重置',
                onActionPressed: () => showZToast(context, '已重置'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '长文案换行与居中排版' : 'Long Copy Wrapping',
            description: isZh
                ? '验证长标题与多行说明在 360px 窄屏下的居中折行表现'
                : 'Ensure long titles and descriptions wrap cleanly without overflow',
            child: _card(
              context,
              ZEmptyState(
                preset: ZEmptyStatePreset.error,
                title: '企业月结账户对账服务当前正在例行维护升级',
                description:
                    '预计将于今晚 23:00 恢复全部历史行程单与发票导出功能，期间您仍可正常发起国内高铁和机票预订。',
                actionLabel: '了解维护公告',
                onActionPressed: () => showZToast(context, '打开公告详情'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
