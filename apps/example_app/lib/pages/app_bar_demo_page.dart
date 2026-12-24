import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// AppBar 顶部导航栏独立演示页。
class AppBarDemoPage extends StatelessWidget {
  const AppBarDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  Widget _frame(Widget child) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'AppBar 顶部导航栏' : 'AppBar',
      themeController: themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '浅底标准样式（Surface）' : 'Surface Variant',
            child: _frame(
              ZAppBar(
                title: '行程详情',
                subtitle: '杭州东 → 北京南',
                safeAreaTop: false,
                onBack: () => showZToast(context, '点击返回'),
                actions: [
                  ZAppBarAction(
                    icon: const Icon(Icons.notifications_outlined),
                    badge: '3',
                    onTap: () => showZToast(context, '打开通知'),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '主色与渐变样式（Primary / Gradient）' : 'Primary & Gradient',
            child: Column(
              children: [
                _frame(
                  ZAppBar(
                    title: '主色导航栏',
                    variant: ZAppBarVariant.primary,
                    safeAreaTop: false,
                    onBack: () => showZToast(context, '点击返回'),
                    actions: [
                      ZAppBarAction(
                        icon: const Icon(Icons.share_outlined),
                        dot: true,
                        onTap: () => showZToast(context, '点击分享'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                _frame(
                  ZAppBar(
                    title: '渐变左对齐导航栏',
                    variant: ZAppBarVariant.gradient,
                    titleAlignment: ZAppBarTitleAlignment.start,
                    safeAreaTop: false,
                    onBack: () => showZToast(context, '点击返回'),
                    actions: [
                      ZAppBarAction(
                        label: '规则',
                        onTap: () => showZToast(context, '查看规则'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '底部扩展槽位（Bottom Slot）' : 'Bottom Slot',
            child: _frame(
              ZAppBar(
                title: '车次查询',
                safeAreaTop: false,
                onBack: () => showZToast(context, '点击返回'),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(56),
                  child: ZSearchBar(
                    readOnly: true,
                    placeholder: '搜索车次、站点',
                    onTap: () => showZToast(context, '跳转搜索页'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
