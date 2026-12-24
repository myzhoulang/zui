import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// DropdownMenu 下拉筛选菜单演示页。
class DropdownMenuDemoPage extends StatefulWidget {
  const DropdownMenuDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<DropdownMenuDemoPage> createState() => _DropdownMenuDemoPageState();
}

class _DropdownMenuDemoPageState extends State<DropdownMenuDemoPage> {
  String _sort = 'default';
  String _cabin = 'all';

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'DropdownMenu 下拉菜单' : 'DropdownMenu',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '锚点弹出与筛选面板' : 'Anchored Dropdown & Custom Panel',
            description: isZh
                ? '基于 OverlayPortal 精准定位，支持安全区裁切、遮罩与 Esc 关闭'
                : 'OverlayPortal anchoring with safe-area clamping and Esc/scrim dismiss',
            child: ZDropdownMenu(
              items: [
                ZDropdownMenuItem<Object?>(
                  title: _sort == 'default' ? '综合排序' : '价格最低',
                  value: _sort,
                  isActive: _sort != 'default',
                  options: const [
                    ZDropdownOption(value: 'default', label: '综合排序'),
                    ZDropdownOption(value: 'price', label: '价格最低'),
                    ZDropdownOption(value: 'time', label: '出发最早'),
                  ],
                  onChanged: (v) => setState(() => _sort = v as String),
                ),
                ZDropdownMenuItem<Object?>(
                  title: _cabin == 'all' ? '全部舱位' : '公务/头等',
                  value: _cabin,
                  isActive: _cabin != 'all',
                  options: const [
                    ZDropdownOption(value: 'all', label: '全部舱位'),
                    ZDropdownOption(value: 'biz', label: '公务/头等'),
                  ],
                  onChanged: (v) => setState(() => _cabin = v as String),
                ),
                ZDropdownMenuItem<Object?>(
                  title: '更多筛选',
                  contentBuilder: (ctx, close) => Padding(
                    padding: const EdgeInsets.all(ZSpacing.s4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '可在此嵌入自定义筛选表单',
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.body.copyWith(
                            color: ctx.zTokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: ZSpacing.s3),
                        ZBaseButton(
                          label: '确定筛选',
                          onPressed: close,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
