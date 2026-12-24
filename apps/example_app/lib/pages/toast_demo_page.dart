import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Toast 轻提示独立演示页。
class ToastDemoPage extends StatelessWidget {
  const ToastDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'Toast 轻提示' : 'Toast',
      themeController: themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础用法' : 'Basic Usage',
            child: Column(
              children: [
                DemoPillTile(
                  label: '文字提示（showZToast）',
                  subtitle: '默认展示 2 秒',
                  onTap: () => showZToast(context, '操作成功'),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '静态门面调用（ZToast.show）',
                  subtitle: '与 showZToast 行为一致',
                  onTap: () => ZToast.show(context, '已通过 ZToast.show 触发'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '自定义展示时长' : 'Custom Duration',
            child: Column(
              children: [
                DemoPillTile(
                  label: '短提示（800ms）',
                  onTap: () => showZToast(
                    context,
                    '一闪而过的提示',
                    duration: const Duration(milliseconds: 800),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '长提示（4 秒）',
                  onTap: () => showZToast(
                    context,
                    '这条提示将持续显示 4 秒钟',
                    duration: const Duration(seconds: 4),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '连续触发替换' : 'Consecutive Replacement',
            child: DemoPillTile(
              label: '快速替换当前提示',
              subtitle: '点击两次可观察自动覆盖旧提示',
              onTap: () => showZToast(
                context,
                '最新提示时间戳：${DateTime.now().millisecondsSinceEpoch % 10000}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
