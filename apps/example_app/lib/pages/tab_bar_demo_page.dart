import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// TabBar 底部导航栏演示页（6 组示例：4 项带徽标、5 项紧凑防溢出、动态角标控制、纯图标/无边框、内容区联动骨架、主题与无障碍）。
class TabBarDemoPage extends StatefulWidget {
  const TabBarDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<TabBarDemoPage> createState() => _TabBarDemoPageState();
}

class _TabBarDemoPageState extends State<TabBarDemoPage> {
  int _basicIndex = 0;
  int _fiveIndex = 2;
  int _dynamicIndex = 0;
  int _dynamicBadge = 6;
  bool _dynamicDot = true;
  int _iconOnlyIndex = 0;
  int _shellIndex = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    final basicItems = [
      ZTabBarItem(
        label: isZh ? '首页' : 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      ZTabBarItem(
        label: isZh ? '行程' : 'Trips',
        icon: Icons.route_outlined,
        dot: true,
      ),
      ZTabBarItem(
        label: isZh ? '审批' : 'Approval',
        icon: Icons.fact_check_outlined,
        badgeCount: 6,
      ),
      ZTabBarItem(
        label: isZh ? '我的' : 'Mine',
        icon: Icons.person_outline,
        activeIcon: Icons.person_rounded,
      ),
    ];

    final fiveItems = [
      ZTabBarItem(label: isZh ? '首页' : 'Home', icon: Icons.home_outlined),
      ZTabBarItem(
        label: isZh ? '行程' : 'Trips',
        icon: Icons.route_outlined,
        dot: true,
      ),
      ZTabBarItem(
        label: isZh ? '预订' : 'Book',
        icon: Icons.add_circle_outline,
        activeIcon: Icons.add_circle_rounded,
      ),
      ZTabBarItem(
        label: isZh ? '消息' : 'Msg',
        icon: Icons.chat_bubble_outline,
        badgeCount: 128,
      ),
      ZTabBarItem(
        label: isZh ? '我的' : 'Me',
        icon: Icons.person_outline,
        badgeContent: isZh ? '新' : 'NEW',
      ),
    ];

    final shellTitles = isZh
        ? ['工作台首页', '我的差旅日程', '待我审批单据', '个人中心']
        : ['Workspace', 'My Trips', 'Approvals', 'Profile'];

    return DemoPageScaffold(
      title: isZh ? 'TabBar 底部导航' : 'TabBar',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '底部标签栏与徽标联动' : 'Bottom Tab Bar with Badges',
            description: isZh
                ? '复用 ZBadge 展示角标与红点，适配安全区与键盘左右方向键'
                : 'Reuses ZBadge for counts/dots with safe area and arrow-key traversal',
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: ZTabBar(
                items: basicItems,
                currentIndex: _basicIndex,
                safeArea: false,
                onTap: (i) => setState(() => _basicIndex = i),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '5 项紧凑导航（360px 零溢出）' : 'Compact 5-Tab Bar',
            description: isZh
                ? '同时容纳红点、99+ 封顶数字与文字角标'
                : 'Supports dot, 99+ cap, and text badges on narrow screens',
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: ZTabBar(
                items: fiveItems,
                currentIndex: _fiveIndex,
                safeArea: false,
                onTap: (i) => setState(() => _fiveIndex = i),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '动态徽标控制与一键清零' : 'Dynamic Badge Updates',
            description: isZh
                ? '模拟推送到达后更新角标计数与红点状态'
                : 'Update badge counts and dots dynamically',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.lg),
                  ),
                  child: ZTabBar(
                    safeArea: false,
                    currentIndex: _dynamicIndex,
                    items: [
                      ZTabBarItem(
                        label: isZh ? '首页' : 'Home',
                        icon: Icons.home_outlined,
                      ),
                      ZTabBarItem(
                        label: isZh ? '动态' : 'Feed',
                        icon: Icons.explore_outlined,
                        dot: _dynamicDot,
                      ),
                      ZTabBarItem(
                        label: isZh ? '审批' : 'Approval',
                        icon: Icons.fact_check_outlined,
                        badgeCount: _dynamicBadge,
                      ),
                    ],
                    onTap: (i) => setState(() => _dynamicIndex = i),
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    ZBaseButton(
                      label: isZh ? '审批 +1' : 'Count +1',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(() => _dynamicBadge++),
                    ),
                    ZBaseButton(
                      label: isZh ? '切换红点' : 'Toggle Dot',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () =>
                          setState(() => _dynamicDot = !_dynamicDot),
                    ),
                    ZBaseButton(
                      label: isZh ? '全部已读' : 'Clear All',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(() {
                        _dynamicBadge = 0;
                        _dynamicDot = false;
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '纯图标与无边框悬浮模式' : 'Icon-Only & Borderless',
            description: isZh
                ? '设置 showLabels: false 与 border: false 打造轻盈悬浮导航栏'
                : 'Hide labels and top border for floating navigation styles',
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(ZRadius.pill),
                boxShadow: [
                  BoxShadow(
                    color: ZTokens.pureDark.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(ZRadius.pill),
                child: ZTabBar(
                  items: basicItems,
                  currentIndex: _iconOnlyIndex,
                  showLabels: false,
                  border: false,
                  safeArea: false,
                  onTap: (i) => setState(() => _iconOnlyIndex = i),
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '内容区联动迷你页面骨架' : 'Interactive Shell Preview',
            description: isZh
                ? '点击下方 Tab 切换对应页面视图'
                : 'Switch tab content area interactively',
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: Column(
                children: [
                  Container(
                    height: 110,
                    width: double.infinity,
                    color: t.surface,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          basicItems[_shellIndex].icon,
                          size: 28,
                          color: t.primary,
                        ),
                        const SizedBox(height: ZSpacing.s2),
                        Text(
                          shellTitles[_shellIndex],
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.section.copyWith(
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ZTabBar(
                    items: basicItems,
                    currentIndex: _shellIndex,
                    safeArea: false,
                    onTap: (i) => setState(() => _shellIndex = i),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '无障碍与键盘漫游说明' : 'Accessibility & Focus',
            description: isZh
                ? '内嵌 ZCompositeFocusGroup 支持左右方向键切换焦点，每项满足 ≥ 44px 触控高度'
                : 'Horizontal arrow-key traversal with >= 44px touch targets and selected Semantics',
            child: const ZNoticeBanner(
              tone: ZNoticeBannerTone.info,
              text: '当前示例页均可在右上角一键切换亮/暗主题，验证激活色与未读角标对比度。',
            ),
          ),
        ],
      ),
    );
  }
}
