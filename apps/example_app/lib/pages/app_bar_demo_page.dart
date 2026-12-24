import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// AppBar 顶部导航栏独立演示页（覆盖浅底、主色、渐变、透明悬浮、标题对齐与多操作项/底部插槽）。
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
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'AppBar 顶部导航栏' : 'AppBar',
      themeController: themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '浅底标准样式（Surface）' : 'Surface Variant',
            description: isZh
                ? '默认白底细分割线，支持双行副标题与带数字徽标操作项'
                : 'Default surface bar with subtitle and badged trailing action',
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
            description: isZh
                ? '自动通过 ZTokens.contrastOn 计算前景色，高亮黄等浅主色也能清晰可读'
                : 'Foreground contrast automatically adapts to injected primary colors',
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
                    title: '渐变导航栏',
                    subtitle: '支持品牌渐变色背景',
                    variant: ZAppBarVariant.gradient,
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
            title: isZh ? '透明悬浮样式（Transparent）' : 'Transparent Overlay',
            description: isZh
                ? '叠加在头图或渐变卡片上方，适合目的地详情或个人中心首页'
                : 'Float over hero backgrounds or destination banners',
            child: _frame(
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      t.primary.withValues(alpha: 0.9),
                      t.primary.withValues(alpha: 0.55),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZAppBar(
                      title: '杭州西湖差旅指南',
                      variant: ZAppBarVariant.transparent,
                      safeAreaTop: false,
                      onBack: () => showZToast(context, '点击返回'),
                      actions: [
                        ZAppBarAction(
                          icon: const Icon(Icons.bookmark_border),
                          onTap: () => showZToast(context, '已收藏指南'),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ZSpacing.s4,
                        ZSpacing.s2,
                        ZSpacing.s4,
                        ZSpacing.s4,
                      ),
                      child: Text(
                        '头部渐变沉浸区 · 与透明导航栏无缝衔接',
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.onPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '标题对齐与无返回按钮' : 'Title Alignment',
            description: isZh
                ? '切换 titleAlignment 适配列表首页（靠左）或二级详情页（居中）'
                : 'Compare start-aligned and centered title placements',
            child: Column(
              children: [
                _frame(
                  ZAppBar(
                    title: '靠左标题（无返回按钮）',
                    titleAlignment: ZAppBarTitleAlignment.start,
                    showBack: false,
                    safeAreaTop: false,
                    actions: [
                      ZAppBarAction(
                        label: '新建',
                        icon: const Icon(Icons.add),
                        onTap: () => showZToast(context, '新建行程'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                _frame(
                  ZAppBar(
                    title: '居中长标题截断测试与副标题展示',
                    subtitle: '2026-12-24 周四',
                    titleAlignment: ZAppBarTitleAlignment.center,
                    safeAreaTop: false,
                    onBack: () => showZToast(context, '点击返回'),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '多右侧操作项与禁用态' : 'Multiple Actions & Disabled',
            description: isZh
                ? '同一导航栏内可组合数字徽标、红点、纯文字及禁用按钮'
                : 'Combine badge, dot, text label, and disabled actions',
            child: _frame(
              ZAppBar(
                title: '审批中心',
                safeAreaTop: false,
                onBack: () => showZToast(context, '点击返回'),
                actions: [
                  ZAppBarAction(
                    icon: const Icon(Icons.filter_list),
                    dot: true,
                    onTap: () => showZToast(context, '筛选审批'),
                  ),
                  ZAppBarAction(
                    icon: const Icon(Icons.mail_outline),
                    badge: '9+',
                    onTap: () => showZToast(context, '查看消息'),
                  ),
                  ZAppBarAction(
                    label: '保存',
                    disabled: true,
                    onTap: () => showZToast(context, '不可点击'),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '底部扩展槽位（SearchBar / Tabs）' : 'Bottom Slots',
            description: isZh
                ? '通过 bottom 嵌入搜索栏或选项卡，保持顶部区域视觉一体化'
                : 'Mount ZSearchBar or ZTabs seamlessly in the bottom slot',
            child: Column(
              children: [
                _frame(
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
                const SizedBox(height: ZSpacing.s3),
                _frame(
                  ZAppBar(
                    title: '我的订单',
                    safeAreaTop: false,
                    showDivider: false,
                    onBack: () => showZToast(context, '点击返回'),
                    bottom: const PreferredSize(
                      preferredSize: Size.fromHeight(44),
                      child: ZTabs(
                        tabs: [
                          ZTabPane(title: '全部'),
                          ZTabPane(title: '待出行', badge: '2'),
                          ZTabPane(title: '已完成'),
                        ],
                      ),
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
