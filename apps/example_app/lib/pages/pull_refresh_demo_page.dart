import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// PullRefresh 下拉刷新演示页。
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

  @override
  Widget build(BuildContext context) {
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
            child: Text(
              isZh ? '兼容 iOS / Android / 鸿蒙物理特性' : 'Cross-platform Refresh Physics',
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.section.copyWith(
                color: context.zTokens.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: ZPullRefresh(
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 500));
                if (mounted) {
                  setState(() => _refreshCount++);
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(ZSpacing.s4),
                children: [
                  ZFormGroup(
                    children: [
                      ZFormRow(
                        label: isZh ? '已刷新次数' : 'Refreshes',
                        value: '$_refreshCount',
                      ),
                      for (var i = 1; i <= 8; i++)
                        ZListTile(
                          title: isZh ? '差旅订单 #$i' : 'Travel Order #$i',
                          subtitle: isZh ? '下拉顶部区域即可触发刷新' : 'Pull down to refresh',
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
