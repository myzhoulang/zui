import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// CascaderSheet 级联选择器演示页（不内置省市区 JSON，演示外部数据与异步懒加载）。
class CascaderDemoPage extends StatefulWidget {
  const CascaderDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<CascaderDemoPage> createState() => _CascaderDemoPageState();
}

class _CascaderDemoPageState extends State<CascaderDemoPage> {
  static const _orgTree = <ZCascaderOption<String>>[
    ZCascaderOption(
      value: 'east',
      label: '华东大区',
      children: [
        ZCascaderOption(
          value: 'hz',
          label: '杭州研发中心',
          children: [
            ZCascaderOption(value: 'mob', label: '移动端团队'),
            ZCascaderOption(value: 'srv', label: '服务端团队'),
          ],
        ),
        ZCascaderOption(
          value: 'sh',
          label: '上海办事处',
          children: [
            ZCascaderOption(value: 'biz', label: '商旅拓展部'),
          ],
        ),
      ],
    ),
    ZCascaderOption(
      value: 'north',
      label: '华北大区',
      children: [
        ZCascaderOption(value: 'bj', label: '北京总部'),
      ],
    ),
  ];

  String _selectedLabel = '未选择';

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'Cascader 级联选择' : 'Cascader',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '底部弹窗级联（数据外部注入）' : 'Sheet Cascader (Data-Driven)',
            description: isZh
                ? '复用 ZBottomSheet + ZTabs + ZListTile，不内置任何省市区 JSON'
                : 'Composes ZBottomSheet, ZTabs and ZListTile without bundled region JSON',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '成本中心' : 'Cost Center',
                  value: _selectedLabel,
                  isLink: true,
                  showDivider: false,
                  onTap: () async {
                    final res = await ZCascaderSheet.show<String>(
                      context: context,
                      title: isZh ? '选择成本中心' : 'Select Cost Center',
                      options: _orgTree,
                    );
                    if (res != null && mounted) {
                      setState(() => _selectedLabel = res.labels.join(' / '));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
