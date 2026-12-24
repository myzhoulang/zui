import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// EmptyState 空状态独立演示页。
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
            child: Wrap(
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
          ),
          const SizedBox(height: ZSpacing.s4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
            ),
            child: ZEmptyState(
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
              secondaryActionLabel: '返回',
              onActionPressed: () =>
                  showZToast(context, '触发主操作：${_preset.name}'),
              onSecondaryActionPressed: () => showZToast(context, '触发次操作'),
            ),
          ),
          DemoSection(
            title: isZh ? '紧凑模式（Compact）' : 'Compact Mode',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: ZEmptyState(
                preset: ZEmptyStatePreset.search,
                compact: true,
                description: '适用于局部卡片或弹窗内部占位',
                actionLabel: '重置',
                onActionPressed: () => showZToast(context, '已重置'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
