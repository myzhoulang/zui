import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Collapse 折叠面板演示页。
class CollapseDemoPage extends StatelessWidget {
  const CollapseDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'Collapse 折叠面板' : 'Collapse',
      themeController: themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '手风琴卡片模式' : 'Accordion Card Mode',
            description: isZh
                ? '同一时间仅展开一项，带展开态 Semantics 与禁用控制'
                : 'Single expanded panel at a time with expanded Semantics',
            child: const ZCollapse(
              accordion: true,
              card: true,
              initialExpandedIds: {'rules'},
              items: [
                ZCollapseItem(
                  id: 'rules',
                  title: '退改签规则',
                  value: '起飞前2h免费',
                  child: Text('起飞前 2 小时（含）申请退票免手续费；起飞前 2 小时内收取 10% 退票费。'),
                ),
                ZCollapseItem(
                  id: 'baggage',
                  title: '免费行李额',
                  value: '20kg',
                  child: Text('每位旅客可免费携带 1 件不超过 7kg 的手提行李及 20kg 托运行李。'),
                ),
                ZCollapseItem(
                  id: 'invoice',
                  title: '企业月结发票说明',
                  disabled: true,
                  child: Text('管理员已关闭自助修改权限。'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
