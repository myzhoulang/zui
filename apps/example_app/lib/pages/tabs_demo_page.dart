import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Tabs 标签页独立演示页。
class TabsDemoPage extends StatelessWidget {
  const TabsDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    Widget panel(String text, {double? height}) => Container(
          width: double.infinity,
          height: height,
          padding: const EdgeInsets.all(ZSpacing.s4),
          color: t.surface,
          child: Text(
            text,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: t.textSecondary),
          ),
        );

    return DemoPageScaffold(
      title: isZh ? 'Tabs 标签页' : 'Tabs',
      themeController: themeController,
      padding: const EdgeInsets.only(bottom: ZSpacing.s6 * 2),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础用法' : 'Basic Usage',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s4,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              border: true,
              tabs: [
                ZTabPane(title: '标签 1', content: panel('内容 1')),
                ZTabPane(title: '标签 2', content: panel('内容 2')),
                ZTabPane(title: '标签 3', content: panel('内容 3')),
                ZTabPane(title: '标签 4', content: panel('内容 4')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '两端对齐、徽标与红点' : 'SpaceBetween, Badge & Dot',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              alignment: ZTabsAlignment.spaceBetween,
              border: true,
              tabs: [
                ZTabPane(title: '单程', content: panel('单程筛选视图')),
                ZTabPane(title: '往返', badge: '2', content: panel('往返筛选视图')),
                ZTabPane(title: '多程', dot: true, content: panel('多程筛选视图')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '标签栏滚动' : 'Scrollable Nav',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              swipeThreshold: 4,
              border: true,
              tabs: [
                for (var i = 1; i <= 8; i++)
                  ZTabPane(title: '标签 $i', content: panel('滚动标签页内容 $i')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '禁用标签' : 'Disabled Tab',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              border: true,
              onDisabledTap: (_, __, title) =>
                  showZToast(context, '「$title」已禁用'),
              tabs: [
                ZTabPane(title: '标签 1', content: panel('可用内容 1')),
                ZTabPane(
                  title: '禁用项',
                  disabled: true,
                  content: panel('禁用内容'),
                ),
                ZTabPane(title: '标签 3', content: panel('可用内容 3')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '样式风格（Card）' : 'Card Style',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: ZSpacing.s4),
            child: ZTabs(
              type: ZTabsType.card,
              tabs: [
                ZTabPane(title: '机票', content: panel('机票视图')),
                ZTabPane(title: '火车票', content: panel('火车票视图')),
                ZTabPane(title: '酒店', content: panel('酒店视图')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '收缩布局（Shrink）' : 'Shrink Alignment',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              alignment: ZTabsAlignment.shrink,
              border: true,
              tabs: [
                ZTabPane(title: '全部', content: panel('全部订单')),
                ZTabPane(title: '待付款', content: panel('待付款订单')),
                ZTabPane(title: '待出行', content: panel('待出行订单')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '滑动切换与动画（Swipeable）' : 'Swipeable & Animated',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              border: true,
              swipeable: true,
              animated: true,
              contentHeight: 88,
              tabs: [
                ZTabPane(title: '滑动 1', content: panel('左右滑动切换内容 1')),
                ZTabPane(title: '滑动 2', content: panel('左右滑动切换内容 2')),
                ZTabPane(title: '滑动 3', content: panel('左右滑动切换内容 3')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '异步切换拦截（beforeChange）' : 'BeforeChange Interception',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              border: true,
              beforeChange: (targetIndex, _) {
                if (targetIndex == 2) {
                  showZToast(context, '已拦截切换到「受限标签」');
                  return false;
                }
                return true;
              },
              tabs: [
                ZTabPane(title: '标签 1', content: panel('可正常切换')),
                ZTabPane(title: '标签 2', content: panel('可正常切换')),
                ZTabPane(title: '受限标签', content: panel('不可达')),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '滚动导航联动（Scrollspy）' : 'Scrollspy',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              border: true,
              scrollspy: true,
              contentHeight: 160,
              tabs: [
                ZTabPane(
                  title: '第一段',
                  content: panel('第一段滚动区块（继续向下滚动可联动切换）', height: 110),
                ),
                ZTabPane(
                  title: '第二段',
                  content: panel('第二段滚动区块', height: 110),
                ),
                ZTabPane(
                  title: '第三段',
                  content: panel('第三段滚动区块', height: 140),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '竖向侧边栏（Vertical）' : 'Vertical Sidebar',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s6,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZTabs(
              direction: ZTabsDirection.vertical,
              border: true,
              contentHeight: 200,
              tabs: [
                ZTabPane(title: '热门推荐', content: panel('热门推荐内容')),
                ZTabPane(title: '差规酒店', content: panel('差规酒店内容')),
                ZTabPane(title: '机场附近', content: panel('机场附近内容')),
                ZTabPane(title: '火车站', content: panel('火车站周边内容')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
