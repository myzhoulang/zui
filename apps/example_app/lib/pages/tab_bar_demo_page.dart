import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// TabBar 底部导航栏演示页。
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
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final items = [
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
                items: items,
                currentIndex: _index,
                safeArea: false,
                onTap: (i) => setState(() => _index = i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
