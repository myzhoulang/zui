import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// ListTile 列表项独立演示页。
class ListTileDemoPage extends StatefulWidget {
  const ListTileDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<ListTileDemoPage> createState() => _ListTileDemoPageState();
}

class _ListTileDemoPageState extends State<ListTileDemoPage> {
  int _selectedIdx = 0;

  Widget _card(BuildContext context, List<Widget> children) {
    final t = context.zTokens;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.surface),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'ListTile 列表项' : 'ListTile',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '标准列表与徽章/标签' : 'Standard, Tag & Badge',
            child: _card(context, [
              ZListTile(
                title: '杭州东 → 北京南',
                subtitle: 'G20 · 08:00 - 12:32',
                value: '¥538',
                leading: const Icon(Icons.train_outlined),
                tag: const ZTag(label: '差规内', color: ZTagColor.success),
                isLink: true,
                onTap: () => showZToast(context, '打开车次详情'),
              ),
              ZListTile(
                title: '待审批消息',
                subtitle: '有 3 条差旅申请等待处理',
                leading: const Icon(Icons.notifications_outlined),
                badge: '3',
                isLink: true,
                onTap: () => showZToast(context, '打开审批中心'),
              ),
              ZListTile(
                title: '系统通知',
                dot: true,
                leading: const Icon(Icons.campaign_outlined),
                isLink: true,
                showDivider: false,
                onTap: () => showZToast(context, '打开系统通知'),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '大号与选中/加载/禁用' : 'Large, Selected & States',
            child: _card(context, [
              for (var i = 0; i < 2; i++)
                ZListTile(
                  title: i == 0 ? '企业公对公月结' : '个人垫付后报销',
                  subtitle: i == 0 ? '推荐 · 自动开票' : '需上传行程单',
                  size: ZListTileSize.lg,
                  selected: _selectedIdx == i,
                  trailing: _selectedIdx == i
                      ? const Icon(Icons.check_circle_rounded)
                      : null,
                  onTap: () => setState(() => _selectedIdx = i),
                ),
              const ZListTile(
                title: '账单同步中',
                loading: true,
              ),
              const ZListTile(
                title: '历史已归档行程',
                subtitle: '不可操作',
                disabled: true,
                showDivider: false,
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
